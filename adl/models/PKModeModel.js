import pool from "../config/db.js";

/**
 * Add new PK mode
 */
export const addPkMode = async (data) => {
  const sql = `
    INSERT INTO pk_modes
    (status, code, label, description, is_active)
    VALUES (?, ?, ?, ?, ?)
  `;

  const [result] = await pool.query(sql, [
    data.status,
    data.code,
    data.label,
    data.description || null,
    data.is_active ?? 1
  ]);

  return result.insertId;
};

/**
 * Get PK mode by ID
 */
export const getPkModeById = async (id) => {
  const [rows] = await pool.query(
    `
    SELECT *
    FROM pk_modes
    WHERE id = ? AND is_active = 1
    LIMIT 1
    `,
    [id]
  );

  return rows[0] || null;
};

/**
 * Get PK mode by status (2 = 1V1, 4 = 4V4)
 */
export const getPkModeByStatus = async (status) => {
  const [rows] = await pool.query(
    `
    SELECT *
    FROM pk_modes
    WHERE status = ? AND is_active = 1
    LIMIT 1
    `,
    [status]
  );

  return rows[0] || null;
};

/**
 * Get PK mode by code (1V1 / 4V4)
 */
export const getPkModeByCode = async (code) => {
  const [rows] = await pool.query(
    `
    SELECT *
    FROM pk_modes
    WHERE code = ? AND is_active = 1
    LIMIT 1
    `,
    [code]
  );

  return rows[0] || null;
};

/**
 * Get all active PK modes (for selection)
 */
export const getAllPkModes = async () => {
  const [rows] = await pool.query(
    `
    SELECT *
    FROM pk_modes
    WHERE is_active = 1
    ORDER BY status ASC
    `
  );

  return rows;
};

/**
 * Enable / Disable PK mode
 */
export const updatePkModeStatus = async (id, is_active) => {
  const [result] = await pool.query(
    `
    UPDATE pk_modes
    SET is_active = ?
    WHERE id = ?
    `,
    [is_active, id]
  );

  return result.affectedRows > 0;
};

/**
 * Get all active PK time options (for selection)
 */
export const getAllPkTimeOptions = async () => {
  const [rows] = await pool.query(
    `
    SELECT *
    FROM pk_time_options
    WHERE is_active = 1
    ORDER BY duration_minutes ASC
    `
  );

  return rows;
};
