import pool from "../config/db.js";

export const insertDiamondTransaction = async (data, conn) => {
  const sql = `
    INSERT INTO diamond_transactions
    (user_id, type, diamonds, reason, reference_id, reference_type)
    VALUES (?, ?, ?, ?, ?, ?)
  `;

  await pool.query(sql, [
    data.user_id,
    data.type,
    data.diamonds,
    data.reason,
    data.reference_id,
    data.reference_type
  ]);
};


export const insertGoldTransaction = async (data, conn) => {
  const sql = `
    INSERT INTO gold_transactions
    (user_id, type, golds, reason, reference_id, reference_type)
    VALUES (?, ?, ?, ?, ?, ?)
  `;

  await pool.query(sql, [
    data.user_id,
    data.type,
    data.golds,
    data.reason,
    data.reference_id,
    data.reference_type
  ]);
};

export const insertDiamondToGoldTransactions = async (
  user_id,
  diamonds,
  golds
) => {
  // Debit diamonds
  await pool.query(
    `
    INSERT INTO diamond_transactions
    (user_id, type, diamonds, reason, reference_type)
    VALUES (?, 'debit', ?, 'Diamond to Gold Conversion', 'admin')
  `,
    [user_id, diamonds]
  );

  // Credit golds
  await pool.query(
    `
    INSERT INTO gold_transactions
    (user_id, type, golds, reason, reference_type)
    VALUES (?, 'credit', ?, 'Diamond to Gold Conversion', 'admin')
  `,
    [user_id, golds]
  );
};

export const getDiamondToGoldHistoryByUserId = async (user_id) => {
  const sql = `
    SELECT 
      'diamond' AS currency,
      dt.type,
      dt.diamonds AS amount,
      dt.reason,
      dt.created_at
    FROM diamond_transactions dt
    WHERE dt.user_id = ?
      AND dt.reason = 'Diamond to Gold Conversion'

    UNION ALL

    SELECT
      'gold' AS currency,
      gt.type,
      gt.golds AS amount,
      gt.reason,
      gt.created_at
    FROM gold_transactions gt
    WHERE gt.user_id = ?
      AND gt.reason = 'Diamond to Gold Conversion'

    ORDER BY created_at DESC
  `;

  const [rows] = await pool.query(sql, [user_id, user_id]);
  return rows;
};



