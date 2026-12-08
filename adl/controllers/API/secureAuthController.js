// Verified login endpoints (Google ID token, Facebook access token, WhatsApp OTP).
// Identity is always taken from the verified token / OTP, never from
// client-supplied email or user id fields.
//
// Response shape matches the legacy login APIs:
//   existing user -> { status:true, register:true, access_token, token_type, data }
//   new user      -> { status:true, register:false, registration_token, profile }
import { getUserByEmail, getUserByMobile } from "../../models/usersModel.js";
import { verifyGoogleIdToken } from "../../services/auth/googleVerifier.js";
import { verifyFacebookAccessToken, facebookConfigured } from "../../services/auth/facebookVerifier.js";
import {
  loginSuccessPayload,
  registrationTokenFor,
  rateLimit,
  clientIp
} from "../../services/auth/authHelpers.js";
import {
  normalizePhone,
  requestOtp,
  verifyOtp,
  whatsappOtpStatus,
  maskPhone,
  OtpError
} from "../../services/whatsappOtp/whatsappOtpService.js";
import { googleAudiences } from "../../services/auth/googleVerifier.js";

const fail = (res, http, code, message, extra = {}) =>
  res.status(http).json({ status: false, code, message, ...extra });

/** Same account rules as the password login: blocked accounts cannot sign in. */
function loginOrBlocked(res, user) {
  if (Number(user.status) === 0) {
    return fail(res, 403, "ACCOUNT_BLOCKED", "Your account has been blocked by admin. Please contact support.");
  }
  return res.json(loginSuccessPayload(user));
}

async function tooMany(res, key, limit, windowSec) {
  const rl = await rateLimit(key, limit, windowSec);
  if (!rl.allowed) {
    res.set("Retry-After", String(rl.retryAfter));
    fail(res, 429, "RATE_LIMITED", "Too many attempts. Please try again later.", {
      retry_after: rl.retryAfter
    });
    return true;
  }
  return false;
}

/** Short, PII-free reason for a rejected Google token (library messages embed
 *  the token / its payload, so they are never logged verbatim). */
function googleRejectReason(err) {
  if (err?.code) return err.code;
  const m = String(err?.message || "");
  if (/too late/i.test(m)) return "EXPIRED";
  if (/too early/i.test(m)) return "NOT_YET_VALID";
  if (/issuer/i.test(m)) return "WRONG_ISSUER";
  if (/audience|recipient/i.test(m)) return "WRONG_AUDIENCE";
  if (/signature|pem|envelope/i.test(m)) return "BAD_SIGNATURE";
  if (/segments|parse|json/i.test(m)) return "MALFORMED";
  return "INVALID";
}

/** GET /api/auth/providers - which sign-in options are configured. */
export const authProviders = (req, res) => {
  res.json({
    status: true,
    providers: {
      google: googleAudiences().length > 0,
      facebook: facebookConfigured(),
      whatsapp: whatsappOtpStatus().enabled
    }
  });
};

/** POST /api/auth/google  { id_token } */
export const googleLogin = async (req, res) => {
  try {
    if (await tooMany(res, `google:${clientIp(req)}`, 30, 600)) return;
    const idToken = req.body?.id_token;
    if (!idToken || typeof idToken !== "string") {
      return fail(res, 400, "BAD_REQUEST", "Google sign-in failed. Please try again.");
    }
    let identity;
    try {
      identity = await verifyGoogleIdToken(idToken);
    } catch (err) {
      if (err.code === "NOT_CONFIGURED") {
        return fail(res, 503, "NOT_CONFIGURED", "Google sign-in is not available yet.");
      }
      console.warn("[auth/google] token rejected:", googleRejectReason(err));
      return fail(res, 401, "INVALID_TOKEN", "Google sign-in could not be verified. Please try again.");
    }

    const user = await getUserByEmail(identity.email);
    if (user) return loginOrBlocked(res, user);

    return res.json({
      status: true,
      register: false,
      message: "Please complete your profile to continue.",
      registration_token: registrationTokenFor({ provider: "google", email: identity.email, sub: identity.sub }),
      profile: { email: identity.email, name: identity.name, avatar_url: identity.picture }
    });
  } catch (err) {
    console.error("[auth/google] error:", err);
    return fail(res, 500, "SERVER_ERROR", "Something went wrong. Please try again.");
  }
};

