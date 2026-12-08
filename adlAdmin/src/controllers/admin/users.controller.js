import pool from "../../config/db.js";
import { getList, updateUserStatus,updateCoinSellerStatus,permanentDeleteUser,temporaryDeleteUser,restoreUser,updateProfile } from "../../models/user.model.js";
import Tag from "../../models/admin/tag.model.js";
import Medal from "../../models/admin/medal.model.js";
import { uploadToCloudinary } from "../../utils/cloudinaryUpload.js";
import axios from "axios";

import {
  fetchUserFamily,
  fetchGiftTransactions,
  fetchUserVIP,
  fetchUserBackpack,
  fetchUserVIPAndBackpack
} from "../../models/admin/adminUserModel.js";

export const usersListPage = async (req, res) => {
  try {
    const query = req.query;

    const page = Number(query.page || 1);
    const limit = Number(query.limit || 10);
    const offset = (page - 1) * limit;

    // ✅ Build filter object
    const filters = {
      id: query.id || "",
      name: query.name || "",
      email: query.email || "",
      phone: query.phone || "",
      status: query.status ?? "",

      // ✅ Blocked Users tab
      // blocked=1 means show only users with status = 0
      blocked: query.blocked || "",
      is_deleted: query.is_deleted || ""
    };

    console.log("req_permissions", req.permissions);
    console.log("users filters", filters);

    // ✅ Pass filters to model
    const { rows: users, total } =
      await getList(
        filters,
        limit,
        offset,
        "users"
      );

    res.render("admin/users/users_list", {
      pageTitle: "Users",

      users,

      // ✅ Used by EJS for filters + active tab
      query,

      pagination: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },

      permissions: req.permissions
    });

  } catch (err) {

    console.error("usersListPage error:", err);

    req.toast(
      "error",
      "Unable to load users"
    );

    res.redirect("/admin/dashboard");
  }
};



/* =====================================================
   USER DETAIL PAGE (OVERVIEW + WALLET)
===================================================== */

export const userViewPage = async (req, res) => {
  try {
    const userId = Number(req.params.id);
    /* TAGS + MEDALS */
    const tags = await Tag.getAllActive();
    const userTags = await Tag.getUserTags(userId);
    const medals = await Medal.getAllActive();
    const userMedals = await Medal.getUserMedals(userId);
    
    //console.log("get all permissions", req.permissions);
   
   
    /* USER INFO */
    const [[user]] = await pool.query(
      `
      SELECT *
      FROM users
      WHERE id = ?
      LIMIT 1
      `,
      [userId]
    );

    if (!user) {
      req.toast("error", "User not found");
      return res.redirect("/admin/users");
    }

    /* WALLET */
    const [[wallet]] = await pool.query(
      `
      SELECT golds, diamonds, updated_at
      FROM user_wallets
      WHERE user_id = ?
      LIMIT 1
      `,
      [userId]
    );

    /* ROOMS */
    const [rooms] = await pool.query(
      `
      SELECT id, room_code, title, status, created_at
      FROM rooms
      WHERE host_id = ?
      ORDER BY id DESC
      `,
      [userId]
    );

    /* LIKES */
    const [likes] = await pool.query(
      `
      SELECT pl.id, p.description, pl.created_at
      FROM likes pl
      LEFT JOIN posts p ON p.id = pl.post_id
      WHERE pl.user_id = ?
      ORDER BY pl.id DESC
      `,
      [userId]
    );

    /* FOLLOWERS */
    const [followers] = await pool.query(
      `
      SELECT u.id, u.name, u.email, u.phone, f.created_at
      FROM followers f
      JOIN users u ON u.id = f.follower_id
      WHERE f.user_id = ?
      ORDER BY f.id DESC
      `,
      [userId]
    );

    /* ================= NEW ADD START ================= */

    /* POSTS (FULL DATA) */
    const [posts] = await pool.query(
      `
      SELECT *
      FROM posts
      WHERE user_id = ?
      ORDER BY id DESC
      `,
      [userId]
    );

    /* GIFT TRANSACTIONS (GROUPED) */
    const [giftTransactions] = await pool.query(
      `
      SELECT 
        rg.id AS gift_id,
        rg.name AS gift_name,
        rg.image AS gift_image,

        COUNT(gt.id) AS total_gifts,
        COALESCE(SUM(gt.diamonds_used),0) AS total_diamonds,
        COALESCE(SUM(gt.host_earning),0) AS total_host_earning,
        COALESCE(SUM(gt.receiver_amount),0) AS total_receiver_amount,
        COALESCE(SUM(gt.admin_amount),0) AS total_admin_amount

      FROM room_gifts rg

      LEFT JOIN gift_transactions gt 
        ON gt.gift_id = rg.id 
        AND gt.sender_id = ?
        AND gt.is_availble = 1

      GROUP BY rg.id
      ORDER BY total_diamonds DESC
      `,
      [userId]
    );

    /* FAMILY */
    const [[family]] = await pool.query(
      `
      SELECT f.*
      FROM family_members fm
      JOIN families f ON f.id = fm.family_id
      WHERE fm.user_id = ?
      LIMIT 1
      `,
      [userId]
    );

    /* ================= NEW ADD END ================= */
  
    res.render("admin/users/users_view", {
      pageTitle: "User Details",

      profileUser: user,   // <-- ye add karo
      wallet: wallet || null,

      tags,
      userTags,
      medals,
      userMedals,
      rooms,
      likes,
      followers,
      /* NEW DATA */
      posts,
      giftTransactions,
      family,

      permissions: req.permissions
    });

  } catch (err) {
    console.error("userViewPage error:", err);
    req.toast("error", "Unable to load user");
    res.redirect("/admin/users");
  }
};



