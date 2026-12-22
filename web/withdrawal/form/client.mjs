const ENDPOINT = "/api/withdrawal";
const MAX_RESPONSE_BYTES = 4096;
const TIMEOUT_MS = 65000;

function retryHint(response) {
  const raw = response.headers.get("retry-after");
  return typeof raw === "string" && /^[0-9]{1,5}$/.test(raw) && Number(raw) >= 1 && Number(raw) <= 86400 ? Number(raw) : null;
}

/**
 * Same-origin only. No redirect, automatic retry or PII in URL.
 * Live submissions omit credentials. The isolated preview may require the
 * Cloud Workstations gateway's existing same-origin session cookie.
 * Preview mode comes exclusively from the served configuration, not the URL.
 */
export function createWithdrawalClient({fetchImpl = globalThis.fetch, timeoutMs = TIMEOUT_MS, preview = false} = {}) {
  if (typeof fetchImpl !== "function" || !Number.isInteger(timeoutMs) || timeoutMs <= 0 || timeoutMs > TIMEOUT_MS ||
      typeof preview !== "boolean") {
    throw new Error("invalid-withdrawal-client");
  }
  const credentials = preview ? "same-origin" : "omit";
  return async function send(payload) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), timeoutMs);
    try {
      const response = await fetchImpl(ENDPOINT, {method: "POST", headers: {"Content-Type": "application/json; charset=utf-8", Accept: "application/json"},
        body: JSON.stringify(payload), credentials, cache: "no-store", redirect: "error",
        referrerPolicy: "no-referrer", signal: controller.signal});
      const jsonType = response.headers.get("content-type");
      const declaredLength = response.headers.get("content-length");
      const empty = {httpStatus: response.status, body: null, retryAfter: retryHint(response)};
      if (!jsonType || !/^application\/json(?:\s*;|$)/i.test(jsonType) ||
          (declaredLength !== null && Number(declaredLength) > MAX_RESPONSE_BYTES)) return empty;
      // Bound the bytes read, not merely the untrusted Content-Length header.
      if (!response.body?.getReader) return empty;
      const reader = response.body.getReader();
      const decoder = new TextDecoder("utf-8", {fatal: true});
      let text = "";
      let bytes = 0;
      try {
        while (true) {
          const {done, value} = await reader.read();
          if (done) break;
          bytes += value.byteLength;
          if (bytes > MAX_RESPONSE_BYTES) { await reader.cancel(); return empty; }
          text += decoder.decode(value, {stream: true});
        }
        text += decoder.decode();
        return {...empty, body: JSON.parse(text)};
      } catch { return empty; }
      finally { reader.releaseLock(); }
    } catch { return {httpStatus: 0, body: null, retryAfter: null}; }
    finally { clearTimeout(timer); }
  };
}
