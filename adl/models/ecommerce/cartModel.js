import db from '../../config/db.js';

export const addOrUpdateCart = async ({ userId, productId, variantId, quantity }) => {

  // ❌ Invalid quantity
  if (quantity < 0) {
    throw new Error("Invalid quantity");
  }

  // 🔹 1. Get/Create Cart
  let [cart] = await db.query(`SELECT id FROM carts WHERE user_id = ?`, [userId]);

  let cartId;

  if (cart.length === 0) {
    const [newCart] = await db.query(
      `INSERT INTO carts (user_id) VALUES (?)`,
      [userId]
    );
    cartId = newCart.insertId;
  } else {
    cartId = cart[0].id;
  }

  // 🔹 2. Get Variant (price + stock)
  const [variant] = await db.query(
    `SELECT price, stock FROM product_variants WHERE id = ?`,
    [variantId]
  );

  if (variant.length === 0) {
    throw new Error("Variant not found");
  }

  const price = variant[0].price;
  const stock = variant[0].stock;

  // ❌ OUT OF STOCK
  if (stock <= 0) {
    throw new Error("Product is out of stock");
  }

  // 🔹 3. Check existing item
  const [existing] = await db.query(
    `SELECT id, quantity FROM cart_items 
     WHERE cart_id = ? AND product_variant_id = ?`,
    [cartId, variantId]
  );

  // 🔥 REMOVE ITEM (quantity = 0)
  if (quantity === 0) {
    if (existing.length > 0) {
      await db.query(
        `DELETE FROM cart_items WHERE id = ?`,
        [existing[0].id]
      );
    }

    return { message: "Item removed from cart" };
  }

  // ❌ STOCK VALIDATION
  if (quantity > stock) {
    throw new Error(`Only ${stock} items available in stock`);
  }

  if (existing.length > 0) {
    // 🔥 UPDATE
    await db.query(
      `UPDATE cart_items 
       SET quantity = ?, price = ? 
       WHERE id = ?`,
      [quantity, price, existing[0].id]
    );

    return { message: "Cart updated successfully" };

  } else {
    // 🔥 INSERT
    await db.query(
      `INSERT INTO cart_items 
       (cart_id, product_id, product_variant_id, quantity, price)
       VALUES (?, ?, ?, ?, ?)`,
      [cartId, productId, variantId, quantity, price]
    );

    return { message: "Added to cart successfully" };
  }
};
export const getCartDetails = async (userId) => {

  // 🔹 Get Cart
  const [cart] = await db.query(
    `SELECT id FROM carts WHERE user_id = ?`,
    [userId]
  );

  if (cart.length === 0) {
    return { cartId: null, items: [], cart_total: 0 };
  }

  const cartId = cart[0].id;

  // 🔹 Get Cart Items + Product + Variant
  const [items] = await db.query(`
    SELECT 
      ci.id as cart_item_id,
      ci.product_id,
      ci.product_variant_id,
      ci.quantity,
      ci.price,

      p.name,

      pv.sku

    FROM cart_items ci
    JOIN products p ON p.id = ci.product_id
    JOIN product_variants pv ON pv.id = ci.product_variant_id

    WHERE ci.cart_id = ?
  `, [cartId]);

  let cartTotal = 0;

  for (let item of items) {

    // 🔹 Calculate total
    item.total = item.price * item.quantity;
    cartTotal += item.total;

    // 🔹 Attributes
    const [attributes] = await db.query(`
      SELECT 
        a.name AS attribute_name,
        av.value AS attribute_value
      FROM product_variant_attributes pva
      JOIN product_attributes a ON a.id = pva.attribute_id
      JOIN product_attribute_values av ON av.id = pva.attribute_value_id
      WHERE pva.product_variant_id = ?
    `, [item.product_variant_id]);

    // 🔹 Image (primary)
    const [images] = await db.query(`
      SELECT image 
      FROM product_variant_images
      WHERE product_variant_id = ?
      ORDER BY is_primary DESC
      LIMIT 1
    `, [item.product_variant_id]);

    item.variant = {
      id: item.product_variant_id,
      sku: item.sku,
      attributes,
      image: images.length ? images[0].image : null
    };

    // 🔹 Remove unwanted fields
    delete item.product_variant_id;
    delete item.sku;
  }

  return {
    cartId,
    items,
    cart_total: cartTotal
  };
};