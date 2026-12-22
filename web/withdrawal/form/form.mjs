import {mode} from "./config.mjs";
import {copy} from "./copy.mjs";
import {FORM_FIELDS, createWithdrawalFlow, initialLanguage, receiptText} from "./model.mjs";
import {createWithdrawalClient} from "./client.mjs";

const $ = (id) => document.getElementById(id);
const preview = mode === "preview";
const enabled = preview || mode === "live";
const flow = enabled ? createWithdrawalFlow({createId: () => globalThis.crypto.randomUUID(), send: createWithdrawalClient({preview})}) : null;
const fields = {name: $("person-name"), contract: $("contract"), email: $("confirmation-email")};
let locale;
let invalid = [];
let savedLanguage;
try { savedLanguage = localStorage.getItem("filalog-language"); } catch { /* Optional existing language preference. */ }
locale = initialLanguage({requested: new URLSearchParams(location.search).get("lang"), saved: savedLanguage, browser: navigator.language});

function text(id, value) { $(id).textContent = value; }
function show(id, visible) { $(id).hidden = !visible; }
function focus(id) { $(id).focus(); }
function translations() {
  const strings = copy[locale];
  document.documentElement.lang = locale;
  document.title = `${preview ? strings.previewPrefix : ""}${strings.title} – FilaLog`;
  for (const element of document.querySelectorAll("[data-copy]")) {
    element.textContent = strings[element.dataset.copy];
  }
  for (const lang of ["de", "en"]) $("language-" + lang).setAttribute("aria-pressed", String(lang === locale));
  $("provider-link").href = `/withdrawal/?lang=${locale}`;
  $("privacy-link").href = `/privacy/?lang=${locale}`;
}
function changeLanguage(lang) {
  locale = lang;
  // Only an explicit language choice is persisted, never declaration fields.
  try { localStorage.setItem("filalog-language", lang); } catch { /* Optional. */ }
  render();
}
function validationMessages() {
  for (const field of FORM_FIELDS) {
    const bad = invalid.includes(field);
    fields[field].setAttribute("aria-invalid", String(bad));
    text(`${field}-error`, bad ? copy[locale][`${field}Error`] : "");
    show(`${field}-error`, bad);
  }
}
function fillDetails(prefix, details) {
  for (const field of FORM_FIELDS) text(`${prefix}-${field}`, details[field]);
}
function render(moveFocus = false) {
  translations();
  const strings = copy[locale];
  show("preview-notice", preview);
  show("unavailable", !enabled);
  if (!flow) return;
  const s = flow.state();
  updateNavigationWarning();
  const editing = s.phase === "editing";
  const reviewing = s.phase === "review";
  const sending = s.phase === "sending";
  show("entry", editing);
  show("review", reviewing);
  show("result", !editing && !reviewing);
  $("entry-fields").disabled = !editing;
  $("confirm-button").disabled = !reviewing;
  $("result").setAttribute("aria-busy", String(sending));
  validationMessages();
  if (editing) { if (moveFocus) focus("entry-title"); return; }
  if (reviewing) {
    fillDetails("review", s.draft);
    const idError = s.issue?.code === "id-error";
    text("review-error", idError ? strings.idError : "");
    show("review-error", idError);
    if (moveFocus) focus("review-title");
    return;
  }
  const prefix = preview ? strings.previewPrefix : "";
  let heading;
  let description;
  if (s.receipt) {
    heading = strings.acceptedTitle;
    description = strings.acceptedBody;
  } else if (sending) {
    heading = strings.sendingTitle;
    description = strings.sendingBody;
  } else if (s.phase === "correctable") {
    heading = strings.correctableTitle;
    description = strings.correctableBody;
  } else {
    heading = strings.unconfirmedTitle;
    description = strings.unconfirmedBody;
  }
  text("result-title", prefix + heading);
  text("result-description", description);
  show("receipt-details", Boolean(s.receipt));
  show("pending-reference", !s.receipt && !!s.payload);
  text("pending-id", s.payload?.requestId || "");
  if (s.receipt) {
    text("receipt-id", s.receipt.requestId);
    text("receipt-time", s.receipt.receivedAt);
    fillDetails("receipt", s.payload);
    const mail = sending ? strings.mailChecking : s.receipt.confirmation === "smtp-accepted" ? strings.mailAccepted :
      s.receipt.confirmation === "pending" ? strings.mailPending : strings.mailUnconfirmed;
    text("receipt-mail", preview ? strings.previewPrefix + mail : mail);
  }
  let issue = "";
  if (s.issue) {
    if (s.receipt) issue = strings.mailCheckFailed;
    if (s.issue.code === "rate-limited" || s.issue.code === "temporarily-busy") issue += `${issue ? " " : ""}${strings.rateLimited}`;
    else if (s.issue.code === "request-conflict") issue += `${issue ? " " : ""}${strings.conflict}`;
    else if (s.phase === "correctable" && s.issue.field) issue = strings[`${s.issue.field}Error`];
    else if (!issue) issue = strings.genericIssue;
  }
  text("result-issue", issue);
  show("result-issue", Boolean(issue));
  text("retry-hint", s.issue?.retryAfter ? strings.retryHint(s.issue.retryAfter) : "");
  show("retry-hint", Boolean(s.issue?.retryAfter));
  show("download-button", Boolean(s.receipt));
  show("retry-button", flow.canRetry());
  text("retry-button", s.receipt ? strings.retryMail : strings.retry);
  show("correct-button", s.phase === "correctable");
  $("retry-button").disabled = sending;
  $("download-button").disabled = false;
  if (moveFocus) focus("result-title");
}

