import Gift from "../../models/admin/gift.model.js";
import RoomGiftSubcategoryModel from "../../models/admin/roomGiftSubcategory.model.js";

import pool from "../../config/db.js";
import { uploadToCloudinary } from "../../utils/cloudinaryUpload.js";

/* ======================
   LIST
====================== */
export const showRoomGiftCreate = async (req, res) => {

  const [categories] = await pool.query(
    `SELECT id, name
     FROM room_gift_categories
     WHERE is_deleted = 0`
  );

  res.render("admin/gifts/room_gift_add", {
    categories
  });
};


export const roomGiftCreateProcess = async (req, res) => {
  try {
    let thumbnailUrl = null;
    let animationUrl = null;

    /* ================= THUMBNAIL (REQUIRED) ================= */
    if (req.files?.thumbnail_image) {
      const thumbnailFile = req.files.thumbnail_image[0];

      const ext = thumbnailFile.originalname
        .split(".")
        .pop()
        .toLowerCase();

      // SVG/SVGA should be uploaded as raw
      if (ext === "svg" || ext === "svga") {
        const result = await uploadToCloudinary(
          thumbnailFile.buffer,
          "loca/room-gifts/thumbnails",
          "raw",
          thumbnailFile.originalname
        );

        thumbnailUrl = result.secure_url;
      } else {
        // JPG, JPEG, PNG, WEBP, GIF etc.
        const result = await uploadToCloudinary(
          thumbnailFile.buffer,
          "loca/room-gifts/thumbnails"
        );

        thumbnailUrl = result.secure_url;
      }
    }

    /* ================= ANIMATION (OPTIONAL) ================= */
    if (req.files?.animation) {
      const animationFile = req.files.animation[0];

      const result = await uploadToCloudinary(
        animationFile.buffer,
        "loca/room-gifts/animations",
        "raw",
        animationFile.originalname
      );

      animationUrl = result.secure_url;
    }

    /* ================= VALIDATION ================= */

    if (!thumbnailUrl) {
      req.toast("error", "Thumbnail image is required");
      return res.redirect("/admin/room-gifts/create");
    }

    if (!req.body.name) {
      req.toast("error", "Gift name is required");
      return res.redirect("/admin/room-gifts/create");
    }

    if (!req.body.category_id) {
      req.toast("error", "Category is required");
      return res.redirect("/admin/room-gifts/create");
    }

    /* ================= INSERT ROOM GIFT ================= */

    await Gift.createRoomGift({
      name: req.body.name,
      category_id: req.body.category_id,
      subcategory_id: req.body.subcategory_id || null,
      coin_value: Number(req.body.coin_value),
      image: thumbnailUrl,
      animation: animationUrl,
      status: 1,
      is_deleted: 0
    });

    req.toast("success", "Room Gift created successfully");
    return res.redirect("/admin/room-gifts");

  } catch (err) {
    console.error("CREATE ROOM GIFT ERROR:", err);

    req.toast(
      "error",
      err.message || "Room Gift creation failed"
    );

    return res.redirect("/admin/room-gifts/create");
  }
};


/* LOAD SUBCATEGORY */
export const getRoomSubcategories = async (req, res) => {

  const { categoryId } = req.params;

  const [rows] = await Gift.getRoomSubcategories(categoryId);

  res.json({ data: rows });
};
export const RoomgiftsListPage = async (req, res) => {
  try {
    const {
      page = 1,
      limit = 10,
      search = "",
      status = ""
    } = req.query;

    const pageNum = Number(page);
    const limitNum = Number(limit);
    const offset = (pageNum - 1) * limitNum;

    let where = "WHERE g.is_deleted = 0";
    const params = [];

    if (search) {
      where += " AND g.name LIKE ?";
      params.push(`%${search}%`);
    }


    const [gifts] = await Gift.roomGiftGetList({
      where,
      params,
      limit: limitNum,
      offset
    });

    const [[countRow]] = await Gift.count({ where, params });

    res.render("admin/gifts/room_gift_list", {
      pageTitle: "Room Gift Management",
      gifts,
      query: req.query,
      pagination: {
        page: pageNum,
        limit: limitNum,
        total: countRow.total,
         totalPages: Math.ceil(countRow.total / limit)
      },
      permissions: req.permissions || {}
    });

  } catch (err) {
    console.error("❌ Gift list error:", err);
    res.status(500).send("Internal Server Error");
  }
};

export const showLuckyGiftCreate = async (req, res) => {

  const [categories] = await pool.query(
    `SELECT id, name
     FROM room_gift_categories
     WHERE is_deleted = 0 AND id= 7`
  );

  res.render("admin/gifts/lucky_gift_add", {
    categories
  });
};

