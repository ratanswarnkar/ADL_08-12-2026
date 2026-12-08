import pool from "../../config/db.js";
import { paginate } from "../../utils/paginate.js";
import EducationModel from "../../models/admin/education.model.js";

/* LIST */
export const listPage = async (req, res) => {
  const { page = 1, limit = 10, search = "", status = "" } = req.query;

  let where = "is_deleted = 0";
  const params = [];

  if (search) {
    where += " AND name LIKE ?";
    params.push(`%${search}%`);
  }

  if (status !== "") {
    where += " AND status = ?";
    params.push(status);
  }

  const result = await paginate({
    pool,
    table: "education",
    where,
    params,
    page: Number(page),
    limit: Number(limit),
    orderBy: "id",
    orderDir: "DESC",
    allowOrderBy: ["id", "name", "created_at"]
  });

  res.render("admin/education/education_list", {
    pageTitle: "Education",
    activePage: "education",
    educations: result.data,
    pagination: {
      page: result.meta.page,
      limit: result.meta.limit,
      total: result.meta.totalRecords
    },
    query: { page, limit, search, status }
  });
};

/* ADD */
export const addPage = (req, res) => {
  res.render("admin/education/education_add", {
    pageTitle: "Add Education"
  });
};

/* STORE */
export const store = async (req, res) => {
  const { name, status } = req.body;

  await EducationModel.create({ name, status });

  req.toast("Education added successfully", "success");
  res.redirect("/admin/education");
};

/* EDIT */
export const editPage = async (req, res) => {
  const education = await EducationModel.getById(req.params.id);

  res.render("admin/education/education_edit", {
    pageTitle: "Edit Education",
    education
  });
};

/* UPDATE */
export const update = async (req, res) => {
  const { name, status } = req.body;

  await EducationModel.update(req.params.id, { name, status });

  req.toast("Education updated successfully", "success");
  res.redirect("/admin/education");
};

/* DELETE */
export const remove = async (req, res) => {
  await EducationModel.softDelete(req.body.id);

  res.json({
    status: 200,
    message: "Education deleted successfully"
  });
};
