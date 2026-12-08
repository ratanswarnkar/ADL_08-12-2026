import crypto from 'crypto';
import pool from '../../config/db.js';
import redis from '../../config/redis.js';

export const BAISHUN_ERROR = {
  SUCCESS: 0,
  DATA_ERROR: 1001,
  DATA_READ_ERROR: 1002,
  SIGNATURE_ERROR: 1003,
  SEND_FAILED: 1004,
  PARSE_FAILED: 1005,
  SERIALIZATION_FAILED: 1006,
  APP_NOT_ADDED: 1007,
  INSUFFICIENT_BALANCE: 1008,
  CHANNEL_GAME_NOT_FOUND: 1012,
  GAME_MAINTENANCE: 1019,
  USER_BANNED: 1020,
  INTERNAL_ERROR: 1021,
  FEATURE_RESTRICTED: 1022,
  RESTRICTED_IP: 1023,
  TOO_FREQUENT: 1024,
};

const CONFIG_CACHE_KEY = 'baishun:config:active';
const CONFIG_CACHE_TTL_SEC = 60;

/**
 * Generate BAISHUN MD5 signature:
 * Signature = md5(SignatureNonce + AppKey + Timestamp) -> 32-char lowercase hex
 */
export function generateBaishunSignature(signatureNonce, appKey, timestamp) {
  const raw = `${signatureNonce}${appKey}${timestamp}`;
  return crypto.createHash('md5').update(raw, 'utf8').digest('hex').toLowerCase();
}

/**
 * Generate a random 16-char hex nonce
 */
export function generateSignatureNonce() {
  return crypto.randomBytes(8).toString('hex');
}

/**
 * Generate a unique request ID string
 */
export function buildUniqueId() {
  return `${Date.now()}${crypto.randomInt(100000, 999999)}`;
}

/**
 * Standardized BAISHUN response builder
 */
export function baishunResponse(code, message, data = undefined, extra = {}) {
  const payload = {
    code,
    message,
    unique_id: buildUniqueId(),
    ...extra,
  };
  if (data !== undefined) {
    payload.data = data;
  }
  return payload;
}

/**
 * Load active BAISHUN configuration from Redis cache or MySQL,
 * with environment variable overrides if DB values are blank.
 */
export async function getBaishunConfig() {
  try {
    const cached = await redis.get(CONFIG_CACHE_KEY);
    if (cached) {
      return JSON.parse(cached);
    }
  } catch (_) {
    // Redis unavailable; fall back directly to MySQL
  }

  let row = null;
  try {
    const [rows] = await pool.query(
      'SELECT * FROM baishun_config WHERE is_active = 1 ORDER BY id ASC LIMIT 1'
    );
    row = rows[0] || null;
  } catch (err) {
    console.error('Error reading baishun_config:', err.message);
  }

  const config = {
    env: row?.env || process.env.BAISHUN_ENV || 'test',
    api_base_url: (
      row?.api_base_url ||
      process.env.BAISHUN_API_URL ||
      'https://game-cn-test.jieyou.shop'
    ).replace(/\/+$/, ''),
    app_id: Number(row?.app_id || process.env.BAISHUN_APP_ID || 0),
    app_channel: row?.app_channel || process.env.BAISHUN_APP_CHANNEL || '',
    app_key: row?.app_key || process.env.BAISHUN_APP_KEY || '',
    gsp: Number(row?.gsp || process.env.BAISHUN_GSP || 101),
    currency_icon_url:
      row?.currency_icon_url || process.env.BAISHUN_CURRENCY_ICON || '',
    default_language: String(row?.default_language || '2'),
    is_active: row ? Boolean(row.is_active) : true,
  };

  try {
    await redis.set(CONFIG_CACHE_KEY, JSON.stringify(config), 'EX', CONFIG_CACHE_TTL_SEC);
  } catch (_) {
    // Ignore cache write errors
  }

  return config;
}

export async function invalidateBaishunConfigCache() {
  try {
    await redis.del(CONFIG_CACHE_KEY);
  } catch (_) {
    // Ignore cache delete errors
  }
}

