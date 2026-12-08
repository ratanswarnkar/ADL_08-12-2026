import db from "../../config/db.js";
import Agency from "../../models/agencyModel.js";
const allowedSortFields = {
  id: "a.id",
  agency_name: "a.agency_name",
  created_at: "a.created_at",
  status: "a.status",
  commission_percentage: "a.commission_percentage",
};

const getRequestedUserId = (req) => {
  const fromAuth = req.user?.id;
  const fromBody = req.body?.user_id || req.body?.owner_user_id || req.body?.userId;
  const fromQuery = req.query?.user_id || req.query?.owner_user_id || req.query?.userId;
  const fromParams = req.params?.user_id;

  return fromAuth || fromBody || fromQuery || fromParams || null;
};

const getAgencyId = (req) => {
  const fromParams = req.params?.agency_id;
  const fromBody = req.body?.agency_id;
  const fromQuery = req.query?.agency_id;
  return fromParams || fromBody || fromQuery || null;
};

const getAgencyMembership = async (agencyId, userId) => {
  const [rows] = await db.execute(
    "SELECT * FROM agency_members WHERE agency_id = ? AND user_id = ? LIMIT 1",
    [agencyId, userId]
  );

  return rows[0] || null;
};

const canManageAgency = async (agencyId, userId) => {
  const membership = await getAgencyMembership(agencyId, userId);

  if (!membership || membership.status !== "approved") {
    return false;
  }

  return ["owner", "manager", "recruiter"].includes(membership.role);
};

const buildPagination = (page, limit, total) => {
  const safePage = Number(page) > 0 ? Number(page) : 1;
  const safeLimit = Number(limit) > 0 ? Number(limit) : 20;
  const totalPages = Math.max(1, Math.ceil(total / safeLimit));

  return {
    page: safePage,
    limit: safeLimit,
    total,
    totalPages,
  };
};

const getAgencyOwner = async (agencyId) => {
  const [rows] = await db.execute(
    `SELECT a.*, u.username AS owner_username, u.first_name, u.last_name, u.avatar_url AS owner_avatar
     FROM agencies a
     LEFT JOIN users u ON u.id = a.owner_user_id
     WHERE a.id = ? AND a.is_deleted = 0 LIMIT 1`,
    [agencyId]
  );

  return rows[0] || null;
};

const generateAgencyCode = async () => {
  const prefix = "AGY";
  let attempts = 0;

  while (attempts < 10) {
    const randomSuffix = Math.floor(100000 + Math.random() * 900000);
    const candidate = `${prefix}${randomSuffix}`;
    const [rows] = await db.execute("SELECT id FROM agencies WHERE agency_code = ? LIMIT 1", [candidate]);

    if (!rows.length) {
      return candidate;
    }

    attempts += 1;
  }

  return `${prefix}${Date.now().toString().slice(-6)}`;
};