export const luckyGiftCreateProcess = async (req, res) => {
  try {
    let thumbnailUrl = null;
    let animationUrl = null;

    // Icon / Thumbnail
    if (req.files?.thumbnail_image?.length > 0) {
      const file = req.files.thumbnail_image[0];

      const extension = file.originalname
        .split(".")
        .pop()
        .toLowerCase();

      const resourceType = extension === "svga"
        ? "raw"
        : "auto";

      const result = await uploadToCloudinary(
        file.buffer,
        "loca/room-gifts/thumbnails",
        resourceType,
        file.originalname
      );

      thumbnailUrl = result.secure_url;

      console.log("Icon uploaded:", thumbnailUrl);
    }

    // Animation
    if (req.files?.animation?.length > 0) {
      const file = req.files.animation[0];

      const extension = file.originalname
        .split(".")
        .pop()
        .toLowerCase();

      const resourceType = extension === "svga"
        ? "raw"
        : "auto";

      const result = await uploadToCloudinary(
        file.buffer,
        "loca/room-gifts/animations",
        resourceType,
        file.originalname
      );

      animationUrl = result.secure_url;

      console.log("Animation uploaded:", animationUrl);
    }

    // Create Room Gift
    await Gift.createRoomGift({
      name: req.body.name,
      category_id: req.body.category_id,
      subcategory_id: req.body.subcategory_id || null,
      coin_value: Number(req.body.coin_value),
      image: thumbnailUrl,
      animation: animationUrl,
      status: 1,
      is_deleted: 0
    });

    req.toast(
      "success",
      "Room Gift created successfully"
    );

    return res.redirect(
      "/admin/lucky-gifts"
    );

  } catch (err) {
    console.error(
      "CREATE ROOM GIFT ERROR:",
      err
    );

    req.toast(
      "error",
      "Room Gift creation failed"
    );

    return res.redirect(
      "/admin/room-gifts/create"
    );
  }
};
export const luckyGiftEditPage = async (req, res) => {
  try {

    const { id } = req.params;

    /* ===== Get Gift ===== */
    const [giftRows] = await Gift.getRoomGiftById(id);
    const gift = giftRows[0];

    if (!gift) {
      req.toast("error", "Gift not found");
      return res.redirect("/admin/lucky-gifts");
    }

    /* ===== Get Categories ===== */
     const [categories] = await pool.query(
        `SELECT id, name
         FROM room_gift_categories
         WHERE is_deleted = 0 AND id= 7`
      );

   

    /* ===== Render Edit Page ===== */
    return res.render("admin/gifts/lucky_gift_edit", {
      pageTitle: "Edit Lucky Gift",
      gift,
      categories    });

  } catch (err) {

    console.error("EDIT PAGE ERROR:", err);

    req.toast("error", "Something went wrong");
    return res.redirect("/admin/lucky-gifts");
  }
};
export const luckyGiftUpdateProcess = async (req, res) => {
  try {
    const { id } = req.params;

    const [oldGiftRows] = await Gift.getRoomGiftById(id);
    const oldGift = oldGiftRows[0];

    if (!oldGift) {
      req.toast("error", "Gift not found");
      return res.redirect("/admin/lucky-gifts");
    }

    let thumbnailUrl = oldGift.image;
    let animationUrl = oldGift.animation;

    // Icon / Thumbnail
    if (req.files?.thumbnail_image?.length > 0) {
      const file = req.files.thumbnail_image[0];

      const extension = file.originalname
        .split(".")
        .pop()
        .toLowerCase();

      const resourceType = extension === "svga"
        ? "raw"
        : "auto";

      const result = await uploadToCloudinary(
        file.buffer,
        "loca/room-gifts/thumbnails",
        resourceType,
        file.originalname
      );

      thumbnailUrl = result.secure_url;

      console.log("Icon uploaded:", thumbnailUrl);
    }

    // Animation
    if (req.files?.animation?.length > 0) {
      const file = req.files.animation[0];

      const extension = file.originalname
        .split(".")
        .pop()
        .toLowerCase();

      const resourceType = extension === "svga"
        ? "raw"
        : "auto";

      const result = await uploadToCloudinary(
        file.buffer,
        "loca/room-gifts/animations",
        resourceType,
        file.originalname
      );

      animationUrl = result.secure_url;

      console.log("Animation uploaded:", animationUrl);
    }

    await Gift.updateRoomGift(id, {
      name: req.body.name,
      category_id: req.body.category_id,
      subcategory_id: req.body.subcategory_id || null,
      coin_value: Number(req.body.coin_value),
      image: thumbnailUrl,
      animation: animationUrl
    });

    req.toast("success", "Lucky Gift updated successfully");
    return res.redirect("/admin/lucky-gifts");
  } catch (err) {
    console.error("UPDATE LUCKY GIFT ERROR:", err);

    req.toast("error", "Lucky Gift update failed");
    return res.redirect("/admin/lucky-gifts");
  }
};
export const luckygiftsListPage = async (req, res) => {
  try {
    const {
      page = 1,
      limit = 10,
      search = "",
      status = ""
    } = req.query;

    const pageNum = Number(page);
    const limitNum = Number(limit);
    const offset = (pageNum - 1) * limitNum;

    let where = "WHERE g.is_deleted = 0";
    const params = [];

    if (search) {
      where += " AND g.name LIKE ?";
      params.push(`%${search}%`);
    }


    const [gifts] = await Gift.luckyGiftGetList({
      where,
      params,
      limit: limitNum,
      offset
    });

    const [[countRow]] = await Gift.luckyGiftCount({ where, params });

    res.render("admin/gifts/lucky_gift_list", {
      pageTitle: "Room Gift Management",
      gifts,
      query: req.query,
      pagination: {
        page: pageNum,
        limit: limitNum,
        total: countRow.total
      },
      permissions: req.permissions || {}
    });

  } catch (err) {
    console.error("❌ Gift list error:", err);
    res.status(500).send("Internal Server Error");
  }
};
export const LuckyGiftupdateGiftStatus = async (req, res) => {

  try {

    const { id, status } = req.body;

    if (!id || (status !== 0 && status !== 1)) {
      return res.json({
        success: false,
        message: "Invalid request"
      });
    }

    const updated = await Gift.roomGiftUpdateStatus(id, status);

    if (!updated) {
      return res.json({
        success: false,
        message: "Gift not found"
      });
    }

    return res.json({
      success: true,
      message: "Status updated successfully"
    });

  } catch (error) {

    console.error("Update Gift Status Error:", error);

    return res.json({
      success: false,
      message: "Server error"
    });

  }

};
export const LuckyGiftdeleteGift = async (req, res) => {

  try {

    const { id } = req.body;

    const deleted = await Gift.roomGiftSoftDelete(id);

    res.json({ success: deleted });

  } catch (error) {

    console.error(error);
    res.json({ success: false });

  }

};