export const deleteUser =async (req, res)=> {

  try {

    const userId = req.params.id;
    const { delete_type } = req.body;

    if (delete_type === "temporary") {
      await temporaryDeleteUser(userId);
    }

    if (delete_type === "permanent") {
      await permanentDeleteUser(userId);
    }

    res.json({
      success: true,
      message: "User deleted successfully"
    });

  } catch (err) {

    console.error(err);

    res.json({
      success: false,
      message: "Delete failed"
    });

  }

};
export const UserRestore=async (req, res)=> {

  try {

    const userId = req.params.id;

    await restoreUser(userId);

    res.json({
      success: true,
      message: "User restored successfully"
    });

  } catch (err) {

    console.error(err);

    res.json({
      success: false,
      message: "Restore failed"
    });

  }

};

/* =====================================================
   TOGGLE USER STATUS
===================================================== */
export const toggleUserStatus = async (req, res) => {
  try {
    const { user_id, status } = req.body;

    if (user_id === undefined || status === undefined) {
      return res.json({ success: false, message: "Invalid request" });
    }

    await updateUserStatus(user_id, status);

    res.json({
      success: true,
      message: `User ${status == 1 ? "activated" : "blocked"} successfully`
    });

  } catch (err) {
    console.error("toggleUserStatus error:", err);
    res.json({ success: false, message: "Update failed" });
  }
};
export const toggleCoinSeller = async (req, res) => {
  try {
    const { user_id, status } = req.body;

    if (!user_id || typeof status === "undefined") {
      return res.json({
        status: false,
        message: "Invalid request"
      });
    }

    const updated = await updateCoinSellerStatus(
      Number(user_id),
      Number(status)
    );


    return res.json({
      status: true,
      message:
        status == 1
          ? "Coin Seller Enabled"
          : "Coin Seller Disabled"
    });

  } catch (err) {
    console.error("toggleCoinSeller Error:", err);
    return res.json({
      status: false,
      message: "Something went wrong"
    });
  }
};

/* =====================================================
   USER DETAIL PAGE (OVERVIEW + WALLET)
===================================================== */
// export const userViewPage = async (req, res) => {
//   try {
//     const userId = Number(req.params.id);
//     /* TAGS + MEDALS */
//     const tags = await Tag.getAllActive();
//     const userTags = await Tag.getUserTags(userId);
//     const medals = await Medal.getAllActive();
//     const userMedals = await Medal.getUserMedals(userId);

