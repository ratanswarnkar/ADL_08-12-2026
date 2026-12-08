import pool from "../config/db.js";

function generateRoomCode() {
  const chars = "1234567890";
  let code = "";
  for (let i = 0; i < 6; i++)
    code += chars.charAt(Math.floor(Math.random() * chars.length));
  return code;
}
export const getUserByMobile = async (mobile) => {
  const [rows] = await pool.query(
    "SELECT * FROM users WHERE phone = ? AND is_deleted= 0",
    [mobile]
  );
  return rows.length ? rows[0] : null;
};
export const getUserByMobileActive = async (mobile) => {
  const [rows] = await pool.query(
    "SELECT * FROM users WHERE phone = ? AND is_deleted= 0",
    [mobile]
  );
  return rows.length ? rows[0] : null;
};
export const getUserById = async (userid) => {
  const [rows] = await pool.query(
    "SELECT * FROM users WHERE id = ? LIMIT 1",
    [userid]
  );
  return rows.length ? rows[0] : null;
};
export const getUserByEmail = async (email) => {
  const [rows] = await pool.query(
    "SELECT * FROM users WHERE email = ? AND is_deleted= 0",
    [email]
  );
  return rows.length ? rows[0] : null;
};
export const getTotalUserCount = async () => {
  const [[result]] = await pool.query(
    "SELECT COUNT(*) AS total_users FROM users"
  );
  return result.total_users;
};

export const registerUserService = async (data) => {
     const room_code = generateRoomCode();
      const sql = `
        INSERT INTO users (
          userid,
          username,
          email,
          name,
          phone,
          password,
          gender,
          dob,
          age,
          avatar_url,
          interested_in,
          content_language,
          fcm_token,
          rashi,
          room_code
        ) VALUES (?,?, ?,?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?,?)
      `;

  const params = [
    data.userid,
    data.username,
    data.email,
    data.name,
    data.phone,
    data.password,
    data.gender,
    data.dob,
    data.age,
    data.avatar_url,
    data.interested_in,
    data.content_language,
    data.fcm_token,
    data.rashi,
    room_code
  ];

  const [result] = await pool.query(sql, params);
  const userId = result.insertId;
   const sql2 = `
      INSERT INTO user_settings (user_id)
      VALUES (?)
    `;

    await pool.query(sql2, [userId]);

  if (result.insertId) {
    return { id: result.insertId, ...data };
  }

  return null;
};
// export const getUserProfileService = async (user_id) => {
//   const [rows] = await pool.query(
//     `SELECT *
//      FROM users
//      WHERE id = ?`,
//     [user_id]
//   );

//   if (rows.length === 0) return null;
//   const user = rows[0];
//   if (user.interested_in) {
//     try {
//       user.interested_in = JSON.parse(user.interested_in);
//     } catch (e) {
//       user.interested_in = [];
//     }
//   }

//   return user;
// };


export const getUserProfileService = async (user_id) => {

  // USER
  const [rows] = await pool.query(
    `SELECT *
     FROM users
     WHERE id = ?`,
    [user_id]
  );

  if (rows.length === 0) return null;

  const user = rows[0];

  // interested_in JSON parse
  if (user.interested_in) {
    try {
      user.interested_in = JSON.parse(user.interested_in);
    } catch (e) {
      user.interested_in = [];
    }
  }

  let vip_level = null;
  let privillages = [];
  let vip_level_identification = [];
  let purchased_gifts = [];
  let avatar_frames = [];

  /* ================= VIP LEVEL ================= */
  if (user.vip_level_id) {

    // ✅ CHECK VIP VALIDITY FROM PURCHASE TABLE
    const [vipPurchaseRows] = await pool.query(
      `SELECT *
       FROM vip_level_purchases
       WHERE user_id = ?
       AND vip_level_id = ?
       AND payment_status = 'success'
       AND DATE_ADD(created_at, INTERVAL valid_days DAY) >= NOW()
       ORDER BY id DESC
       LIMIT 1`,
      [user.id, user.vip_level_id]
    );

    // ❌ अगर VIP valid नहीं है
    if (vipPurchaseRows.length === 0) {
      vip_level = null;
      privillages = [];
      vip_level_identification = [];
    } else {

      // ✅ VIP LEVEL FETCH
      const [vipRows] = await pool.query(
        `SELECT *
         FROM vip_level
         WHERE id = ?`,
        [user.vip_level_id]
      );

      if (vipRows.length > 0) {

        vip_level = vipRows[0];

        let availablePrivillages = [];

        if (vip_level.availble_privillages) {
          try {
            availablePrivillages = JSON.parse(vip_level.availble_privillages);
          } catch (e) {
            availablePrivillages = [];
          }
        }

        // PRIVILLAGES
        if (availablePrivillages.length > 0) {
          const [privRows] = await pool.query(
            `SELECT *
             FROM vip_level_privillages
             WHERE id IN (?)`,
            [availablePrivillages]
          );

          privillages = privRows;
        }

        // VIP LEVEL IDENTIFICATION
        const [identificationRows] = await pool.query(
          `SELECT *
           FROM vip_level_identification
           WHERE level_id = ?`,
          [vip_level.id]
        );

        vip_level_identification = identificationRows;
      }
    }
  }

  /* ================= GIFT PURCHASE ================= */
  const [giftTransactions] = await pool.query(
    `SELECT *
     FROM gift_purchase_transactions
     WHERE user_id = ? AND is_availble = 1`,
    [user_id]
  );
   const [profileBackgrounds] = await pool.query(
    `SELECT * FROM user_profile_backgrounds WHERE user_id = ?`,
    [user_id]
  );
  if (giftTransactions.length > 0) {

    const giftIds = giftTransactions.map(g => g.gift_id);

    const [giftRows] = await pool.query(
      `SELECT *
       FROM gifts
       WHERE id IN (?) AND is_deleted = 0`,
      [giftIds]
    );

    // ALL PURCHASED GIFTS
    purchased_gifts = giftRows;

    // CATEGORY 4 GIFTS (AVATAR FRAMES)
    avatar_frames = giftRows
      .filter(g => g.category_id === 4)
      .map(g => ({
        id: g.id,
        avatar_frame_name: g.name
      }));
  }

  /* ================= FINAL RESPONSE ================= */
  return {
    user,
    vip_level,
    privillages,
    vip_level_identification,
    purchased_gifts,
    avatar_frames,
    profileBackgrounds
  };
};
export const addMultipleBackgroundsService = async (user_id, images) => {

  // check user exists
  const [user] = await pool.query(
    `SELECT id FROM users WHERE id = ?`,
    [user_id]
  );

  if (user.length === 0) return null;

  // 👉 prepare bulk values
  const values = images.map((img, index) => [
    user_id,
    img,
    index === 0 ? 1 : 0   // first image active (optional)
  ]);

  // ❌ remove old active backgrounds
  await pool.query(
    `UPDATE user_profile_backgrounds 
     SET is_active = 0 
     WHERE user_id = ?`,
    [user_id]
  );

  // ✅ bulk insert
  await pool.query(
    `INSERT INTO user_profile_backgrounds 
     (user_id, image, is_active)
     VALUES ?`,
    [values]
  );

  // return all backgrounds
  const [rows] = await pool.query(
    `SELECT * FROM user_profile_backgrounds WHERE user_id = ?`,
    [user_id]
  );

  return rows;
};


