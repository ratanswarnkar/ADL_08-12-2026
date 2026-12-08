import db from "../config/db.js";

class FamilyHistory {

  // ✅ Add History
  static async addHistory({
    family_id,
    actor_id = null,
    target_id = null,
    action_type,
    meta = null
  }) {
      console.log("addHistory");
    await db.query(
      `INSERT INTO family_history 
       (family_id, actor_id, target_id, action_type, meta)
       VALUES (?, ?, ?, ?, ?)`,
      [
        family_id,
        actor_id,
        target_id,
        action_type,
        meta ? JSON.stringify(meta) : null
      ]
    );
  }

  // ✅ Get History
  static async getFamilyHistory(family_id, limit = 50, offset = 0) {
    const [rows] = await db.query(
      `SELECT 
        fh.*,

        actor.id as actor_id,
        actor.name as actor_name,
        actor.avatar_url as actor_image,

        target.id as target_id,
        target.name as target_name,
        target.avatar_url as target_image

       FROM family_history fh

       LEFT JOIN users actor ON actor.id = fh.actor_id
       LEFT JOIN users target ON target.id = fh.target_id

       WHERE fh.family_id = ?
       ORDER BY fh.id DESC
       LIMIT ? OFFSET ?`,
      [family_id, limit, offset]
    );

    return rows;
  }

}

export default FamilyHistory;