export const RoomGiftupdateGiftStatus = async (req, res) => {

  try {

    const { id, status } = req.body;

    if (!id || (status !== 0 && status !== 1)) {
      return res.json({
        success: false,
        message: "Invalid request"
      });
    }

    const updated = await Gift.roomGiftUpdateStatus(id, status);

    if (!updated) {
      return res.json({
        success: false,
        message: "Gift not found"
      });
    }

    return res.json({
      success: true,
      message: "Status updated successfully"
    });

  } catch (error) {

    console.error("Update Gift Status Error:", error);

    return res.json({
      success: false,
      message: "Server error"
    });

  }

};
export const RoomGiftdeleteGift = async (req, res) => {

  try {

    const { id } = req.body;

    const deleted = await Gift.roomGiftSoftDelete(id);

    res.json({ success: deleted });

  } catch (error) {

    console.error(error);
    res.json({ success: false });

  }

};
export const RoomGiftCategory = async (req, res) => {
  try {
    const page  = Number(req.query.page || 1);
    const limit = Number(req.query.limit || 10);
    const search = req.query.search || "";

    const offset = (page - 1) * limit;

    let where = "WHERE is_deleted=0";
    let params = [];

    if (search) {
      where += " AND name LIKE ?";
      params.push(`%${search}%`);
    }

    // Total count
    const [[countRow]] = await pool.query(
      `SELECT COUNT(*) as total
       FROM room_gift_categories
       ${where}`,
      params
    );

    // Data
    const [categories] = await pool.query(
      `SELECT *
       FROM room_gift_categories
       ${where}
       ORDER BY id DESC
       LIMIT ? OFFSET ?`,
      [...params, limit, offset]
    );

    res.render("admin/gifts/room_gift_category", {
      pageTitle: "Room Gift Categories",
      categories,
      query: req.query,
      pagination: {
        total: countRow.total,
        page,
        limit
      }
    });

  } catch (err) {
    console.error("Category Error:", err);
    res.redirect("/admin/dashboard");
  }
};
export const deleteCategory = async (req, res) => {
  try {
    const { id } = req.body;

    if (!id) {
      return res.json({ success: false, message: "Invalid category id" });
    }

    // Check if gifts exist in this category
    const [[gift]] = await pool.query(
      `SELECT id FROM room_gifts WHERE category_id = ? LIMIT 1`,
      [id]
    );

    if (gift) {
      return res.json({
        success: false,
        message: "Cannot delete. Gifts exist in this category."
      });
    }

    // Soft delete using is_deleted
    await pool.query(
      `UPDATE room_gift_categories
       SET is_deleted = 1
       WHERE id = ?`,
      [id]
    );

    res.json({ success: true });

  } catch (err) {
    console.error("Delete Category Error:", err);
    res.json({ success: false, message: "Something went wrong" });
  }
};
export const updateCategoryStatus = async (req, res) => {
  try {
    const { id, status } = req.body;

    // Validate input
    if (!id || (status !== 0 && status !== 1)) {
      return res.json({
        success: false,
        message: "Invalid request"
      });
    }

    // Update status
    const [result] = await pool.query(
      `UPDATE room_gift_categories
       SET status = ?
       WHERE id = ? AND is_deleted = 0`,
      [status, id]
    );

    if (result.affectedRows === 0) {
      return res.json({
        success: false,
        message: "Category not found"
      });
    }

    return res.json({
      success: true,
      message: "Status updated successfully"
    });

  } catch (error) {
    console.error("Update Status Error:", error);
    return res.json({
      success: false,
      message: "Server error"
    });
  }
};

