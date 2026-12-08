import { findUserByEmail } from "../../models/user.model.js";
import pool from "../../config/db.js";
import { getPortalRedirectUrl } from "../../utils/portalRouter.js";

/* LOGIN PAGE */
// LOGIN PAGE
export const loginPage = (req, res) => {
  if (req.session.user) {
    // ✅ User already logged in → redirect to their portal
    const portalUrl = "/admin/dashboard"; // Will be determined by dashboard middleware
    return res.redirect(portalUrl);
  }

  res.render("admin/auth/login", {
    pageTitle: "Login",
    layout: false
  });
};

/* LOGIN */
export const login = async (req, res) => {
  const { email, password } = req.body;

  try {
    /* =========================
       BASIC VALIDATION
    ========================= */
    if (!email) {
      req.toast("error", "Email is required");
      return res.redirect("/admin/login");
    }

    if (!password) {
      req.toast("error", "Password is required");
      return res.redirect("/admin/login");
    }

    /* =========================
       ADMIN LOGIN (NO AGENCY)
    ========================= */
    const admin = await findUserByEmail(email, "admins");

    if (admin && admin.role !== "AGENCY") {
      if (admin.password !== password) {
        req.toast("error", "Incorrect password");
        return res.redirect("/admin/login");
      }

      if (admin.status !== "ACTIVE") {
        req.toast("error", "Admin account is not active");
        return res.redirect("/admin/login");
      }

      req.session.user = {
        id: admin.id,
        name: admin.name,
        email: admin.email,
        role: admin.role,
        agency_id: null,
        passwordChangedAt: admin.password_changed_at
      };

      const portalUrl = await getPortalRedirectUrl(admin.id, admin.role);
      return res.redirect(portalUrl);
    }

    /* =========================
       AGENCY LOGIN (SELLERS TABLE ONLY)
    ========================= */
    const [sellerRows] = await pool.query(
      `SELECT
        s.*
      FROM sellers s
      WHERE s.email = ? 
        AND s.request_status = 'approved' 
        AND s.is_deleted = 0
      LIMIT 1`,
      [email]
    );

    const seller = sellerRows[0];
  

    if (seller) {
      if (seller.password !== password) {
        req.toast("error", "Incorrect password");
        return res.redirect("/admin/login");
      }

      req.session.user = {
        id: seller.id,
        name: seller.name,
        email: seller.email,
        role: "COIN_SELLER",
        agency_id: seller.agency_id,
        seller_id: seller.id,
        passwordChangedAt: null
      };

      const portalUrl = await getPortalRedirectUrl(seller.id, "COIN_SELLER");
      return res.redirect(portalUrl);
    }

    /* =========================
       AGENT LOGIN
    ========================= */
    // const [rows] = await pool.query(
    //   `
    //   SELECT 
    //     aa.id AS agent_id,
    //     aa.agency_id,
    //     aa.status,
    //     u.id AS user_id,
    //     u.name,
    //     u.email,
    //     u.password,
    //     u.password_changed_at
    //   FROM agency_agent aa
    //   JOIN users u ON u.id = aa.user_id
    //   WHERE u.email = ?
    //   LIMIT 1
    //   `,
    //   [email]
    // );

    // const agent = rows[0];

    // if (!agent) {
    //   req.toast("error", "Email not found");
    //   return res.redirect("/admin/login");
    // }

    // if (agent.password !== password) {
    //   req.toast("error", "Incorrect password");
    //   return res.redirect("/admin/login");
    // }

    // if (agent.status !== 1) {
    //   req.toast("error", "Agent account is inactive");
    //   return res.redirect("/admin/login");
    // }

    // req.session.user = {
    //   id: agent.user_id,
    //   name: agent.name,
    //   email: agent.email,
    //   role: "AGENT",
    //   agency_id: agent.agency_id,
    //   agent_id: agent.agent_id,
    //   passwordChangedAt: agent.password_changed_at
    // };

    // // Force password change
    // if (!agent.password_changed_at) {
    //   return res.redirect("/admin/change-password");
    // }

    // const portalUrl = await getPortalRedirectUrl(agent.user_id, "AGENT");
    // return res.redirect(portalUrl);
    req.toast("error", "Please enter correct login details.");
    return res.redirect("/admin/login");
  } catch (err) {
    console.error("LOGIN ERROR:", err);
    req.toast("error", "Please enter correct login details.");
    return res.redirect("/admin/login");
  }
};

/* LOGOUT */
export const logout = (req, res) => {
  req.session.destroy(() => {
    res.clearCookie(process.env.SESSION_NAME);
    res.redirect("/admin/login");
  });
};
/* CHANGE PASSWORD PAGE */
export const changePasswordPage = (req, res) => {
  res.render("admin/auth/change-password", {
    pageTitle: "Change Password"
  });
};

/* CHANGE PASSWORD PROCESS */
export const changePassword = async (req, res) => {
  const { current_password, new_password } = req.body;
  const user = req.session.user;

  try {
    let table = user.role === "ADMIN" ? "admins" : "users";

    const [rows] = await pool.query(
      `SELECT password FROM ${table} WHERE id = ? LIMIT 1`,
      [user.id]
    );

    if (!rows.length || rows[0].password !== current_password) {
      req.toast("error", "Current password is incorrect");
      return res.redirect("/admin/change-password");
    }

    await pool.query(
      `
      UPDATE ${table}
      SET password = ?, password_changed_at = NOW()
      WHERE id = ?
      `,
      [new_password, user.id]
    );

    /* 🔥 Destroy session after password change */
    req.session.destroy(() => {
      res.clearCookie(process.env.SESSION_NAME);
      res.redirect("/admin/login");
    });

  } catch (err) {
    console.error("PASSWORD CHANGE ERROR:", err);
    req.toast("error", "Something went wrong");
    res.redirect("/admin/change-password");
  }
};