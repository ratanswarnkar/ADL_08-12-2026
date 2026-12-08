import VipLevel from "../../models/admin/viplevel.model.js";
import RoomGiftSubcategoryModel from "../../models/admin/roomGiftSubcategory.model.js";
import pool from "../../config/db.js";
import { uploadToCloudinary } from "../../utils/cloudinaryUpload.js";

/* ============================================================
   ===================== VIP LEVELS ===========================
============================================================ */
/* LIST */
export const vipLevelListPage = async (req, res) => {
  try {

    const { page = 1, limit = 10, search = "", status = "" } = req.query;

    const pageNum = Number(page);
    const limitNum = Number(limit);
    const offset = (pageNum - 1) * limitNum;

    let where = "WHERE is_deleted = 0";
    const params = [];

    if (search) {
      where += " AND level_name LIKE ?";
      params.push(`%${search}%`);
    }

    if (status !== "") {
      where += " AND status = ?";
      params.push(status);
    }
    const [levels] = await VipLevel.vipLevelGetList({
      where,
      params,
      limit: limitNum,
      offset
    });
    const [[countRow]] = await VipLevel.vipLevelCount({
      where,
      params
    });
    res.render("admin/viplevel/vip_level_list", {
      pageTitle: "VIP Level Management",
      levels,
      query: req.query,
      pagination: {
        page: pageNum,
        limit: limitNum,
        total: countRow.total,
         totalPages: Math.ceil(countRow.total / limit)
      }
    });

  } catch (err) {
    console.error(err);
    res.redirect("/admin/dashboard");
  }
};


/* CREATE */
export const vipLevelCreatePage = async (req, res) => {
  res.render("admin/viplevel/vip_level_add", {
    pageTitle: "Add VIP Level"
  });
};


