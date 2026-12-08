import InterestModel from "../../models/admin/interest.model.js";
import { paginate } from "../../utils/paginate.js";
import pool from "../../config/db.js";
/* ======================
   LIST
====================== */

export const listPage = async (req, res) => {
  try {
    const {
      page = 1,
      limit = 10,
      search = "",
      status = ""
    } = req.query;

    let where = "is_deleted = 0";
    const params = [];

    if (search) {
      where += " AND interest_name LIKE ?";
      params.push(`%${search}%`);
    }

    if (status !== "") {
      where += " AND status = ?";
      params.push(status);
    }

    const result = await paginate({
      pool,
      table: "interests",
      where,
      params,
      page: Number(page),
      limit: Number(limit),
      orderBy: "id",
      orderDir: "DESC",
      allowOrderBy: ["id", "interest_name", "created_at"]
    });

    res.render("admin/interests/interests_list", {
      pageTitle: "Interests",
      activePage: "interests",

      interests: result.data,
      pagination: {
        page: result.meta.page,
        limit: result.meta.limit,
        total: result.meta.totalRecords
      },

      query: {
        page,
        limit,
        search,
        status
      }
    });

  } catch (err) {
    console.error(err);
    res.render("admin/error", { message: "Failed to load interests" });
  }
};


/* ======================
   ADD PAGE
====================== */
export const addPage = (req, res) => {
  res.render("admin/interests/interests_add", {
    pageTitle: "Add Interest",
    activePage: "interests"
  });
};

/* ======================
   STORE
====================== */
export const store = async (req, res) => {
  const { interest_name } = req.body;

  if (!interest_name) {
    req.toast("Interest name is required", "error");
    return res.redirect("/admin/interests");
  }

  await InterestModel.create({ interest_name });

  req.toast("Interest added successfully", "success");
  res.redirect("/admin/interests");
};

/* ======================
   EDIT PAGE
====================== */
export const editPage = async (req, res) => {
  const interest = await InterestModel.getById(req.params.id);

  if (!interest) {
    req.toast("Interest not found", "error");
    return res.redirect("/admin/interests");
  }

  res.render("admin/interests/interests_edit", {
    pageTitle: "Edit Interest",
    activePage: "interests",
    interest
  });
};

/* ======================
   UPDATE
====================== */
export const update = async (req, res) => {
  try {
    const { interest_name, status } = req.body;
    const { id } = req.params;

    if (!interest_name) {
      req.toast("Interest name is required", "error");
      return res.redirect(`/admin/interests/edit/${id}`);
    }

    await InterestModel.update(id, {
      interest_name,
      status
    });

    req.toast("Interest updated successfully", "success");
    return res.redirect("/admin/interests");

  } catch (error) {
    console.error(error);
    req.toast("Failed to update interest", "error");
    return res.redirect("/admin/interests");
  }
};



/* ======================
   SOFT DELETE
====================== */
export const remove = async (req, res) => {
  await InterestModel.softDelete(req.body.id);

  return res.status(200).json({
    status: 200,
    message: "Interest deleted successfully"
  });
};