/** POST /api/auth/facebook  { access_token } */
export const facebookLogin = async (req, res) => {
  try {
    if (!facebookConfigured()) {
      return fail(res, 503, "NOT_CONFIGURED", "Facebook login is not available yet.");
    }
    if (await tooMany(res, `facebook:${clientIp(req)}`, 30, 600)) return;
    const accessToken = req.body?.access_token;
    if (!accessToken || typeof accessToken !== "string") {
      return fail(res, 400, "BAD_REQUEST", "Facebook login failed. Please try again.");
    }
    let identity;
    try {
      identity = await verifyFacebookAccessToken(accessToken);
    } catch (err) {
      console.warn("[auth/facebook] token rejected:", err.code || err.message);
      return fail(res, 401, "INVALID_TOKEN", "Facebook login could not be verified. Please try again.");
    }

    // users has no facebook_id column; match on the verified email only.
    if (identity.email) {
      const user = await getUserByEmail(identity.email);
      if (user) return loginOrBlocked(res, user);
    }
    return res.json({
      status: true,
      register: false,
      message: "Please complete your profile to continue.",
      registration_token: registrationTokenFor({
        provider: "facebook",
        facebook_id: identity.id,
        email: identity.email
      }),
      profile: { email: identity.email, name: identity.name, avatar_url: identity.picture }
    });
  } catch (err) {
    console.error("[auth/facebook] error:", err);
    return fail(res, 500, "SERVER_ERROR", "Something went wrong. Please try again.");
  }
};

/** POST /api/auth/whatsapp/request-otp  { country_code, mobile } */
export const whatsappRequestOtp = async (req, res) => {
  try {
    const phone = normalizePhone(req.body?.country_code, req.body?.mobile);
    if (await tooMany(res, `wa_send_ip:${clientIp(req)}`, 20, 3600)) return;
    if (await tooMany(res, `wa_send_phone:${phone.e164}`, 5, 3600)) return;

    const r = await requestOtp(phone);
    return res.json({
      status: true,
      message: r.deliveryConfirmed
        ? "We sent a code to your WhatsApp."
        : "Your code is on its way. If it does not arrive within a minute, tap Resend.",
      request_id: r.requestId,
      expires_in: r.expiresIn,
      resend_in: r.resendIn,
      delivery_confirmed: r.deliveryConfirmed,
      masked_mobile: maskPhone(phone)
    });
  } catch (err) {
    if (err instanceof OtpError) return fail(res, err.httpStatus, err.code, err.message, err.extra);
    console.error("[auth/whatsapp/request] error:", err);
    return fail(res, 502, "PROVIDER_ERROR", "Could not send the WhatsApp code. Please try again.");
  }
};

/** POST /api/auth/whatsapp/verify-otp  { country_code, mobile, request_id, otp } */
export const whatsappVerifyOtp = async (req, res) => {
  try {
    const phone = normalizePhone(req.body?.country_code, req.body?.mobile);
    if (await tooMany(res, `wa_verify_ip:${clientIp(req)}`, 60, 3600)) return;
    if (await tooMany(res, `wa_verify_phone:${phone.e164}`, 30, 3600)) return;

    await verifyOtp(phone, req.body?.request_id, req.body?.otp);

    const user = await getUserByMobile(phone.dbPhone);
    if (user) return loginOrBlocked(res, user);
    return res.json({
      status: true,
      register: false,
      message: "Please complete your profile to continue.",
      registration_token: registrationTokenFor({ provider: "whatsapp", phone: phone.dbPhone }),
      profile: { phone: phone.dbPhone, country_code: phone.countryCode }
    });
  } catch (err) {
    if (err instanceof OtpError) return fail(res, err.httpStatus, err.code, err.message, err.extra);
    console.error("[auth/whatsapp/verify] error:", err);
    return fail(res, 500, "SERVER_ERROR", "Something went wrong. Please try again.");
  }
};
