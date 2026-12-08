export const paginate = async ({
  pool,
  table,
  where = "1=1",
  params = [],
  page = 1,
  limit = 20,
  orderBy = "created_at",
  orderDir = "DESC",
  columns = "*"
}) => {
  const offset = (page - 1) * limit;

  const [[{ total }]] = await pool.query(
    `SELECT COUNT(*) AS total FROM ${table} WHERE ${where}`,
    params
  );

  const [rows] = await pool.query(
    `
    SELECT ${columns}
    FROM ${table}
    WHERE ${where}
    ORDER BY ${orderBy} ${orderDir}
    LIMIT ? OFFSET ?
    `,
    [...params, limit, offset]
  );

  return {
    data: rows,
    meta: {
      page,
      limit,
      totalRecords: total,
      totalPages: Math.ceil(total / limit)
    }
  };
};
