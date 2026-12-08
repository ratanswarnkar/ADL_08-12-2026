import pool from "../config/db.js";

/* =====================================================
   AGENCY LIST
===================================================== */
export const getAgencies = async (filters = {}, limit = 10, offset = 0) => {
  let where = "WHERE a.is_deleted = 0";
  const params = [];

  // Agency name filter
  if (filters.agency_name) {
    where += " AND a.agency_name LIKE ?";
    params.push(`%${filters.agency_name}%`);
  }

  // Agency ID filter
  if (filters.agency_id) {
    where += " AND a.id = ?";
    params.push(filters.agency_id);
  }

  // Status filter
  if (filters.status) {
    where += " AND a.status = ?";
    params.push(filters.status);
  }

  // Created date - begin
  if (filters.create_begin_date) {
    where += " AND DATE(a.created_at) >= ?";
    params.push(filters.create_begin_date);
  }

  // Created date - end
  if (filters.create_end_date) {
    where += " AND DATE(a.created_at) <= ?";
    params.push(filters.create_end_date);
  }

  // Common search
  if (filters.search) {
    const q = `%${filters.search}%`;

    where += `
      AND (
        a.agency_name LIKE ?
        OR a.agency_contact_whatsapp LIKE ?
        OR a.agency_code LIKE ?
      )
    `;

    params.push(q, q, q);
  }

  // Pagination
  const pageLimit = Math.max(parseInt(limit, 10) || 10, 1);
  const pageOffset = Math.max(parseInt(offset, 10) || 0, 0);

  const [rows] = await pool.query(
    `
    SELECT
      a.*,

      -- Agency Owner
      u.userid AS owner_userid,
      u.name AS owner_name,

      -- Total agency members
      COALESCE(m.total_users, 0) AS total_users,

      -- Agency earnings
      COALESCE(e.total_earning, 0) AS total_earning,
      COALESCE(e.today_earning, 0) AS today_earning,
      COALESCE(e.monthly_earning, 0) AS monthly_earning,

      -- Current month target
      COALESCE(t.revenue_target, 0) AS current_revenue_target,
      COALESCE(t.active_host_target, 0) AS current_active_host_target,
      COALESCE(t.new_host_target, 0) AS current_new_host_target,
      COALESCE(t.stream_hour_target, 0) AS current_stream_hour_target,
      COALESCE(t.gift_target, 0) AS current_gift_target,
      COALESCE(t.room_target, 0) AS current_room_target,
      COALESCE(t.pk_target, 0) AS current_pk_target,
      COALESCE(t.bonus, 0) AS current_bonus

    FROM agencies a

    -- Agency Owner
    LEFT JOIN users u
      ON u.id = a.owner_id

    LEFT JOIN (
      SELECT
        agency_id,
        COUNT(*) AS total_users
      FROM agency_members
      GROUP BY agency_id
    ) m
      ON m.agency_id = a.id

    LEFT JOIN (
      SELECT
        agency_id,

        SUM(agency_income) AS total_earning,

        SUM(
          CASE
            WHEN earning_date = CURDATE()
            THEN agency_income
            ELSE 0
          END
        ) AS today_earning,

        SUM(
          CASE
            WHEN earning_date >= DATE_FORMAT(CURDATE(), '%Y-%m-01')
             AND earning_date <= CURDATE()
            THEN agency_income
            ELSE 0
          END
        ) AS monthly_earning

      FROM agency_earnings
      GROUP BY agency_id
    ) e
      ON e.agency_id = a.id

    LEFT JOIN (
      SELECT
        agency_id,
        revenue_target,
        active_host_target,
        new_host_target,
        stream_hour_target,
        gift_target,
        room_target,
        pk_target,
        bonus
      FROM agency_targets
      WHERE month = MONTH(CURDATE())
        AND year = YEAR(CURDATE())
    ) t
      ON t.agency_id = a.id

    ${where}

    ORDER BY a.id DESC

    LIMIT ? OFFSET ?
    `,
    [...params, pageLimit, pageOffset]
  );

  // Total count
  const [[{ total }]] = await pool.query(
    `
    SELECT COUNT(*) AS total
    FROM agencies a
    ${where}
    `,
    params
  );

  return {
    rows,
    total: Number(total),
    limit: pageLimit,
    offset: pageOffset
  };
};

