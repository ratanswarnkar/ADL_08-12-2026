import Gift from "../../models/admin/gift.model.js";
import pool from "../../config/db.js";
import { uploadToCloudinary } from "../../utils/cloudinaryUpload.js";
import {
  insertGiftPurchase,
  getGiftPurchaseById,
  insertGiftTransaction,
  getGiftById
} from "../../models/GiftTransactionModel.js";

/* ======================
   LIST
====================== */
export const giftsListPage = async (req, res) => {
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

    if (status !== "") {
      where += " AND g.is_published = ?";
      params.push(status);
    }

    const [gifts] = await Gift.getList({
      where,
      params,
      limit: limitNum,
      offset
    });

    const [[countRow]] = await Gift.count({ where, params });

    res.render("admin/gifts/gift_list", {
      pageTitle: "Gift Management",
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

    // ==========================================
    // THUMBNAIL
    // Supports IMAGE + SVGA
    // ==========================================
    if (req.files?.thumbnail_image?.[0]) {
      const thumbnailFile = req.files.thumbnail_image[0];

      const originalFilename = thumbnailFile.originalname || "";

      const extension = originalFilename
        .split(".")
        .pop()
        .toLowerCase();

      let resourceType = "image";

      // SVGA thumbnail must be uploaded as RAW
      if (extension === "svga") {
        resourceType = "raw";
      }

      console.log("Thumbnail Upload:", {
        originalFilename,
        extension,
        resourceType
      });

      const result = await uploadToCloudinary(
        thumbnailFile.buffer,
        "loca/gifts/thumbnails",
        resourceType,
        originalFilename
      );

      thumbnailUrl = result.secure_url;

      console.log("Thumbnail URL:", thumbnailUrl);
    }

    // ==========================================
    // ANIMATION
    // Supports GIF / PNG / JPG / JPEG / SVGA
    // ==========================================
    if (req.files?.animation?.[0]) {
      const animationFile = req.files.animation[0];

      const originalFilename = animationFile.originalname || "";

      const extension = originalFilename
        .split(".")
        .pop()
        .toLowerCase();

      let resourceType = "image";

      // SVGA animation must be uploaded as RAW
      if (extension === "svga") {
        resourceType = "raw";
      }

      console.log("Animation Upload:", {
        originalFilename,
        extension,
        resourceType
      });

      const result = await uploadToCloudinary(
        animationFile.buffer,
        "loca/gifts/animations",
        resourceType,
        originalFilename
      );

      animationUrl = result.secure_url;

      console.log("Animation URL:", animationUrl);
    }

    // ==========================================
    // CREATE GIFT
    // ==========================================
    await Gift.create({
      name: req.body.name,
      icon: req.body.icon,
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
      icon: req.body.icon,
      category_id: req.body.category_id,
      subcategory_id: req.body.subcategory_id || null,
      coin_value: Number(req.body.coin_value),
      status: Number(req.body.status)
    };

    // ==========================================
    // THUMBNAIL UPDATE
    // Supports IMAGE + SVGA
    // ==========================================
    if (req.files?.thumbnail_image?.[0]) {
      const thumbnailFile = req.files.thumbnail_image[0];

      const originalFilename = thumbnailFile.originalname || "";

      const extension = originalFilename
        .split(".")
        .pop()
        .toLowerCase();

      let resourceType = "image";

      // SVGA thumbnail must be uploaded as RAW
      if (extension === "svga") {
        resourceType = "raw";
      }

      console.log("Thumbnail Upload:", {
        originalFilename,
        extension,
        resourceType
      });

      const result = await uploadToCloudinary(
        thumbnailFile.buffer,
        "loca/gifts/thumbnails",
        resourceType,
        originalFilename
      );

      data.thumbnail_image = result.secure_url;

      console.log("Thumbnail URL:", data.thumbnail_image);
    }

    // ==========================================
    // ANIMATION UPDATE
    // Supports GIF / PNG / JPG / JPEG / SVGA
    // ==========================================
    if (req.files?.animation?.[0]) {
      const animationFile = req.files.animation[0];

      const originalFilename = animationFile.originalname || "";

      const extension = originalFilename
        .split(".")
        .pop()
        .toLowerCase();

      let resourceType = "image";

      // SVGA animation must be uploaded as RAW
      if (extension === "svga") {
        resourceType = "raw";
      }

      console.log("Animation Upload:", {
        originalFilename,
        extension,
        resourceType
      });

      const result = await uploadToCloudinary(
        animationFile.buffer,
        "loca/gifts/animations",
        resourceType,
        originalFilename
      );

      data.animation = result.secure_url;

      console.log("Animation URL:", data.animation);
    }

    // ==========================================
    // UPDATE GIFT
    // ==========================================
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


export const assignGift = async (req, res) =>{
  try {
    const { user_id, gift_id } = req.body;

    const [[user]] = await pool.query(
    "SELECT id FROM users WHERE userid = ? LIMIT 1",
      [user_id]
    );
   const userid=user.id;
    const gift = await Gift.getGiftById(gift_id);
    if (!gift) {
      return res.status(404).json({
        status: false,
        message: "Gift not found"
      });
    }

    // 2️⃣ (Optional) Check user exists
    const users = await Gift.getUserById(userid);
    if (!users) {
      return res.status(404).json({
        status: false,
        message: "User not found"
      });
    }

    // 3️⃣ Save gift assignment (NO WALLET)
    const assignId = await insertGiftPurchase({
      userid,
      gift_id,
      diamonds_used: 0 // no deduction
    });

    const assignData = await getGiftPurchaseById(assignId);

    // 4️⃣ Response
    return res.json({
      status: true,
      message: "Gift assigned successfully",
      data: assignData
    });

  } catch (err) {
    return res.status(500).json({
      status: false,
      message: err.message
    });
  }
}
