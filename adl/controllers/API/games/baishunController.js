import {
  BAISHUN_ERROR,
  baishunResponse,
} from '../../../services/gameProvider/baishunConfigService.js';
import {
  changeBalance,
  consumeAuthCodeAndIssueSSToken,
  createLaunchSession,
  getEnabledGames,
  getUserInfoBySSToken,
  refreshSSToken,
} from '../../../services/gameProvider/baishunService.js';

/**
 * ============================================================================
 * MERCHANT SERVER CALLBACKS (Called by BAISHUN Server - Section 3)
 * ============================================================================
 */

export const getSSToken = async (req, res) => {
  try {
    const { user_id, code } = req.body || {};
    if (!user_id || !code) {
      return res.json(baishunResponse(BAISHUN_ERROR.DATA_ERROR, 'Missing user_id or code'));
    }

    const result = await consumeAuthCodeAndIssueSSToken({
      userId: Number(user_id),
      code: String(code),
    });

    if (result.error !== BAISHUN_ERROR.SUCCESS) {
      return res.json(baishunResponse(result.error, result.message));
    }

    return res.json(
      baishunResponse(BAISHUN_ERROR.SUCCESS, 'succeed', result.data, {
        user_info: result.user_info,
      })
    );
  } catch (error) {
    console.error('BAISHUN get_sstoken error:', error);
    return res.json(baishunResponse(BAISHUN_ERROR.INTERNAL_ERROR, 'Internal server error'));
  }
};

export const getUserInfo = async (req, res) => {
  try {
    const { user_id, ss_token, game_id } = req.body || {};
    if (!user_id || !ss_token) {
      return res.json(baishunResponse(BAISHUN_ERROR.DATA_ERROR, 'Missing user_id or ss_token'));
    }

    const result = await getUserInfoBySSToken({
      userId: Number(user_id),
      ssToken: String(ss_token),
      gameId: game_id ? Number(game_id) : 0,
    });

    if (result.error !== BAISHUN_ERROR.SUCCESS) {
      return res.json(baishunResponse(result.error, result.message));
    }

    return res.json(baishunResponse(BAISHUN_ERROR.SUCCESS, 'succeed', result.data));
  } catch (error) {
    console.error('BAISHUN get_user_info error:', error);
    return res.json(baishunResponse(BAISHUN_ERROR.INTERNAL_ERROR, 'Internal server error'));
  }
};

export const updateSSToken = async (req, res) => {
  try {
    const { user_id, ss_token, game_id } = req.body || {};
    if (!user_id || !ss_token) {
      return res.json(baishunResponse(BAISHUN_ERROR.DATA_ERROR, 'Missing user_id or ss_token'));
    }

    const result = await refreshSSToken({
      userId: Number(user_id),
      ssToken: String(ss_token),
      gameId: game_id ? Number(game_id) : 0,
    });

    if (result.error !== BAISHUN_ERROR.SUCCESS) {
      return res.json(baishunResponse(result.error, result.message));
    }

    return res.json(baishunResponse(BAISHUN_ERROR.SUCCESS, 'succeed', result.data));
  } catch (error) {
    console.error('BAISHUN update_sstoken error:', error);
    return res.json(baishunResponse(BAISHUN_ERROR.INTERNAL_ERROR, 'Internal server error'));
  }
};

export const handleChangeBalance = async (req, res) => {
  try {
    const result = await changeBalance(req.body || {}, req.io);
    if (result.error !== BAISHUN_ERROR.SUCCESS) {
      return res.json(baishunResponse(result.error, result.message));
    }

    return res.json(baishunResponse(BAISHUN_ERROR.SUCCESS, 'succeed', result.data));
  } catch (error) {
    console.error('BAISHUN change_balance error:', error);
    return res.json(baishunResponse(BAISHUN_ERROR.INTERNAL_ERROR, 'Internal server error'));
  }
};

/**
 * ============================================================================
 * APP-FACING ENDPOINTS (Called by Flutter App)
 * ============================================================================
 */

export const listGames = async (req, res) => {
  try {
    const games = await getEnabledGames();
    return res.json({ status: true, data: games });
  } catch (error) {
    console.error('BAISHUN listGames error:', error);
    return res.status(500).json({ status: false, message: 'Failed to load games' });
  }
};

export const launchGame = async (req, res) => {
  try {
    const userId = req.user?.id;
    const { game_id, room_id, language, game_mode } = req.body || {};

    if (!userId || !game_id) {
      return res.status(400).json({ status: false, message: 'game_id is required' });
    }

    const session = await createLaunchSession({
      userId,
      gameId: Number(game_id),
      roomId: room_id || '',
      language: language || null,
      gameMode: game_mode || null,
    });

    return res.json({ status: true, data: session });
  } catch (error) {
    console.error('BAISHUN launchGame error:', error);
    return res.status(400).json({ status: false, message: error.message });
  }
};

