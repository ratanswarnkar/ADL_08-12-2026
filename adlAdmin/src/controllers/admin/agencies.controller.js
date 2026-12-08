import {
  getAgencies,
  createAgency,
  updateAgencyStatus
} from "../../models/agency.model.js";
import pool from "../../config/db.js";
export const agenciesListPage = async (req, res) => {
  try {
    const query = req.query;

    const page  = Number(query.page || 1);
    const limit = Number(query.limit || 10);
    const offset = (page - 1) * limit;

    const { rows: agencies, total } =
      await getAgencies(query, limit, offset);
      
      

    return res.render("admin/pages/agencies/agencies_list", {
      pageTitle: "Agencies",
      activePage: "agencies",
      agencies,
      query,
      permissions: req.permissions,
      pagination: { page, limit, total }
    });

  } catch (err) {
    console.error("Agencies list error:", err);
    req.toast("error", "Unable to load agencies");
    return res.redirect("/admin/dashboard");
  }
};

/* ======================
   ADD AGENCY (UI)
====================== */
export const agenciesCreatePage = async (req, res) => {
  try {
    return res.render("admin/pages/agencies/agencies_create", {
      pageTitle: "Add Agency",
      activePage: "agencies",
      user: req.session.user,
      permissions: req.permissions
    });
  } catch (error) {
    console.error("Add Agency Page Error:", error);
    return res.render("admin/pages/agencies/agencies_create", {
      pageTitle: "Add Agency",
      activePage: "agencies",
      user: req.session.user,
      permissions: req.permissions
    });
  }
};

/* ======================
   ADD AGENCY (PROCESS)
====================== */
export const agenciesCreateProcess = async (req, res) => {
  try {
    const {
      owner_user_id,
      agency_name,
      agency_contact_whatsapp,
      pay_mode,
      inviter_id
    } = req.body;

    // Required fields validation
    if (
      !owner_user_id ||
      !agency_name ||
      !agency_contact_whatsapp ||
      !pay_mode
    ) {
      req.toast("error", "All required fields must be filled");
      return res.redirect("/admin/agencies/create");
    }

    await createAgency({
      owner_user_id,
      agency_name,
      agency_contact_whatsapp,
      pay_mode,
      inviter_id
    });

    req.toast("success", "Agency created successfully");
    return res.redirect("/admin/agencies");

  } catch (err) {
    console.error("Create agency error:", err);

    // Show specific error message from createAgency()
    req.toast(
      "error",
      err.message || "Failed to create agency"
    );

    return res.redirect("/admin/agencies/create");
  }
};

/* ======================
   TOGGLE AGENCY STATUS (AJAX)
====================== */
export const toggleAgencyStatus = async (req, res) => {
  try {
    const { agency_id, status } = req.body;

    if (agency_id === undefined || status === undefined) {
      return res.status(400).json({
        success: false,
        message: "Invalid request"
      });
    }

    await updateAgencyStatus(agency_id, status);

    const statusText = {
      pending: "marked as Pending",
      approved: "approved",
      rejected: "rejected"
    }[status] || "updated";

    return res.json({
      success: true,
      message: `Agency ${statusText} successfully`
    });

  } catch (err) {
    console.error("Toggle agency status error:", err);
    return res.status(500).json({
      success: false,
      message: "Failed to update agency status"
    });
  }
};

/* ======================
   AGENCY TRANSFER LOGS (UI)
====================== */
export const agencyTransferLogsPage = async (req, res) => {
  const page  = Number(req.query.page) || 1;
  const limit = Number(req.query.limit) || 10;

  return res.render("admin/pages/agencies/agency_transfer_logs", {
    pageTitle: "Agency Transfer Logs",
    activePage: "agencies",
    user: req.session.user,
    permissions: req.permissions,
    query: req.query || {},
    logs: [],
    pagination: { page, limit, total: 0 }
  });
};

/* ======================
   AGENCY ANNOUNCEMENTS (UI)
====================== */
export const agencyAnnouncementsPage = async (req, res) => {
  const page  = Number(req.query.page) || 1;
  const limit = Number(req.query.limit) || 10;

  return res.render("admin/pages/agencies/agency_announcements", {
    pageTitle: "Agency Announcements",
    activePage: "agencies",
    user: req.session.user,
    permissions: req.permissions,
    query: req.query || {},
    announcements: [],
    pagination: { page, limit, total: 0 }
  });
};

/* ======================
   ADD ANNOUNCEMENT (UI)
====================== */
export const agencyAnnouncementAddPage = async (req, res) => {
  return res.render("admin/pages/agencies/agency_announcement_add", {
    pageTitle: "Add Announcement",
    activePage: "agencies",
    user: req.session.user,
    permissions: req.permissions
  });
};

export const getAgencyUsersPage = async (req, res) => {
  try {
    const agencyId = req.params.id;

    const [agencyRows] = await pool.query(
      `SELECT id, agency_name, status FROM agencies WHERE id = ? AND is_deleted = 0 LIMIT 1`,
      [agencyId]
    );

    const agency = agencyRows[0] || null;

    const [users] = await pool.query(
      `
      SELECT
        am.id,
        u.id AS user_id,
        u.name,
        u.phone,
        am.status,
        am.joined_at,
        am.left_at
      FROM agency_members am
      JOIN users u ON u.id = am.user_id
      WHERE am.agency_id = ?
      ORDER BY am.created_at DESC
      `,
      [agencyId]
    );

    const [currentTargetRows] = await pool.query(
      `
      SELECT
        revenue_target,
        active_host_target,
        new_host_target,
        stream_hour_target,
        gift_target,
        room_target,
        pk_target,
        bonus
      FROM agency_targets
      WHERE agency_id = ?
        AND month = MONTH(CURDATE())
        AND year = YEAR(CURDATE())
      ORDER BY id DESC
      LIMIT 1
      `,
      [agencyId]
    );

    res.render("admin/pages/agencies/agency-user-list", {
      title: "Agency Users",
      users,
      agency,
      currentTarget: currentTargetRows[0] || null,
      agencyId,
      permissions: req.permissions || {}
    });
  } catch (err) {
    console.error("Agency users page error:", err);
    res.status(500).send("Server Error");
  }
};
