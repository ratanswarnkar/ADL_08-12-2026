// =====================================================
// CONTROLLER
// FILE: src/controllers/admin/levelMasterController.js
// =====================================================

import LevelMasterModel from "../../models/levelMasterModel.js";
import { uploadToCloudinary } from "../../utils/cloudinaryUpload.js";

const levelMasterController = {

  // LIST / INDEX
  async index(req, res) {
    try {
      const page = Number(req.query.page || 1);
      const limit = Number(req.query.limit || 10);
      const offset = (page - 1) * limit;

      const filters = {
        level: req.query.level || "",
        type: req.query.type || "",
        status: req.query.status || "",
        search: req.query.search || ""
      };

      const levels = await LevelMasterModel.getAll(filters, limit, offset);
      const total = await LevelMasterModel.getTotal(filters);
      const totalPages = Math.ceil(total / limit) || 1;

      res.render("admin/level-master/list", {
        levels,
        query: req.query,
        pagination: {
          total,
          page,
          limit,
          totalPages,
          pages: Array.from({ length: totalPages }, (_, i) => i + 1)
        },
        filters
      });

    } catch (err) {
      console.error('LevelMaster index error:', err);
      if (req.flash) req.flash("error", "Server Error");
      res.redirect("/admin/dashboard");
    }
  },

  // ADD PAGE
  addPage(req, res) {
    res.render("admin/level-master/add");
  },

  // CREATE
  async create(req, res) {
    try {
      let icon = "";
      let animation = "";

      if (req.files?.icon?.[0]) {
        const result = await uploadToCloudinary(req.files.icon[0].buffer, "loca/level-master/icons");
        icon = result.secure_url;
      }

      if (req.files?.animation?.[0]) {
        const result = await uploadToCloudinary(req.files.animation[0].buffer, "loca/level-master/animations");
        animation = result.secure_url;
      }

      const status = req.body.status === '1' ? 1 : 0;
      await LevelMasterModel.create({
        level: req.body.level,
        type: req.body.type,
        title: req.body.title,
        description: req.body.description,
        value_bigint: req.body.value_bigint || 0,
        value_varchar: req.body.value_varchar || "",
        duration_days: req.body.duration_days || 0,
        quantity: req.body.quantity || 0,
        extra_json: req.body.extra_json || "{}",
        icon,
        animation,
        status
      });

      if (req.flash) req.flash("success", "Level Master Added Successfully");
      res.redirect("/admin/level-master");

    } catch (err) {
      console.error('LevelMaster create error:', err);
      if (req.flash) req.flash("error", "Error adding level master");
      res.redirect("/admin/level-master");
    }
  },

  // EDIT PAGE
  async editPage(req, res) {
    try {
      const item = await LevelMasterModel.getById(req.params.id);
      if (!item) {
        if (req.flash) req.flash("error", "Level Master not found");
        return res.redirect("/admin/level-master");
      }
      res.render("admin/level-master/edit", { item });
    } catch (err) {
      console.error('LevelMaster editPage error:', err);
      if (req.flash) req.flash("error", "Error loading level master");
      res.redirect("/admin/level-master");
    }
  },

  // UPDATE
  async update(req, res) {
    try {
      const old = await LevelMasterModel.getById(req.params.id);
      if (!old) {
        if (req.flash) req.flash("error", "Level Master not found");
        return res.redirect("/admin/level-master");
      }

      let icon = old.icon;
      let animation = old.animation;

      if (req.files?.icon?.[0]) {
        const result = await uploadToCloudinary(req.files.icon[0].buffer, "loca/level-master/icons");
        icon = result.secure_url;
      }

      if (req.files?.animation?.[0]) {
        const result = await uploadToCloudinary(req.files.animation[0].buffer, "loca/level-master/animations");
        animation = result.secure_url;
      }

      const status = req.body.status === '1' ? 1 : 0;
      await LevelMasterModel.update(req.params.id, {
        level: req.body.level,
        type: req.body.type,
        title: req.body.title,
        description: req.body.description,
        value_bigint: req.body.value_bigint || 0,
        value_varchar: req.body.value_varchar || "",
        duration_days: req.body.duration_days || 0,
        quantity: req.body.quantity || 0,
        extra_json: req.body.extra_json || "{}",
        icon,
        animation,
        status
      });

      if (req.flash) req.flash("success", "Level Master Updated Successfully");
      res.redirect("/admin/level-master");

    } catch (err) {
      console.error('LevelMaster update error:', err);
      if (req.flash) req.flash("error", "Error updating level master");
      res.redirect("/admin/level-master");
    }
  },

  // UPDATE STATUS
  async updateStatus(req, res) {
    try {
      const { id, status } = req.body;
      if (!id || typeof status === 'undefined') {
        return res.status(400).json({ status: false, message: 'Invalid parameters' });
      }

      const result = await LevelMasterModel.updateStatus(id, status);

      let ok = false;
      if (Array.isArray(result) && result[0] && typeof result[0].affectedRows !== 'undefined') {
        ok = result[0].affectedRows > 0;
      } else if (result && typeof result.affectedRows !== 'undefined') {
        ok = result.affectedRows > 0;
      } else if (result && result.success === false) {
        return res.status(400).json({ status: false, message: result.message || 'Status update failed' });
      }

      if (ok) {
        return res.json({ status: true, message: 'Status updated successfully' });
      }

      return res.status(400).json({ status: false, message: 'No rows updated' });

    } catch (err) {
      console.error('Error in updateStatus:', err && err.stack ? err.stack : err);
      return res.status(500).json({ status: false, message: err.message || 'Error updating status' });
    }
  },

  // DELETE
  async delete(req, res) {
    try {
      await LevelMasterModel.delete(req.params.id);
      return res.json({ status: true, message: 'Deleted Successfully' });
    } catch (err) {
      console.error('LevelMaster delete error:', err);
      return res.json({ status: false, message: 'Error deleting level master' });
    }
  }

};

export default levelMasterController;
