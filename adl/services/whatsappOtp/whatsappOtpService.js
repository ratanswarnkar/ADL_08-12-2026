// Provider-independent WhatsApp OTP service.
//
// Configuration (all via environment, nothing hardcoded; legacy names in brackets):
//   WHATSAPP_OTP_ENABLED=true|false          master switch (default false)
//   WHATSAPP_PROVIDER=disabled|mock|pchat     [WHATSAPP_OTP_PROVIDER]
//   WHATSAPP_OTP_EXPIRY_SECONDS=300           code lifetime [WHATSAPP_OTP_TTL_SECONDS]
//   WHATSAPP_OTP_RESEND_SECONDS=60            resend cooldown
//   WHATSAPP_OTP_MAX_ATTEMPTS=5               wrong codes before the code is burned
//   WHATSAPP_OTP_LENGTH=6                     only 6 is supported (the app has 6 boxes)
//   WHATSAPP_OTP_HMAC_SECRET=<random>         pepper for stored code hashes
//   WHATSAPP_OTP_DAILY_LIMIT_PER_PHONE=10     sends per number per 24 h
//   WHATSAPP_OTP_GLOBAL_HOURLY_LIMIT=300      sends per hour across all numbers (cost guard)
//   WHATSAPP_OTP_ALLOWED_NUMBERS=+91...,+91.. optional allowlist (E.164, comma separated).
//                                            When set, codes are sent ONLY to these numbers
//                                            (authorized-testing mode). Empty = everyone.
//   + provider-specific variables (see providers/*.js)
//
// Guarantees:
//   - Codes from crypto.randomInt (CSPRNG), stored only as HMAC-SHA256 in Redis
//     with a TTL; never logged and never returned by the API.
//   - One send per number per cooldown window, enforced atomically (SET NX), so
//     double taps / parallel requests cannot send two messages.
//   - A new request replaces the previous code (old codes stop working).
//   - Attempts counted atomically (INCR) per request; the code is burned at the limit.
//   - Single use: only the request that actually deletes the record (DEL == 1) wins.
//   - Ambiguous provider failures (timeout etc.) are never retried automatically.
import crypto from "crypto";
import redis from "../../config/redis.js";
import { getProvider } from "./providers/index.js";
import { ProviderError } from "./providers/pchatProvider.js";

const OTP_LENGTH = 6;

const cfg = () => ({
  enabled: String(process.env.WHATSAPP_OTP_ENABLED).toLowerCase() === "true",
  ttl: clampInt(process.env.WHATSAPP_OTP_EXPIRY_SECONDS ?? process.env.WHATSAPP_OTP_TTL_SECONDS, 300, 60, 900),
  resend: clampInt(process.env.WHATSAPP_OTP_RESEND_SECONDS, 60, 30, 600),
  maxAttempts: clampInt(process.env.WHATSAPP_OTP_MAX_ATTEMPTS, 5, 1, 10),
  dailyPerPhone: clampInt(process.env.WHATSAPP_OTP_DAILY_LIMIT_PER_PHONE, 10, 1, 50),
  globalHourly: clampInt(process.env.WHATSAPP_OTP_GLOBAL_HOURLY_LIMIT, 300, 1, 100000),
  allowlist: String(process.env.WHATSAPP_OTP_ALLOWED_NUMBERS || "")
    .split(",")
    .map(n => n.trim().replace(/[^\d]/g, ""))
    .filter(Boolean)
    .map(d => `+${d}`),
  lengthOk: !process.env.WHATSAPP_OTP_LENGTH || parseInt(process.env.WHATSAPP_OTP_LENGTH, 10) === OTP_LENGTH,
  secret: process.env.WHATSAPP_OTP_HMAC_SECRET || process.env.JWT_SECRET || ""
});

function clampInt(v, def, min, max) {
  const n = parseInt(v, 10);
  if (!Number.isFinite(n)) return def;
  return Math.min(max, Math.max(min, n));
}

