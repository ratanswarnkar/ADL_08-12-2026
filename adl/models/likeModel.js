import db from "../config/db.js";

export const toggleLikeService = async (post_id, user_id) => {
  // Check if like exists
  const [existing] = await db.query(
    `SELECT id FROM likes WHERE post_id = ? AND user_id = ?`,
    [post_id, user_id]
  );

  if (existing.length > 0) {
    // Unlike
    await db.query(
      `DELETE FROM likes WHERE post_id = ? AND user_id = ?`,
      [post_id, user_id]
    );
    return { liked: false };
  }

  // Like
  await db.query(
    `INSERT INTO likes (post_id, user_id) VALUES (?, ?)`,
    [post_id, user_id]
  );

  return { liked: true };
};
