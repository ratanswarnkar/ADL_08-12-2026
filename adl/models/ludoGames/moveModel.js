import db from "../../config/db.js";

export const insertMove = async (data) => {
  await db.query(
    "INSERT INTO ludo_moves (game_id,player_id,dice_value,token_index,from_position,to_position) VALUES (?,?,?,?,?,?)",
    [data.gameId,data.playerId,data.dice,data.tokenIndex,data.from,data.to]
  );
};