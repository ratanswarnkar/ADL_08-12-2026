import db from "../config/db.js";

class Agency {
  static async findByOwnerUserId(userId) {
  const [ownerRows] = await db.execute(
    "SELECT * FROM agency WHERE owner_user_id = ?",
    [userId]
  );

  if (ownerRows.length > 0) {
    return {
      ...ownerRows[0],
      role: "owner"
    };
  }
  const [joinedRows] = await db.execute(`
    SELECT a.* 
    FROM agency_join_requests ajr
    JOIN agency a ON a.id = ajr.agency_id
    WHERE ajr.user_id = ? 
      AND ajr.status = 'approved'
    LIMIT 1
  `, [userId]);

  if (joinedRows.length > 0) {
    return {
      ...joinedRows[0],
      role: "member"
    };
  }
  return null;
}
  static async getAllAgency() {
  const [rows] = await db.execute(`
    SELECT  
        a.id AS agency_id,
        a.owner_user_id,
        a.agency_name,
        a.agency_contact_whatsapp,
        a.inviter_id,
        a.pay_mode,
        a.status AS agency_status,
        a.is_deleted,
        a.created_at AS agency_created_at,
        a.updated_at AS agency_updated_at,

        u.id AS user_id,
        u.username,
        u.email,
        u.first_name,
        u.last_name,
        u.phone,
        u.avatar_url,
        u.gender,
        u.dob,
        u.age,
        u.online_status,
        u.is_verified,
        u.room_code,
        u.created_at AS user_created_at,
        u.updated_at AS user_updated_at

    FROM agency a
    LEFT JOIN users u 
        ON u.id = a.owner_user_id
    WHERE a.is_deleted = 0
    ORDER BY a.id DESC
  `);

  return rows;
}


  static async create(data) {
    const {
      owner_user_id,
      agency_name,
      agency_contact_whatsapp,
      inviter_id,
      pay_mode,
    } = data;

    const [result] = await db.execute(
      `INSERT INTO agency 
       (owner_user_id, agency_name, agency_contact_whatsapp, inviter_id, pay_mode)
       VALUES (?, ?, ?, ?, ?)`,
      [
        owner_user_id,
        agency_name,
        agency_contact_whatsapp,
        inviter_id,
        pay_mode,
      ]
    );

    return result.insertId;
  }
  static async createJoinRequest(agencyId, userId){
      await db.query(
        `INSERT INTO agency_join_requests (agency_id, user_id)
         VALUES (?, ?)
         ON DUPLICATE KEY UPDATE status='pending'`,
        [agencyId, userId]
      );
    }
  static async checkUserInAgency(userId) {
  const [rows] = await db.query(
    `SELECT * FROM agency_hosts WHERE user_id=?`,
    [userId]
  );
  return rows.length > 0;
}
// 🔍 Get agency by host user
  static async getAgencyByUser(userId){
      const [rows] = await db.query(`
        SELECT a.*
        FROM agencies a
        JOIN agency_members ah ON ah.agency_id = a.id
        WHERE ah.user_id = ?
      `, [userId]);
      return rows[0];
    }
static async updateAgencyEarning({
    agencyId,
    date,
    totalGift,
    agencyIncome,
    hostIncome
}) {
    await db.query(
        `INSERT INTO agency_earnings
        (agency_id, earning_date, total_gift, agency_income, host_income)
        VALUES (?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
            total_gift = total_gift + VALUES(total_gift),
            agency_income = agency_income + VALUES(agency_income),
            host_income = host_income + VALUES(host_income)`,
        [agencyId, date, totalGift, agencyIncome, hostIncome]
    );
}
  static async updateHostEarning ({ userId, agencyId, date, totalGift, agencyShare, hostShare }) {
    await db.query(`
      INSERT INTO host_earnings
      (user_id, agency_id, earning_date, total_gift, agency_share, host_share)
      VALUES (?, ?, ?, ?, ?, ?)
      ON DUPLICATE KEY UPDATE
        total_gift   = total_gift   + VALUES(total_gift),
        agency_share = agency_share + VALUES(agency_share),
        host_share   = host_share   + VALUES(host_share)
    `, [userId, agencyId, date, totalGift, agencyShare, hostShare]);
  }
  static async getTodayStats (userId, today){
      const [rows] = await db.query(
        `SELECT energy_points, working_minutes 
         FROM user_daily_stats 
         WHERE user_id=? AND date=?`,
        [userId, today]
      );
      return rows[0];
    }
  static async getWeekStats (userId){
  const [rows] = await db.query(`
    SELECT 
      SUM(energy_points) as energy,
      SUM(working_minutes) as minutes
    FROM user_daily_stats
    WHERE user_id=? AND date >= CURDATE() - INTERVAL 7 DAY
  `, [userId]);

  return rows[0];
};

