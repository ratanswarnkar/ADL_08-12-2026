// Verifies Google ID tokens server-side (signature, issuer, expiry, audience).
// Allowed audiences come from GOOGLE_OAUTH_CLIENT_IDS (comma separated OAuth
// client IDs, normally the "Web client" ID that Android uses as serverClientId).
import { OAuth2Client } from "google-auth-library";

const client = new OAuth2Client();

export function googleAudiences() {
  return (process.env.GOOGLE_OAUTH_CLIENT_IDS || "")
    .split(",")
    .map(s => s.trim())
    .filter(Boolean);
}

/**
 * @returns {Promise<{sub:string,email:string,name:string|null,picture:string|null}>}
 * @throws on invalid token / unverified email / missing config
 */
export async function verifyGoogleIdToken(idToken) {
  const audience = googleAudiences();
  if (audience.length === 0) {
    const err = new Error("Google sign-in is not configured on the server");
    err.code = "NOT_CONFIGURED";
    throw err;
  }
  const ticket = await client.verifyIdToken({ idToken, audience });
  const p = ticket.getPayload();
  if (!p?.email || p.email_verified !== true) {
    const err = new Error("Google account email is not verified");
    err.code = "EMAIL_NOT_VERIFIED";
    throw err;
  }
  return {
    sub: p.sub,
    email: String(p.email).toLowerCase(),
    name: p.name || null,
    picture: p.picture || null
  };
}