export const RoomGiftSubcategory = async (req, res) => {

  try {

    const page  = Number(req.query.page || 1);
    const limit = Number(req.query.limit || 10);
    const offset = (page - 1) * limit;

    const search = req.query.search || "";
    const category_id = req.query.category_id || "";

    const { total, data } =
      await RoomGiftSubcategoryModel.getAll({
        search,
        category_id,
        limit,
        offset
      });

    const [categories] = await pool.query(
      `SELECT id, name
       FROM room_gift_categories
       WHERE is_deleted = 0`
    );

    res.render("admin/gifts/room_gift_subcategory", {
      subcategories: data,
      categories,
      query: req.query,
      pagination: {
        total,
        page,
        limit
      }
    });

  } catch (err) {
    console.error("Subcategory Error:", err);
    res.redirect("/admin/dashboard");
  }

};
export const updateSubcategoryStatus = async (req, res) => {

  try {

    const { id, status } = req.body;

    if (!id) {
      return res.json({ success: false, message: "Invalid ID" });
    }

    const updated =
      await RoomGiftSubcategoryModel.updateStatus(id, status);

    res.json({ success: updated });

  } catch (err) {
    console.error(err);
    res.json({ success: false });
  }

};
export const deleteSubcategory = async (req, res) => {

  try {

    const { id } = req.body;

    if (!id) {
      return res.json({ success: false });
    }

    const deleted =
      await RoomGiftSubcategoryModel.softDelete(id);

    res.json({ success: deleted });

  } catch (err) {
    console.error(err);
    res.json({ success: false });
  }

};



/* CREATE PAGE */
export const giftCreatePage = async (req, res) => {
  const [categories = []] = await pool.query(
    `SELECT id, name FROM gift_categories WHERE status = 1`
  );

  res.render("admin/gifts/gift_add", {
    pageTitle: "Add Gift",
    categories
  });
};

/* CREATE */
export const giftCreateProcess = async (req, res) => {
  try {
    let thumbnailUrl = null;
    let animationUrl = null;

    // THUMBNAIL IMAGE (REQUIRED)
    if (req.files?.thumbnail_image) {
      const result = await uploadToCloudinary(
        req.files.thumbnail_image[0].buffer,
        "loca/gifts/thumbnails"
      );
      thumbnailUrl = result.secure_url;
    }

    // ANIMATION (OPTIONAL)
    if (req.files?.animation) {
      const result = await uploadToCloudinary(
        req.files.animation[0].buffer,
        "loca/gifts/animations"
      );
      animationUrl = result.secure_url;
    }

    await Gift.create({
      name: req.body.name,
      icon: req.body.icon,                  // ✅ TEXT ICON NAME
      category_id: req.body.category_id,
      subcategory_id: req.body.subcategory_id || null,
      coin_value: Number(req.body.coin_value),
      thumbnail_image: thumbnailUrl,
      animation: animationUrl,
      status: 1
    });

    req.toast("success", "Gift created successfully");
    res.redirect("/admin/gifts");

  } catch (err) {
    console.error("CREATE GIFT ERROR:", err);
    req.toast("error", "Gift creation failed");
    res.redirect("/admin/gifts");
  }
};


