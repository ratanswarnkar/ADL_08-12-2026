import db from "../config/db.js";

export default {

  addComment: async (data) => {
    return db.query(
      `INSERT INTO comments 
       (user_id, post_id, comment, parent_id, tagged_user_id)
       VALUES (?, ?, ?, ?, ?)`,
      [
        data.user_id,
        data.post_id,
        data.comment,
        data.parent_id || null,
        data.tagged_user_id || null
      ]
    );
  },

  getCommentsByPost: async (post_id) => {
    return db.query(
      `SELECT 
          c.id,
          c.user_id,
          c.comment,
          c.parent_id,
          c.tagged_user_id,

          u.username AS comment_username,
          u.avatar_url AS comment_avatar,

          t.username AS tagged_username,
          t.avatar_url AS tagged_avatar

       FROM comments c
       LEFT JOIN users u ON u.id = c.user_id
       LEFT JOIN users t ON t.id = c.tagged_user_id
       WHERE c.post_id = ?
       ORDER BY c.id ASC`,
      [post_id]
    );
  }

};