export const vipLevelCreateProcess = async (req, res) => {
  try {
    let levelImage = null;
    let levelBg = null;

    // ==========================================
    // LEVEL IMAGE
    // Supports IMAGE + SVGA
    // ==========================================
    if (req.files?.level_image?.[0]) {
      const levelImageFile = req.files.level_image[0];

      const originalFilename = levelImageFile.originalname || "";

      const extension = originalFilename
        .split(".")
        .pop()
        .toLowerCase();

      let resourceType = "image";

      // SVGA must be uploaded as RAW
      if (extension === "svga") {
        resourceType = "raw";
      }

      console.log("Level Image Upload:", {
        originalFilename,
        extension,
        resourceType
      });

      const result = await uploadToCloudinary(
        levelImageFile.buffer,
        "loca/vip/levels",
        resourceType,
        originalFilename
      );

      levelImage = result.secure_url;

      console.log("Level Image URL:", levelImage);
    }

    // ==========================================
    // LEVEL BACKGROUND
    // Supports IMAGE + SVGA
    // ==========================================
    if (req.files?.level_bg?.[0]) {
      const levelBgFile = req.files.level_bg[0];

      const originalFilename = levelBgFile.originalname || "";

      const extension = originalFilename
        .split(".")
        .pop()
        .toLowerCase();

      let resourceType = "image";

      // SVGA must be uploaded as RAW
      if (extension === "svga") {
        resourceType = "raw";
      }

      console.log("Level Background Upload:", {
        originalFilename,
        extension,
        resourceType
      });

      const result = await uploadToCloudinary(
        levelBgFile.buffer,
        "loca/vip/backgrounds",
        resourceType,
        originalFilename
      );

      levelBg = result.secure_url;

      console.log("Level Background URL:", levelBg);
    }

    // ==========================================
    // CREATE VIP LEVEL
    // ==========================================
    await VipLevel.vipLevelCreate({
      level_name: req.body.level_name,
      level_image: levelImage,
      level_bg: levelBg,
      availble_privillages: req.body.availble_privillages,
      validity: Number(req.body.validity),
      validity_type: req.body.validity_type,
      amount: Number(req.body.amount),
      status: 1,
      is_deleted: 0
    });

    req.toast("success", "VIP Level created successfully");
    res.redirect("/admin/vip-levels");

  } catch (err) {
    console.error("VIP LEVEL CREATE ERROR:", err);

    req.toast("error", "VIP Level creation failed");
    res.redirect("/admin/vip-levels");
  }
};
/* UPDATE */
export const vipLevelUpdateProcess = async (req, res) => {
  try {

    const data = {
      level_name: req.body.level_name,
      availble_privillages: req.body.availble_privillages,
      validity: Number(req.body.validity),
      validity_type: req.body.validity_type,
      amount: Number(req.body.amount),
      status: Number(req.body.status)
    };

    // ==========================================
    // LEVEL IMAGE UPDATE
    // Supports IMAGE + SVGA
    // ==========================================
    if (req.files?.level_image?.[0]) {
      const levelImageFile = req.files.level_image[0];

      const originalFilename = levelImageFile.originalname || "";

      const extension = originalFilename
        .split(".")
        .pop()
        .toLowerCase();

      let resourceType = "image";

      // SVGA -> RAW
      if (extension === "svga") {
        resourceType = "raw";
      }

      console.log("Level Image Upload:", {
        originalFilename,
        extension,
        resourceType
      });

      const result = await uploadToCloudinary(
        levelImageFile.buffer,
        "loca/vip/levels",
        resourceType,
        originalFilename
      );

      data.level_image = result.secure_url;

      console.log("Level Image URL:", data.level_image);
    }

    // ==========================================
    // LEVEL BACKGROUND UPDATE
    // Supports IMAGE + SVGA
    // ==========================================
    if (req.files?.level_bg?.[0]) {
      const levelBgFile = req.files.level_bg[0];

      const originalFilename = levelBgFile.originalname || "";

      const extension = originalFilename
        .split(".")
        .pop()
        .toLowerCase();

      let resourceType = "image";

      // SVGA -> RAW
      if (extension === "svga") {
        resourceType = "raw";
      }

      console.log("Level Background Upload:", {
        originalFilename,
        extension,
        resourceType
      });

      const result = await uploadToCloudinary(
        levelBgFile.buffer,
        "loca/vip/backgrounds",
        resourceType,
        originalFilename
      );

      data.level_bg = result.secure_url;

      console.log("Level Background URL:", data.level_bg);
    }

    // ==========================================
    // UPDATE VIP LEVEL
    // ==========================================
    await VipLevel.vipLevelUpdate(req.params.id, data);

    req.toast("success", "VIP Level updated successfully");
    res.redirect("/admin/vip-levels");

  } catch (err) {
    console.error("VIP LEVEL UPDATE ERROR:", err);

    req.toast("error", "VIP update failed");
    res.redirect("/admin/vip-levels");
  }
};
/* STATUS */
export const vipLevelToggleStatus = async (req, res) => {
  await VipLevel.vipLevelToggleStatus(req.body.id, req.body.status);
  res.json({ success: true });
};
/* DELETE */
export const vipLevelDelete = async (req, res) => {
  await VipLevel.vipLevelSoftDelete(req.body.id);
  res.json({ success: true });
};
export const editVipLevel = async (req, res) => {

  const id = req.params.id;

  const [vip] = await pool.query(
    "SELECT * FROM vip_level WHERE id = ?",
    [id]
  );

  res.render("admin/viplevel/vip_level_edit", {
    vip: vip[0]
  });

};
export const vipLevelUpdateProcessnew = async (req, res) => {
  try {

    const vipId = req.params.id;

    // ==========================================
    // GET EXISTING VIP LEVEL
    // ==========================================
    const vip = await VipLevel.getVipLevelById(vipId);

    let levelImage = vip.level_image;
    let levelBg = vip.level_bg;

    // ==========================================
    // LEVEL IMAGE UPDATE
    // Supports IMAGE + SVGA
    // ==========================================
    if (req.files?.level_image?.[0]) {

      const levelImageFile = req.files.level_image[0];

      const originalFilename =
        levelImageFile.originalname || "";

      const extension = originalFilename
        .split(".")
        .pop()
        .toLowerCase();

      let resourceType = "image";

      // SVGA -> RAW
      if (extension === "svga") {
        resourceType = "raw";
      }

      console.log("Level Image Upload:", {
        originalFilename,
        extension,
        resourceType
      });

      const result = await uploadToCloudinary(
        levelImageFile.buffer,
        "loca/vip/levels",
        resourceType,
        originalFilename
      );

      levelImage = result.secure_url;

      console.log("New Level Image:", levelImage);
    }

    // ==========================================
    // LEVEL BACKGROUND UPDATE
    // Supports IMAGE + SVGA
    // ==========================================
    if (req.files?.level_bg?.[0]) {

      const levelBgFile = req.files.level_bg[0];

      const originalFilename =
        levelBgFile.originalname || "";

      const extension = originalFilename
        .split(".")
        .pop()
        .toLowerCase();

      let resourceType = "image";

      // SVGA -> RAW
      if (extension === "svga") {
        resourceType = "raw";
      }

      console.log("Level Background Upload:", {
        originalFilename,
        extension,
        resourceType
      });

      const result = await uploadToCloudinary(
        levelBgFile.buffer,
        "loca/vip/backgrounds",
        resourceType,
        originalFilename
      );

      levelBg = result.secure_url;

      console.log("New Level Background:", levelBg);
    }

    // ==========================================
    // UPDATE VIP LEVEL
    // ==========================================
    await VipLevel.updateVipLevel(vipId, {
      level_name: req.body.level_name,
      level_image: levelImage,
      level_bg: levelBg,
      availble_privillages: req.body.availble_privillages,
      validity: Number(req.body.validity),
      validity_type: req.body.validity_type,
      amount: Number(req.body.amount)
    });

    req.toast("success", "VIP Level updated successfully");
    res.redirect("/admin/vip-levels");

  } catch (err) {

    console.error("VIP LEVEL UPDATE ERROR:", err);

    req.toast("error", "VIP Level update failed");
    res.redirect("/admin/vip-levels");
  }
};

