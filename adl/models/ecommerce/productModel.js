import db from '../../config/db.js';
const attachVariants = async (products) => {
  for (let product of products) {

    const [variants] = await db.query(`
      SELECT * FROM product_variants WHERE product_id = ?
    `, [product.id]);

    for (let variant of variants) {

       const [attributes] = await db.query(`
            SELECT 
              a.name AS attribute_name,
              av.value AS attribute_value
            FROM product_variant_attributes pva
            JOIN product_attributes a ON a.id = pva.attribute_id
            JOIN product_attribute_values av ON av.id = pva.attribute_value_id
            WHERE pva.product_variant_id = ?
          `, [variant.id]);

      const [images] = await db.query(`
        SELECT image FROM product_variant_images 
        WHERE product_variant_id = ?
      `, [variant.id]);

      variant.attributes = attributes;
      variant.images = images.map(i => i.image);
    }

    product.variants = variants;
  }

  return products;
};
export const createProduct = async (productData) => {
  const {
    name,
    description,
    categoryId,
    subcategoryId,
    variants
  } = productData;

  const slug = name.toLowerCase().replace(/\s+/g, '-');

  // 🔹 Insert Product
  const [productResult] = await db.query(
    `INSERT INTO products 
    (name, slug, description, category_id, subcategory_id, base_price) 
    VALUES (?, ?, ?, ?, ?, ?)`,
    [name, slug, description, categoryId, subcategoryId, variants[0].price]
  );

  const productId = productResult.insertId;

  // 🔹 Insert Variants
  for (const variant of variants) {

    const [variantResult] = await db.query(
      `INSERT INTO product_variants 
      (product_id, price, stock, sku) 
      VALUES (?, ?, ?, ?)`,
      [productId, variant.price, variant.stock, variant.sku]
    );

    const variantId = variantResult.insertId;

    // 🔹 Insert Variant Attributes
    for (const attr of variant.attributes) {
      await db.query(
        `INSERT INTO product_variant_attributes
        (product_variant_id, attribute_id, attribute_value_id)
        VALUES (?, ?, ?)`,
        [variantId, attr.attributeId, attr.valueId]
      );
    }

    // 🔹 Insert Variant Images
    for (let i = 0; i < variant.images.length; i++) {
      await db.query(
        `INSERT INTO product_variant_images
        (product_variant_id, image, is_primary)
        VALUES (?, ?, ?)`,
        [variantId, variant.images[i], i === 0 ? 1 : 0]
      );
    }
  }

  return { productId };
};
export const getProducts = async (filters) => {
  const { categoryId, subcategoryId, search, page = 1, limit = 10, excludeIds = [] } = filters;

  const offset = (page - 1) * limit;

  let where = "WHERE p.status = 1";
  let params = [];

  if (categoryId) {
    where += " AND p.category_id = ?";
    params.push(categoryId);
  }

  if (subcategoryId) {
    where += " AND p.subcategory_id = ?";
    params.push(subcategoryId);
  }

  if (search) {
    where += " AND p.name LIKE ?";
    params.push(`%${search}%`);
  }

  if (excludeIds.length > 0) {
    where += ` AND p.id NOT IN (${excludeIds.map(() => '?').join(',')})`;
    params.push(...excludeIds);
  }

  // 🔹 Get Products
  const [products] = await db.query(`
    SELECT * FROM products p
    ${where}
    ORDER BY p.id DESC
    LIMIT ? OFFSET ?
  `, [...params, parseInt(limit), parseInt(offset)]);

  // 🔥 Build Nested Structure
  for (let product of products) {

    // 🔹 Get Variants
    const [variants] = await db.query(`
      SELECT * FROM product_variants WHERE product_id = ?
    `, [product.id]);

    for (let variant of variants) {

      // 🔹 Attributes
      const [attributes] = await db.query(`
        SELECT 
          pva.attribute_id as attributeId,
          pva.attribute_value_id as valueId
        FROM product_variant_attributes pva
        WHERE pva.product_variant_id = ?
      `, [variant.id]);

      // 🔹 Images
      const [images] = await db.query(`
        SELECT image FROM product_variant_images 
        WHERE product_variant_id = ?
      `, [variant.id]);

      variant.attributes = attributes;
      variant.images = images.map(i => i.image);
    }

    product.variants = variants;
  }

  // 🔹 Count
  const [count] = await db.query(`
    SELECT COUNT(*) as total FROM products p ${where}
  `, params);

  return {
    products,
    total: count[0].total
  };
};
export const getTopRatedProducts = async () => {
  const [products] = await db.query(`
    SELECT * FROM products
    WHERE status = 1
    ORDER BY avg_rating DESC
    LIMIT 10
  `);

  return await attachVariants(products);
};
export const getTopSellingProducts = async () => {
  const [products] = await db.query(`
    SELECT p.*
    FROM order_items oi
    JOIN products p ON p.id = oi.product_id
    GROUP BY p.id
    ORDER BY SUM(oi.quantity) DESC
    LIMIT 10
  `);

  return await attachVariants(products);
};