    static async getAgencyByOwner (userId){
      const [rows] = await db.query(`
        SELECT a.*, u.name as owner_name, u.avatar_url as owner_image
        FROM agency a
        JOIN users u ON u.id = a.owner_user_id
        WHERE a.owner_user_id = ?
      `, [userId]);
    
      return rows[0];
    }
    
    static async getAgencyAnchors (agencyId) {
      const [rows] = await db.query(
        `SELECT COUNT(*) as total 
         FROM agency_hosts 
         WHERE agency_id=?`,
        [agencyId]
      );
      return rows[0];
    }
    
    static async getAgencyEnergy (agencyId) {
      const [rows] = await db.query(`
        SELECT SUM(total_energy) as energy
        FROM agency_stats
        WHERE agency_id=? 
          AND date >= CURDATE() - INTERVAL 15 DAY
      `, [agencyId]);
    
      return rows[0];
    }
    
    static async getAgencyEarning (agencyId) {
      const [rows] = await db.query(`
        SELECT
          SUM(total_gift)    AS total_gift,
          SUM(agency_income) AS agency_income,
          SUM(host_income)   AS host_income
        FROM agency_earnings
        WHERE agency_id=?
          AND MONTH(earning_date) = MONTH(CURDATE())
          AND YEAR(earning_date)  = YEAR(CURDATE())
      `, [agencyId]);
      return rows[0];
    }
    
    static async getAgencyHosts (agencyId) {
      const [rows] = await db.query(`
        SELECT u.id, u.name, u.avatar_url, ah.joined_at
        FROM agency_hosts ah
        JOIN users u ON u.id = ah.user_id
        WHERE ah.agency_id=?
        ORDER BY ah.id DESC
        LIMIT 20
      `, [agencyId]);
    
      return rows;
    }
    
    static async getHostEarnings (agencyId) {
      const [rows] = await db.query(`
        SELECT u.name, he.total_gift, he.host_share, he.agency_share, he.earning_date
        FROM host_earnings he
        JOIN users u ON u.id = he.user_id
        WHERE he.agency_id=?
        ORDER BY he.earning_date DESC
        LIMIT 50
      `, [agencyId]);
      return rows;
    }

    static async updateAgencyWallet (agencyId, agencyIncome) {
      await db.query(`
        INSERT INTO agency_wallet (agency_id, available_balance, total_income)
        VALUES (?, ?, ?)
        ON DUPLICATE KEY UPDATE
          available_balance = available_balance + VALUES(available_balance),
          total_income      = total_income      + VALUES(total_income)
      `, [agencyId, agencyIncome, agencyIncome]);
    }

    static async logWalletTransaction (agencyId, amount, source, referenceId, remarks) {
      await db.query(`
        INSERT INTO agency_wallet_transactions
        (agency_id, amount, type, source, reference_id, remarks)
        VALUES (?, ?, 'credit', ?, ?, ?)
      `, [agencyId, amount, source, referenceId, remarks]);
    }
    static async getUserAgency (userId){
  const [rows] = await db.query(`
    SELECT ajr.*, a.owner_user_id 
    FROM agency_join_requests ajr
    JOIN agency a ON a.id = ajr.agency_id
    WHERE ajr.user_id=? 
      AND ajr.status='approved'
  `, [userId]);

  return rows[0];
}

