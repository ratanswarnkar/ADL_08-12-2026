import db from '../../config/db.js';

export const placeOrder = async ({ userId, addressId, paymentMethod }) => {

  const connection = await db.getConnection();

  try {

    await connection.beginTransaction();

    // 🔹 1. Get Cart
    const [cart] = await connection.query(
      `SELECT id FROM carts WHERE user_id = ?`,
      [userId]
    );

    if (cart.length === 0) {
      throw new Error("Cart is empty");
    }

    const cartId = cart[0].id;

    // 🔹 2. Get Cart Items
    const [items] = await connection.query(`
      SELECT ci.*, pv.stock, pv.price, p.name
      FROM cart_items ci
      JOIN product_variants pv ON pv.id = ci.product_variant_id
      JOIN products p ON p.id = ci.product_id
      WHERE ci.cart_id = ?
    `, [cartId]);

    if (items.length === 0) {
      throw new Error("Cart is empty");
    }

    let totalAmount = 0;

    // 🔥 3. Validate stock
    for (let item of items) {

      if (item.quantity > item.stock) {
        throw new Error(`${item.name} is out of stock`);
      }

      totalAmount += item.price * item.quantity;
    }

    // =====================================================
    // 🔥 WALLET PAYMENT LOGIC
    // =====================================================

    if (paymentMethod === "WALLET") {

      // Get wallet
      const [walletRows] = await connection.query(
        `SELECT id, golds 
         FROM user_wallets 
         WHERE user_id = ? 
         FOR UPDATE`,
        [userId]
      );

      if (walletRows.length === 0) {
        throw new Error("Wallet not found");
      }

      const wallet = walletRows[0];

      // Check balance
      if (Number(wallet.golds) < Number(totalAmount)) {
        throw new Error("Insufficient wallet balance");
      }

      // Deduct wallet balance
      await connection.query(
        `UPDATE user_wallets
         SET golds = golds - ?
         WHERE user_id = ?`,
        [totalAmount, userId]
      );

      // Create wallet transaction
      await connection.query(`
        INSERT INTO wallet_transactions
        (
          user_id,
          wallet_id,
          type,
          amount,
          transaction_type,
          status,
          description
        )
        VALUES (?, ?, ?, ?, ?, ?, ?)
      `, [
        userId,
        wallet.id,
        'DEBIT',
        totalAmount,
        'ORDER_PAYMENT',
        'SUCCESS',
        `Wallet payment for order`
      ]);
    }

    // 🔹 4. Get Address
    let addressQuery;

    if (addressId) {

      [addressQuery] = await connection.query(
        `SELECT * FROM user_addresses 
         WHERE id = ? AND user_id = ?`,
        [addressId, userId]
      );

    } else {

      [addressQuery] = await connection.query(
        `SELECT * FROM user_addresses 
         WHERE user_id = ? AND is_default = 1`,
        [userId]
      );
    }

    if (addressQuery.length === 0) {
      throw new Error("Address not found");
    }

    const addr = addressQuery[0];

    // 🔹 5. Create Order
    const orderNumber = `ORD_${Date.now()}`;

    const [order] = await connection.query(`
      INSERT INTO orders 
      (
        user_id,
        order_number,
        total_amount,
        final_amount,
        payment_method,
        payment_status,
        order_status,
        name,
        mobile,
        address_line1,
        address_line2,
        city,
        state,
        pincode
      )
      VALUES
      (
        ?, ?, ?, ?, ?,
        ?, 'PLACED',
        ?, ?, ?, ?, ?, ?, ?
      )
    `, [
      userId,
      orderNumber,
      totalAmount,
      totalAmount,
      paymentMethod,

      paymentMethod === "WALLET" ? "PAID" : "PENDING",

      addr.name,
      addr.mobile,
      addr.address_line1,
      addr.address_line2,
      addr.city,
      addr.state,
      addr.pincode
    ]);

    const orderId = order.insertId;

    // 🔹 6. Insert Order Items + Reduce Stock
    for (let item of items) {

      // Insert order item
      await connection.query(`
        INSERT INTO order_items
        (
          order_id,
          product_id,
          product_variant_id,
          product_name,
          price,
          quantity,
          total
        )
        VALUES (?, ?, ?, ?, ?, ?, ?)
      `, [
        orderId,
        item.product_id,
        item.product_variant_id,
        item.name,
        item.price,
        item.quantity,
        item.price * item.quantity
      ]);

      // Reduce stock safely
      const [stockUpdate] = await connection.query(
        `UPDATE product_variants
         SET stock = stock - ?
         WHERE id = ? AND stock >= ?`,
        [item.quantity, item.product_variant_id, item.quantity]
      );

      if (stockUpdate.affectedRows === 0) {
        throw new Error(`Stock not available for ${item.name}`);
      }
    }

    // 🔹 7. Clear Cart
    await connection.query(
      `DELETE FROM cart_items WHERE cart_id = ?`,
      [cartId]
    );

    // 🔥 Commit
    await connection.commit();

    return {
      orderId,
      orderNumber,
      totalAmount
    };

  } catch (error) {

    // ❌ Rollback
    await connection.rollback();
    throw error;

  } finally {

    connection.release();
  }
};
export const getOrderList = async ({ userId, page = 1, limit = 10 }) => {
  const offset = (page - 1) * limit;
   const [orders] = await db.query(`
    SELECT 
      id as orderId,
      order_number,
      final_amount,
      order_status,
      created_at
    FROM orders
    WHERE user_id = ?
    ORDER BY id DESC
    LIMIT ? OFFSET ?
  `, [userId, parseInt(limit), parseInt(offset)]);

  // 🔹 Count
  const [count] = await db.query(
    `SELECT COUNT(*) as total FROM orders WHERE user_id = ?`,
    [userId]
  );

  // 🔥 Attach Items
  for (let order of orders) {

    const [items] = await db.query(`
      SELECT 
        oi.*,
        pv.id as variant_id,

        (SELECT image 
         FROM product_variant_images 
         WHERE product_variant_id = pv.id 
         LIMIT 1) as image

      FROM order_items oi
      JOIN product_variants pv ON pv.id = oi.product_variant_id
      WHERE oi.order_id = ?
    `, [order.orderId]);

    // 🔥 Add attributes per item
    for (let item of items) {

      const [attributes] = await db.query(`
        SELECT 
          a.name as attribute_name,
          av.value as attribute_value
        FROM product_variant_attributes pva
        JOIN product_attributes a ON a.id = pva.attribute_id
        JOIN product_attribute_values av ON av.id = pva.attribute_value_id
        WHERE pva.product_variant_id = ?
      `, [item.variant_id]);

      item.attributes = attributes;
    }

    order.items = items;
  }

  return {
    orders,
    total: count[0].total
  };
};
export const getOrderDetails = async (orderId, userId) => {

  // 🔹 1. Get Order
  const [orders] = await db.query(`
    SELECT 
      id,
      order_number,
      final_amount,
      payment_method,
      order_status,
      created_at,

      name,
      mobile,
      address_line1,
      address_line2,
      city,
      state,
      pincode

    FROM orders
    WHERE id = ? AND user_id = ?
  `, [orderId, userId]);

  if (orders.length === 0) {
    throw new Error("Order not found");
  }

  const order = orders[0];

  // 🔹 2. Get Order Items
  const [items] = await db.query(`
    SELECT 
      oi.*,
      pv.id as variant_id,

      (SELECT image 
       FROM product_variant_images 
       WHERE product_variant_id = pv.id 
       ORDER BY is_primary DESC
       LIMIT 1) as image

    FROM order_items oi
    JOIN product_variants pv ON pv.id = oi.product_variant_id
    WHERE oi.order_id = ?
  `, [orderId]);

  // 🔥 3. Attach Attributes
  for (let item of items) {

    const [attributes] = await db.query(`
      SELECT 
        a.name as attribute_name,
        av.value as attribute_value
      FROM product_variant_attributes pva
      JOIN product_attributes a ON a.id = pva.attribute_id
      JOIN product_attribute_values av ON av.id = pva.attribute_value_id
      WHERE pva.product_variant_id = ?
    `, [item.variant_id]);

    item.attributes = attributes;
  }

  return {
    orderId: order.id,
    orderNumber: order.order_number,
    status: order.order_status,
    totalAmount: order.final_amount,
    paymentMethod: order.payment_method,
    created_at: order.created_at,

    address: {
      name: order.name,
      mobile: order.mobile,
      address_line1: order.address_line1,
      address_line2: order.address_line2,
      city: order.city,
      state: order.state,
      pincode: order.pincode
    },

    items
  };
};