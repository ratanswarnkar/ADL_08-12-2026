import pool from "../config/db.js";

export const addDiamondPackage = async (data) => {
  const sql = `
    INSERT INTO diamond_packages
    (package_name, diamonds, bonus_diamonds, price, currency, is_popular, status)
    VALUES (?, ?, ?, ?, ?, ?, ?)
  `;

  const [result] = await pool.query(sql, [
    data.package_name,
    data.diamonds,
    data.bonus_diamonds || 0,
    data.price,
    data.currency || "INR",
    data.is_popular || 0,
    data.status || 1
  ]);

  return result.insertId;
};

export const getPackageById = async (package_id) => {
  const [rows] = await pool.query(
    `SELECT * FROM diamond_packages WHERE id = ? AND status = 1 LIMIT 1`,
    [package_id]
  );
  return rows[0] || null;
};


export const getGoldPackageById = async (package_id) => {
  const [rows] = await pool.query(
    `SELECT * FROM gold_packages WHERE id = ? AND status = 1 LIMIT 1`,
    [package_id]
  );
  return rows[0] || null;
};

export const getAllPackages = async () => {
  const [rows] = await pool.query(
    `
    SELECT 
      id,
      package_name,
      diamonds,
      bonus_diamonds,
      price,
      currency,
      is_popular,
      status
    FROM diamond_packages
    WHERE status = 1
    ORDER BY is_popular DESC, price ASC
    `
  );

  return rows;
};

export const getAllGoldPackages = async () => {
  const [rows] = await pool.query(
    `
    SELECT 
      id,
      package_name,
      golds,
      bonus_golds,
      price,
      currency,
      is_popular,
      status
    FROM gold_packages
    WHERE status = 1
    ORDER BY is_popular DESC, price ASC
    `
  );

  return rows;
};
