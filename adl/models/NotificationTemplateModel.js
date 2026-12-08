import pool from "../config/db.js";

export const NotificationTemplateModel = {

  async getByTemplateKey(templateKey) {
    const sql = `
      SELECT 
        id,
        template_key,
        title,
        description,
        status,
        created
      FROM notification_template
      WHERE template_key = ?
      AND status = 1
      LIMIT 1
    `;

    const [rows] = await pool.query(sql, [templateKey]);
    return rows.length ? rows[0] : null;
  }

};
