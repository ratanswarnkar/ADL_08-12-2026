// PCHAT WhatsApp gateway provider (https://whatsapp-gateway.example).
//
// Sends our own OTP text through the "send-message" endpoint:
//   POST WHATSAPP_API_URL   Content-Type: application/json
//   { "api_key": "...", "sender": "91XXXXXXXXXX", "number": "91XXXXXXXXXX", "message": "..." }
//
// POST + JSON body keeps the API key out of URLs, proxy logs and access logs.
//
// Response handling is deliberately conservative because the public API
// reference is behind the PCHAT dashboard login and could not be verified:
//   - Success ONLY when the JSON body has status === true (or "true"/"success").
//   - Explicit failures (status false) are "definite": nothing was sent.
//   - Timeouts, 5xx and unparseable bodies are "ambiguous": the message MAY
//     have been sent, so we never retry automatically (no duplicate messages).
//
// Environment:
//   WHATSAPP_API_URL        default https://whatsapp-gateway.example/send-message
//   WHATSAPP_API_KEY        secret, backend only
//   WHATSAPP_SENDER         sender number, digits with country code (e.g. 91XXXXXXXXXX)
//   WHATSAPP_API_TIMEOUT_MS default 10000 (3000-30000)
//
// Never log: the API key, the message body (it contains the OTP) or full
// recipient numbers.

export class ProviderError extends Error {
  /**
   * @param {"CONFIG"|"INVALID_RECIPIENT"|"DISCONNECTED"|"REJECTED"|"UNAVAILABLE"|"AMBIGUOUS"} kind
   * @param {boolean} definite true -> provider certainly did not send the message
   */
  constructor(kind, definite, detail) {
    super(`WhatsApp provider ${kind}`);
    this.kind = kind;
    this.definite = definite;
    this.detail = detail;
  }
}

const DEFAULT_URL = "https://whatsapp-gateway.example/send-message";

function conf() {
  const timeout = parseInt(process.env.WHATSAPP_API_TIMEOUT_MS, 10);
  return {
    url: (process.env.WHATSAPP_API_URL || DEFAULT_URL).trim(),
    apiKey: (process.env.WHATSAPP_API_KEY || "").trim(),
    sender: String(process.env.WHATSAPP_SENDER || "").replace(/[^\d]/g, ""),
    timeoutMs: Number.isFinite(timeout) ? Math.min(30000, Math.max(3000, timeout)) : 10000
  };
}

function validUrl(u) {
  try {
    return new URL(u).protocol === "https:";
  } catch {
    return false;
  }
}

/** Provider messages may echo input; strip long digit runs before logging. */
const sanitize = s => String(s ?? "").replace(/\d{4,}/g, "<digits>").slice(0, 200);

const mask = digits => `${digits.slice(0, 4)}******${digits.slice(-2)}`;

function classifyFailure(msg) {
  const m = String(msg || "").toLowerCase();
  if (/api.?key|apikey|unauthori[sz]ed|invalid key|token|forbidden|expired plan|subscription|quota|balance|credit/.test(m)) {
    return "CONFIG";
  }
  if (/not (registered|exist|on whatsapp|a whatsapp)|invalid (number|recipient|phone)|number.*(invalid|not found)/.test(m)) {
    return "INVALID_RECIPIENT";
  }
  if (/disconnect|not connected|device|session|logged out|qr|scan|offline|sender.*(not|invalid)/.test(m)) {
    return "DISCONNECTED";
  }
  return "REJECTED";
}

function isSuccess(body) {
  if (!body || typeof body !== "object") return false;
  const s = body.status;
  return s === true || s === "true" || String(s).toLowerCase() === "success";
}

export default {
  name: "pchat",
  managesOtp: false,

  ready() {
    const c = conf();
    return Boolean(c.apiKey) && /^\d{10,15}$/.test(c.sender) && validUrl(c.url);
  },

  /** Non-secret configuration summary for diagnostics. */
  describe() {
    const c = conf();
    return {
      provider: "pchat",
      url: validUrl(c.url) ? new URL(c.url).origin + new URL(c.url).pathname : "invalid",
      api_key_configured: Boolean(c.apiKey),
      sender: c.sender ? mask(c.sender) : "missing",
      sender_valid: /^\d{10,15}$/.test(c.sender),
      timeout_ms: c.timeoutMs
    };
  },

  /**
   * @param {{to: string, message: string}} p  to = E.164 (+91...)
   * Resolves on confirmed acceptance; throws ProviderError otherwise.
   */
  async sendText({ to, message }) {
    const c = conf();
    if (!this.ready()) throw new ProviderError("CONFIG", true, "provider not configured");
    const number = String(to).replace(/[^\d]/g, "");

    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), c.timeoutMs);
    let res;
    try {
      res = await fetch(c.url, {
        method: "POST",
        headers: { "Content-Type": "application/json", Accept: "application/json" },
        body: JSON.stringify({ api_key: c.apiKey, sender: c.sender, number, message }),
        signal: controller.signal,
        redirect: "error"
      });
    } catch (err) {
      clearTimeout(timer);
      const code = err?.cause?.code || err?.code || err?.name;
      // Failed before the request reached the provider -> definitely not sent.
      if (["ENOTFOUND", "ECONNREFUSED", "EAI_AGAIN", "ERR_INVALID_URL", "CERT_HAS_EXPIRED"].includes(code)) {
        console.error(`[whatsapp/pchat] unreachable (${code}) to=${mask(number)}`);
        throw new ProviderError("UNAVAILABLE", true, code);
      }
      // Timeout / reset mid-request -> the message may or may not have gone out.
      console.error(`[whatsapp/pchat] no response (${code}) to=${mask(number)}`);
      throw new ProviderError("AMBIGUOUS", false, code);
    }

    let text = "";
    try {
      text = await res.text();
    } catch {
      /* body read failed */
    } finally {
      clearTimeout(timer);
    }
    let body = null;
    try {
      body = JSON.parse(text);
    } catch {
      /* non-JSON */
    }

    if (res.ok && isSuccess(body)) {
      console.log(`[whatsapp/pchat] accepted http=${res.status} to=${mask(number)}`);
      return { accepted: true, providerMessage: sanitize(body.msg ?? body.message) };
    }

    const providerMsg = sanitize(body?.msg ?? body?.message ?? body?.error ?? text);
    if (res.status >= 500 || (res.ok && body === null)) {
      console.error(`[whatsapp/pchat] unclear response http=${res.status} to=${mask(number)} msg="${providerMsg}"`);
      throw new ProviderError("AMBIGUOUS", false, providerMsg);
    }
    const kind = res.status === 401 || res.status === 403 ? "CONFIG" : classifyFailure(providerMsg);
    console.error(`[whatsapp/pchat] rejected http=${res.status} kind=${kind} to=${mask(number)} msg="${providerMsg}"`);
    throw new ProviderError(kind, true, providerMsg);
  },

  async sendOtp({ to, message }) {
    return this.sendText({ to, message });
  }
};
