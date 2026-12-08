import db from '../../config/db.js';

export const addOrUpdateAddress = async (data) => {

  const {
    addressId,
    userId,
    name,
    mobile,
    address_line1,
    address_line2,
    city,
    state,
    pincode,
    is_default = 0
  } = data;

  // 🔥 If default = 1 → reset others
  if (is_default === 1) {
    await db.query(
      `UPDATE user_addresses SET is_default = 0 WHERE user_id = ?`,
      [userId]
    );
  }

  // 🔹 UPDATE
  if (addressId) {
    await db.query(`
      UPDATE user_addresses SET
        name = ?, mobile = ?, address_line1 = ?, address_line2 = ?,
        city = ?, state = ?, pincode = ?, is_default = ?
      WHERE id = ? AND user_id = ?
    `, [
      name, mobile, address_line1, address_line2,
      city, state, pincode, is_default,
      addressId, userId
    ]);

    return { message: "Address updated successfully" };
  }

  // 🔹 INSERT
  else {
    const [result] = await db.query(`
      INSERT INTO user_addresses 
      (user_id, name, mobile, address_line1, address_line2, city, state, pincode, is_default)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    `, [
      userId, name, mobile, address_line1, address_line2,
      city, state, pincode, is_default
    ]);

    return { message: "Address added successfully", addressId: result.insertId };
  }
};
export const getAllAddresses = async (userId) => {

  const [rows] = await db.query(`
    SELECT 
      id,
      name,
      mobile,
      address_line1,
      address_line2,
      city,
      state,
      pincode,
      is_default,
      created_at
    FROM user_addresses
    WHERE user_id = ?
    ORDER BY is_default DESC, id DESC
  `, [userId]);

  return rows;
};
export const deleteAddress = async (userId, addressId) => {

  // 🔹 Check if address exists
  const [check] = await db.query(
    `SELECT id FROM user_addresses WHERE id = ? AND user_id = ?`,
    [addressId, userId]
  );

  if (check.length === 0) {
    throw new Error("Address not found");
  }

  // 🔹 Delete
  await db.query(
    `DELETE FROM user_addresses WHERE id = ? AND user_id = ?`,
    [addressId, userId]
  );

  return { message: "Address deleted successfully" };
};