$("language-de").addEventListener("click", () => changeLanguage("de"));
$("language-en").addEventListener("click", () => changeLanguage("en"));
$("withdrawal-form").addEventListener("submit", (event) => {
  event.preventDefault();
  if (!flow) return;
  const input = Object.fromEntries(FORM_FIELDS.map((field) => [field, fields[field].value]));
  const result = flow.review(input);
  invalid = result.errors;
  render(!invalid.length);
  if (invalid.length) fields[invalid[0]].focus();
});
for (const field of FORM_FIELDS) fields[field].addEventListener("input", () => {
  invalid = invalid.filter((value) => value !== field);
  validationMessages();
});
function edit() {
  if (!flow) return;
  const previous = flow.state();
  const s = flow.edit();
  if (s.phase !== "editing") return;
  invalid = previous.phase === "correctable" && previous.issue?.field ? [previous.issue.field] : [];
  if (s.draft) for (const field of FORM_FIELDS) fields[field].value = s.draft[field];
  render(true);
  if (invalid.length) fields[invalid[0]].focus();
}
$("edit-button").addEventListener("click", edit);
$("correct-button").addEventListener("click", edit);
async function submit() {
  if (!flow) return;
  const promise = flow.submit(locale);
  render(true);
  await promise;
  render(true);
}
$("confirm-button").addEventListener("click", submit);
$("retry-button").addEventListener("click", submit);
$("download-button").addEventListener("click", () => {
  const s = flow?.state();
  if (!s?.receipt) return;
  const value = receiptText({payload: s.payload, receipt: s.receipt, strings: copy[locale], preview});
  const url = URL.createObjectURL(new Blob([value], {type: "text/plain;charset=utf-8"}));
  const link = document.createElement("a");
  link.href = url;
  link.download = `${preview ? "TEST-" : ""}FilaLog-Widerruf-${s.receipt.requestId}.txt`;
  document.body.append(link);
  link.click();
  link.remove();
  setTimeout(() => URL.revokeObjectURL(url), 1000);
});
// Install a navigation warning only while the result is uncertain. Modern
// browsers may suppress this warning, so the interface also explains it.
function onBeforeUnload(event) {
  event.preventDefault();
  event.returnValue = "";
}
let warningInstalled = false;
function updateNavigationWarning() {
  const s = flow?.state();
  const needed = !!s && !s.receipt && ["unconfirmed", "sending"].includes(s.phase);
  if (needed && !warningInstalled) window.addEventListener("beforeunload", onBeforeUnload);
  else if (!needed && warningInstalled) window.removeEventListener("beforeunload", onBeforeUnload);
  warningInstalled = needed;
}
render();
