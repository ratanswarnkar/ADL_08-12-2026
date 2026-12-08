import pool from "../config/db.js";

export const getAgencyTargetMasters = async (filters = {}, limit = 10, offset = 0) => {
  let where = "WHERE 1=1";
  const params = [];

  if (filters.target_name) {
    where += " AND target_name LIKE ?";
    params.push(`%${filters.target_name}%`);
  }

  if (filters.target_code) {
    where += " AND target_code LIKE ?";
    params.push(`%${filters.target_code}%`);
  }

  if (filters.level) {
    where += " AND level = ?";
    params.push(filters.level);
  }

  if (filters.status) {
    where += " AND status = ?";
    params.push(filters.status);
  }

  if (filters.search) {
    const q = `%${filters.search}%`;
    where += ` AND (
      target_name LIKE ?
      OR target_code LIKE ?
      OR level LIKE ?
      OR description LIKE ?
    )`;
    params.push(q, q, q, q);
  }

  const [rows] = await pool.query(
    `
    SELECT
      id,
      target_name,
      target_code,
      level,
      revenue_target,
      active_host_target,
      new_host_target,
      stream_hour_target,
      gift_target,
      room_target,
      pk_target,
      commission_percentage,
      bonus,
      badge,
      description,
      sort_order,
      status,
      created_at,
      updated_at
    FROM agency_target_master
    ${where}
    ORDER BY sort_order ASC, id DESC
    LIMIT ? OFFSET ?
    `,
    [...params, Number(limit), Number(offset)]
  );

  const [[{ total }]] = await pool.query(
    `SELECT COUNT(*) AS total FROM agency_target_master ${where}`,
    params
  );

  return { rows, total };
};

export const getAgencyTargetMasterById = async (id) => {
  const [rows] = await pool.query(
    `SELECT * FROM agency_target_master WHERE id = ? LIMIT 1`,
    [id]
  );

  return rows[0] || null;
};

export const createAgencyTargetMaster = async (data) => {
  const {
    target_name,
    target_code,
    level,
    revenue_target = 0,
    active_host_target = 0,
    new_host_target = 0,
    stream_hour_target = 0,
    gift_target = 0,
    room_target = 0,
    pk_target = 0,
    commission_percentage = 0,
    bonus = 0,
    badge = null,
    description = null,
    sort_order = 0,
    status = 'active'
  } = data;

  const code = target_code || `ATM-${Date.now()}`;

  const [result] = await pool.query(
    `
    INSERT INTO agency_target_master (
      target_name,
      target_code,
      level,
      revenue_target,
      active_host_target,
      new_host_target,
      stream_hour_target,
      gift_target,
      room_target,
      pk_target,
      commission_percentage,
      bonus,
      badge,
      description,
      sort_order,
      status
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `,
    [
      target_name,
      code,
      level,
      revenue_target,
      active_host_target,
      new_host_target,
      stream_hour_target,
      gift_target,
      room_target,
      pk_target,
      commission_percentage,
      bonus,
      badge,
      description,
      sort_order,
      status
    ]
  );

  return result.insertId;
};

export const updateAgencyTargetMaster = async (id, data) => {
  const {
    target_name,
    target_code,
    level,
    revenue_target = 0,
    active_host_target = 0,
    new_host_target = 0,
    stream_hour_target = 0,
    gift_target = 0,
    room_target = 0,
    pk_target = 0,
    commission_percentage = 0,
    bonus = 0,
    badge = null,
    description = null,
    sort_order = 0,
    status = 'active'
  } = data;

  return pool.query(
    `
    UPDATE agency_target_master SET
      target_name = ?,
      target_code = ?,
      level = ?,
      revenue_target = ?,
      active_host_target = ?,
      new_host_target = ?,
      stream_hour_target = ?,
      gift_target = ?,
      room_target = ?,
      pk_target = ?,
      commission_percentage = ?,
      bonus = ?,
      badge = ?,
      description = ?,
      sort_order = ?,
      status = ?
    WHERE id = ?
    `,
    [
      target_name,
      target_code,
      level,
      revenue_target,
      active_host_target,
      new_host_target,
      stream_hour_target,
      gift_target,
      room_target,
      pk_target,
      commission_percentage,
      bonus,
      badge,
      description,
      sort_order,
      status,
      id
    ]
  );
};

export const updateAgencyTargetMasterStatus = async (id, status) => {
  return pool.query(
    `UPDATE agency_target_master SET status = ? WHERE id = ?`,
    [status, id]
  );
};

export const deleteAgencyTargetMaster = async (id) => {
  return pool.query(`DELETE FROM agency_target_master WHERE id = ?`, [id]);
};
