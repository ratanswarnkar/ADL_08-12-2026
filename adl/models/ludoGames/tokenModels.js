import db from "../../config/db.js";

export const updateToken = async (playerId, tokenIndex, position) => {
  await db.query(`
    UPDATE ludo_tokens 
    SET position=?, updated_at=NOW()
    WHERE player_id=? AND token_index=?
  `, [position, playerId, tokenIndex]);
};
export const createTokensDB = async (gameId, playerId) => {
  for (let i = 0; i < 4; i++) {
    await db.query(`
      INSERT INTO ludo_tokens (game_id, player_id, token_index, position)
      VALUES (?, ?, ?, 0)
    `, [gameId, playerId, i]);
  }
};