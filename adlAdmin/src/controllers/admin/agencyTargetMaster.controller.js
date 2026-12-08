import {
  getAgencyTargetMasters,
  getAgencyTargetMasterById,
  createAgencyTargetMaster,
  updateAgencyTargetMaster,
  updateAgencyTargetMasterStatus,
  deleteAgencyTargetMaster
} from "../../models/agencyTargetMaster.model.js";

const agencyTargetMasterController = {
  async index(req, res) {
    try {
      const page = Number(req.query.page || 1);
      const limit = Number(req.query.limit || 10);
      const offset = (page - 1) * limit;

      const filters = {
        target_name: req.query.target_name || "",
        target_code: req.query.target_code || "",
        level: req.query.level || "",
        status: req.query.status || "",
        search: req.query.search || ""
      };

      const { rows, total } = await getAgencyTargetMasters(filters, limit, offset);
      const totalPages = Math.ceil(total / limit) || 1;

      res.render("admin/pages/agencies/target-master-list", {
        title: "Agency Target Master",
        activePage: "agencies",
        targets: rows,
        query: req.query,
        filters,
        pagination: {
          total,
          page,
          limit,
          totalPages,
          pages: Array.from({ length: totalPages }, (_, i) => i + 1)
        },
        permissions: req.permissions || {}
      });
    } catch (err) {
      console.error("Agency target master list error:", err);
      req.toast?.("error", "Unable to load agency target master");
      res.redirect("/admin/dashboard");
    }
  },

  async addPage(req, res) {
    res.render("admin/pages/agencies/target-master-form", {
      title: "Add Agency Target",
      activePage: "agencies",
      target: null,
      permissions: req.permissions || {}
    });
  },

  async editPage(req, res) {
    try {
      const target = await getAgencyTargetMasterById(req.params.id);
      if (!target) {
        req.toast?.("error", "Target not found");
        return res.redirect("/admin/agency-target-master");
      }

      res.render("admin/pages/agencies/target-master-form", {
        title: "Edit Agency Target",
        activePage: "agencies",
        target,
        permissions: req.permissions || {}
      });
    } catch (err) {
      console.error("Agency target master edit page error:", err);
      req.toast?.("error", "Unable to load target");
      res.redirect("/admin/agency-target-master");
    }
  },

  async create(req, res) {
    try {
      const payload = {
        target_name: req.body.target_name,
        target_code: req.body.target_code,
        level: req.body.level,
        revenue_target: req.body.revenue_target || 0,
        active_host_target: req.body.active_host_target || 0,
        new_host_target: req.body.new_host_target || 0,
        stream_hour_target: req.body.stream_hour_target || 0,
        gift_target: req.body.gift_target || 0,
        room_target: req.body.room_target || 0,
        pk_target: req.body.pk_target || 0,
        commission_percentage: req.body.commission_percentage || 0,
        bonus: req.body.bonus || 0,
        badge: req.body.badge || null,
        description: req.body.description || null,
        sort_order: req.body.sort_order || 0,
        status: req.body.status || 'active'
      };

      await createAgencyTargetMaster(payload);
      req.toast?.("success", "Target created successfully");
      res.redirect("/admin/agency-target-master");
    } catch (err) {
      console.error("Agency target master create error:", err);
      req.toast?.("error", "Failed to create target");
      res.redirect("/admin/agency-target-master/add");
    }
  },

  async update(req, res) {
    try {
      const targetId = req.params.id;
      const payload = {
        target_name: req.body.target_name,
        target_code: req.body.target_code,
        level: req.body.level,
        revenue_target: req.body.revenue_target || 0,
        active_host_target: req.body.active_host_target || 0,
        new_host_target: req.body.new_host_target || 0,
        stream_hour_target: req.body.stream_hour_target || 0,
        gift_target: req.body.gift_target || 0,
        room_target: req.body.room_target || 0,
        pk_target: req.body.pk_target || 0,
        commission_percentage: req.body.commission_percentage || 0,
        bonus: req.body.bonus || 0,
        badge: req.body.badge || null,
        description: req.body.description || null,
        sort_order: req.body.sort_order || 0,
        status: req.body.status || 'active'
      };

      await updateAgencyTargetMaster(targetId, payload);
      req.toast?.("success", "Target updated successfully");
      res.redirect("/admin/agency-target-master");
    } catch (err) {
      console.error("Agency target master update error:", err);
      req.toast?.("error", "Failed to update target");
      res.redirect(`/admin/agency-target-master/edit/${req.params.id}`);
    }
  },

  async updateStatus(req, res) {
    try {
      const { id, status } = req.body;
      if (!id || typeof status === 'undefined') {
        return res.status(400).json({ success: false, message: "Invalid parameters" });
      }

      await updateAgencyTargetMasterStatus(id, status);
      return res.json({ success: true, message: "Status updated successfully" });
    } catch (err) {
      console.error("Agency target master status error:", err);
      return res.status(500).json({ success: false, message: "Failed to update status" });
    }
  },

  async delete(req, res) {
    try {
      await deleteAgencyTargetMaster(req.params.id);
      return res.json({ success: true, message: "Deleted successfully" });
    } catch (err) {
      console.error("Agency target master delete error:", err);
      return res.status(500).json({ success: false, message: "Failed to delete target" });
    }
  }
};

export default agencyTargetMasterController;