    static async leaveAgency  (userId){
      await db.query(`
        UPDATE agency_join_requests
        SET status='left', left_at=NOW()
        WHERE user_id=? AND status='approved'
      `, [userId]);
    }
    static async getAgencyLeaderboard (limit = 20) {
      const [rows] = await db.query(`
        SELECT 
          a.id,
          a.agency_name,
          u.name AS owner_name,
          u.avatar_url AS owner_image,
          COUNT(ah.user_id) AS total_hosts,
          COALESCE(SUM(ae.agency_income), 0) AS total_earning
            FROM agency a
            LEFT JOIN users u ON u.id = a.owner_user_id
            LEFT JOIN agency_join_requests ah ON ah.agency_id = a.id
            LEFT JOIN agency_earnings ae ON ae.agency_id = a.id
            GROUP BY a.id
            ORDER BY total_earning DESC
            LIMIT ?
          `, [limit]);
      return rows;
    }
    static async getAllAgencyTargets() {

    const [rows] = await db.execute(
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
            description
        FROM agency_target_master
        WHERE status='active'
        ORDER BY sort_order ASC
        `
    );

    return rows;

}

static async getAgencyLevelData(agencyId) {

    // ===========================
    // Agency Details
    // ===========================
    const [agencyRows] = await db.execute(
        `
        SELECT
            a.id,
            a.agency_name,
            a.current_level,
            a.current_points,

            u.id AS owner_id,
            u.name AS owner_name,
            u.avatar_url AS owner_image,

            atm.target_name,
            atm.target_code,
            atm.revenue_target,
            atm.badge

        FROM agencies a

        LEFT JOIN users u
            ON u.id = a.owner_id

        LEFT JOIN agency_target_master atm
            ON atm.level = a.current_level

        WHERE a.id = ?
        LIMIT 1
        `,
        [agencyId]
    );

    if (!agencyRows.length) {
        return null;
    }

    const agency = agencyRows[0];

    // ===========================
    // Target List
    // ===========================
    const [targetList] = await db.execute(
        `
        SELECT
            id,
            level,
            target_name,
            target_code,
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
            description
        FROM agency_target_master
        WHERE status='active'
        ORDER BY level ASC
        `
    );

    // ===========================
    // Medal List
    // ===========================
    const [medalList] = await db.execute(
        `
        SELECT
            id,
            level,
            medal_name AS name,
            medal_icon AS icon
        FROM agency_medal_master
        WHERE status='active'
        ORDER BY level ASC
        `
    );

    // ===========================
    // Rule List
    // ===========================
    const [rules] = await db.execute(
        `
        SELECT
            title,
            description
        FROM agency_rule_master
        WHERE status='active'
        ORDER BY sort_order ASC
        `
    );

    // ===========================
    // Benefits
    // ===========================
   
    const currentMedal =
        medalList.find(x => x.level == agency.current_level) || null;

    // ===========================
    // Next Level
    // ===========================
    const nextLevel =
        targetList.find(x => x.level == agency.current_level + 1);

    // ===========================
    // Current Level
    // ===========================
    const currentLevel = {

        agency_id: agency.id,

        agency_name: agency.agency_name,

        owner: {

            id: agency.owner_id,

            name: agency.owner_name,

            image: agency.owner_image

        },

        level: agency.current_level,

        target_name: agency.target_name,

        target_code: agency.target_code,

        current_points: agency.current_points,

        next_level_points: nextLevel
            ? nextLevel.required_points
            : agency.required_points,

        remaining_points: nextLevel
            ? Math.max(
                0,
                nextLevel.required_points - agency.current_points
            )
            : 0,

        badge: agency.badge,

        medal: currentMedal

    };

    // ===========================
    // Target Progress
    // ===========================
    const updatedTargetList = targetList.map(item => {

        let progress = 0;

        if (item.required_points > 0) {

            progress = Math.min(
                100,
                Math.round(
                    (agency.current_points / item.required_points) * 100
                )
            );

        }

        return {

            ...item,

            current_points: agency.current_points,

            remaining_points:
                Math.max(
                    0,
                    item.required_points - agency.current_points
                ),

            progress,

            is_completed:
                agency.current_points >= item.required_points,

            is_current:
                agency.current_level == item.level,

            is_locked:
                agency.current_level < item.level

        };

    });

    // ===========================
    // Final Response
    // ===========================
    return {

        current_level: currentLevel,

        target_list: updatedTargetList,

        medal_list: medalList,

        rules

    };

}
}

export default Agency;