export const registerAgency = async (req, res) => {
  try {
     const {
        owner_id,
      agency_name,
      agency_contact_whatsapp,
      agency_email,
      inviter_id,
      pay_mode,
      commission_percentage,
      status,
    } = req.body;

    if (!owner_id || !agency_name || !agency_contact_whatsapp) {
      return res.status(400).json({
        success: false,
        message: "Owner user ID, agency name, and contact number are required",
      });
    }

    const allowedPayModes = ["upi", "bank", "paypal"];
    const safePayMode = allowedPayModes.includes(pay_mode) ? pay_mode : "bank";
    const safeStatus = ["pending", "approved", "rejected", "blocked"].includes(status) ? status : "pending";
    const [existingAgencyRows] = await db.execute(
      "SELECT id FROM agencies WHERE owner_user_id = ? AND is_deleted = 0 LIMIT 1",
      [owner_id]
    );

    if (existingAgencyRows.length > 0) {
      return res.status(409).json({
        success: false,
        message: "Agency already registered for this user",
      });
    }

    // const [existingMemberRows] = await db.execute(
    //   "SELECT id FROM agency_members WHERE user_id = ? AND agency_id= ? AND status IN ('approved','pending') LIMIT 1",
    //   [owner_id]
    // );

    // if (existingMemberRows.length > 0) {
    //   return res.status(409).json({
    //     success: false,
    //     message: "User already has an active agency membership request",
    //   });
    // }

    const connection = await db.getConnection();

    try {
      await connection.beginTransaction();

      const agencyCode = await generateAgencyCode();

      const [agencyResult] = await connection.execute(
        `INSERT INTO agencies (agency_code, owner_id, agency_name, logo, agency_contact_whatsapp, email, pay_mode, commission_percentage, status)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [
          agencyCode,
          owner_id,
          agency_name,
           null,
          agency_contact_whatsapp,
          agency_email || null,
          safePayMode,
          commission_percentage || 10.0,
          safeStatus,
        ]
      );

      const agencyId = agencyResult.insertId;
       await db.execute(
          "UPDATE users SET agency_id= ? WHERE id = ?",
          [agencyId, owner_id]
        );

      await connection.execute(
        `INSERT INTO agency_wallet (agency_id, available_balance, hold_balance, total_income, total_withdraw)
         VALUES (?, 0, 0, 0, 0)`,
        [agencyId]
      );

      await connection.execute(
        `INSERT INTO agency_members (agency_id, user_id, role, status, joined_at)
         VALUES (?, ?, 'owner', 'approved', NOW())`,
        [agencyId, owner_id]
      );

      await connection.commit();

      return res.status(201).json({
        success: true,
        message: "Agency registered successfully",
        data: { agency_id: agencyId },
      });
    } catch (error) {
      await connection.rollback();
      throw error;
    } finally {
      connection.release();
    }
  } catch (error) {
    console.error(error);
    return res.status(500).json({
      success: false,
      message: error.message || "Internal server error",
    });
  }
};

export const getAgencyDetails = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);

    if (!agencyId) {
      return res.status(400).json({ success: false, message: "Agency ID is required" });
    }

    const agency = await getAgencyOwner(agencyId);
    if (!agency) {
      return res.status(404).json({ success: false, message: "Agency not found" });
    }

    const [memberRows] = await db.execute(
      "SELECT COUNT(*) AS total_members FROM agency_members WHERE agency_id = ? AND status = 'approved'",
      [agencyId]
    );
    const [pendingRows] = await db.execute(
      "SELECT COUNT(*) AS pending_members FROM agency_members WHERE agency_id = ? AND status = 'pending'",
      [agencyId]
    );

    return res.status(200).json({
      success: true,
      message: "Agency details fetched successfully",
      data: {
        ...agency,
        approved_members: memberRows[0]?.total_members || 0,
        pending_members: pendingRows[0]?.pending_members || 0,
      },
    });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const updateAgencyProfile = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);
    const userId = getRequestedUserId(req);

    if (!agencyId || !userId) {
      return res.status(400).json({ success: false, message: "Agency ID and user ID are required" });
    }

    const agency = await getAgencyOwner(agencyId);
    if (!agency) {
      return res.status(404).json({ success: false, message: "Agency not found" });
    }

    const membership = await getAgencyMembership(agencyId, userId);
    if (!membership || membership.status !== "approved" || !["owner", "manager"].includes(membership.role)) {
      return res.status(403).json({ success: false, message: "Only agency owner or manager can update agency profile" });
    }

    const allowedFields = [
      "agency_name",
      "agency_logo",
      "agency_contact_whatsapp",
      "agency_email",
      "pay_mode",
      "commission_percentage",
      "status",
    ];
    const updates = [];
    const values = [];

    for (const field of allowedFields) {
      if (Object.prototype.hasOwnProperty.call(req.body, field) && req.body[field] !== undefined && req.body[field] !== null) {
        updates.push(`${field} = ?`);
        values.push(req.body[field]);
      }
    }

    if (updates.length === 0) {
      return res.status(400).json({ success: false, message: "No valid fields provided" });
    }

    if (req.body.status && membership.role !== "owner") {
      return res.status(403).json({ success: false, message: "Only agency owner can change agency status" });
    }

    values.push(agencyId);
    await db.execute(`UPDATE agencies SET ${updates.join(", ")} WHERE id = ?`, values);

    return res.status(200).json({ success: true, message: "Agency profile updated successfully" });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const getAgencies = async (req, res) => {
  try {
    const { page = 1, limit = 20, search = "", status, sortBy = "created_at", sortOrder = "DESC" } = req.query;
    const safePage = Number(page) > 0 ? Number(page) : 1;
    const safeLimit = Number(limit) > 0 ? Number(limit) : 20;
    const offset = (safePage - 1) * safeLimit;
    const sortField = allowedSortFields[sortBy] || "a.created_at";
    const orderDirection = sortOrder?.toUpperCase() === "ASC" ? "ASC" : "DESC";

    let query = `
      SELECT a.*, u.username AS owner_username, u.first_name, u.last_name, u.avatar_url AS owner_avatar
      FROM agencies a
      LEFT JOIN users u ON u.id = a.owner_id
      WHERE a.is_deleted = 0 AND a.status='active'
    `;
    const params = [];

    if (search) {
      query += ` AND (a.agency_name LIKE ? OR a.agency_code LIKE ? OR a.agency_contact_whatsapp LIKE ? OR u.username LIKE ? OR u.first_name LIKE ? OR u.last_name LIKE ?)`;
      const searchValue = `%${search}%`;
      params.push(searchValue, searchValue, searchValue, searchValue, searchValue, searchValue);
    }

    if (status) {
      query += " AND a.status = ?";
      params.push(status);
    }

    const countParams = [];
    let countQuery = `SELECT COUNT(*) AS total FROM agencies a LEFT JOIN users u ON u.id = a.owner_id WHERE a.is_deleted = 0`;

    if (search) {
      countQuery += ` AND (a.agency_name LIKE ? OR a.agency_code LIKE ? OR a.agency_contact_whatsapp LIKE ? OR u.username LIKE ? OR u.first_name LIKE ? OR u.last_name LIKE ?)`;
      const searchValue = `%${search}%`;
      countParams.push(searchValue, searchValue, searchValue, searchValue, searchValue, searchValue);
    }

    if (status) {
      countQuery += " AND a.status = ?";
      countParams.push(status);
    }

    const [countRows] = await db.execute(countQuery, countParams);

    const [rows] = await db.execute(
      `${query} ORDER BY ${sortField} ${orderDirection} LIMIT ? OFFSET ?`,
      [...params, safeLimit, offset]
    );

    return res.status(200).json({
      success: true,
      message: "Agencies fetched successfully",
      data: rows,
      pagination: buildPagination(safePage, safeLimit, countRows[0]?.total || 0),
    });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

// export const getAgencyDashboard = async (req, res) => {
//   try {
//     const userId = getRequestedUserId(req);
//     const agencyId = getAgencyId(req);

//     if (!userId) {
//       return res.status(400).json({
//         success: false,
//         message: "User ID is required",
//       });
//     }

//     let targetAgencyId = agencyId;

//     if (!targetAgencyId) {
//       const [memberRows] = await db.execute(
//         `SELECT agency_id
//          FROM agency_members
//          WHERE user_id = ?
//          LIMIT 1`,
//         [userId]
//       );

//       if (!memberRows.length) {
//         return res.status(404).json({
//           success: false,
//           message: "User is not assigned to any agency",
//         });
//       }

//       targetAgencyId = memberRows[0].agency_id;
//     }

//     const agency = await getAgencyOwner(targetAgencyId);

//     if (!agency) {
//       return res.status(404).json({
//         success: false,
//         message: "Agency not found",
//       });
//     }

//     // ===========================
//     // Agency Owner Details
//     // ===========================
//     const [ownerRows] = await db.execute(
//       `SELECT
//           id,
//           name,
//           username,
//           email,
//           phone,
//           avatar_url,
//           gender,
//           created_at
//       FROM users
//       WHERE id = ?
//       LIMIT 1`,
//       [agency.owner_id]
//     );

//     // ===========================
//     // Total Members
//     // ===========================
//     const [memberCountRows] = await db.execute(
//       `SELECT COUNT(*) AS total_members
//       FROM agency_members
//       WHERE agency_id = ? AND status = 'approved'`,
//       [targetAgencyId]
//     );

//     // ===========================
//     // Wallet
//     // ===========================
//     const [walletRows] = await db.execute(
//       `SELECT
//           available_balance,
//           hold_balance,
//           total_income,
//           total_withdraw
//       FROM agency_wallet
//       WHERE agency_id = ?
//       LIMIT 1`,
//       [targetAgencyId]
//     );

//     // ===========================
//     // Monthly Earnings
//     // ===========================
//     const [earningsRows] = await db.execute(
//       `SELECT
//           COALESCE(SUM(agency_income),0) AS agency_income,
//           COALESCE(SUM(host_income),0) AS host_income
//       FROM agency_earnings
//       WHERE agency_id = ?
//          AND YEAR(earning_date)=YEAR(CURDATE())
//          AND MONTH(earning_date)=MONTH(CURDATE())`,
//       [targetAgencyId]
//     );

//     // ===========================
//     // Current Target
//     // ===========================
//     const [targetRows] = await db.execute(
//       `SELECT *
//       FROM agency_targets
//       WHERE agency_id = ?
//          AND year = YEAR(CURDATE())
//          AND month = MONTH(CURDATE())
//       ORDER BY created_at DESC
//       LIMIT 1`,
//       [targetAgencyId]
//     );

//     // ===========================
//     // Target Progress
//     // ===========================
//     const [progressRows] = await db.execute(
//       `SELECT *
//       FROM agency_target_progress
//       WHERE target_id = ?
//       ORDER BY progress_date DESC
//       LIMIT 1`,
//       [targetRows[0]?.id || 0]
//     );

//     const [rewardRows] = await db.execute(
//       `SELECT COUNT(*) AS total_rewards
//       FROM agency_rewards
//       WHERE agency_id = ?`,
//       [targetAgencyId]
//     );
//     const [withdrawalRows] = await db.execute(
//       `SELECT COUNT(*) AS pending_withdrawals
//       FROM agency_withdraw_requests
//       WHERE agency_id = ?
//          AND status = 'pending'`,
//       [targetAgencyId]
//     );
//     const [rankingRows] = await db.execute(
//       `SELECT *
//       FROM agency_rankings
//       WHERE agency_id = ?
//          AND ranking_year = YEAR(CURDATE())
//          AND ranking_month = MONTH(CURDATE())
//       ORDER BY rank_position ASC
//       LIMIT 1`,
//       [targetAgencyId]
//     );
//     const [rateRows] = await db.execute(
//               `SELECT admin_settings
//               FROM settings
//               WHERE setting_key = 'superbeans_rate'
//               LIMIT 1`
//             );
            
//      const superbeansRate = Number(
//           rateRows[0]?.setting_value || 10000
//         );
//     return res.status(200).json({
//       success: true,
//       message: "Agency dashboard fetched successfully",
//       data: {
//         agency: {
//           id: agency.id,
//           agency_name: agency.agency_name,
//           agency_code: agency.agency_code,
//           owner_user_id: agency.owner_user_id,
//           status: agency.status,
//           commission_percentage: agency.commission_percentage,
//           created_at: agency.created_at,
//         },

//         // ✅ Added Agency Owner Details
//         agency_owner: ownerRows[0] || null,

//         members: memberCountRows[0]?.total_members || 0,

//         wallet:
//           walletRows[0] || {
//             available_balance: 0,
//             hold_balance: 0,
//             total_income: 0,
//             total_withdraw: 0,
//           },

//         monthly_earnings:
//           earningsRows[0] || {
//             agency_income: 0,
//             host_income: 0,
//           },

//         current_target: targetRows[0] || null,

//         latest_target_progress: progressRows[0] || null,

//         rewards: rewardRows[0]?.total_rewards || 0,

//         pending_withdrawals:
//           withdrawalRows[0]?.pending_withdrawals || 0,

//         ranking: rankingRows[0] || null,
//       },
//     });
//   } catch (error) {
//     console.error(error);

//     return res.status(500).json({
//       success: false,
//       message: error.message || "Internal server error",
//     });
//   }
// };

export const getAgencyDashboard = async (req, res) => {
  try {
    const userId = getRequestedUserId(req);
    const agencyId = getAgencyId(req);

    // ===========================
    // Validate User
    // ===========================
    if (!userId) {
      return res.status(400).json({
        success: false,
        message: "User ID is required",
      });
    }

    // ===========================
    // Get Agency ID
    // ===========================
    let targetAgencyId = agencyId;

    if (!targetAgencyId) {
      const [memberRows] = await db.execute(
        `SELECT agency_id
         FROM agency_members
         WHERE user_id = ? AND status != ?
         LIMIT 1`,
        [userId,'left']
      );

      if (!memberRows.length) {
        return res.status(404).json({
          success: false,
          message: "User is not assigned to any agency",
        });
      }

      targetAgencyId = memberRows[0].agency_id;
    }

    // ===========================
    // Get Agency
    // ===========================
    const agency = await getAgencyOwner(targetAgencyId);

    if (!agency) {
      return res.status(404).json({
        success: false,
        message: "Agency not found",
      });
    }

    // ===========================
    // Agency Owner Details
    // ===========================
    const [ownerRows] = await db.execute(
      `SELECT
          id,
          name,
          username,
          email,
          phone,
          avatar_url,
          gender,
          created_at
       FROM users
       WHERE id = ?
       LIMIT 1`,
      [agency.owner_id]
    );

    // ===========================
    // Total Members
    // ===========================
    const [memberCountRows] = await db.execute(
      `SELECT COUNT(*) AS total_members
       FROM agency_members
       WHERE agency_id = ?
         AND status = 'approved'`,
      [targetAgencyId]
    );

    // ===========================
    // Wallet
    // ===========================
    const [walletRows] = await db.execute(
      `SELECT
          available_balance,
          hold_balance,
          total_income,
          total_withdraw
       FROM agency_wallet
       WHERE agency_id = ?
       LIMIT 1`,
      [targetAgencyId]
    );

    const membership = await getAgencyMembership(targetAgencyId, userId);
    const isHostUser = membership?.status === "approved" && membership?.role === "host";

    // ===========================
    // Monthly Earnings
    // ===========================
    let agencyIncomeSuperBeans = 0;
    let hostIncomeSuperBeans = 0;

    if (isHostUser) {
      const [hostEarningsRows] = await db.execute(
        `SELECT
            COALESCE(SUM(host_share), 0) AS host_income
         FROM host_earnings
         WHERE agency_id = ?
           AND user_id = ?
           AND YEAR(earning_date) = YEAR(CURDATE())
           AND MONTH(earning_date) = MONTH(CURDATE())`,
        [targetAgencyId, userId]
      );

      hostIncomeSuperBeans = Number(hostEarningsRows[0]?.host_income || 0);
    } else {
      const [earningsRows] = await db.execute(
        `SELECT
            COALESCE(SUM(agency_income), 0) AS agency_income,
            COALESCE(SUM(host_income), 0) AS host_income
         FROM agency_earnings
         WHERE agency_id = ?
           AND YEAR(earning_date) = YEAR(CURDATE())
           AND MONTH(earning_date) = MONTH(CURDATE())`,
        [targetAgencyId]
      );

      agencyIncomeSuperBeans = Number(earningsRows[0]?.agency_income || 0);
      hostIncomeSuperBeans = Number(earningsRows[0]?.host_income || 0);
    }

    const [rateRows] = await db.execute(
      `SELECT setting_value
       FROM admin_settings
       WHERE setting_key = 'superbeans_rate'
       LIMIT 1`
    );
    const superbeansRate = Number(
      rateRows[0]?.setting_value || 10000
    );

    // Prevent division by zero
    if (superbeansRate <= 0) {
      return res.status(500).json({
        success: false,
        message: "Invalid SuperBeans conversion rate",
      });
    }

    // ===========================
    // Monthly Income Values
    // ===========================
    const agencyIncomeDollar =
      agencyIncomeSuperBeans / superbeansRate;

    const hostIncomeDollar =
      hostIncomeSuperBeans / superbeansRate;

    // ===========================
    // Current Target
    // ===========================
    const [targetRows] = await db.execute(
      `SELECT *
       FROM agency_targets
       WHERE agency_id = ?
         AND year = YEAR(CURDATE())
         AND month = MONTH(CURDATE())
       ORDER BY created_at DESC
       LIMIT 1`,
      [targetAgencyId]
    );

    // ===========================
    // Target Progress
    // ===========================
    const [progressRows] = await db.execute(
      `SELECT *
       FROM agency_target_progress
       WHERE target_id = ?
       ORDER BY progress_date DESC
       LIMIT 1`,
      [targetRows[0]?.id || 0]
    );

    // ===========================
    // Total Rewards
    // ===========================
    const [rewardRows] = await db.execute(
      `SELECT COUNT(*) AS total_rewards
       FROM agency_rewards
       WHERE agency_id = ?`,
      [targetAgencyId]
    );

    // ===========================
    // Pending Withdrawals
    // ===========================
    const [withdrawalRows] = await db.execute(
      `SELECT COUNT(*) AS pending_withdrawals
       FROM agency_withdraw_requests
       WHERE agency_id = ?
         AND status = 'pending'`,
      [targetAgencyId]
    );

    // ===========================
    // Agency Ranking
    // ===========================
    const [rankingRows] = await db.execute(
      `SELECT *
       FROM agency_rankings
       WHERE agency_id = ?
         AND ranking_year = YEAR(CURDATE())
         AND ranking_month = MONTH(CURDATE())
       ORDER BY rank_position ASC
       LIMIT 1`,
      [targetAgencyId]
    );

    // ===========================
    // Final Response
    // ===========================
    return res.status(200).json({
      success: true,
      message: "Agency dashboard fetched successfully",
      data: {
        agency: {
          id: agency.id,
          agency_name: agency.agency_name,
          agency_code: agency.agency_code,
          owner_user_id: agency.owner_user_id,
          status: agency.status,
          commission_percentage: agency.commission_percentage,
          created_at: agency.created_at,
        },
        agency_owner: ownerRows[0] || null,
        members:
          Number(memberCountRows[0]?.total_members || 0),
        wallet:
          walletRows[0] || {
            available_balance: 0,
            hold_balance: 0,
            total_income: 0,
            total_withdraw: 0,
          },

        // ===========================
        // Monthly Earnings
        // ===========================
        monthly_earnings: {
          // Agency Income
          agency_income:
            agencyIncomeSuperBeans,
          agency_income_superbeans:
            agencyIncomeSuperBeans,

          agency_income_dollar:
            Number(agencyIncomeDollar.toFixed(2)),

          // Host Income
          host_income_superbeans:
            hostIncomeSuperBeans,
            host_income:
            hostIncomeSuperBeans,

          host_income_dollar:
            Number(hostIncomeDollar.toFixed(2)),

          superbeans_rate: superbeansRate,
        },

        // ===========================
        // Current Target
        // ===========================
        current_target:
          targetRows[0] || null,

        // ===========================
        // Latest Target Progress
        // ===========================
        latest_target_progress:
          progressRows[0] || null,

        // ===========================
        // Rewards
        // ===========================
        rewards:
          Number(rewardRows[0]?.total_rewards || 0),

        // ===========================
        // Pending Withdrawals
        // ===========================
        pending_withdrawals:
          Number(
            withdrawalRows[0]?.pending_withdrawals || 0
          ),

        // ===========================
        // Ranking
        // ===========================
        ranking:
          rankingRows[0] || null,
      },
    });
  } catch (error) {
    console.error("getAgencyDashboard Error:", error);

    return res.status(500).json({
      success: false,
      message: error.message || "Internal server error",
    });
  }
};

export const getAgencyMembers = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);
    const userId = getRequestedUserId(req);

    if (!agencyId) {
      return res.status(400).json({ success: false, message: "Agency ID is required" });
    }

    const agency = await getAgencyOwner(agencyId);
    if (!agency) {
      return res.status(404).json({ success: false, message: "Agency not found" });
    }

    // if (userId) {
    //   const canAccess = await canManageAgency(agencyId, userId);
    //   if (!canAccess && Number(userId) !== Number(agency.owner_user_id)) {
    //     return res.status(403).json({ success: false, message: "You are not authorized to view agency members" });
    //   }
    // }

    const { page = 1, limit = 50, status, role } = req.query;
    const safePage = Number(page) > 0 ? Number(page) : 1;
    const safeLimit = Number(limit) > 0 ? Number(limit) : 50;
    const offset = (safePage - 1) * safeLimit;

    let query = `
      SELECT m.*, u.username, u.first_name, u.last_name, u.avatar_url
      FROM agency_members m
      LEFT JOIN users u ON u.id = m.user_id
      WHERE m.agency_id = ?
    `;
    const params = [agencyId];

    if (status) {
      query += " AND m.status = ?";
      params.push(status);
    }

    if (role) {
      query += " AND m.role = ?";
      params.push(role);
    }

    query += " ORDER BY m.created_at DESC LIMIT ? OFFSET ?";
    params.push(safeLimit, offset);

    const [rows] = await db.execute(query, params);
    const [countRows] = await db.execute(
      `SELECT COUNT(*) AS total FROM agency_members m WHERE m.agency_id = ?${status ? " AND m.status = ?" : ""}${role ? " AND m.role = ?" : ""}`,
      status && role ? [agencyId, status, role] : status ? [agencyId, status] : role ? [agencyId, role] : [agencyId]
    );

    return res.status(200).json({
      success: true,
      message: "Agency members fetched successfully",
      data: rows,
      pagination: buildPagination(safePage, safeLimit, countRows[0]?.total || 0),
    });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const requestJoinAgency = async (req, res) => {
  try {
    const { userId, agencyId, type } = req.body;
  
    if (!userId || !agencyId) {
      return res.status(400).json({
        success: false,
        message: "User ID and agency ID are required"
      });
    }

    const [agencyRows] = await db.execute(
      "SELECT id, status FROM agencies WHERE id = ? AND is_deleted = 0 LIMIT 1",
      [agencyId]
    );

    if (!agencyRows.length) {
      return res.status(404).json({
        success: false,
        message: "Agency not found"
      });
    }

    if (agencyRows[0].status !== "active") {
      return res.status(400).json({
        success: false,
        message: "Agency is not active for new members"
      });
    }


           const [existingRows] = await db.execute(
          `SELECT id, status
           FROM agency_members
           WHERE agency_id = ?
             AND user_id = ?
             AND status != ?
           LIMIT 1`,
          [agencyId, userId, 'left']
        );

    if (existingRows.length > 0) {
      return res.status(409).json({
        success: false,
        message: "Join request already exists for this agency"
      });
    }

   const memberStatus = type === "invited" ? "approved" : "pending";
   
   await db.execute( `INSERT INTO agency_members (agency_id, user_id, role, status) VALUES (?, ?, 'host', ?)`, [agencyId, userId, memberStatus] );
     await db.execute(
          "UPDATE users SET agency_id= ? WHERE id = ?",
          [agencyId, userId]
        );
    return res.status(201).json({ success: true, message: type === "invited" ? "User successfully joined the agency" : "Join request sent successfully" });

  } catch (error) {
    console.error(error);
    return res.status(500).json({
      success: false,
      message: error.message || "Internal server error"
    });
  }
};

export const approveJoinRequest = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);
    const userId = getRequestedUserId(req);
    const targetUserId = req.body?.target_user_id || req.body?.user_id;

    if (!agencyId || !userId || !targetUserId) {
      return res.status(400).json({ success: false, message: "Agency ID, requester ID, and target user ID are required" });
    }

    // const canManage = await canManageAgency(agencyId, userId);
    // if (!canManage) {
    //   return res.status(403).json({ success: false, message: "Only owners and managers can approve requests" });
    // }

    const [memberRows] = await db.execute(
      "SELECT id, status FROM agency_members WHERE agency_id = ? AND user_id = ? LIMIT 1",
      [agencyId, targetUserId]
    );

    if (!memberRows.length) {
      return res.status(404).json({ success: false, message: "Join request not found" });
    }

    if (memberRows[0].status !== "pending") {
      return res.status(409).json({ success: false, message: "Join request is not pending" });
    }

    await db.execute(
      "UPDATE agency_members SET status = 'approved', role = COALESCE(?, role), joined_at = NOW() WHERE agency_id = ? AND user_id = ?",
      [req.body?.role || null, agencyId, targetUserId]
    );

    return res.status(200).json({ success: true, message: "Join request approved successfully" });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const rejectJoinRequest = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);
    const userId = getRequestedUserId(req);
    const targetUserId = req.body?.target_user_id || req.body?.user_id;

    if (!agencyId || !userId || !targetUserId) {
      return res.status(400).json({ success: false, message: "Agency ID, requester ID, and target user ID are required" });
    }

    // const canManage = await canManageAgency(agencyId, userId);
    // if (!canManage) {
    //   return res.status(403).json({ success: false, message: "Only owners and managers can reject requests" });
    // }

    await db.execute(
      "UPDATE agency_members SET status = 'rejected' WHERE agency_id = ? AND user_id = ? AND status = 'pending'",
      [agencyId, targetUserId]
    );

    return res.status(200).json({ success: true, message: "Join request rejected successfully" });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};
