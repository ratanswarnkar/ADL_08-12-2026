// Shared helpers for the verified social / WhatsApp login endpoints.
import jwt from "jsonwebtoken";
import redis from "../../config/redis.js";
import { generateToken } from "../../utils/jwt.js";

const REGISTRATION_TOKEN_TTL = "15m";

/** Response for an existing, active user (same shape as the legacy login APIs). */
export function loginSuccessPayload(user, message = "Login successful") {
  // Never send credential material back to the client.
  // eslint-disable-next-line no-unused-vars
  const { password, remember_token, ...safeUser } = user || {};
  return {
    status: true,
    register: true,
    message,
    access_token: generateToken({ id: user.id, phone: user.phone, email: user.email }),
    token_type: "Bearer",
    data: safeUser
  };
}

/**
 * Short-lived signed proof of a verified identity for a user that does not
 * exist yet. The app passes it to the registration flow so the backend can
 * trust the verified email/phone instead of client-supplied values.
 */
export function registrationTokenFor(identity) {
  if (!process.env.JWT_SECRET) throw new Error("JWT_SECRET not configured");
  return jwt.sign({ purpose: "registration", ...identity }, process.env.JWT_SECRET, {
    expiresIn: REGISTRATION_TOKEN_TTL
  });
}

export function verifyRegistrationToken(token) {
  const payload = jwt.verify(token, process.env.JWT_SECRET);
  if (payload?.purpose !== "registration") throw new Error("Wrong token purpose");
  return payload;
}

/**
 * Fixed-window rate limit backed by Redis. Returns { allowed, retryAfter }.
 * Fails closed (blocks) if Redis is unavailable, so a Redis outage cannot
 * turn into unlimited OTP sends.
 */
export async function rateLimit(key, limit, windowSeconds) {
  try {
    const k = `rl:${key}`;
    const count = await redis.incr(k);
    if (count === 1) await redis.expire(k, windowSeconds);
    if (count > limit) {
      const ttl = await redis.ttl(k);
      return { allowed: false, retryAfter: ttl > 0 ? ttl : windowSeconds };
    }
    return { allowed: true, retryAfter: 0 };
  } catch (err) {
    console.error("[rateLimit] redis unavailable:", err?.message);
    return { allowed: false, retryAfter: windowSeconds };
  }
}

export function clientIp(req) {
  return (req.ip || req.socket?.remoteAddress || "unknown").replace(/^::ffff:/, "");
}
