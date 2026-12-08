// Verifies a Facebook Login user access token with the Graph API.
// Disabled until FACEBOOK_APP_ID and FACEBOOK_APP_SECRET are configured.
import axios from "axios";

const GRAPH = "https://graph.facebook.com/v19.0";

export function facebookConfigured() {
  return Boolean(process.env.FACEBOOK_APP_ID && process.env.FACEBOOK_APP_SECRET);
}

/**
 * @returns {Promise<{id:string,email:string|null,name:string|null,picture:string|null}>}
 */
export async function verifyFacebookAccessToken(accessToken) {
  if (!facebookConfigured()) {
    const err = new Error("Facebook login is not configured on the server");
    err.code = "NOT_CONFIGURED";
    throw err;
  }
  const appId = process.env.FACEBOOK_APP_ID;
  const appToken = `${appId}|${process.env.FACEBOOK_APP_SECRET}`;

  // 1. The token must be valid and issued for OUR app.
  const { data: dbg } = await axios.get(`${GRAPH}/debug_token`, {
    params: { input_token: accessToken, access_token: appToken },
    timeout: 8000
  });
  const info = dbg?.data;
  if (!info?.is_valid || String(info.app_id) !== String(appId) || !info.user_id) {
    const err = new Error("Invalid Facebook token");
    err.code = "INVALID_TOKEN";
    throw err;
  }

  // 2. Profile for the verified user id.
  const { data: me } = await axios.get(`${GRAPH}/me`, {
    params: { fields: "id,name,email,picture.type(large)", access_token: accessToken },
    timeout: 8000
  });
  if (String(me?.id) !== String(info.user_id)) {
    const err = new Error("Facebook token/user mismatch");
    err.code = "INVALID_TOKEN";
    throw err;
  }
  return {
    id: String(me.id),
    email: me.email ? String(me.email).toLowerCase() : null,
    name: me.name || null,
    picture: me.picture?.data?.url || null
  };
}