/* EDIT PAGE */
export const giftEditPage = async (req, res) => {
  const [[gift]] = await Gift.getById(req.params.id);
  if (!gift) return res.redirect("/admin/gifts");

  const [categories = []] = await pool.query(
    `SELECT id, name FROM gift_categories WHERE status = 1`
  );

  res.render("admin/gifts/gift_edit", {
    pageTitle: "Edit Gift",
    gift,
    categories
  });
};


/* UPDATE */
export const giftUpdateProcess = async (req, res) => {
  try {
    console.log("BODY:", req.body);
    console.log("FILES:", req.files);

    const data = {
      name: req.body.name,
      icon: req.body.icon,                  // ✅ text icon name
      category_id: req.body.category_id,
      subcategory_id: req.body.subcategory_id || null,
      coin_value: Number(req.body.coin_value),
      status: Number(req.body.status)
    };

    // THUMBNAIL UPDATE
    if (req.files?.thumbnail_image) {
      const result = await uploadToCloudinary(
        req.files.thumbnail_image[0].buffer,
        "loca/gifts/thumbnails"
      );
      data.thumbnail_image = result.secure_url;
    }

    // ANIMATION UPDATE
    if (req.files?.animation) {
      const result = await uploadToCloudinary(
        req.files.animation[0].buffer,
        "loca/gifts/animations"
      );
      data.animation = result.secure_url;
    }

    await Gift.update(req.params.id, data);

    req.toast("success", "Gift updated successfully");
    res.redirect("/admin/gifts");

  } catch (err) {
    console.error("UPDATE GIFT ERROR:", err);
    req.toast("error", "Gift update failed");
    res.redirect("/admin/gifts");
  }
};

/* STATUS */
export const toggleGiftStatus = async (req, res) => {
  await Gift.toggleStatus(
    Number(req.body.gift_id),
    Number(req.body.is_published)
  );

  res.json({ success: true });
};


/* SUBCATEGORY AJAX */
export const getSubcategoriesAjax = async (req, res) => {
  const [rows = []] = await pool.query(
    `SELECT id, name FROM gift_subcategories WHERE category_id = ? AND status = 1`,
    [req.params.categoryId]
  );

  res.json({ success: true, data: rows });
};

/* SOFT DELETE */
export const deleteGift = async (req, res) => {
  try {
    console.log("DELETE BODY:", req.body);   // 🔴 ADD THIS

    const { id } = req.body;

    if (!id) {
      return res.json({
        success: false,
        message: "Gift ID missing"
      });
    }

    const result = await Gift.softDelete(id);
    console.log("DELETE RESULT:", result);   // 🔴 ADD THIS

    res.json({
      success: true,
      message: "Gift deleted successfully"
    });

  } catch (err) {
    console.error("❌ Gift soft delete error:", err); // 🔴 IMPORTANT
    res.json({
      success: false,
      message: "Delete failed"
    });
  }
};
export const luckySettingsPage = async (req, res) => {

  try {

    const [rows] = await pool.query(`
      SELECT coin, multiplier, amount
      FROM earning_matrix
    `);

    const matrix = {};

    rows.forEach(r => {
      if (!matrix[r.coin]) matrix[r.coin] = {};
      matrix[r.coin][r.multiplier] = r.amount;
    });

    res.render("admin/gifts/lucky_setting", {
      matrix: matrix || {}   // ✅ always send
    });

  } catch (err) {

    console.error(err);

    res.render("admin/gifts/lucky_setting", {
      matrix: {}   // ✅ fallback
    });

  }

};
export const updateluckySettingsRanges = async (req,res)=>{

    const { min_coin, max_coin, earning_percent } = req.body;
    
    await Gift.updateRanges(min_coin,max_coin,earning_percent);
    
    res.redirect("/admin/lucky-settings");

};
// export const updateLuckySettings = async (req, res) => {

//   await Gift.updateLuckySettings({
//     win_percent: Number(req.body.win_percent),
//     max_multiplier: Number(req.body.max_multiplier),
//     is_guaranteed: Number(req.body.is_guaranteed)
//   });

//   req.toast("success", "Lucky settings updated");
//   res.redirect("/admin/lucky-settings");
// };

export const updateLuckySettings = async (req, res) => {

  try {

    const { earning } = req.body;

    if (!earning) {
      return res.redirect("/admin/lucky-settings");
    }

    await Gift.updateMatrix(earning);

    res.redirect("/admin/lucky-settings");

  } catch (err) {

    console.error("update matrix error:", err);
    res.redirect("/admin/lucky-settings");

  }

};