export const cancelJoinRequest = async (req, res) => {
  try {
    const { agency_id, user_id } = req.body;

    if (!agency_id || !user_id) {
      return res.status(400).json({
        success: false,
        message: "Agency ID and User ID are required",
      });
    }

    const [memberRows] = await db.execute(
      `SELECT id
       FROM agency_members
       WHERE agency_id = ?
         AND user_id = ?
         AND status = 'pending'
       LIMIT 1`,
      [agency_id, user_id]
    );

    if (!memberRows.length) {
      return res.status(404).json({
        success: false,
        message: "Pending join request not found",
      });
    }

    await db.execute(
      `UPDATE agency_members
       SET status = 'rejected'
       WHERE agency_id = ?
         AND user_id = ?
         AND status = 'pending'`,
      [agency_id, user_id]
    );

    return res.status(200).json({
      success: true,
      message: "Join request cancelled successfully",
    });

  } catch (error) {
    console.error(error);

    return res.status(500).json({
      success: false,
      message: error.message || "Internal server error",
    });
  }
};
export const leaveAgency = async (req, res) => {
  try {
    const { agency_id, user_id } = req.body;

    if (!agency_id || !user_id) {
      return res.status(400).json({
        success: false,
        message: "Agency ID and User ID are required",
      });
    }

    const membership = await getAgencyMembership(agency_id, user_id);

    if (!membership) {
      return res.status(404).json({
        success: false,
        message: "Membership not found",
      });
    }

    if (membership.role === "owner") {
      return res.status(403).json({
        success: false,
        message: "Agency owner cannot leave the agency",
      });
    }

    await db.execute(
      `UPDATE agency_members
       SET status = 'left',
           left_at = NOW()
       WHERE agency_id = ?
         AND user_id = ?`,
      [agency_id, user_id]
    );
    
    await db.execute(
      `UPDATE users
       SET agency_id = NULL
       WHERE id = ?`,
      [user_id]
    );

    return res.status(200).json({
      success: true,
      message: "You left the agency successfully",
    });

  } catch (error) {
    console.error(error);

    return res.status(500).json({
      success: false,
      message: error.message || "Internal server error",
    });
  }
};