/* ============================================================
   ================= VIP LEVEL IDENTIFICATION =================
============================================================ */

/* IDENTIFICATION PAGE */
export const vipLevelIdentificationPage = async (req, res) => {
  try {

    const levelId = req.params.id;

    const [level] = await pool.query(
      "SELECT * FROM vip_level WHERE id = ?",
      [levelId]
    );

    const [identifications] = await pool.query(
      "SELECT * FROM vip_level_identification WHERE level_id = ? AND is_deleted=0",
      [levelId]
    );

    res.render("admin/viplevel/vip_level_identification", {
      level: level[0],
      identifications
    });

  } catch (err) {
    console.error(err);
    res.redirect("/admin/vip-levels");
  }
};
/* UPDATE IDENTIFICATION STATUS */
export const vipIdentificationToggleStatus = async (req, res) => {
  try {

    const { id, status } = req.body;

    await pool.query(
      "UPDATE vip_level_identification SET status=? WHERE id=?",
      [status, id]
    );

    res.json({ success: true });

  } catch (err) {
    console.error(err);
    res.json({ success: false });
  }
};
export const vipIdentificationDelete = async (req, res) => {

  await pool.query(
    `UPDATE vip_level_identification
     SET is_deleted = 1
     WHERE id = ?`,
    [req.body.id]
  );

  res.json({ success: true });

};
/* ============================================================
   ================= VIP LEVEL PRIVILEGES =====================
============================================================ */
/* PRIVILEGES PAGE */
export const vipLevelPrivilegesPage = async (req, res) => {
  try {

    const levelId = req.params.id;

    const [level] = await pool.query(
      "SELECT * FROM vip_level WHERE id = ?",
      [levelId]
    );

    const [privileges] = await pool.query(
      "SELECT * FROM vip_level_privillages WHERE level_id = ? AND is_deleted= 0",
      [levelId]
    );

    res.render("admin/viplevel/vip_level_privileges", {
      level: level[0],
      privileges
    });

  } catch (err) {
    console.error(err);
    res.redirect("/admin/vip-levels");
  }
};
/* UPDATE PRIVILEGE STATUS */
export const vipPrivilegeToggleStatus = async (req, res) => {
  try {

    const { id, status } = req.body;

    await pool.query(
      "UPDATE vip_level_privillages SET status=? WHERE id=?",
      [status, id]
    );

    res.json({ success: true });

  } catch (err) {
    console.error(err);
    res.json({ success: false });
  }
};
export const deleteVipIdentification = async (req,res)=>{

    await pool.query(
    `UPDATE vip_level_identification
     SET is_deleted=1
     WHERE id=?`,
      [req.body.id]
    )
    res.json({success:true})

};
export const vipIdentificationCreatePage = async (req, res) => {
      const level_id = req.params.level_id;

    res.render("admin/viplevel/vip_identification_add", {
      level_id
    });

};
export const vipIdentificationCreateProcess = async (req, res) => {
  try {
    let icon = null;

    const level_id = Number(req.body.level_id);

    // Upload icon
    if (req.files?.icon?.length > 0) {
      const file = req.files.icon[0];

      const extension = file.originalname
        .split(".")
        .pop()
        .toLowerCase();

      const resourceType = extension === "svga"
        ? "raw"
        : "auto";

      const result = await uploadToCloudinary(
        file.buffer,
        "loca/vip/identification",
        resourceType,
        file.originalname
      );

      icon = result.secure_url;

      console.log(
        "VIP Identification icon uploaded:",
        icon
      );
    }

    await pool.query(
      `INSERT INTO vip_level_identification
       (
         identification_name,
         level_id,
         identification_image,
         status,
         is_deleted
       )
       VALUES (?, ?, ?, 1, 0)`,
      [
        req.body.name,
        level_id,
        icon
      ]
    );

    req.toast(
      "success",
      "VIP Identification created successfully"
    );

    return res.redirect(
      `/admin/vip-level-identification/${level_id}`
    );

  } catch (err) {
    console.error(
      "VIP IDENTIFICATION CREATE ERROR:",
      err
    );

    req.toast(
      "error",
      "VIP Identification creation failed"
    );

    return res.redirect(
      `/admin/vip-level-identification/${req.body.level_id}`
    );
  }
};
export const editVipIdentification = async (req, res) => {

  const id = req.params.id;

  const [[identification]] = await pool.query(
    `SELECT *
     FROM vip_level_identification
     WHERE id = ?`,
    [id]
  );

  res.render("admin/viplevel/vip_identification_edit", {
    identification
  });

};
export const vipIdentificationUpdateProcess = async (req, res) => {
  try {
    const id = req.params.id;
    const level_id = req.body.level_id;

    const [[existing]] = await pool.query(
      `SELECT identification_image
       FROM vip_level_identification
       WHERE id = ?`,
      [id]
    );

    if (!existing) {
      req.toast("error", "VIP Identification not found");
      return res.redirect(
        `/admin/vip-level-identification/${level_id}`
      );
    }

    let icon = existing.identification_image;

    if (req.files?.icon?.length > 0) {
      const file = req.files.icon[0];

      const extension = file.originalname
        .split(".")
        .pop()
        .toLowerCase();

      const resourceType = extension === "svga"
        ? "raw"
        : "auto";

      const result = await uploadToCloudinary(
        file.buffer,
        "loca/vip/identification",
        resourceType,
        file.originalname
      );

      icon = result.secure_url;

      console.log(
        "VIP Identification uploaded:",
        icon
      );
    }

    await pool.query(
      `UPDATE vip_level_identification
       SET identification_name = ?,
           level_id = ?,
           identification_image = ?
       WHERE id = ?`,
      [
        req.body.name,
        Number(level_id),
        icon,
        id
      ]
    );

    req.toast(
      "success",
      "VIP Identification updated successfully"
    );

    return res.redirect(
      `/admin/vip-level-identification/${level_id}`
    );

  } catch (err) {
    console.error(
      "VIP IDENTIFICATION UPDATE ERROR:",
      err
    );

    req.toast(
      "error",
      "VIP Identification update failed"
    );

    return res.redirect(
      `/admin/vip-level-identification/${req.body.level_id}`
    );
  }
};


