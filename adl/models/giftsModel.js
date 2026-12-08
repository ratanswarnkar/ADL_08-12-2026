import pool from "../config/db.js";

export const GiftModel = {

  // ✅ Get all categories
  async getCategories() {
    const [rows] = await pool.query(
      `SELECT * 
       FROM gift_categories 
       WHERE status = 1 
       ORDER BY id ASC`
    );
    return rows;
  },
  async giftCombos() {
    const [rows] = await pool.query(
      `SELECT * 
       FROM gift_combos 
       WHERE is_active = 1 
       ORDER BY id ASC`
    );
    return rows;
  },

  // ✅ Get subcategories by category
  async getSubCategories() {
    const [rows] = await pool.query(
      `SELECT *
       FROM gift_subcategories 
       WHERE status = 1
       ORDER BY id ASC`
    );
    return rows;
  },
  async getLastGiftHistoryByRoom(room_id, sender_id) {
      const [rows] = await pool.query(
        `
        SELECT 
            gtl.id,
            gtl.room_id,
            gtl.sender_id,
            gtl.receiver_id,
            gtl.gift_id,
    
            -- 🔥 summed values (today)
            gs.diamonds_used,
            gs.host_earning,
            gs.platform_fee,
            gs.publisher_earning,
            gtl.agency_id,
            gs.agency_amount,
            gs.receiver_amount,
            gs.admin_amount,
    
            gtl.is_availble,
            gtl.created_at,
    
            u.name AS sender_name,
            u.avatar_url AS sender_avatar,
            u.online_status AS sender_online_status
    
        FROM
        (
            -- latest gift row for this sender (today)
            SELECT *
            FROM gift_transactions
            WHERE room_id = ?
              AND sender_id = ?
              AND created_at >= CURDATE()
              AND created_at < CURDATE() + INTERVAL 1 DAY
            ORDER BY id DESC
            LIMIT 1
        ) gtl
    
        JOIN
        (
            -- summed totals for this sender (today)
            SELECT
                sender_id,
                SUM(diamonds_used) AS diamonds_used,
                SUM(host_earning) AS host_earning,
                SUM(platform_fee) AS platform_fee,
                SUM(publisher_earning) AS publisher_earning,
                SUM(agency_amount) AS agency_amount,
                SUM(receiver_amount) AS receiver_amount,
                SUM(admin_amount) AS admin_amount
            FROM gift_transactions
            WHERE room_id = ?
              AND sender_id = ?
              AND created_at >= CURDATE()
              AND created_at < CURDATE() + INTERVAL 1 DAY
            GROUP BY sender_id
        ) gs ON gs.sender_id = gtl.sender_id
    
        JOIN users u ON u.id = gtl.sender_id
        `,
        [room_id, sender_id, room_id, sender_id]
      );
    
      return rows[0] || null; // ✅ single row only
    },


  // ✅ Get gifts by subcategory
  async getGifts() {
    const [rows] = await pool.query(
      `SELECT * 
       FROM gifts 
       WHERE status = 1 AND is_deleted=0
       ORDER BY coin_value ASC` 
    );
    return rows;
  },
  async getGiftById(gift_id) {
      const [rows] = await pool.query(
        `SELECT id, name, icon, coin_value
         FROM gifts
         WHERE id = ? AND status = 1 AND is_deleted='0'
         LIMIT 1`,
        [gift_id]
      );
      return rows.length ? rows[0] : null;
    },
     async getroomgiftCategories() {
    const [rows] = await pool.query(
      `SELECT * 
       FROM room_gift_categories 
       WHERE status = 1 AND is_deleted=0
       ORDER BY id ASC`
    );
    return rows;
  },
  async getroomgiftSubCategories() {
    const [rows] = await pool.query(
      `SELECT *
       FROM room_gift_subcategories 
       WHERE status = 1 AND is_deleted=0
       ORDER BY id ASC`
    );
    return rows;
  },
  async getRoomGifts() {
    const [rows] = await pool.query(
      `SELECT * 
       FROM room_gifts 
       WHERE status = 1  AND is_deleted=0
       ORDER BY coin_value ASC` 
    );
    return rows;
  },
  async getRoomGiftById(gift_id) {
      const [rows] = await pool.query(
        `SELECT id, name, image, coin_value
         FROM room_gifts
         WHERE id = ? AND status = 1 
         LIMIT 1`,
        [gift_id]
      );
      return rows.length ? rows[0] : null;
    },
  async getLuckyRangeByCoin(coin) {
      const [rows] = await pool.query(
        ` SELECT *
        FROM lucky_settings
        WHERE ? BETWEEN min_coin AND max_coin
        LIMIT 1
        `,
        [coin]
      );
      return rows[0] || null;
 },
  async getGiftHistory(userId, type, filter = "all", limit = 20, offset = 0) {

    const where = [];
    const params = [];

    // Sender / Receiver
    if (type === 1) {
        where.push("gh.sender_id = ?");
    } else {
        where.push("gh.receiver_id = ?");
    }

    params.push(userId);

    // Date Filters
    switch (filter) {

        case "daily":

            where.push("gh.created_at >= CURDATE()");
            where.push("gh.created_at < CURDATE() + INTERVAL 1 DAY");

            break;

        case "weekly":

            where.push("gh.created_at >= DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY)");
            where.push("gh.created_at < DATE_ADD(DATE_SUB(CURDATE(), INTERVAL WEEKDAY(CURDATE()) DAY), INTERVAL 7 DAY)");

            break;

        case "monthly":

            where.push("gh.created_at >= DATE_FORMAT(CURDATE(), '%Y-%m-01')");
            where.push("gh.created_at < DATE_FORMAT(CURDATE() + INTERVAL 1 MONTH, '%Y-%m-01')");

            break;

        case "all":
        default:
            break;
    }

    const whereClause = where.join(" AND ");

    // -----------------------
    // Summary Query
    // -----------------------

    const summarySql = `
        SELECT
            COUNT(*) AS total_gifts,
            COALESCE(SUM(gh.diamonds_used),0) AS total_diamonds
        FROM gift_transactions gh
        WHERE ${whereClause}
    `;

    // -----------------------
    // History Query
    // -----------------------

    const historySql = `
        SELECT

            gh.id,
            gh.sender_id,
            gh.receiver_id,
            gh.gift_id,
            gh.diamonds_used,
            gh.created_at,

            g.name AS gift_name,
            g.image AS gift_image,
            g.coin_value,

            sender.name AS sender_name,
            sender.avatar_url AS sender_image,

            receiver.name AS receiver_name,
            receiver.avatar_url AS receiver_image

        FROM gift_transactions gh

        LEFT JOIN room_gifts g
            ON g.id = gh.gift_id

        LEFT JOIN users sender
            ON sender.id = gh.sender_id

        LEFT JOIN users receiver
            ON receiver.id = gh.receiver_id

        WHERE ${whereClause}

        ORDER BY gh.created_at DESC

        LIMIT ? OFFSET ?
    `;

    const [[summary]] = await pool.query(summarySql, params);

    const historyParams = [...params, limit, offset];

    const [history] = await pool.query(historySql, historyParams);

    return {

        total_gifts: Number(summary.total_gifts),

        total_diamonds: Number(summary.total_diamonds),

        limit,

        offset,

        has_more: (offset + history.length) < Number(summary.total_gifts),

        history
    };
},
  async getUserSuperbeans(userId) {
    const [rows] = await pool.query(
        `SELECT superbeans FROM users WHERE id = ?`,
        [userId]
    );
    return rows.length ? rows[0].superbeans : 0;
   }

};