//     /* USER INFO */
//     const [[user]] = await pool.query(
//       `
//       SELECT *
//       FROM users
//       WHERE id = ?
//       LIMIT 1
//       `,
//       [userId]
//     );

//     if (!user) {
//       req.toast("error", "User not found");
//       return res.redirect("/admin/users");
//     }

//     /* WALLET */
//     const [[wallet]] = await pool.query(
//       `
//       SELECT golds, diamonds, updated_at
//       FROM user_wallets
//       WHERE user_id = ?
//       LIMIT 1
//       `,
//       [userId]
//     );

//     /* ROOMS */
//     const [rooms] = await pool.query(
//       `
//       SELECT id, room_code, title, status, created_at
//       FROM rooms
//       WHERE host_id = ?
//       ORDER BY id DESC
//       `,
//       [userId]
//     );

//     /* LIKES */
//     const [likes] = await pool.query(
//       `
//       SELECT pl.id, p.description, pl.created_at
//       FROM likes pl
//       LEFT JOIN posts p ON p.id = pl.post_id
//       WHERE pl.user_id = ?
//       ORDER BY pl.id DESC
//       `,
//       [userId]
//     );

//     /* FOLLOWERS */
//     const [followers] = await pool.query(
//       `
//       SELECT u.id, u.name, u.email, u.phone, f.created_at
//       FROM followers f
//       JOIN users u ON u.id = f.follower_id
//       WHERE f.user_id = ?
//       ORDER BY f.id DESC
//       `,
//       [userId]
//     );

//     /* ================= NEW ADD START ================= */

//     /* POSTS (FULL DATA) */
//     const [posts] = await pool.query(
//       `
//       SELECT *
//       FROM posts
//       WHERE user_id = ?
//       ORDER BY id DESC
//       `,
//       [userId]
//     );

//     /* GIFT TRANSACTIONS (GROUPED) */
//     const [giftTransactions] = await pool.query(
//       `
//       SELECT 
//         rg.id AS gift_id,
//         rg.name AS gift_name,
//         rg.image AS gift_image,

//         COUNT(gt.id) AS total_gifts,
//         COALESCE(SUM(gt.diamonds_used),0) AS total_diamonds,
//         COALESCE(SUM(gt.host_earning),0) AS total_host_earning,
//         COALESCE(SUM(gt.receiver_amount),0) AS total_receiver_amount,
//         COALESCE(SUM(gt.admin_amount),0) AS total_admin_amount

//       FROM room_gifts rg

//       LEFT JOIN gift_transactions gt 
//         ON gt.gift_id = rg.id 
//         AND gt.sender_id = ?
//         AND gt.is_availble = 1

//       GROUP BY rg.id
//       ORDER BY total_diamonds DESC
//       `,
//       [userId]
//     );

//     /* FAMILY */
//     const [[family]] = await pool.query(
//       `
//       SELECT f.*
//       FROM family_members fm
//       JOIN families f ON f.id = fm.family_id
//       WHERE fm.user_id = ?
//       LIMIT 1
//       `,
//       [userId]
//     );

//     /* ================= NEW ADD END ================= */
//   ///console.log("get all permissions",req.permissions);
//     res.render("admin/users/users_view", {
//       pageTitle: "User Details",

//       user,
//       wallet: wallet || null,

//       tags,
//       userTags,
//       medals,
//       userMedals,
//       rooms,
//       likes,
//       followers,
//       /* NEW DATA */
//       posts,
//       giftTransactions,
//       family,

//       permissions: req.permissions
//     });

//   } catch (err) {
//     console.error("userViewPage error:", err);
//     req.toast("error", "Unable to load user");
//     res.redirect("/admin/users");
//   }
// };

/* =====================================================
   AJAX: USER POSTS
===================================================== */

