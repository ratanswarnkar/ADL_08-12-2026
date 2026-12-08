import db from "../../../config/db.js";

export const getAllReviews = async (filters = {}) => {
  // Detect the actual review/status columns in the product_reviews table
  const [columns] = await db.query(
    `SELECT COLUMN_NAME FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = ? AND TABLE_NAME = 'product_reviews' AND COLUMN_NAME IN ('review', 'review_text', 'status', 'review_status')`,
    [process.env.DB_NAME]
  );

  const reviewColumn = columns.some(col => col.COLUMN_NAME === 'review')
    ? 'pr.review'
    : columns.some(col => col.COLUMN_NAME === 'review_text')
      ? 'pr.review_text'
      : "''";

  const statusColumn = columns.some(col => col.COLUMN_NAME === 'status')
    ? 'pr.status'
    : columns.some(col => col.COLUMN_NAME === 'review_status')
      ? 'pr.review_status'
      : "'active'";

  let sql = `
    SELECT 
      pr.id,
      p.name AS product_name,
      u.name AS user_name,
      pr.rating,
      ${reviewColumn} AS review_text,
      pr.created_at,
      ${statusColumn} AS status
    FROM product_reviews pr
    JOIN products p ON p.id = pr.product_id
    JOIN users u ON u.id = pr.user_id
    WHERE 1=1`;

  const params = [];

  if (filters.search) {
    sql += ` AND (p.name LIKE ? OR u.name LIKE ?)`;
    params.push(`%${filters.search}%`, `%${filters.search}%`);
  }

  sql += ` ORDER BY pr.id DESC`;

  // Get total count
//   const countSql = sql.replace(/SELECT product_reviews FROM/, 'SELECT COUNT(*) as total FROM');
//   const [[{total}]] = await db.query(countSql, params);

  // Get paginated results
  if (filters.limit && filters.offset !== undefined) {
    sql += ` LIMIT ? OFFSET ?`;
    params.push(filters.limit, filters.offset);
  }

  const [rows] = await db.query(sql, params);

  return { rows };
};