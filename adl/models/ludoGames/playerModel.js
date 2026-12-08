import db from "../../config/db.js";

export const addPlayerDB = async (gameId, userId, order, color) => {
  const [res] = await db.query(`
    INSERT INTO ludo_game_players
    (game_id, user_id, player_order, color, is_turn)
    VALUES (?, ?, ?, ?, ?)
  `, [
    gameId,
    userId,
    order,
    color,
    order === 0 ? 1 : 0
  ]);

  return res.insertId; // 🔥 player DB id
};
export const updatePlayerTurn = async (gameId, turnIndex) => {
  await db.query(`
    UPDATE ludo_game_players 
    SET is_turn = (player_order = ?)
    WHERE game_id = ?
  `, [turnIndex, gameId]);
};
export const insertKill = async (
  gameId,
  killerId,
  victimId,
  tokenIndex,
  position
) => {
  await db.query(`
    INSERT INTO ludo_kills 
    (game_id, killer_player_id, victim_player_id, token_index, position)
    VALUES (?, ?, ?, ?, ?)
  `, [gameId, killerId, victimId, tokenIndex, position]);
};