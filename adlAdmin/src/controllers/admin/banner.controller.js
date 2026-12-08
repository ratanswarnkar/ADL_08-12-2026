import pool from "../../config/db.js";
import { uploadToCloudinary } from "../../utils/cloudinaryUpload.js";
import { deleteFromCloudinary } from "../../utils/cloudinaryDelete.js";

/* ======================
   BANNERS LIST PAGE
====================== */
export const bannersListPage = async (req, res) => {
  try {
    const page = Math.max(parseInt(req.query.page) || 1, 1);
    const limit = parseInt(req.query.limit) || 10;
    const offset = (page - 1) * limit;

    const { search = "", status = "" } = req.query;

   let where = "WHERE 1=1";
    const params = [];

    if (search) {
      where += " AND title LIKE ?";
      params.push(`%${search}%`);
    }

    if (status !== "") {
      where += " AND status = ?";
      params.push(status);
    }

    const [[{ total }]] = await pool.query(
      `SELECT COUNT(*) AS total FROM sliders ${where}`,
      params
    );

    const [banners] = await pool.query(
      `
      SELECT *
      FROM sliders
      ${where}
      ORDER BY created_at DESC
      LIMIT ? OFFSET ?
      `,
      [...params, limit, offset]
    );
    console.log(banners);
    res.render("admin/banners/banners_list", {
      pageTitle: "Banners | LOCA Admin",
      banners,
      query: req.query,
      pagination: { page, limit, total }
    });

  } catch (err) {
    console.error("bannersListPage:", err);
    res.status(500).render("errors/500");
  }
};

/* ======================
   TOGGLE BANNER STATUS (SAFE)
====================== */
export const toggleBannerStatus = async (req, res) => {
  try {
    const id = Number(req.body.id);

    if (!id) {
      return res.status(400).json({
        success: false,
        message: "Invalid banner ID"
      });
    }

    const [[banner]] = await pool.query(
      "SELECT status FROM sliders WHERE id = ?",
      [id]
    );

    if (!banner) {
      return res.status(404).json({
        success: false,
        message: "Banner not found"
      });
    }

    const newStatus = banner.status ? 0 : 1;

    await pool.query(
      "UPDATE sliders SET status = ? WHERE id = ?",
      [newStatus, id]
    );

    res.json({
      success: true,
      message: "Banner status updated",
      status: newStatus
    });

  } catch (err) {
    console.error("toggleBannerStatus:", err);
    res.status(500).json({
      success: false,
      message: "Server error"
    });
  }
};

/* ======================
   ADD BANNER PAGE
====================== */
export const addBannerPage = (req, res) => {
  res.render("admin/banners/banner_add", {
    pageTitle: "Add Banner | LOCA Admin"
  });
};

/* ======================
   STORE BANNER (CLOUDINARY)
====================== */
export const bannerStoreProcess = async (req, res) => {
  try {
    const { title,type,roomid, description, status = 1 } = req.body;

    if (!title || !req.file) {
      req.session.flash = {
        type: "error",
        message: "Title and image are required"
      };
      return res.redirect("/admin/banners/add");
    }

const allowedTypes = ["image/jpeg", "image/png", "image/webp"];

if (!allowedTypes.includes(req.file.mimetype)) {
  req.session.flash = {
    type: "error",
    message: "Only JPG, PNG, or WEBP images are allowed (no GIF or videos)"
  };
  return res.redirect("/admin/banners/add");
}
    const uploadResult = await uploadToCloudinary(
      req.file.buffer,
      "loca/banners"
    );

    await pool.query(
      `
      INSERT INTO sliders
      (title, description, image, image_public_id,redirect_id, status, type)
      VALUES (?,?, ?, ?, ?, ?,?)
      `,
      [
        title,
        description || null,
        uploadResult.secure_url,
        uploadResult.public_id,
        roomid,
        status,
        type
      ]
    );

    req.session.flash = {
      type: "success",
      message: "Banner created successfully"
    };

    res.redirect("/admin/banners");

  } catch (err) {
    console.error("bannerStoreProcess:", err);
    req.session.flash = {
      type: "error",
      message: "Failed to create banner"
    };
    res.redirect("/admin/banners/add");
  }
};

/* ======================
   EDIT BANNER PAGE
====================== */
export const bannerEditPage = async (req, res) => {
  try {
    const { id } = req.params;

    const [[banner]] = await pool.query(
      "SELECT * FROM sliders WHERE id = ?",
      [id]
    );

    if (!banner) {
      return res.status(404).render("errors/404");
    }

    res.render("admin/banners/banner_edit", {
      pageTitle: "Edit Banner | LOCA Admin",
      banner
    });

  } catch (err) {
    console.error("bannerEditPage:", err);
    res.status(500).render("errors/500");
  }
};

/* ======================
   UPDATE BANNER
====================== */
export const bannerUpdateProcess = async (req, res) => {
  try {
    const { id } = req.params;
    const { title,type,roomid, description } = req.body;

    if (!title) {
      req.session.flash = {
        type: "error",
        message: "Title is required"
      };
      return res.redirect(`/admin/banners/edit/${id}`);
    }

    const [[banner]] = await pool.query(
      "SELECT image_public_id FROM sliders WHERE id = ?",
      [id]
    );

    if (!banner) {
      req.session.flash = {
        type: "error",
        message: "Banner not found"
      };
      return res.redirect("/admin/banners");
    }

    let imageSql = "";
    const params = [title,type,roomid, description || null];

    if (req.file) {
      const allowedTypes = ["image/jpeg", "image/png", "image/webp"];

    if (!allowedTypes.includes(req.file.mimetype)) {
      req.session.flash = {
        type: "error",
        message: "Only JPG, PNG, or WEBP images are allowed (no GIF or videos)"
      };
      return res.redirect("/admin/banners/add");
    }
      if (banner.image_public_id) {
        await deleteFromCloudinary(banner.image_public_id);
      }

      const uploadResult = await uploadToCloudinary(
        req.file.buffer,
        "loca/banners"
      );

      imageSql = ", image = ?, image_public_id = ?";
      params.push(uploadResult.secure_url, uploadResult.public_id);
    }

    params.push(id);

    await pool.query(
      `
      UPDATE sliders
      SET title = ?,type=?,redirect_id = ?, description = ?
      ${imageSql},
      updated_at = NOW()
      WHERE id = ?
      `,
      params
    );

    req.session.flash = {
      type: "success",
      message: "Banner updated successfully"
    };

    res.redirect("/admin/banners");

  } catch (err) {
    console.error("bannerUpdateProcess:", err);
    req.session.flash = {
      type: "error",
      message: "Failed to update banner"
    };
    res.redirect(`/admin/banners/edit/${req.params.id}`);
  }
};

export const bannerDeleteProcess = async (req, res) => {
  try {
    const { id } = req.body;

    if (!id) {
      return res.status(400).json({
        success: false,
        message: "Invalid banner ID"
      });
    }

    const [[banner]] = await pool.query(
      "SELECT image_public_id FROM sliders WHERE id = ?",
      [id]
    );

    if (!banner) {
      return res.status(404).json({
        success: false,
        message: "Banner not found"
      });
    }

    if (banner.image_public_id) {
      await deleteFromCloudinary(banner.image_public_id);
    }

    await pool.query(
      "DELETE FROM sliders WHERE id = ?",
      [id]
    );

    res.json({
      success: true,
      message: "Banner deleted successfully"
    });

  } catch (err) {
    console.error("bannerDeleteProcess:", err);
    res.status(500).json({
      success: false,
      message: "Failed to delete banner"
    });
  }
};
