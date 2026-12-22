const uuidV4 = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/;
const controlsSingle = /[\u0000-\u001f\u007f-\u009f\u2028\u2029\u202a-\u202e\u2066-\u2069]/u;
const controlsMulti = /[\u0000-\u0008\u000b-\u001f\u007f-\u009f\u202a-\u202e\u2066-\u2069]/u;
const unpaired = /[\ud800-\udfff]/u;
export const FORM_FIELDS = Object.freeze(["name", "contract", "email"]);
const CONFIRMATIONS = new Set(["smtp-accepted", "pending", "not-confirmed"]);
const encoder = new TextEncoder();
const language = (value) => value === "de" || value === "en";

function normalizeText(raw, limit, multiline) {
  if (typeof raw !== "string" || raw.length > 2 * limit) return null;
  const cleaned = raw.replace(/\r\n?/g, "\n").normalize("NFC");
  const value = cleaned.trim();
  if (!value || [...value].length > limit || (multiline ? controlsMulti : controlsSingle).test(cleaned) ||
      unpaired.test(value)) return null;
  return value;
}

function normalizeEmail(raw) {
  if (typeof raw !== "string" || raw.length > 512 || /[\u0000-\u001f\u007f-\u009f\u2028\u2029]/u.test(raw)) return null;
  const email = raw.trim();
  const separator = email.lastIndexOf("@");
  if (separator <= 0 || separator === email.length - 1) return null;
  const local = email.slice(0, separator);
  const rawDomain = email.slice(separator + 1);
  if (!/^[\p{L}\p{M}\p{N}.\-\u3002\uff0e\uff61]+$/u.test(rawDomain)) return null;
  let domain;
  try { domain = new URL(`https://${rawDomain}/`).hostname.toLowerCase(); } catch { return null; }
  const labels = domain.split(".");
  const atom = /^[\p{L}\p{M}\p{N}!#$%&'*+/=?^_`{|}~.-]+$/u;
  if (!atom.test(local) || local.startsWith(".") || local.endsWith(".") || local.includes("..") ||
      encoder.encode(local).length > 64 || labels.length < 2 ||
      labels.some((label) => !/^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$/.test(label)) ||
      encoder.encode(`${local}@${domain}`).length > 254) return null;
  return `${local}@${domain}`;
}

export function validateFields(input) {
  const values = {name: normalizeText(input?.name, 160, false),
    contract: normalizeText(input?.contract, 600, true), email: normalizeEmail(input?.email)};
  const errors = FORM_FIELDS.filter((field) => values[field] === null);
  return {values: errors.length ? null : Object.freeze(values), errors};
}

export function initialLanguage({requested, saved, browser}) {
  return language(requested) ? requested : language(saved) ? saved :
    typeof browser === "string" && browser.toLowerCase().startsWith("de") ? "de" : "en";
}

export function validReceipt(value, requestId) {
  if (!value || typeof value !== "object" || Array.isArray(value) || value.status !== "accepted" ||
      value.requestId !== requestId || typeof requestId !== "string" || requestId.length !== 36 ||
      !uuidV4.test(requestId) || !CONFIRMATIONS.has(value.confirmation) ||
      typeof value.receivedAt !== "string") return null;
  const ms = Date.parse(value.receivedAt);
  if (!Number.isSafeInteger(ms) || ms < 0 || new Date(ms).toISOString() !== value.receivedAt) return null;
  // Copy only the expected receipt fields. Never render unrelated response fields.
  return Object.freeze({requestId, receivedAt: value.receivedAt, confirmation: value.confirmation});
}

function issueFrom(result) {
  const body = result?.body;
  const envelope = body?.status === "unconfirmed";
  const code = envelope && ["rate-limited", "temporarily-busy", "request-conflict", "invalid-request"].includes(body.code) ? body.code : "unavailable";
  const field = envelope && FORM_FIELDS.includes(body.field) ? body.field : null;
  const seconds = Number.isInteger(result?.retryAfter) && result.retryAfter >= 1 && result.retryAfter <= 86400 ? result.retryAfter : null;
  return Object.freeze({code, field, retryAfter: seconds});
}

/** A single in-memory declaration lifecycle, never persisted to browser storage. */
export function createWithdrawalFlow({createId, send}) {
  if (typeof createId !== "function" || typeof send !== "function") throw new Error("invalid-withdrawal-flow");
  let phase = "editing";
  let draft = null;
  let payload = null;
  let receipt = null;
  let issue = null;
  let attempts = 0;
  const state = () => Object.freeze({phase, draft, payload, receipt, issue, attempts});
  const canRetry = () => (phase === "unconfirmed" || (phase === "accepted" && receipt.confirmation !== "smtp-accepted")) &&
    issue?.code !== "request-conflict";

  function review(input) {
    if (phase !== "editing") return {errors: [], state: state()};
    const validation = validateFields(input);
    if (validation.errors.length) return {errors: validation.errors, state: state()};
    draft = validation.values;
    issue = null;
    phase = "review";
    return {errors: [], state: state()};
  }
  function edit() {
    if (phase === "review" || phase === "correctable") {
      phase = "editing";
      // Only a definitive first-submission validation rejection permits a new
      // payload. No correction path is offered after a possibly accepted send.
      payload = null; receipt = null; attempts = 0;
      issue = null;
    }
    return state();
  }
  async function submit(locale) {
    if (phase !== "review" && !canRetry()) return state();
    if (payload === null) {
      try {
        const id = createId();
        if (typeof id !== "string" || id.length !== 36 || !uuidV4.test(id) || !language(locale)) throw new Error("invalid-id");
        payload = Object.freeze({requestId: id, ...draft, locale, confirmed: true});
      } catch {
        issue = Object.freeze({code: "id-error", field: null, retryAfter: null});
        return state();
      }
    }
    phase = "sending";
    issue = null;
    attempts += 1;
    let result;
    try { result = await send(payload); } catch { result = null; }
    const next = result?.httpStatus === 200 ? validReceipt(result.body, payload.requestId) : null;
    if (next && (!receipt || next.receivedAt === receipt.receivedAt)) {
      // A stale or inconsistent response must not downgrade an accepted SMTP state.
      receipt = receipt?.confirmation === "smtp-accepted" ? receipt : next;
      phase = "accepted";
      return state();
    }
    issue = issueFrom(result);
    if (receipt) {
      // A failed refresh never withdraws the previously confirmed receipt.
      phase = "accepted";
    } else if (attempts === 1 && result?.httpStatus === 400 && issue.code === "invalid-request" && issue.field) {
      phase = "correctable";
    } else {
      phase = "unconfirmed";
    }
    return state();
  }
  return Object.freeze({state, review, edit, submit, canRetry});
}

export function receiptText({payload, receipt, strings, preview = false}) {
  if (!payload || !receipt || !strings || payload.requestId !== receipt.requestId) throw new Error("invalid-receipt");
  const mail = receipt.confirmation === "smtp-accepted" ? strings.mailAccepted : receipt.confirmation === "pending" ? strings.mailPending : strings.mailUnconfirmed;
  return [preview ? strings.downloadPreview : null, strings.downloadTitle, "",
    `${strings.referenceLabel}: ${receipt.requestId}`, `${strings.receivedLabel}: ${receipt.receivedAt}`,
    `${strings.receiptLanguage}: ${payload.locale}`, strings.declaration,
    `${strings.nameLabel}: ${payload.name}`, `${strings.contractLabel}:`, payload.contract,
    `${strings.emailLabel}: ${payload.email}`, "", mail, strings.receiptCaveat, "support@filalog.de", "",
  ].filter((line) => line !== null).join("\n");
}