export class OtpError extends Error {
  constructor(code, message, httpStatus = 400, extra = {}) {
    super(message);
    this.code = code;
    this.httpStatus = httpStatus;
    this.extra = extra;
  }
}

/**
 * Normalise to E.164. India (+91) requires a 10-digit mobile starting 6-9.
 * Returns { e164, national, countryCode, dbPhone } where dbPhone is the format
 * stored in users.phone (10-digit national for India, E.164 digits otherwise).
 */
export function normalizePhone(countryCode, number) {
  const cc = String(countryCode ?? "+91").replace(/[^\d]/g, "") || "91";
  let digits = String(number ?? "").replace(/[^\d]/g, "");
  if (!/^\d{1,4}$/.test(cc)) throw new OtpError("INVALID_PHONE", "Please choose a valid country code.");
  if (cc === "91") {
    if (digits.length === 12 && digits.startsWith("91")) digits = digits.slice(2);
    if (digits.length === 11 && digits.startsWith("0")) digits = digits.slice(1);
    if (!/^[6-9]\d{9}$/.test(digits)) {
      throw new OtpError("INVALID_PHONE", "Please enter a valid 10-digit Indian mobile number.");
    }
    return { e164: `+91${digits}`, national: digits, countryCode: "+91", dbPhone: digits };
  }
  if (digits.startsWith(cc) && digits.length > cc.length + 6) digits = digits.slice(cc.length);
  digits = digits.replace(/^0+/, "");
  const full = `${cc}${digits}`;
  if (!/^\d{8,15}$/.test(full) || digits.length < 6) {
    throw new OtpError("INVALID_PHONE", "Please enter a valid mobile number.");
  }
  return { e164: `+${full}`, national: digits, countryCode: `+${cc}`, dbPhone: full };
}

/** "+91 98******10" style mask for responses and logs. */
export function maskPhone(phone) {
  const n = phone.national;
  return `${phone.countryCode} ${n.slice(0, 2)}${"*".repeat(Math.max(0, n.length - 4))}${n.slice(-2)}`;
}

/** WhatsApp-formatted OTP message. */
export function buildOtpMessage(code, ttlSeconds) {
  const mins = Math.max(1, Math.round(ttlSeconds / 60));
  return [
    "*ADL VOICE CHAT*",
    "",
    "Your secure login verification code is:",
    "",
    `*${code}*`,
    "",
    `This code is valid for ${mins} minute${mins === 1 ? "" : "s"}.`,
    "",
    "For your security, do not share this code with anyone.",
    "",
    "If you did not request this code, please ignore this message.",
    "",
    "*ADL Voice Chat – Security Team*"
  ].join("\n");
}

const keys = e164 => ({
  otp: `wa_otp:code:${e164}`,
  cooldown: `wa_otp:cooldown:${e164}`,
  attempts: requestId => `wa_otp:attempts:${e164}:${requestId}`,
  daily: `wa_otp:daily:${e164}`,
  global: `wa_otp:global:${new Date().toISOString().slice(0, 13)}`
});

const hashCode = (secret, e164, requestId, code) =>
  crypto.createHmac("sha256", secret).update(`${e164}|${requestId}|${code}`).digest("hex");

export function whatsappOtpStatus() {
  const c = cfg();
  const provider = getProvider();
  return { enabled: c.enabled && provider.ready() && Boolean(c.secret) && c.lengthOk, provider: provider.name };
}