export const getProductDetails = async (productId, userId = null) => {

  // 🔹 1. Product Info
  const [products] = await db.query(`
    SELECT 
      id,
      name,
      description,
      avg_rating,
      total_reviews
    FROM products
    WHERE id = ? AND status = 1
  `, [productId]);

  if (products.length === 0) return null;

  const product = products[0];

  // 🔥 2. Favourite Check
  if (userId) {
    const [fav] = await db.query(
      `SELECT 1 FROM favourites WHERE user_id = ? AND product_id = ?`,
      [userId, productId]
    );

    product.isFavourite = fav.length > 0;
  } else {
    product.isFavourite = false;
  }

  // 🔥 3. Get Cart Items
  let cartItems = [];

  if (userId) {
    const [cart] = await db.query(
      `SELECT id FROM carts WHERE user_id = ?`,
      [userId]
    );

    if (cart.length > 0) {
      const [items] = await db.query(
        `SELECT product_variant_id, quantity 
         FROM cart_items 
         WHERE cart_id = ?`,
        [cart[0].id]
      );

      cartItems = items;
    }
  }

  // 🔹 4. Get Variants
  const [variants] = await db.query(`
    SELECT 
      id,
      price,
      stock,
      sku
    FROM product_variants
    WHERE product_id = ?
  `, [productId]);

  for (let variant of variants) {

    // 🔹 Attributes
    const [attributes] = await db.query(`
      SELECT 
        a.name AS attribute_name,
        av.value AS attribute_value
      FROM product_variant_attributes pva
      JOIN product_attributes a ON a.id = pva.attribute_id
      JOIN product_attribute_values av ON av.id = pva.attribute_value_id
      WHERE pva.product_variant_id = ?
    `, [variant.id]);

    // 🔹 Images
    const [images] = await db.query(`
      SELECT image 
      FROM product_variant_images
      WHERE product_variant_id = ?
      ORDER BY is_primary DESC
    `, [variant.id]);

    variant.attributes = attributes;
    variant.images = images.map(i => i.image);

    // 🔥 Cart Check
    const cartItem = cartItems.find(c => c.product_variant_id === variant.id);

    if (cartItem) {
      variant.isInCart = true;
      variant.cartQuantity = cartItem.quantity;
    } else {
      variant.isInCart = false;
      variant.cartQuantity = 0;
    }

    // 🔥 Stock Status
    variant.stock_status = variant.stock > 0 ? "In Stock" : "Out of Stock";
  }

  product.variants = variants;

  // 🔥 5. Reviews
  const [reviews] = await db.query(`
    SELECT 
      r.rating,
      r.review,
      r.created_at,
      u.name as user_name
    FROM product_reviews r
    JOIN users u ON u.id = r.user_id
    WHERE r.product_id = ?
    ORDER BY r.id DESC
  `, [productId]);

  product.reviews = reviews;

  // 🔥 6. Rating Summary
  const [summary] = await db.query(`
    SELECT 
      COUNT(*) as total,
      AVG(rating) as avg_rating,
      SUM(rating = 5) as five_star,
      SUM(rating = 4) as four_star,
      SUM(rating = 3) as three_star,
      SUM(rating = 2) as two_star,
      SUM(rating = 1) as one_star
    FROM product_reviews
    WHERE product_id = ?
  `, [productId]);

  product.rating_summary = {
    total: summary[0].total || 0,
    avg_rating: summary[0].avg_rating || 0,
    "5": summary[0].five_star || 0,
    "4": summary[0].four_star || 0,
    "3": summary[0].three_star || 0,
    "2": summary[0].two_star || 0,
    "1": summary[0].one_star || 0
  };

  return product;
};