import pool from "../../config/db.js";

// ✅ Show All Feedback / Reports in Admin Panel
export const manageFeedback = async (req, res) => {
  try {
    let { page = 1, limit = 10, search = "" } = req.query;

    page = parseInt(page);
    limit = parseInt(limit);
    const offset = (page - 1) * limit;

    // 🔍 Search condition
    let searchSql = "";
    let params = [];

    if (search) {
      searchSql = `AND (r.message LIKE ? OR u.name LIKE ?)`;
      params.push(`%${search}%`, `%${search}%`);
    }

    // ✅ Data query
    const [rows] = await pool.query(
      `
      SELECT r.*, u.name AS username
      FROM reports r
      LEFT JOIN users u ON u.id = r.user_id
      WHERE 1=1 ${searchSql}
      ORDER BY r.id DESC
      LIMIT ? OFFSET ?
      `,
      [...params, limit, offset]
    );

    // ✅ Count
    const [[{ total }]] = await pool.query(
      `
      SELECT COUNT(*) as total
      FROM reports r
      LEFT JOIN users u ON u.id = r.user_id
      WHERE 1=1 ${searchSql}
      `,
      params
    );

    res.render("admin/pages/feedback", {
      reports: rows,
      query: req.query,
      pagination: {
        page,
        limit,
        total
      }
    });

  } catch (err) {
    console.error(err);
    res.render("admin/pages/feedback", { reports: [] });
  }
};

export const replyReport = async (req, res) => {
  try {
    const { id, reply, status } = req.body;

    // 🔴 Validation
    if (!id || !reply) {
      return res.json({
        status: false,
        msg: "ID and reply are required"
      });
    }

    // ✅ Update query
    const [result] = await pool.query(
      `UPDATE reports 
       SET admin_reply = ?, status = ?
       WHERE id = ?`,
      [reply, status || "resolved", id]
    );

    // ❌ If not found
    if (result.affectedRows === 0) {
      return res.json({
        status: false,
        msg: "Report not found"
      });
    }

    // ✅ Success
    return res.json({
      status: true,
      msg: "Reply submitted successfully"
    });

  } catch (err) {
    console.error("Reply Error:", err);

    return res.status(500).json({
      status: false,
      msg: "Server error"
    });
  }
};