/** Non-secret diagnostics (never includes the API key). */
export function whatsappOtpDiagnostics() {
  const c = cfg();
  const provider = getProvider();
  return {
    enabled_flag: c.enabled,
    provider: provider.name,
    provider_ready: provider.ready(),
    provider_config: typeof provider.describe === "function" ? provider.describe() : undefined,
    hmac_secret_configured: Boolean(c.secret),
    dedicated_hmac_secret: Boolean(process.env.WHATSAPP_OTP_HMAC_SECRET),
    otp_length_ok: c.lengthOk,
    expiry_seconds: c.ttl,
    resend_seconds: c.resend,
    max_attempts: c.maxAttempts,
    daily_limit_per_phone: c.dailyPerPhone,
    global_hourly_limit: c.globalHourly,
    allowlist_mode: c.allowlist.length > 0,
    allowlisted_numbers: c.allowlist.length,
    effective_enabled: whatsappOtpStatus().enabled
  };
}

function assertEnabled() {
  const c = cfg();
  const provider = getProvider();
  if (!whatsappOtpStatus().enabled) {
    throw new OtpError(
      "NOT_CONFIGURED",
      "WhatsApp login is not available yet. Please use another sign-in option.",
      503
    );
  }
  return { c, provider };
}

/** Increment a windowed counter; returns the new count. */
async function bump(key, windowSec) {
  const n = await redis.incr(key);
  if (n === 1) await redis.expire(key, windowSec);
  return n;
}

/**
 * Send (or resend) a code.
 * Returns { requestId, expiresIn, resendIn, deliveryConfirmed }.
 */
export async function requestOtp(phone) {
  const { c, provider } = assertEnabled();
  if (c.allowlist.length && !c.allowlist.includes(phone.e164)) {
    // Authorized-testing mode: nothing is sent and no counters are touched.
    throw new OtpError(
      "NOT_ALLOWED",
      "WhatsApp login is currently limited to authorized test numbers. Please use another sign-in option.",
      403
    );
  }
  const k = keys(phone.e164);
  const requestId = crypto.randomUUID();

  // Atomic per-number lock: only one send per cooldown window, even for parallel requests.
  const locked = await redis.set(k.cooldown, requestId, "EX", c.resend, "NX");
  if (locked !== "OK") {
    const ttl = await redis.ttl(k.cooldown);
    const wait = ttl > 0 ? ttl : c.resend;
    throw new OtpError("RESEND_COOLDOWN", `Please wait ${wait}s before requesting a new code.`, 429, {
      retry_after: wait
    });
  }

  const releaseLock = async () => {
    // Only release our own lock.
    if ((await redis.get(k.cooldown)) === requestId) await redis.del(k.cooldown);
  };

  // Abuse / cost limits (counted only for requests that got the lock).
  if ((await bump(k.daily, 86400)) > c.dailyPerPhone) {
    throw new OtpError("DAILY_LIMIT", "Too many codes requested for this number today. Please try again tomorrow.", 429);
  }
  if ((await bump(k.global, 3600)) > c.globalHourly) {
    await releaseLock();
    console.error("[whatsapp-otp] global hourly send limit reached");
    throw new OtpError("BUSY", "WhatsApp login is busy right now. Please try again in a few minutes.", 503);
  }

  if (provider.managesOtp) {
    const ref = await provider.startVerification({ to: phone.e164 });
    await redis.set(k.otp, JSON.stringify({ requestId, providerRef: ref ?? null }), "EX", c.ttl);
    return { requestId, expiresIn: c.ttl, resendIn: c.resend, deliveryConfirmed: true };
  }

  const code = String(crypto.randomInt(0, 10 ** OTP_LENGTH)).padStart(OTP_LENGTH, "0");
  const record = { requestId, hash: hashCode(c.secret, phone.e164, requestId, code) };
  // Store before sending, so a code that arrives is always verifiable. A new
  // request replaces (and so invalidates) any previous code.
  await redis.set(k.otp, JSON.stringify(record), "EX", c.ttl);

  try {
    await provider.sendOtp({ to: phone.e164, code, ttlSeconds: c.ttl, message: buildOtpMessage(code, c.ttl) });
  } catch (err) {
    const definite = err instanceof ProviderError ? err.definite : false;
    if (definite) {
      // Nothing was sent: drop our record and lock so the user can fix and retry.
      const raw = await redis.get(k.otp);
      if (raw && JSON.parse(raw).requestId === requestId) await redis.del(k.otp);
      await releaseLock();
      const kind = err.kind;
      if (kind === "INVALID_RECIPIENT") {
        throw new OtpError("NOT_ON_WHATSAPP", "This number does not appear to be on WhatsApp. Please check the number.", 400);
      }
      if (kind === "CONFIG" || kind === "DISCONNECTED") {
        throw new OtpError("PROVIDER_UNAVAILABLE", "WhatsApp login is temporarily unavailable. Please use another sign-in option.", 503);
      }
      throw new OtpError("PROVIDER_ERROR", "Could not send the WhatsApp code. Please try again.", 502);
    }
    // Ambiguous: the message may have been delivered. Keep the code valid and the
    // cooldown in place; never retry automatically (no duplicate messages).
    console.warn(`[whatsapp-otp] delivery unconfirmed to=${maskPhone(phone)} (${err?.kind || err?.message})`);
    return { requestId, expiresIn: c.ttl, resendIn: c.resend, deliveryConfirmed: false };
  }

  return { requestId, expiresIn: c.ttl, resendIn: c.resend, deliveryConfirmed: true };
}

