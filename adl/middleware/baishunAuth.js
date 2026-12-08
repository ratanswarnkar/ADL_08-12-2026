import crypto from 'crypto';
import redis from '../config/redis.js';
import {
  BAISHUN_ERROR,
  baishunResponse,
  generateBaishunSignature,
  getBaishunConfig,
} from '../services/gameProvider/baishunConfigService.js';

// In-memory fallback for nonce replay protection if Redis is unreachable
const localNonceCache = new Map();

function pruneLocalNonces(nowMs) {
  if (localNonceCache.size < 500) return;
  for (const [k, exp] of localNonceCache.entries()) {
    if (exp <= nowMs) localNonceCache.delete(k);
  }
}

async function claimNonce(nonce) {
  const key = `baishun:nonce:${nonce}`;
  try {
    const res = await redis.set(key, '1', 'EX', 20, 'NX');
    return res === 'OK';
  } catch (_) {
    const now = Date.now();
    pruneLocalNonces(now);
    const existingExp = localNonceCache.get(nonce);
    if (existingExp && existingExp > now) {
      return false;
    }
    localNonceCache.set(nonce, now + 20_000);
    return true;
  }
}

/**
 * Mutual authentication middleware for BAISHUN -> Merchant Server callbacks:
 * - signature_nonce (unique within 15s)
 * - timestamp (valid within 15s)
 * - signature = md5(signature_nonce + appKey + timestamp)
 */
export const verifyBaishunSignature = async (req, res, next) => {
  try {
    const { signature_nonce, timestamp, signature, app_id } = req.body || {};

    if (!signature_nonce || !timestamp || !signature) {
      return res.json(
        baishunResponse(BAISHUN_ERROR.DATA_ERROR, 'Missing authentication parameters')
      );
    }

    const config = await getBaishunConfig();
    if (!config.app_key) {
      return res.json(
        baishunResponse(BAISHUN_ERROR.APP_NOT_ADDED, 'BAISHUN app_key is not configured')
      );
    }

    if (app_id !== undefined && config.app_id > 0 && Number(app_id) !== Number(config.app_id)) {
      return res.json(
        baishunResponse(BAISHUN_ERROR.APP_NOT_ADDED, 'Invalid app_id')
      );
    }

    const reqTs = Number(timestamp);
    const nowSec = Math.floor(Date.now() / 1000);
    if (!Number.isFinite(reqTs) || Math.abs(nowSec - reqTs) > 15) {
      return res.json(
        baishunResponse(BAISHUN_ERROR.SIGNATURE_ERROR, 'Request timestamp expired')
      );
    }

    const expectedSig = generateBaishunSignature(
      String(signature_nonce),
      config.app_key,
      String(timestamp)
    );
    const providedSig = String(signature).toLowerCase();

    const sigMatches =
      expectedSig.length === providedSig.length &&
      crypto.timingSafeEqual(Buffer.from(expectedSig), Buffer.from(providedSig));

    if (!sigMatches) {
      return res.json(
        baishunResponse(BAISHUN_ERROR.SIGNATURE_ERROR, 'Signature verification failed')
      );
    }

    const isFreshNonce = await claimNonce(String(signature_nonce));
    if (!isFreshNonce) {
      return res.json(
        baishunResponse(BAISHUN_ERROR.SIGNATURE_ERROR, 'Duplicate signature_nonce within 15s')
      );
    }

    req.baishunConfig = config;
    next();
  } catch (error) {
    console.error('BAISHUN auth middleware error:', error);
    return res.json(
      baishunResponse(BAISHUN_ERROR.INTERNAL_ERROR, 'Internal authentication error')
    );
  }
};