export const removeMember = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);
    const userId = getRequestedUserId(req);
    const targetUserId = req.body?.target_user_id || req.body?.user_id;
  

    if (!agencyId || !userId || !targetUserId) {
      return res.status(400).json({ success: false, message: "Agency ID, requester ID, and target user ID are required" });
    }

    // const canManage = await canManageAgency(agencyId, userId);
    // if (!canManage) {
    //   return res.status(403).json({ success: false, message: "Only owners and managers can remove agency members" });
    // }

    const targetMembership = await getAgencyMembership(agencyId, targetUserId);
    if (!targetMembership) {
      return res.status(404).json({ success: false, message: "Agency member not found" });
    }

    if (targetMembership.role === "owner") {
      return res.status(403).json({ success: false, message: "Agency owner cannot be removed" });
    }

    await db.execute(
      "UPDATE agency_members SET status = 'left', left_at = NOW() WHERE agency_id = ? AND user_id = ?",
      [agencyId, targetUserId]
    );
    await db.execute(
      `UPDATE users
       SET agency_id = NULL
       WHERE id = ?`,
      [targetUserId]
    );

    return res.status(200).json({ success: true, message: "Agency member removed successfully" });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const getAgencyEarnings = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);
    const { start_date, end_date } = req.query;

    if (!agencyId) {
      return res.status(400).json({ success: false, message: "Agency ID is required" });
    }

    const agency = await getAgencyOwner(agencyId);
    if (!agency) {
      return res.status(404).json({ success: false, message: "Agency not found" });
    }

    let query = "SELECT * FROM agency_earnings WHERE agency_id = ?";
    const params = [agencyId];

    if (start_date) {
      query += " AND earning_date >= ?";
      params.push(start_date);
    }

    if (end_date) {
      query += " AND earning_date <= ?";
      params.push(end_date);
    }

    query += " ORDER BY earning_date DESC";
    const [rows] = await db.execute(query, params);

    return res.status(200).json({ success: true, message: "Agency earnings fetched successfully", data: rows });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const getHostEarnings = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);
    const userId = req.query?.user_id || req.body?.user_id;

    if (!agencyId) {
      return res.status(400).json({ success: false, message: "Agency ID is required" });
    }

    const agency = await getAgencyOwner(agencyId);
    if (!agency) {
      return res.status(404).json({ success: false, message: "Agency not found" });
    }

    let query = "SELECT * FROM host_earnings WHERE agency_id = ?";
    const params = [agencyId];

    if (userId) {
      query += " AND user_id = ?";
      params.push(userId);
    }

    query += " ORDER BY earning_date DESC";
    const [rows] = await db.execute(query, params);

    return res.status(200).json({ success: true, message: "Host earnings fetched successfully", data: rows });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const getAgencyStatistics = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);
    const { period = "monthly" } = req.query;

    if (!agencyId) {
      return res.status(400).json({ success: false, message: "Agency ID is required" });
    }

    const agency = await getAgencyOwner(agencyId);
    if (!agency) {
      return res.status(404).json({ success: false, message: "Agency not found" });
    }

    let query = "SELECT * FROM agency_earnings WHERE agency_id = ?";
    const params = [agencyId];

    if (period === "daily") {
      query += " AND earning_date = CURDATE()";
    } else if (period === "weekly") {
      query += " AND earning_date >= CURDATE() - INTERVAL 7 DAY";
    } else if (period === "monthly") {
      query += " AND YEAR(earning_date) = YEAR(CURDATE()) AND MONTH(earning_date) = MONTH(CURDATE())";
    } else if (period === "yearly") {
      query += " AND YEAR(earning_date) = YEAR(CURDATE())";
    }

    query += " ORDER BY earning_date DESC";
    const [rows] = await db.execute(query, params);

    const summary = rows.reduce(
      (acc, row) => {
        acc.total_gift += Number(row.total_gift || 0);
        acc.agency_income += Number(row.agency_income || 0);
        acc.host_income += Number(row.host_income || 0);
        return acc;
      },
      { total_gift: 0, agency_income: 0, host_income: 0 }
    );

    return res.status(200).json({ success: true, message: "Agency statistics fetched successfully", data: { period, summary, rows } });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const upsertAgencyTarget = async (req, res) => {
  try {
    const agencyId = req.body?.agency_id || getAgencyId(req);
    const userId = getRequestedUserId(req);

    if (!agencyId || !userId) {
      return res.status(400).json({ success: false, message: "Agency ID and user ID are required" });
    }

    const canManage = await canManageAgency(agencyId, userId);
    if (!canManage) {
      return res.status(403).json({ success: false, message: "Only owners and managers can manage targets" });
    }

    const {
      month,
      year,
      revenue_target,
      active_host_target,
      new_host_target,
      stream_hour_target,
      gift_target,
      room_target,
      pk_target,
      bonus,
      status = "running",
    } = req.body;

    if (!month || !year) {
      return res.status(400).json({ success: false, message: "Month and year are required" });
    }

    const connection = await db.getConnection();
    try {
      await connection.beginTransaction();
      const [existingRows] = await connection.execute(
        "SELECT id FROM agency_targets WHERE agency_id = ? AND month = ? AND year = ? LIMIT 1",
        [agencyId, month, year]
      );

      if (existingRows.length > 0) {
        await connection.execute(
          `UPDATE agency_targets SET revenue_target = ?, active_host_target = ?, new_host_target = ?, stream_hour_target = ?, gift_target = ?, room_target = ?, pk_target = ?, bonus = ?, status = ? WHERE id = ?`,
          [revenue_target || 0, active_host_target || 0, new_host_target || 0, stream_hour_target || 0, gift_target || 0, room_target || 0, pk_target || 0, bonus || 0, status, existingRows[0].id]
        );
      } else {
        await connection.execute(
          `INSERT INTO agency_targets (agency_id, month, year, revenue_target, active_host_target, new_host_target, stream_hour_target, gift_target, room_target, pk_target, bonus, status)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
          [agencyId, month, year, revenue_target || 0, active_host_target || 0, new_host_target || 0, stream_hour_target || 0, gift_target || 0, room_target || 0, pk_target || 0, bonus || 0, status]
        );
      }

      await connection.commit();
      return res.status(200).json({ success: true, message: "Agency target saved successfully" });
    } catch (error) {
      await connection.rollback();
      throw error;
    } finally {
      connection.release();
    }
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const saveAgencyTargetProgress = async (req, res) => {
  try {
    const agencyId = req.body?.agency_id || getAgencyId(req);
    const userId = getRequestedUserId(req);

    if (!agencyId || !userId) {
      return res.status(400).json({ success: false, message: "Agency ID and user ID are required" });
    }

    const canManage = await canManageAgency(agencyId, userId);
    if (!canManage) {
      return res.status(403).json({ success: false, message: "Only owners and managers can update progress" });
    }

    const { target_id, progress_date, revenue, active_hosts, new_hosts, stream_hours, gift_coin, room_count, pk_count } = req.body;
    if (!target_id || !progress_date) {
      return res.status(400).json({ success: false, message: "Target ID and progress date are required" });
    }

    await db.execute(
      `INSERT INTO agency_target_progress (target_id, progress_date, revenue, active_hosts, new_hosts, stream_hours, gift_coin, room_count, pk_count)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
       ON DUPLICATE KEY UPDATE revenue = VALUES(revenue), active_hosts = VALUES(active_hosts), new_hosts = VALUES(new_hosts), stream_hours = VALUES(stream_hours), gift_coin = VALUES(gift_coin), room_count = VALUES(room_count), pk_count = VALUES(pk_count)`,
      [target_id, progress_date, revenue || 0, active_hosts || 0, new_hosts || 0, stream_hours || 0, gift_coin || 0, room_count || 0, pk_count || 0]
    );

    return res.status(200).json({ success: true, message: "Target progress updated successfully" });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const getAgencyWallet = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);

    if (!agencyId) {
      return res.status(400).json({ success: false, message: "Agency ID is required" });
    }

    const [rows] = await db.execute(
      "SELECT * FROM agency_wallet WHERE agency_id = ? LIMIT 1",
      [agencyId]
    );

    if (!rows.length) {
      return res.status(404).json({ success: false, message: "Agency wallet not found" });
    }

    return res.status(200).json({ success: true, message: "Agency wallet fetched successfully", data: rows[0] });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const getAgencyWalletTransactions = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);

    if (!agencyId) {
      return res.status(400).json({ success: false, message: "Agency ID is required" });
    }

    const [rows] = await db.execute(
      "SELECT * FROM agency_wallet_transactions WHERE agency_id = ? ORDER BY created_at DESC",
      [agencyId]
    );

    return res.status(200).json({ success: true, message: "Wallet transactions fetched successfully", data: rows });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const createAgencyWithdrawal = async (req, res) => {
  try {
    const agencyId = req.body?.agency_id || getAgencyId(req);
    const userId = getRequestedUserId(req);
    const { amount, payment_method, account_number, account_name, ifsc_code, upi_id, remarks } = req.body;

    if (!agencyId || !userId || !amount) {
      return res.status(400).json({ success: false, message: "Agency ID, user ID, and amount are required" });
    }

    const canManage = await canManageAgency(agencyId, userId);
    if (!canManage) {
      return res.status(403).json({ success: false, message: "Only owners and managers can request withdrawals" });
    }

    const connection = await db.getConnection();

    try {
      await connection.beginTransaction();
      const [walletRows] = await connection.execute(
        "SELECT available_balance, hold_balance, total_withdraw FROM agency_wallet WHERE agency_id = ? LIMIT 1 FOR UPDATE",
        [agencyId]
      );

      if (!walletRows.length) {
        await connection.rollback();
        return res.status(404).json({ success: false, message: "Agency wallet not found" });
      }

      const wallet = walletRows[0];
      const amountValue = Number(amount);
      if (amountValue <= 0 || amountValue > Number(wallet.available_balance || 0)) {
        await connection.rollback();
        return res.status(400).json({ success: false, message: "Insufficient available balance" });
      }

      const [requestResult] = await connection.execute(
        `INSERT INTO agency_withdraw_requests (agency_id, amount, payment_method, account_number, account_name, ifsc_code, upi_id, status, remarks, approved_by, approved_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, 'pending', ?, ?, NULL)`,
        [agencyId, amountValue, payment_method || null, account_number || null, account_name || null, ifsc_code || null, upi_id || null, remarks || null, userId]
      );

      await connection.execute(
        `UPDATE agency_wallet SET available_balance = available_balance - ?, hold_balance = hold_balance + ?, total_withdraw = total_withdraw + ? WHERE agency_id = ?`,
        [amountValue, amountValue, amountValue, agencyId]
      );

      await connection.execute(
        `INSERT INTO agency_wallet_transactions (agency_id, amount, type, source, reference_id, remarks)
         VALUES (?, ?, 'debit', 'withdraw', ?, ?)`,
        [agencyId, amountValue, requestResult.insertId, remarks || "Withdrawal requested"]
      );

      await connection.commit();
      return res.status(201).json({ success: true, message: "Withdrawal request created successfully", data: { withdrawal_id: requestResult.insertId } });
    } catch (error) {
      await connection.rollback();
      throw error;
    } finally {
      connection.release();
    }
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const getAgencyWithdrawals = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);

    if (!agencyId) {
      return res.status(400).json({ success: false, message: "Agency ID is required" });
    }

    const [rows] = await db.execute(
      "SELECT * FROM agency_withdraw_requests WHERE agency_id = ? ORDER BY created_at DESC",
      [agencyId]
    );

    return res.status(200).json({ success: true, message: "Withdrawal history fetched successfully", data: rows });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const getAgencyRewards = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);

    if (!agencyId) {
      return res.status(400).json({ success: false, message: "Agency ID is required" });
    }

    const [rows] = await db.execute(
      "SELECT * FROM agency_rewards WHERE agency_id = ? ORDER BY created_at DESC",
      [agencyId]
    );

    return res.status(200).json({ success: true, message: "Agency rewards fetched successfully", data: rows });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const getAgencyRankings = async (req, res) => {
  try {
    const agencyId = getAgencyId(req);

    if (!agencyId) {
      return res.status(400).json({ success: false, message: "Agency ID is required" });
    }

    const [rows] = await db.execute(
      "SELECT * FROM agency_rankings WHERE agency_id = ? ORDER BY ranking_year DESC, ranking_month DESC, rank_position ASC",
      [agencyId]
    );

    return res.status(200).json({ success: true, message: "Agency rankings fetched successfully", data: rows });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const getAgencyLeaderboard = async (req, res) => {
  try {
    const { limit = 20 } = req.query;
    const safeLimit = Number(limit) > 0 ? Number(limit) : 20;

    const [rows] = await db.execute(`
      SELECT a.id, a.agency_name, a.status, u.username AS owner_name, u.avatar_url AS owner_image,
             COUNT(DISTINCT CASE WHEN m.status = 'approved' THEN m.user_id END) AS total_hosts,
             COALESCE(SUM(e.agency_income), 0) AS total_earning
      FROM agencies a
      LEFT JOIN users u ON u.id = a.owner_id
      LEFT JOIN agency_members m ON m.agency_id = a.id
      LEFT JOIN agency_earnings e ON e.agency_id = a.id
      WHERE a.is_deleted = 0
      GROUP BY a.id
      ORDER BY total_earning DESC, a.agency_name ASC
      LIMIT ?
    `, [safeLimit]);

    const rankedData = rows.map((item, index) => ({ rank: index + 1, ...item }));

    return res.status(200).json({ success: true, message: "Agency leaderboard fetched successfully", data: rankedData });
  } catch (error) {
    console.error(error);
    return res.status(500).json({ success: false, message: error.message || "Internal server error" });
  }
};

export const getAllAgency = async (req, res) => {
  return getAgencies(req, res);
};

export const getAllAgencyTargets = async (req, res) => {

    try {

        const targets = await Agency.getAllAgencyTargets();

        return res.status(200).json({

            success: true,

            message: "Agency target list fetched successfully.",

            data: targets

        });

    } catch (err) {

        console.log(err);

        return res.status(500).json({

            success: false,

            message: "Internal server error."

        });

    }

};

export const getAgencyLevelData = async (req, res) => {

    try {

        const agencyId = req.params.agencyId;

        if (!agencyId) {
            return res.status(400).json({
                success: false,
                message: "Agency ID is required."
            });
        }

        const data = await Agency.getAgencyLevelData(agencyId);

        if (!data) {
            return res.status(404).json({
                success: false,
                message: "Agency not found."
            });
        }

        return res.status(200).json({
            success: true,
            message: "Agency information fetched successfully.",
            data
        });

    } catch (err) {

        console.error(err);

        return res.status(500).json({
            success: false,
            message: "Internal server error."
        });

    }
};


export const processAgencySalary = async (req, res) => {
  const connection = await db.getConnection();

  try {
    await connection.beginTransaction();

    // ==========================================
    // Current date
    // ==========================================
    const now = new Date();

    // Only process on 4th
    if (now.getDate() !== 4) {
      await connection.rollback();

      return res.status(400).json({
        success: false,
        message: "Agency salary can only be processed on the 4th day of the month"
      });
    }

    // ==========================================
    // Previous month
    // ==========================================
    const previousMonthDate = new Date(
      now.getFullYear(),
      now.getMonth() - 1,
      1
    );

    const salaryMonth = previousMonthDate.getMonth() + 1;
    const salaryYear = previousMonthDate.getFullYear();

    // ==========================================
    // Get all active agencies + owner
    // ==========================================
    const [agencies] = await connection.execute(
      `
      SELECT
          a.id AS agency_id,
          a.owner_id,
          u.superbeans
      FROM agencies a
      INNER JOIN users u
          ON u.id = a.owner_id
      WHERE a.is_deleted = 0
        AND a.status = 'active'
      `
    );

    if (!agencies.length) {
      await connection.commit();

      return res.status(200).json({
        success: true,
        message: "No active agencies found",
        data: []
      });
    }

    const processed = [];

    // ==========================================
    // Process every agency
    // ==========================================
    for (const agency of agencies) {

      const agencyId = agency.agency_id;
      const userId = agency.owner_id;

      // ==========================================
      // Check previous month's agency earnings
      // ==========================================
      const [earningRows] = await connection.execute(
        `
        SELECT
            COALESCE(SUM(agency_income), 0) AS salary_superbeans
        FROM agency_earnings
        WHERE agency_id = ?
          AND YEAR(earning_date) = ?
          AND MONTH(earning_date) = ?
        `,
        [
          agencyId,
          salaryYear,
          salaryMonth
        ]
      );

      const salarySuperbeans = Number(
        earningRows[0]?.salary_superbeans || 0
      );

      // ==========================================
      // Nothing to credit
      // ==========================================
      if (salarySuperbeans <= 0) {
        continue;
      }

      // ==========================================
      // Check already credited
      // ==========================================
      const [existingRows] = await connection.execute(
        `
        SELECT id, status
        FROM agency_salary_history
        WHERE agency_id = ?
          AND user_id = ?
          AND salary_month = ?
          AND salary_year = ?
        LIMIT 1
        `,
        [
          agencyId,
          userId,
          salaryMonth,
          salaryYear
        ]
      );

      if (existingRows.length) {
        processed.push({
          agency_id: agencyId,
          user_id: userId,
          salary_month: salaryMonth,
          salary_year: salaryYear,
          salary_superbeans: salarySuperbeans,
          status: "already_processed"
        });

        continue;
      }

      // ==========================================
      // Add salary to user's SuperBeans
      // ==========================================
      await connection.execute(
        `
        UPDATE users
        SET superbeans = COALESCE(superbeans, 0) + ?
        WHERE id = ?
        `,
        [
          salarySuperbeans,
          userId
        ]
      );
             await connection.execute(
              `
              INSERT INTO superbeans_history
              (
                user_id,
                amount,
                type,
                source,
                remarks,
                created_at
              )
              VALUES (?, ?, 'credit', 'agency_salary', ?, NOW())
              `,
              [
                userId,
                salarySuperbeans,
                `Agency salary credited for ${salaryYear}-${String(salaryMonth).padStart(2, "0")}`
              ]
            );
      await connection.execute(
        `
        INSERT INTO agency_salary_history
        (
            agency_id,
            user_id,
            salary_month,
            salary_year,
            salary_superbeans,
            status,
            credited_at
        )
        VALUES (?, ?, ?, ?, ?, 'credited', NOW())
        `,
        [
          agencyId,
          userId,
          salaryMonth,
          salaryYear,
          salarySuperbeans
        ]
      );

      // ==========================================
      // Optional: Agency wallet transaction
      // ==========================================
      await connection.execute(
        `
        INSERT INTO agency_wallet_transactions
        (
            agency_id,
            amount,
            type,
            source,
            reference_id,
            remarks
        )
        VALUES (?, ?, 'debit', 'salary', ?, ?)
        `,
        [
          agencyId,
          salarySuperbeans,
          userId,
          `Agency salary for ${salaryYear}-${String(salaryMonth).padStart(2, "0")}`
        ]
      );

      processed.push({
        agency_id: agencyId,
        user_id: userId,
        salary_month: salaryMonth,
        salary_year: salaryYear,
        salary_superbeans: salarySuperbeans,
        status: "credited"
      });
    }

    await connection.commit();

    return res.status(200).json({
      success: true,
      message: "Previous month agency salary processed successfully",
      data: {
        salary_month: salaryMonth,
        salary_year: salaryYear,
        processed
      }
    });

  } catch (error) {

    await connection.rollback();

    console.error("processAgencySalary Error:", error);

    return res.status(500).json({
      success: false,
      message: error.message || "Internal server error"
    });

  } finally {
    connection.release();
  }
};