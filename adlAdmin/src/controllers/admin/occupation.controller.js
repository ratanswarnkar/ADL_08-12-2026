import pool from "../../config/db.js";
import slugify from "slugify";

/* ======================
   LIST (WITH FILTER + PAGINATION)
====================== */
export const listPage = async (req, res) => {
  try {
    const limit = 10;
    const page = Math.max(parseInt(req.query.page) || 1, 1);
    const offset = (page - 1) * limit;

    const { search, status } = req.query;

    let where = "WHERE 1=1";
    const params = [];

    if (search) {
      where += " AND name LIKE ?";
      params.push(`%${search}%`);
    }

    if (status !== undefined && status !== "") {
      where += " AND status = ?";
      params.push(status);
    }

    /* DATA QUERY */
    const [rows] = await pool.query(
      `SELECT * FROM occupations
       ${where}
       ORDER BY id DESC
       LIMIT ? OFFSET ?`,
      [...params, limit, offset]
    );

    /* COUNT QUERY */
    const [[count]] = await pool.query(
      `SELECT COUNT(*) AS total FROM occupations ${where}`,
      params
    );

    return res.status(200).render(
      "admin/occupations/occupations_view",
      {
        title: "Occupations",
        occupations: rows,
        pagination: {
          page,
          limit,
          total: count.total
        },
        query: req.query
      }
    );

  } catch (error) {
    console.error("Occupation list error:", error);
    return res.status(500).render("admin/error", {
      message: "Failed to load occupations"
    });
  }
};

/* ======================
   ADD PAGE
====================== */
export const addPage = (req, res) => {
  return res.status(200).render(
    "admin/occupations/occupations_add",
    {
      title: "Add Occupation"
    }
  );
};


/* ======================
   STORE
====================== */
export const store = async (req, res) => {
  try {
    const { name, status } = req.body;

    if (!name) {
      req.toast("Occupation name is required", "error");
      return res.redirect("/admin/occupations/create");
    }

    // 🔒 Prevent duplicate occupation
    const [[exists]] = await pool.query(
      "SELECT id FROM occupations WHERE name = ? LIMIT 1",
      [name.trim()]
    );

    if (exists) {
      req.toast("Occupation already exists", "error");
      return res.redirect("/admin/occupations/create");
    }

    await pool.query(
      "INSERT INTO occupations (name, slug, status) VALUES (?, ?, ?)",
      [
        name.trim(),
        slugify(name, { lower: true, strict: true }),
        status ?? 1
      ]
    );

    req.toast("Occupation added successfully", "success");
    return res.redirect("/admin/occupations");

  } catch (error) {
    console.error("Occupation store error:", error);
    req.toast("Failed to add occupation", "error");
    return res.redirect("/admin/occupations");
  }
};

/* ======================
   EDIT PAGE
====================== */
export const editPage = async (req, res) => {
  try {
    const [[occupation]] = await pool.query(
      "SELECT * FROM occupations WHERE id = ?",
      [req.params.id]
    );

    if (!occupation) {
      return res.status(404).render("admin/error", {
        message: "Occupation not found"
      });
    }

    return res.status(200).render(
      "admin/occupations/occupations_edit",
      {
        title: "Edit Occupation",
        occupation
      }
    );

  } catch (error) {
    console.error("Occupation edit error:", error);
    return res.status(500).render("admin/error", {
      message: "Failed to load occupation"
    });
  }
};


/* ======================
   UPDATE
====================== */
export const update = async (req, res) => {
  try {
    const { name, status } = req.body;

    if (!name) {
      req.toast("Occupation name is required", "error");
      return res.redirect(`/admin/occupations/edit/${req.params.id}`);
    }

    await pool.query(
      "UPDATE occupations SET name=?, slug=?, status=? WHERE id=?",
      [
        name.trim(),
        slugify(name, { lower: true, strict: true }),
        status ?? 1,
        req.params.id
      ]
    );

    req.toast("Occupation updated successfully", "success");
    return res.redirect("/admin/occupations");

  } catch (error) {
    console.error("Occupation update error:", error);
    req.toast("Failed to update occupation", "error");
    return res.redirect("/admin/occupations");
  }
};

/* ======================
   DELETE (AJAX) — SIMPLE
====================== */
export const deleteOccupation = async (req, res) => {
  try {
    const { id } = req.body;

    if (!id) {
      return res.status(400).json({
        success: false,
        message: "Occupation ID is required"
      });
    }

    await pool.query(
      "DELETE FROM occupations WHERE id = ?",
      [id]
    );

    return res.status(200).json({
      success: true,
      message: "Occupation deleted successfully"
    });

  } catch (error) {
    console.error("Occupation delete error:", error);
    return res.status(500).json({
      success: false,
      message: "Deletion failed"
    });
  }
};


/* ======================
   STATUS TOGGLE (AJAX)
====================== */
export const toggleStatus = async (req, res) => {
  try {
    const { id, status } = req.body;

    if (!id) {
      return res.status(400).json({
        success: false,
        message: "Occupation ID is required"
      });
    }

    await pool.query(
      "UPDATE occupations SET status=? WHERE id=?",
      [status ? 1 : 0, id]
    );

    return res.status(200).json({
      success: true,
      message: "Status updated"
    });

  } catch (error) {
    console.error("Occupation toggle error:", error);
    return res.status(500).json({
      success: false,
      message: "Failed to update status"
    });
  }
};
