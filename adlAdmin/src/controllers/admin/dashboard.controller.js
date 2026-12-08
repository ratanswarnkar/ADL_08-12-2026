import pool from "../../config/db.js";

export const dashboard = async (req, res) => {
  try {
    const { from, to } = req.query;

    let dateWhere = "";
    let dateParams = [];
    if (from && to) {
      dateWhere = "AND created_at BETWEEN ? AND ?";
      const fromDate = new Date(from);
      const toDate = new Date(to);
      toDate.setHours(23, 59, 59, 999);
    
      dateParams = [fromDate, toDate];
    }
     // ===== ROOM PAGINATION =====
    const roomLimit = 5;
    const roomPage = Math.max(parseInt(req.query.roomPage) || 1, 1);
    const roomOffset = (roomPage - 1) * roomLimit;
     const [
      [[{ totalUsers }]],
      [[{ newUsersToday }]],
      [[{ liveRooms }]],
      [[{ diamondRevenue }]],
      [[{ pendingReports }]],
      [[{ totalRooms }]],
      [recentRooms],
      [topAgencies]
    ] = await Promise.all([

      // TOTAL USERS
        pool.query(
          `SELECT COUNT(*) AS totalUsers
           FROM users
           WHERE 1=1 ${dateWhere}`,
          dateParams
        ),


      // NEW USERS TODAY
      pool.query(
        `SELECT COUNT(*) AS newUsersToday
         FROM users
         WHERE DATE(created_at) = CURDATE()`
      ),

      // LIVE ROOMS
      pool.query(
        `SELECT COUNT(*) AS liveRooms
         FROM rooms
         WHERE status = 'live'`
      ),

      // DIAMOND TRANSACTIONS COUNT (TEMP)
     pool.query(
  `SELECT COUNT(*) AS diamondRevenue
   FROM diamond_transactions
   WHERE 1=1 ${dateWhere}`,
  dateParams
),

      // PENDING REPORTS
      pool.query(
        `SELECT COUNT(*) AS pendingReports
         FROM room_report
         WHERE status = 'pending'`
      ),

      // TOTAL ROOMS (FOR PAGINATION)
        pool.query(
          `SELECT COUNT(*) AS totalRooms
           FROM rooms
           WHERE 1=1 ${dateWhere}`,
          dateParams
        ),


      // PAGINATED RECENT ROOMS
        pool.query(
          `SELECT id, room_code, title, host_id, status, created_at
           FROM rooms
           WHERE 1=1 ${dateWhere}
           ORDER BY created_at DESC
           LIMIT ? OFFSET ?`,
          [...dateParams, roomLimit, roomOffset]
        ),
        pool.query(`
         SELECT 
              a.id AS agency_id,
              a.owner_id,
              a.agency_name,
              a.agency_contact_whatsapp,
              COALESCE(SUM(ae.agency_income), 0) AS total_earning,
              COUNT(ae.id) AS total_records
            FROM agencies a
            LEFT JOIN agency_earnings ae 
              ON ae.agency_id = a.id
            WHERE 
              a.is_deleted = 0
              AND a.status = 'active'
            GROUP BY a.id
            ORDER BY total_earning DESC
        `),
    ]);

    /* ======================
       RENDER DASHBOARD
    ====================== */
    console.log(topAgencies,'get top agency_id');
    res.render("admin/pages/dashboard", {
      pageTitle: "Dashboard | LOCA Admin",
      activePage: "dashboard",

        filters: {
          from: from || "",
          to: to || ""
        },


      stats: {
        totalUsers,
        newUsersToday,
        liveRooms,
        diamondRevenue,
        pendingReports
      },

      recentRooms,

      roomsPagination: {
        page: roomPage,
        limit: roomLimit,
        total: totalRooms
      },

      topAgencies, // ✅ REAL DATA NOW
      query: req.query
    });

  } catch (err) {
    console.error("Dashboard error:", err);
    res.status(500).send("Dashboard Error");
  }
};
