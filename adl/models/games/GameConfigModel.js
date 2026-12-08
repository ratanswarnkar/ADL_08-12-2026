import pool from '../../config/db.js';

/**
 * Get configuration for a specific game type
 * @param {string} gameType - 'card_game' | 'greedy' | 'spin' | 'dice'
 */
export const getGameConfig = async (gameType) => {
  const [rows] = await pool.query(
    'SELECT * FROM live_game_configs WHERE game_type = ? LIMIT 1',
    [gameType]
  );
  return rows[0] || null;
};

/**
 * Get all game configurations for admin
 */
export const getAllGameConfigs = async () => {
  const [rows] = await pool.query('SELECT * FROM live_game_configs ORDER BY id ASC');
  return rows;
};

/**
 * Update game configuration
 */
export const updateGameConfig = async (gameType, data) => {
  const fields = [];
  const values = [];

  const allowedFields = [
    'title', 'is_enabled', 'low_percentage', 'medium_percentage', 'high_percentage',
    'low_count', 'medium_count', 'high_count', 'total_game_count',
    'min_bet', 'max_bet', 'commission_rate', 'extra_config'
  ];

  for (const [key, value] of Object.entries(data)) {
    if (allowedFields.includes(key)) {
      fields.push(`\`${key}\` = ?`);
      values.push(typeof value === 'object' && value !== null ? JSON.stringify(value) : value);
    }
  }

  if (fields.length === 0) return false;

  values.push(gameType);
  const sql = `UPDATE live_game_configs SET ${fields.join(', ')} WHERE game_type = ?`;
  const [result] = await pool.query(sql, values);
  return result.affectedRows > 0;
};

/**
 * Decrement level count (low, medium, or high) atomically for RTP calculation
 * @param {string} gameType
 * @param {'low'|'medium'|'high'} levelType
 */
export const decrementLevelCount = async (gameType, levelType) => {
  const column = `${levelType}_count`;
  const sql = `UPDATE live_game_configs SET \`${column}\` = GREATEST(0, \`${column}\` - 1) WHERE game_type = ?`;
  const [result] = await pool.query(sql, [gameType]);
  return result.affectedRows > 0;
};

/**
 * Refill level counts when all buckets are exhausted
 */
export const refillLevelCounts = async (gameType, totalCount = 2000) => {
  const config = await getGameConfig(gameType);
  if (!config) return null;

  const lowCount = Math.round((totalCount * config.low_percentage) / 100);
  const mediumCount = Math.round((totalCount * config.medium_percentage) / 100);
  const highCount = Math.round((totalCount * config.high_percentage) / 100);

  await pool.query(
    `UPDATE live_game_configs 
     SET low_count = ?, medium_count = ?, high_count = ?, total_game_count = ?
     WHERE game_type = ?`,
    [lowCount, mediumCount, highCount, totalCount, gameType]
  );

  return { lowCount, mediumCount, highCount };
};
