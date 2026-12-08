import db from '../../../config/db.js';

const Order = {

  // 🔹 GET ORDERS LIST
  getOrders: async (search = '', limit = 10, offset = 0) => {

    const [rows] = await db.query(`
      SELECT *
      FROM orders
      WHERE order_number LIKE ?
      ORDER BY id DESC
      LIMIT ? OFFSET ?
    `, [`%${search}%`, limit, offset]);

    const [[{ total }]] = await db.query(`
      SELECT COUNT(*) as total 
      FROM orders 
      WHERE order_number LIKE ?
    `, [`%${search}%`]);

    return { rows, total };
  },

  // 🔹 ORDER DETAILS
  getOrderDetails: async (id) => {

  const [orders] = await db.query(`
    SELECT * FROM orders WHERE id=?
  `, [id]);

  const order = orders[0];

  const [items] = await db.query(`
    SELECT 
      oi.*,
      p.name AS product_name,
      pv.id AS variant_id,

      (
        SELECT image 
        FROM product_variant_images 
        WHERE product_variant_id = pv.id 
        LIMIT 1
      ) AS image

    FROM order_items oi
    LEFT JOIN products p ON p.id = oi.product_id
    LEFT JOIN product_variants pv ON pv.id = oi.product_variant_id
    WHERE oi.order_id = ?
  `, [id]);

  // 🔥 GET ATTRIBUTES
  for (let item of items) {

    const [attrs] = await db.query(`
      SELECT 
        pa.name,
        pav.value
      FROM product_variant_attributes pva
      LEFT JOIN product_attributes pa ON pa.id = pva.attribute_id
      LEFT JOIN product_attribute_values pav ON pav.id = pva.attribute_value_id
      WHERE pva.product_variant_id = ?
    `, [item.product_variant_id]);

    item.attributes = attrs;
  }

  order.items = items;

  return order;
},

  // 🔹 UPDATE ORDER STATUS
  updateStatus: async (id, status) => {
    await db.query(`
      UPDATE orders SET order_status=? WHERE id=?
    `, [status, id]);
  },

  // 🔹 UPDATE PAYMENT STATUS
  updatePaymentStatus: async (id, status) => {
    await db.query(`
      UPDATE orders SET payment_status=? WHERE id=?
    `, [status, id]);
  }

};

export default Order;