export const checkUserId = async (req, res) => {
     try {
    const { userid, user_id } = req.body;

    const [rows] = await pool.query(
      `SELECT id FROM users WHERE userid = ? AND id != ?`,
      [userid, user_id]
    );

    return res.json({
      exists: rows.length > 0
    });

  } catch (err) {
    console.error(err);
    return res.status(500).json({ error: err.message });
  }
}
export const userPostsAjax = async (req, res) => {
  const userId = Number(req.params.id);

  const page   = Number(req.query.page || 1);
  const limit  = Number(req.query.limit || 10);
  const offset = (page - 1) * limit;
  const search = req.query.search?.trim();

  let where = "WHERE p.user_id = ?";
  const params = [userId];

  if (search) {
    where += " AND p.description LIKE ?";
    params.push(`%${search}%`);
  }

  const [rows] = await pool.query(
    `
    SELECT SQL_CALC_FOUND_ROWS
      p.id,
      p.description,
      p.visibity,
      p.is_pinned,
      p.created_at,
      COUNT(l.id) AS likes_count
    FROM posts p
    LEFT JOIN likes l ON l.post_id = p.id
    ${where}
    GROUP BY p.id
    ORDER BY p.created_at DESC
    LIMIT ? OFFSET ?
    `,
    [...params, limit, offset]
  );

  const [[{ total }]] = await pool.query(
    "SELECT FOUND_ROWS() AS total"
  );

  res.json({
    data: rows,
    pagination: {
      page,
      limit,
      totalRecords: total,
      totalPages: Math.ceil(total / limit)
    }
  });
};

/* =====================================================
   AJAX: USER ROOMS
===================================================== */
export const userRoomsAjax = async (req, res) => {
  const userId = Number(req.params.id);

  const page   = Number(req.query.page || 1);
  const limit  = Number(req.query.limit || 10);
  const offset = (page - 1) * limit;

  const [rows] = await pool.query(
    `
    SELECT SQL_CALC_FOUND_ROWS
      id, room_code, title, status, created_at
    FROM rooms
    WHERE host_id = ?
    ORDER BY created_at DESC
    LIMIT ? OFFSET ?
    `,
    [userId, limit, offset]
  );

  const [[{ total }]] = await pool.query(
    "SELECT FOUND_ROWS() AS total"
  );

  res.json({
    data: rows,
    pagination: {
      page,
      limit,
      totalRecords: total,
      totalPages: Math.ceil(total / limit)
    }
  });
};

/* =====================================================
   AJAX: USER LIKES
===================================================== */
export const userLikesAjax = async (req, res) => {
  const userId = Number(req.params.id);

  const page   = Number(req.query.page || 1);
  const limit  = Number(req.query.limit || 10);
  const offset = (page - 1) * limit;

  const [rows] = await pool.query(
    `
    SELECT SQL_CALC_FOUND_ROWS
      l.id,
      p.description AS post_text,
      l.created_at
    FROM likes l
    JOIN posts p ON p.id = l.post_id
    WHERE l.user_id = ?
    ORDER BY l.created_at DESC
    LIMIT ? OFFSET ?
    `,
    [userId, limit, offset]
  );

  const [[{ total }]] = await pool.query(
    "SELECT FOUND_ROWS() AS total"
  );

  res.json({
    data: rows,
    pagination: {
      page,
      limit,
      totalRecords: total,
      totalPages: Math.ceil(total / limit)
    }
  });
};

/* =====================================================
   AJAX: USER FOLLOWERS
===================================================== */
export const userFollowersAjax = async (req, res) => {
  const userId = Number(req.params.id);

  const page   = Number(req.query.page || 1);
  const limit  = Number(req.query.limit || 10);
  const offset = (page - 1) * limit;
  const search = req.query.search?.trim();

  let where = "WHERE f.user_id = ?";
  const params = [userId];

  if (search) {
    where += " AND (u.name LIKE ? OR u.email LIKE ?)";
    params.push(`%${search}%`, `%${search}%`);
  }

  const [rows] = await pool.query(
    `
    SELECT SQL_CALC_FOUND_ROWS
      u.name,
      u.email,
      u.phone,
      f.created_at
    FROM followers f
    JOIN users u ON u.id = f.follower_id
    ${where}
    ORDER BY f.created_at DESC
    LIMIT ? OFFSET ?
    `,
    [...params, limit, offset]
  );

  const [[{ total }]] = await pool.query(
    "SELECT FOUND_ROWS() AS total"
  );

  res.json({
    data: rows,
    pagination: {
      page,
      limit,
      totalRecords: total,
      totalPages: Math.ceil(total / limit)
    }
  });
};