export const updateUserService = async (user_id, data) => {
  const fields = [];
  const values = [];

  for (const key in data) {
    fields.push(`${key} = ?`);
    values.push(data[key]);
  }

  if (fields.length === 0) {
    throw new Error("No valid fields provided");
  }

  const sql = `
    UPDATE users 
    SET ${fields.join(", ")},
        updated_at = NOW()
    WHERE id = ?
  `;

  values.push(user_id);

  const [result] = await pool.query(sql, values);

  // Fetch and return updated user
  const [updatedUser] = await pool.query(
    "SELECT * FROM users WHERE id = ?",
    [user_id]
  );

  return updatedUser[0];
};

export const updateUserStatus = async (userId, status) => {
  await pool.query(
    `UPDATE users SET online_status = ? WHERE id = ?`,
    [status, userId]
  );
};

export const updateUserRoomJoin = async (userId, status) => {
  await pool.query(
    `UPDATE users SET is_room_join = ? WHERE id = ?`,
    [status, userId]
  );
};

export const getActiveUsers = async () => {
  const [rows] = await pool.query(
    `SELECT id, name, avatar_url 
     FROM users 
     WHERE online_status = 1`
  );

  const activeUsers = rows;
  const activeCount = rows.length;
 
  const finalActiveUserCount = 251100 + activeCount;
  const data = {
    usercount: finalActiveUserCount,
    userlist: activeUsers
  };

  return data;
};

export const getAllUsers = async () => {
  const [rows] = await pool.query(
    `SELECT id,userid, name, avatar_url 
     FROM users `
  );
  const activeUsers = rows;
  const data = {
    userlist: activeUsers
  };
  return data;
};

export const getUsersForMatch = async (user_id) => {
  try {
    const [meArr] = await pool.query(
      "SELECT * FROM users WHERE id = ? LIMIT 1",
      [user_id]
    );

    if (!meArr.length) return [];
    const me = meArr[0];
    const oppositeGender = me.gender === "male" ? "female" : "male";
    const [rows] = await pool.query(
      ` SELECT 
        u.*,
        CASE WHEN u.gender = ? THEN 1 ELSE 0 END AS gender_priority,
        CASE WHEN u.rashi = ? THEN 1 ELSE 0 END AS rashi_priority,
        ABS(u.age - ?) AS age_diff
      FROM users u
      WHERE 
        u.id != ? 
        AND u.verify_audio_url IS NOT NULL
        AND u.verify_audio_url != ''  
        AND u.id NOT IN (
          SELECT matched_user_id 
          FROM user_voice_matches 
          WHERE user_id = ?
        )
      ORDER BY 
        gender_priority DESC,
        rashi_priority DESC,
        age_diff ASC
      `,
      [
        oppositeGender,
        me.rashi,
        me.age,
        user_id,
        user_id  // <-- for NOT IN condition
      ]
    );

    return rows;
  } catch (err) {
    console.log(err);
    return [];
  }
};
export const addUserExp = async (user_id, exp) =>{
  return pool.query(
    `UPDATE users
     SET exp_points = exp_points + ?
     WHERE id = ?`,
    [exp, user_id]
  );
};
export const logUserExp=async (data) => {
  return pool.query(
    `INSERT INTO user_exp_history
    (user_id, sender_id, room_id, gift_id, gift_coin, exp_points, type)
    VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [
      data.user_id,
      data.sender_id,
      data.room_id,
      data.gift_id,
      data.gift_coin,
      data.exp_points,
      data.type
    ]
  );
};