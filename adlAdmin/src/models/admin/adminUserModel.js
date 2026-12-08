// models/adminUserModel.js

import db from "../../config/db.js";

/* COMMON PAGINATION */
const getPagination = (page, limit) => {
  const offset = (page - 1) * limit;
  return { offset: Number(offset), limit: Number(limit) };
};

/* ================= FAMILY ================= */

export const fetchUserFamily = async (user_id, page, limit) => {

  const { offset } = getPagination(page, limit);

  const [rows] = await db.query(`
    SELECT 
      f.id,
      f.name,
      f.level,
      f.members_count,
      f.exp_points
    FROM families f
    WHERE f.head_id = ?
    LIMIT ? OFFSET ?
  `, [user_id, Number(limit), offset]);

  const [[count]] = await db.query(`
    SELECT COUNT(*) as total FROM families WHERE head_id = ?
  `, [user_id]);

  return {
    data: rows,
    pagination: {
      page: Number(page),
      totalPages: Math.ceil(count.total / limit)
    }
  };
};


/* ================= GIFTS ================= */

export const fetchGiftTransactions = async (user_id, page, limit) => {

  const { offset } = getPagination(page, limit);

  const [rows] = await db.query(
    `
    SELECT 
        gt.gift_id,
        rg.name AS gift_name,
        rg.image AS gift_image,
        rg.animation AS gift_animation,

        COUNT(gt.id) AS total_gifts,
        SUM(gt.diamonds_used) AS total_diamonds,

        MAX(gt.created_at) AS last_sent_at

    FROM gift_transactions gt

    LEFT JOIN room_gifts rg 
      ON rg.id = gt.gift_id

    WHERE gt.sender_id = ?
      AND gt.is_availble = 1

    GROUP BY gt.gift_id

    ORDER BY total_diamonds DESC

    LIMIT ? OFFSET ?
    `,
    [user_id, Number(limit), offset]
  );

  const [[count]] = await db.query(`
    SELECT COUNT(DISTINCT gift_id) as total 
    FROM gift_transactions 
    WHERE sender_id=? AND is_availble=1
  `, [user_id]);

  return {
    data: rows,
    pagination: {
      page: Number(page),
      totalPages: Math.ceil(count.total / limit)
    }
  };
};


/* ================= VIP ================= */

export const fetchUserVIP = async (user_id) => {

  const [rows] = await db.query(`
    SELECT 
      v.level,
      v.required_xp as xp,
      v.benefits,
      CASE 
        WHEN uv.user_id IS NOT NULL THEN 1 
        ELSE 0 
      END as active
    FROM vip_levels v
    LEFT JOIN user_vip uv 
      ON uv.vip_level = v.level AND uv.user_id = ?
    ORDER BY v.level ASC
  `, [user_id]);

  return rows;
};


/* ================= BACKPACK ================= */

export const fetchUserBackpack = async (user_id, page, limit) => {

  const { offset } = getPagination(page, limit);

  const [rows] = await db.query(`
    SELECT 
      ub.id,
      i.name as item_name,
      i.type,
      ub.quantity,
      ub.expire_at
    FROM user_backpack ub
    LEFT JOIN items i ON i.id = ub.item_id
    WHERE ub.user_id = ?
    ORDER BY ub.id DESC
    LIMIT ? OFFSET ?
  `, [user_id, Number(limit), offset]);

  const [[count]] = await db.query(`
    SELECT COUNT(*) as total 
    FROM user_backpack 
    WHERE user_id = ?
  `, [user_id]);

  return {
    data: rows,
    pagination: {
      page: Number(page),
      totalPages: Math.ceil(count.total / limit)
    }
  };
};
export const fetchUserVIPAndBackpack = async (user_id) => {

  let vip_level = null;
  let privillages = [];
  let vip_level_identification = [];
  let purchased_gifts = [];
  let avatar_frames = [];

  /* ================= USER ================= */
  const [[user]] = await db.query(
    `SELECT vip_level_id FROM users WHERE id = ?`,
    [user_id]
  );

  /* ================= VIP LEVEL ================= */
  if (user?.vip_level_id) {

    const [vipRows] = await db.query(
      `SELECT * FROM vip_level WHERE id = ?`,
      [user.vip_level_id]
    );

    if (vipRows.length > 0) {

      vip_level = vipRows[0];

      let availablePrivillages = [];

      try {
        availablePrivillages = JSON.parse(vip_level.availble_privillages || "[]");
      } catch (e) {
        availablePrivillages = [];
      }

      /* PRIVILLAGES */
      if (availablePrivillages.length > 0) {
        const [privRows] = await db.query(
          `SELECT * FROM vip_level_privillages WHERE id IN (?)`,
          [availablePrivillages]
        );
        privillages = privRows;
      }

      /* IDENTIFICATION */
      const [identificationRows] = await db.query(
        `SELECT * FROM vip_level_identification WHERE level_id = ?`,
        [vip_level.id]
      );

      vip_level_identification = identificationRows;
    }
  }

  /* ================= PURCHASED GIFTS (AGGREGATED) ================= */
  const [giftTransactions] = await db.query(
    `
    SELECT 
      gift_id,
      COUNT(*) as total_count,
      SUM(diamonds_used) as total_diamonds
    FROM gift_purchase_transactions
    WHERE user_id = ? AND is_availble = 1
    GROUP BY gift_id
    `,
    [user_id]
  );

  if (giftTransactions.length > 0) {

    const giftIds = giftTransactions.map(g => g.gift_id);

    const [giftRows] = await db.query(
      `SELECT 
        id, 
        name, 
        icon, 
        thumbnail_image, 
        animation, 
        category_id
       FROM gifts
       WHERE id IN (?) AND is_deleted = 0`,
      [giftIds]
    );

    /* MERGE GIFT DATA + TRANSACTION DATA */
    purchased_gifts = giftRows.map(g => {

      const txn = giftTransactions.find(t => t.gift_id === g.id) || {};

      return {
        id: g.id,
        name: g.name,
        icon: g.icon,
        image: g.thumbnail_image,
        animation: g.animation,
        category_id: g.category_id,

        total_count: txn.total_count || 0,
        total_diamonds: txn.total_diamonds || 0
      };
    });

    /* AVATAR FRAMES (CATEGORY = 4) */
    avatar_frames = purchased_gifts
      .filter(g => g.category_id === 4)
      .map(g => ({
        id: g.id,
        name: g.name,
        icon: g.icon,
        image: g.image,
        animation: g.animation,
        total_count: g.total_count,
        total_diamonds: g.total_diamonds
      }));
  }

  return {
    vip_level,
    privillages,
    vip_level_identification,
    purchased_gifts,
    avatar_frames
  };
};