/* =====================================================
   POST DETAIL PAGE
===================================================== */
export const postViewPage = async (req, res) => {
  try {
    const postId = Number(req.params.id);

    const [[post]] = await pool.query(
      `
      SELECT
        p.id,
        p.description,
        p.visibity,
        p.is_pinned,
        p.created_at,
        u.id   AS user_id,
        u.name AS user_name,
        u.email
      FROM posts p
      JOIN users u ON u.id = p.user_id
      WHERE p.id = ?
      LIMIT 1
      `,
      [postId]
    );

    if (!post) {
      req.toast("error", "Post not found");
      return res.redirect("/admin/users");
    }

    const [[likes]] = await pool.query(
      `SELECT COUNT(*) AS total FROM likes WHERE post_id = ?`,
      [postId]
    );

    res.render("admin/posts/post_view", {
      pageTitle: "Post Details",
      post,
      likesCount: likes.total,
      permissions: req.permissions
    });

  } catch (err) {
    console.error("postViewPage error:", err);
    req.toast("error", "Unable to load post");
    res.redirect("/admin/users");
  }
};

/* =====================================================
   AJAX: POST COMMENTS
===================================================== */
export const postCommentsAjax = async (req, res) => {
  try {
    const postId = Number(req.params.id);

    const [rows] = await pool.query(
      `
      SELECT
        c.id,
        c.comment,
        c.parent_id,
        c.created_at,
        u.name AS user_name,
        tu.name AS tagged_user_name
      FROM comments c
      JOIN users u ON u.id = c.user_id
      LEFT JOIN users tu ON tu.id = c.tagged_user_id
      WHERE c.post_id = ?
      ORDER BY c.created_at ASC
      `,
      [postId]
    );

    res.json({ success: true, data: rows });

  } catch (err) {
    console.error("postCommentsAjax error:", err);
    res.json({ success: false, data: [] });
  }
};
export const updateWallet = async (req, res) => {
  try {
    const { user_id, wallet_type, action, amount } = req.body;

    // 1️⃣ Get wallet
    const [wallet] = await pool.query(
      `SELECT * FROM user_wallets WHERE user_id=?`,
      [user_id]
    );
       let golds = 0;
       let diamonds = 0;

        if (wallet.length) {
          golds = wallet[0].golds || 0;
          diamonds = wallet[0].diamonds || 0;
        }
        
        // 🔄 Pick opposite wallet
        let value;
        
        if (wallet_type === "golds") {
          // 👉 operate on diamonds
          value = diamonds;
        } else if (wallet_type === "diamonds") {
          // 👉 operate on golds
          value = golds;
        }
        
        // Apply operation
        if (action === "add") {
          value += Number(amount);
        } else {
          value -= Number(amount);
          if (value < 0) value = 0;
        }
        
        // 🔄 Assign back to opposite
        if (wallet_type === "golds") {
          diamonds = value;   // correct opposite
        } else if (wallet_type === "diamonds") {
          golds = value;     // correct opposite
        }

    // 5️⃣ Insert OR Update
    if (!wallet.length) {
      // INSERT
      await pool.query(
        `INSERT INTO user_wallets (user_id, golds, diamonds) VALUES (?, ?, ?)`,
        [user_id, golds, diamonds]
      );
    } else {
      // UPDATE
      await pool.query(
        `UPDATE user_wallets SET golds=?, diamonds=? WHERE user_id=?`,
        [golds, diamonds, user_id]
      );
    }

    // 6️⃣ Response
    res.json({
      success: true,
      wallet: {
        golds,
        diamonds
      }
    });

  } catch (error) {
    console.error("Wallet Update Error:", error);
    res.status(500).json({ success: false });
  }
};
export const assignMedal = async (req, res) => {

  try {

    const { user_id, medal_id, valid_days } = req.body;
    const admin_id = req.session.user.id;
    
    const [[user]] = await pool.query(
        "SELECT id FROM users WHERE userid = ? LIMIT 1",
        [user_id]
    );
     // ✅ Basic validation
    if (!user_id || !medal_id || !valid_days) {
      return res.json({
        success: false,
        message: "All fields are required"
      });
    }

    if (valid_days <= 0) {
      return res.json({
        success: false,
        message: "Valid days must be greater than 0"
      });
    }

    // ✅ Call model
    const result = await Medal.assignMedal(
      user.id,
      medal_id,
      valid_days,
      admin_id
    );

    // ✅ Send proper response
    return res.json(result);

  } catch (err) {

    console.error("assignMedal error:", err);

    return res.json({
      success: false,
      message: "Something went wrong"
    });

  }

};
export const removeMedal = async (req,res)=>{
try{

const {user_id, medal_id} = req.body;

await Medal.removeMedal(user_id, medal_id);

res.json({success:true});

}catch(err){

console.error("removeMedal error:",err);

res.json({success:false});

}

};

