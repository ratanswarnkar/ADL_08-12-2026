import pool from "../config/db.js";

/* ============================
   AUTH (ADMIN / USER ONLY)
============================ */
const findUserByEmail = async (email, table = "admins") => {
  const allowedTables = ["admins"];

  if (!allowedTables.includes(table)) {
    throw new Error("Invalid table name");
  }

  const fields =
    table === "users"
      ? "id, name, email, password, status"
      : "id, name, email, password, role, status";

  const [rows] = await pool.query(
    `SELECT *
     FROM admins
     WHERE email = ?
     LIMIT 1`,
    [email]
  );

  return rows[0] || null;
};

/* =====================================================
   LISTING (USERS / AGENTS / ADMINS)
===================================================== */
const getList = async (filters, limit, offset, table = "users") => {

  const allowedTables = ["users", "agents", "admins"];
  if (!allowedTables.includes(table)) {
    throw new Error("Invalid table name");
  }

  let where = "WHERE is_deleted IN(0,1)";
  const params = [];

  // ✅ ID filter
  if (filters.id && filters.id !== "") {
    where += " AND userid = ?";
    params.push(Number(filters.id));
  }

  // ✅ Name filter
  if (filters.name && filters.name.trim() !== "") {
    where += " AND name LIKE ?";
    params.push(`%${filters.name.trim()}%`);
  }

  // ✅ Email filter
  if (filters.email && filters.email.trim() !== "") {
    where += " AND email LIKE ?";
    params.push(`%${filters.email.trim()}%`);
  }

  // ✅ Phone filter
  if (filters.phone && filters.phone.trim() !== "") {
    where += " AND phone LIKE ?";
    params.push(`%${filters.phone.trim()}%`);
  }

  // ✅ Status filter
  if (filters.status !== undefined && filters.status !== "") {
    where += " AND status = ?";
    params.push(Number(filters.status));
  }
  if (filters.blocked === "1") {

    where += " AND status = 0";

  }
  if (filters.is_deleted === "1") {

    where += " AND is_deleted = 1";

  }

  // ✅ Date range
  if (filters.create_begin_date) {
    where += " AND DATE(created_at) >= ?";
    params.push(filters.create_begin_date);
  }

  if (filters.create_end_date) {
    where += " AND DATE(created_at) <= ?";
    params.push(filters.create_end_date);
  }
  // ✅ Global search (optional)
  if (filters.search && filters.search.trim() !== "") {
    const q = `%${filters.search.trim()}%`;
    where += `
      AND (
        name LIKE ?
        OR username LIKE ?
        OR email LIKE ?
        OR phone LIKE ?
      )
    `;
    params.push(q, q, q, q);
  }

  // ✅ Query
  const [rows] = await pool.query(
    `
    SELECT SQL_CALC_FOUND_ROWS *
    FROM users
    ${where}
    ORDER BY id DESC
    LIMIT ? OFFSET ?
    `,
    [...params, Number(limit), Number(offset)]
  );

  // ✅ Total count
  const [[{ total }]] = await pool.query(
    "SELECT FOUND_ROWS() AS total"
  );

  return { rows, total };
};

/* =====================================================
   STATUS UPDATE
===================================================== */
const updateUserStatus = async (userId, status) => {
  await pool.query(
    "UPDATE users SET status = ? WHERE id = ?",
    [status, userId]
  );
};
const updateCoinSellerStatus = async (userId, status) => {
  await pool.query(
    "UPDATE users SET is_allow_coin_seller  = ? WHERE id = ?",
    [status, userId]
  );
};
const temporaryDeleteUser = async (userId) => {

  await pool.query(
    `
    UPDATE users
    SET is_deleted = 1
    WHERE id = ?
    `,
    [userId]
  );

};
const permanentDeleteUser = async (userId) => {

  await pool.query(
    `
    UPDATE users
    SET is_deleted = 2
    WHERE id = ?
    `,
    [userId]
  );

};
const restoreUser = async (userId) => {

  await pool.query(
    `
    UPDATE users
    SET is_deleted = 0
    WHERE id = ?
    `,
    [userId]
  );

}; 

const updateProfile  = async (data) => {

    const { user_id,userid, name, phone,email, level,gender, status, avatar } = data;

    const query = `
      UPDATE users
      SET
        userid= ?,
        name = ?,
        phone = ?,
        email = ?,
        level = ?,
        gender = ?,
        status = ?,
        avatar_url = COALESCE(?, avatar_url)
      WHERE id = ?
    `;

    await pool.query(query, [
        userid,
      name,
      phone,
      email,
      level,
      gender,
      status,
      avatar,
      user_id
    ]);

  };
/* =====================================================
   🚨 SINGLE, EXPLICIT EXPORT BLOCK (DO NOT REMOVE)
===================================================== */
export {
  findUserByEmail,
  getList,
  updateUserStatus,
  updateCoinSellerStatus,permanentDeleteUser,temporaryDeleteUser,restoreUser,updateProfile
};