/* =====================================================
   CREATE AGENCY
===================================================== */
export const createAgency = async (data) => {
  const {
    owner_user_id,
    agency_name,
    agency_contact_whatsapp,
    agency_email,
    inviter_id,
    pay_mode,
    commission_percentage,
    status,
    agency_code
  } = data;

  const [users] = await pool.query(
    `
    SELECT id, userid, agency_id
    FROM users
    WHERE userid = ?
    LIMIT 1
    `,
    [owner_user_id]
  );

  if (users.length === 0) {
    const error = new Error("User with this User ID does not exist");
    error.code = "USER_NOT_FOUND";
    throw error;
  }

  const user = users[0];

  if (user.agency_id !== null) {
    const error = new Error("This user is already in an agency");
    error.code = "USER_ALREADY_IN_AGENCY";
    throw error;
  }

  const generatedCode =
    agency_code ||
    `AGY${Date.now()}${Math.floor(Math.random() * 900 + 100)}`;

  const [result] = await pool.query(
    `
    INSERT INTO agencies
    (
      agency_code,
      owner_id,
      agency_name,
      agency_contact_whatsapp,
      email,
      pay_mode,
      commission_percentage,
      status
    )
    VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    `,
    [
      generatedCode,
      user.id,
      agency_name,
      agency_contact_whatsapp || null,
      agency_email || null,
      pay_mode || "bank",
      commission_percentage ?? 10.00,
      status || "pending"
    ]
  );

  await pool.query(
    `
    UPDATE users
    SET agency_id = ?
    WHERE id = ?
    `,
    [result.insertId, user.id]
  );
  await pool.query(
        `INSERT INTO agency_members (agency_id, user_id, role, status, joined_at)
         VALUES (?, ?, 'owner', 'approved', NOW())`,
        [result.insertId, user.id]
      );
  return result;
};

/* =====================================================
   UPDATE AGENCY STATUS
===================================================== */
export const updateAgencyStatus = async (agencyId, status) => {
  try {
    const [agencyRows] = await pool.query(
      "SELECT owner_id FROM agencies WHERE id = ?",
      [agencyId]
    );

    if (!agencyRows.length) {
      throw new Error("Agency not found");
    }

    const agencyOwnerId = agencyRows[0].owner_id;

    console.log(agencyOwnerId, "get agencyOwnerId");

    console.log(status, 'get all status');
    await pool.query(
      "UPDATE agencies SET status = ? WHERE id = ?",
      [status, agencyId]
    );

    // When agency is rejected
    if (status === "rejected") {

      // Remove agency from owner
      await pool.query(
        "UPDATE users SET agency_id = NULL WHERE id = ? AND agency_id = ?",
        [agencyOwnerId, agencyId]
      );

      // Mark all agency members as left
      await pool.query(
        "UPDATE agency_members SET status = 'left' WHERE agency_id = ? AND user_id= ?",
        [agencyId,agencyOwnerId ]
      );
    }else if(status==='active'){
        await pool.query(
        "UPDATE users SET agency_id = ? WHERE id = ? ",
        [agencyId,agencyOwnerId]
      );
      // Mark all agency members as left
      await pool.query(
        "UPDATE agency_members SET status = 'approved' WHERE agency_id = ? AND user_id= ?",
        [agencyId,agencyOwnerId ]
      );
    }

    return true;
  } catch (error) {
    console.error("UPDATE AGENCY STATUS ERROR:", error);
    throw error;
  }
};