export const updateUserProfile = async (req, res) => {
  try {
    const {
      user_id,
      userid,
      name,
      phone,
      email,
      level,
      gender,
      status
    } = req.body;

    let avatarUrl = null;

    /* Upload Avatar */
    if (req.files?.avatar?.length) {
      const result = await uploadToCloudinary(
        req.files.avatar[0].buffer,
        "loca/users/avatar"
      );

      avatarUrl = result.secure_url;
    }

    // Convert empty email to NULL
    const finalEmail =
      email && email.trim() !== "" ? email : null;

    // Update profile first
    await updateProfile({
      user_id,
      userid,
      name,
      phone,
      email: finalEmail,
      level,
      gender,
      status,
      avatar: avatarUrl
    });

    /*
     * Force logout user when account is blocked
     */
     
    if (status === "0") {
        console.log(status, "get updateed status");
      try {
        await axios.post(
          "https://api.example.com/api/users/force-logout",
          {
            user_id: user_id,
            reason: "Your account has been blocked by admin"
          },
          {
            headers: {
              "Content-Type": "application/json"
            },
            timeout: 10000
          }
        );

        console.log(`Force logout successful for user: ${user_id}`);
      } catch (logoutError) {
        // Don't fail profile update if force logout API fails
        console.error(
          `Force logout failed for user ${user_id}:`,
          logoutError.response?.data || logoutError.message
        );
      }
    }

    return res.json({
      success: true,
      message: "Profile updated successfully"
    });

  } catch (error) {
    console.error("Update user profile error:", error);

    return res.status(500).json({
      success: false,
      message: "Something went wrong",
      error: error.message
    });
  }
};

export const getUserFamily = async (req, res) => {
  try {
    const user_id = req.params.id;
    const { page = 1, limit = 10 } = req.query;

    const data = await fetchUserFamily(user_id, page, limit);

    res.json(data);

  } catch (err) {
    console.error(err);
    res.json({ success: false });
  }
};

/* GIFTS */
export const getGiftTransactions = async (req, res) => {
  try {
    const user_id = req.params.id;
    const { page = 1, limit = 10 } = req.query;

    const data = await fetchGiftTransactions(user_id, page, limit);

    res.json(data);

  } catch (err) {
    console.error(err);
    res.json({ success: false });
  }
};

/* VIP */
export const getUserVIP = async (req, res) => {
  try {
    const user_id = req.params.id;

    const data = await fetchUserVIP(user_id);

    res.json({ success: true, data });

  } catch (err) {
    console.error(err);
    res.json({ success: false });
  }
};

/* BACKPACK */
export const getUserBackpack = async (req, res) => {
  try {
    const user_id = req.params.id;
    const { page = 1, limit = 10 } = req.query;

    const data = await fetchUserBackpack(user_id, page, limit);

    res.json(data);

  } catch (err) {
    console.error(err);
    res.json({ success: false });
  }
};
export const getVIPAndBackpack = async (req, res) => {
  try {

    const user_id = req.params.id;

    const data = await fetchUserVIPAndBackpack(user_id);

    res.json({
      success: true,
      ...data
    });

  } catch (err) {
    console.error(err);
    res.json({ success: false });
  }
};