/** Verify a code. Single use: exactly one successful verification per code. */
export async function verifyOtp(phone, requestId, code) {
  const { c, provider } = assertEnabled();
  const k = keys(phone.e164);
  if (!new RegExp(`^\\d{${OTP_LENGTH}}$`).test(String(code ?? ""))) {
    throw new OtpError("INVALID_OTP", "Please enter the 6-digit code you received on WhatsApp.");
  }
  if (typeof requestId !== "string" || !/^[0-9a-f-]{36}$/i.test(requestId)) {
    throw new OtpError("OTP_EXPIRED", "This code is no longer valid. Please request a new one.", 410);
  }

  const raw = await redis.get(k.otp);
  if (!raw) throw new OtpError("OTP_EXPIRED", "This code has expired. Please request a new one.", 410);
  const record = JSON.parse(raw);
  if (record.requestId !== requestId) {
    throw new OtpError("OTP_EXPIRED", "This code is no longer valid. Please request a new one.", 410);
  }

  // Atomic attempt counter: parallel guesses cannot exceed the limit.
  const attempts = await bump(k.attempts(requestId), c.ttl);
  if (attempts > c.maxAttempts) {
    await redis.del(k.otp);
    throw new OtpError("TOO_MANY_ATTEMPTS", "Too many wrong attempts. Please request a new code.", 429);
  }

  let ok;
  if (provider.managesOtp) {
    ok = await provider.checkVerification({ to: phone.e164, code: String(code), ref: record.providerRef });
  } else {
    const expected = Buffer.from(record.hash, "hex");
    const actual = Buffer.from(hashCode(c.secret, phone.e164, requestId, String(code)), "hex");
    ok = expected.length === actual.length && crypto.timingSafeEqual(expected, actual);
  }

  if (!ok) {
    const left = c.maxAttempts - attempts;
    if (left <= 0) {
      await redis.del(k.otp);
      throw new OtpError("TOO_MANY_ATTEMPTS", "Too many wrong attempts. Please request a new code.", 429);
    }
    throw new OtpError("INVALID_OTP", "Incorrect code. Please try again.", 400, { attempts_left: left });
  }

  // Single use: atomic compare-and-delete of exactly this record. Only one
  // caller can succeed, and a newer code requested meanwhile is never removed.
  const removed = await redis.eval(
    'if redis.call("GET", KEYS[1]) == ARGV[1] then return redis.call("DEL", KEYS[1]) else return 0 end',
    1,
    k.otp,
    raw
  );
  if (removed !== 1) throw new OtpError("OTP_EXPIRED", "This code has already been used. Please request a new one.", 410);
  await redis.del(k.attempts(requestId));
  return true;
}
