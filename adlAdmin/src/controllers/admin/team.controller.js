import TeamModel from "../../models/team.model.js";
import bcrypt from "bcrypt";
import pool from "../../config/db.js";

/* ======================
   TEAM LIST PAGE
====================== */
export const teamListPage = async (req, res) => {
  try {
    const page = Number(req.query.page) || 1;
    const limit = Number(req.query.limit) || 10;
    const offset = (page - 1) * limit;
    const search = req.query.search || "";

    const result = await TeamModel.getAll({ search, limit, offset });
    
    res.render("admin/pages/team", {
      pageTitle: "Team Members",
      activePage: "team",
      teams: result.rows,
      search,
      pagination: {
        page,
        limit,
        total: result.total,
        totalPages: Math.ceil(result.total / limit)
      }
    });

  } catch (error) {
    console.error(error);
    res.status(500).send("Error loading team members");
  }
};


/* ======================
   CREATE PAGE
====================== */
export const teamCreatePage = async (req, res) => {

  const [roles] = await pool.query(`
    SELECT role_name
    FROM roles
    ORDER BY role_name
  `);

  res.render("admin/pages/team-create", {
    pageTitle: "Add Team Member",
    activePage: "team",
    roles
  });

};


/* ======================
   CREATE PROCESS
====================== */
export const teamCreateProcess = async (req, res) => {
  try {

    const { name, email, password, role } = req.body;

    const hashedPassword = password;

    await TeamModel.create({
      name,
      email,
      password: hashedPassword,
      role
    });

    req.toast("success", "Team member created successfully");
    res.redirect("/admin/team");

  } catch (error) {
    console.error(error);
    req.toast("error", "Failed to create team member");
    res.redirect("/admin/team");
  }
};


/* ======================
   DELETE TEAM MEMBER
====================== */
export const deleteTeam = async (req, res) => {
  try {

    const id = req.params.id;

    await TeamModel.delete(id);

    res.json({
      success: true,
      message: "Team member deleted"
    });

  } catch (error) {

    console.error(error);

    res.json({
      success: false,
      message: "Delete failed"
    });

  }
};