export const vipPrivilegeCreatePage = async (req, res) => {

  const level_id = req.params.level_id;

  res.render("admin/viplevel/vip_privilege_add", {
    level_id
  });

};
export const vipPrivilegeCreateProcess = async (req, res) => {
  try {

    let icon = null;

    const level_id = Number(req.body.level_id);

    if (req.files?.icon) {
      const result = await uploadToCloudinary(
        req.files.icon[0].buffer,
        "loca/vip/privileges"
      );
      icon = result.secure_url;
    }

    await pool.query(
      `INSERT INTO vip_level_privillages
       (name, level_id, icon, status, is_deleted)
       VALUES (?, ?, ?, 1, 0)`,
      [
        req.body.name,
        level_id,
        icon
      ]
    );

    req.toast("success", "VIP Privilege created successfully");

    res.redirect(`/admin/vip-level-privileges/${level_id}`);

  } catch (err) {

    console.error(err);

    req.toast("error", "VIP Privilege creation failed");

    res.redirect(`/admin/vip-level-privileges/${req.body.level_id}`);

  }
};
export const editVipPrivilege = async (req, res) => {

  const id = req.params.id;

  const [[privilege]] = await pool.query(
    `SELECT *
     FROM vip_level_privillages
     WHERE id=?`,
    [id]
  );

  res.render("admin/viplevel/vip_privilege_edit", {
    privilege
  });

};
export const vipPrivilegeUpdateProcess = async (req, res) => {
  try {
    const id = req.params.id;
    const level_id = req.body.level_id;
    const [[existing]] = await pool.query(
      `SELECT icon FROM vip_level_privillages WHERE id=?`,
      [id]
    );

    let icon = existing.icon;

    if (req.files?.icon) {

      const result = await uploadToCloudinary(
        req.files.icon[0].buffer,
        "loca/vip/privileges"
      );

      icon = result.secure_url;

    }

    await pool.query(
      `UPDATE vip_level_privillages
       SET name=?, level_id=?, icon=?
       WHERE id=?`,
      [
        req.body.name,
        Number(level_id),
        icon,
        id
      ]
    );

    req.toast("success", "VIP Privilege updated successfully");

    res.redirect(`/admin/vip-level-privileges/${level_id}`);

  } catch (err) {

    console.error(err);

    req.toast("error", "VIP Privilege update failed");

    res.redirect(`/admin/vip-level-privileges/${req.body.level_id}`);

  }
};
export const vipPrivilegeDelete = async (req, res) => {

  await pool.query(
    `UPDATE vip_level_privillages
     SET is_deleted=1
     WHERE id=?`,
    [req.body.id]
  );

  res.json({ success: true });

};



export const assignVipLevel = async (req, res) => {
  try {
    const { user_id, vip_level_id } = req.body;
    // 1️⃣ Validation
    if (!user_id || !vip_level_id) {
      return res.status(400).json({
        success: false,
        message: "user_id and vip_level_id are required"
      });
    }
    
     const [[user]] = await pool.query(
    "SELECT id FROM users WHERE userid = ? LIMIT 1",
      [user_id]
    );
   const userid=user.id;
    const result = await VipLevel.purchaseVipLevel({
      userid,
      vip_level_id
    });

    // 3️⃣ Response
    return res.status(200).json({
      success: true,
      message: "VIP level assigned successfully",
      data: result
    });

  } catch (error) {
    console.error("❌ assignVipLevel error:", error.message);

    return res.status(500).json({
      success: false,
      message: error.message || "Internal server error"
    });
  }
};
 