// =====================================================
// MODEL
// FILE: src/models/levelMasterModel.js
// =====================================================

import db from "../config/db.js";

const LevelMasterModel = {

  // =====================================================
  // GET ALL
  // =====================================================

  async getAll(filters = {}, limit = 10, offset = 0) {

    let where = ` WHERE 1=1 `;
    let values = [];

    if (filters.level) {

      where += ` AND level = ? `;
      values.push(filters.level);
    }

    if (filters.type) {

      where += ` AND type = ? `;
      values.push(filters.type);
    }

    if (filters.status !== undefined && filters.status !== "") {

      where += ` AND status = ? `;
      values.push(Number(filters.status));
    }

    if (filters.search) {

      where += `
        AND (
          title LIKE ?
          OR description LIKE ?
        )
      `;

      values.push(`%${filters.search}%`);
      values.push(`%${filters.search}%`);
    }

    const query = `
      SELECT
        id,
        level,
        type,
        title,
        description,
        value_bigint,
        value_varchar,
        duration_days,
        quantity,
        extra_json,
        icon,
        animation,
        COALESCE(status, 1) as status,
        created_at
      FROM level_master_config
      ${where}
      ORDER BY level ASC
      LIMIT ? OFFSET ?
    `;

    values.push(Number(limit));
    values.push(Number(offset));

    try {
      const [rows] = await db.query(query, values);
      return rows;
    } catch (err) {
      // If status column doesn't exist, retry without it
      if (err.code === 'ER_BAD_FIELD_ERROR' && err.sqlMessage.includes('status')) {
        const fallbackQuery = `
          SELECT
            id,
            level,
            type,
            title,
            description,
            value_bigint,
            value_varchar,
            duration_days,
            quantity,
            extra_json,
            icon,
            animation,
            1 as status,
            created_at
          FROM level_master_config
          ${where}
          ORDER BY level ASC
          LIMIT ? OFFSET ?
        `;
        const [rows] = await db.query(fallbackQuery, values);
        return rows;
      }
      throw err;
    }
  },



  // =====================================================
  // TOTAL
  // =====================================================

  async getTotal(filters = {}) {

    let where = ` WHERE 1=1 `;
    let values = [];

    if (filters.level) {

      where += ` AND level = ? `;
      values.push(filters.level);
    }

    if (filters.type) {

      where += ` AND type = ? `;
      values.push(filters.type);
    }

    if (filters.status !== undefined && filters.status !== "") {

      where += ` AND status = ? `;
      values.push(Number(filters.status));
    }

    if (filters.search) {

      where += `
        AND (
          title LIKE ?
          OR description LIKE ?
        )
      `;

      values.push(`%${filters.search}%`);
      values.push(`%${filters.search}%`);
    }

    const query = `
      SELECT COUNT(*) AS total
      FROM level_master_config
      ${where}
    `;

    try {
      const [rows] = await db.query(query, values);
      return rows[0].total;
    } catch (err) {
      // If status column doesn't exist, retry without status filter
      if (err.code === 'ER_BAD_FIELD_ERROR' && err.sqlMessage.includes('status')) {
        let fallbackWhere = ` WHERE 1=1 `;
        let fallbackValues = [];

        if (filters.level) {
          fallbackWhere += ` AND level = ? `;
          fallbackValues.push(filters.level);
        }

        if (filters.type) {
          fallbackWhere += ` AND type = ? `;
          fallbackValues.push(filters.type);
        }

        if (filters.search) {
          fallbackWhere += `
            AND (
              title LIKE ?
              OR description LIKE ?
            )
          `;
          fallbackValues.push(`%${filters.search}%`);
          fallbackValues.push(`%${filters.search}%`);
        }

        const fallbackQuery = `
          SELECT COUNT(*) AS total
          FROM level_master_config
          ${fallbackWhere}
        `;

        const [rows] = await db.query(fallbackQuery, fallbackValues);
        return rows[0].total;
      }
      throw err;
    }
  },



  // =====================================================
  // GET BY ID
  // =====================================================

  async getById(id) {

    const [rows] = await db.query(
      `
      SELECT *
      FROM level_master_config
      WHERE id = ?
      `,
      [id]
    );

    return rows[0];
  },



  // =====================================================
  // CREATE
  // =====================================================

  async create(data) {

    const fullDataQuery = `
      INSERT INTO level_master_config
      (
        level,
        type,
        title,
        description,
        value_bigint,
        value_varchar,
        duration_days,
        quantity,
        extra_json,
        icon,
        animation,
        status
      )
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `;

    try {
      return db.query(fullDataQuery, [
        data.level,
        data.type,
        data.title,
        data.description,
        data.value_bigint,
        data.value_varchar,
        data.duration_days,
        data.quantity,
        data.extra_json,
        data.icon,
        data.animation,
        data.status || 1
      ]);
    } catch (err) {
      // If status column doesn't exist, insert without it
      if (err.code === 'ER_BAD_FIELD_ERROR' && err.sqlMessage.includes('status')) {
        const fallbackQuery = `
          INSERT INTO level_master_config
          (
            level,
            type,
            title,
            description,
            value_bigint,
            value_varchar,
            duration_days,
            quantity,
            extra_json,
            icon,
            animation
          )
          VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        `;
        return db.query(fallbackQuery, [
          data.level,
          data.type,
          data.title,
          data.description,
          data.value_bigint,
          data.value_varchar,
          data.duration_days,
          data.quantity,
          data.extra_json,
          data.icon,
          data.animation
        ]);
      }
      throw err;
    }
  },



  // =====================================================
  // UPDATE
  // =====================================================

  async update(id, data) {

    const fullDataQuery = `
      UPDATE level_master_config
      SET
        level = ?,
        type = ?,
        title = ?,
        description = ?,
        value_bigint = ?,
        value_varchar = ?,
        duration_days = ?,
        quantity = ?,
        extra_json = ?,
        icon = ?,
        animation = ?,
        status = ?
      WHERE id = ?
    `;

    try {
      return db.query(fullDataQuery, [
        data.level,
        data.type,
        data.title,
        data.description,
        data.value_bigint,
        data.value_varchar,
        data.duration_days,
        data.quantity,
        data.extra_json,
        data.icon,
        data.animation,
        data.status || 1,
        id
      ]);
    } catch (err) {
      // If status column doesn't exist, update without it
      if (err.code === 'ER_BAD_FIELD_ERROR' && err.sqlMessage.includes('status')) {
        const fallbackQuery = `
          UPDATE level_master_config
          SET
            level = ?,
            type = ?,
            title = ?,
            description = ?,
            value_bigint = ?,
            value_varchar = ?,
            duration_days = ?,
            quantity = ?,
            extra_json = ?,
            icon = ?,
            animation = ?
          WHERE id = ?
        `;
        return db.query(fallbackQuery, [
          data.level,
          data.type,
          data.title,
          data.description,
          data.value_bigint,
          data.value_varchar,
          data.duration_days,
          data.quantity,
          data.extra_json,
          data.icon,
          data.animation,
          id
        ]);
      }
      throw err;
    }
  },



  // =====================================================
  // UPDATE STATUS
  // =====================================================

  async updateStatus(id, status) {

    try {
      return await db.query(
        `
        UPDATE level_master_config
        SET status = ?
        WHERE id = ?
        `,
        [Number(status), id]
      );
    } catch (err) {
      // Detect missing column or similar SQL errors and return a structured response
      const msg = (err && (err.sqlMessage || err.message || '')).toString().toLowerCase();
      if (err && (err.code === 'ER_BAD_FIELD_ERROR' || msg.includes('unknown column') || msg.includes('status'))) {
        return { success: false, message: 'Status column not available yet' };
      }
      throw err;
    }
  },



  // =====================================================
  // DELETE
  // =====================================================

  async delete(id) {

    return db.query(
      `
      DELETE FROM level_master_config
      WHERE id = ?
      `,
      [id]
    );
  }

};

export default LevelMasterModel;