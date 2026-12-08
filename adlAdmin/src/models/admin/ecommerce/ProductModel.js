import db from '../../../config/db.js';

const Product = {

  // 🔹 CREATE PRODUCT
  create: async (data) => {
    const { name, category_id, subcategory_id, description } = data;

    const [result] = await db.query(`
      INSERT INTO products
      (name, category_id, subcategory_id, description, created_at, updated_at)
      VALUES (?, ?, ?, ?, NOW(), NOW())
    `, [name, category_id, subcategory_id, description]);

    return result.insertId;
  },

  // 🔹 UPDATE PRODUCT
  update: async (id, data) => {
    const { name, category_id, subcategory_id, description } = data;

    await db.query(`
      UPDATE products
      SET name=?, category_id=?, subcategory_id=?, description=?, updated_at=NOW()
      WHERE id=?
    `, [name, category_id, subcategory_id, description, id]);
  },
  // 🔥 UPDATE VARIANT
        updateVariant: async (variant_id, data) => {
          const { price, discount, discounted_price, stock, sku } = data;
        
          await db.query(`
            UPDATE product_variants
            SET price=?, discount=?, discounted_price=?, stock=?, sku=?
            WHERE id=?
          `, [price, discount, discounted_price, stock, sku, variant_id]);
        },
  // 🔹 DELETE VARIANTS (FIXED)
  deleteVariants: async (product_id, deleteImages = true) => {

    const [variants] = await db.query(
      `SELECT id FROM product_variants WHERE product_id=?`,
      [product_id]
    );

    const variantIds = variants.map(v => v.id);

    if (variantIds.length > 0) {

      // 🔥 DELETE IMAGES ONLY IF REQUIRED
      if (deleteImages) {
        await db.query(
          `DELETE FROM product_variant_images WHERE product_variant_id IN (?)`,
          [variantIds]
        );
      }

      // 🔥 ALWAYS DELETE ATTRIBUTES
      await db.query(
        `DELETE FROM product_variant_attributes WHERE product_variant_id IN (?)`,
        [variantIds]
      );
    }

    // 🔥 ALWAYS DELETE VARIANTS
    await db.query(
      `DELETE FROM product_variants WHERE product_id=?`,
      [product_id]
    );
  },

  // 🔹 INSERT VARIANT
  insertVariant: async (product_id, data) => {
    const { price, discount, discounted_price, stock, sku } = data;

    const [result] = await db.query(`
      INSERT INTO product_variants
      (product_id, price, discount, discounted_price, stock, sku)
      VALUES (?, ?, ?, ?, ?, ?)
    `, [product_id, price, discount, discounted_price, stock, sku]);

    return result.insertId;
  },

  // 🔹 INSERT VARIANT ATTRIBUTE
  insertVariantAttribute: async (variant_id, data) => {
    const { attribute_id, value_id } = data;

    await db.query(`
      INSERT INTO product_variant_attributes
      (product_variant_id, attribute_id, attribute_value_id)
      VALUES (?, ?, ?)
    `, [variant_id, attribute_id, value_id]);
  },

  // 🔹 INSERT VARIANT IMAGE
  insertVariantImage: async (variant_id, image_url) => {
    await db.query(`
      INSERT INTO product_variant_images
      (product_variant_id, image)
      VALUES (?, ?)
    `, [variant_id, image_url]);
  },

  // 🔹 GET ALL PRODUCTS
  getAllProducts: async () => {
    const [rows] = await db.query(`
      SELECT 
        p.id,
        p.name,
        p.description,
        p.created_at,
        c.name AS category_name,
        s.name AS subcategory_name
      FROM products p
      LEFT JOIN product_categories c ON c.id = p.category_id
      LEFT JOIN product_subcategories s ON s.id = p.subcategory_id
      ORDER BY p.id DESC
    `);

    return rows;
  },

  // 🔹 PAGINATION + SEARCH
  getProductsWithPagination: async (search = '', limit = 10, offset = 0) => {

    const [rows] = await db.query(`
      SELECT 
        p.*,
        c.name AS category_name,
        s.name AS subcategory_name,

        (
          SELECT pvi.image 
          FROM product_variants pv
          LEFT JOIN product_variant_images pvi ON pvi.product_variant_id = pv.id
          WHERE pv.product_id = p.id
          LIMIT 1
        ) AS image

      FROM products p
      LEFT JOIN product_categories c ON c.id = p.category_id
      LEFT JOIN product_subcategories s ON s.id = p.subcategory_id

      WHERE p.name LIKE ? AND p.is_deleted=0

      ORDER BY p.id DESC
      LIMIT ? OFFSET ?
    `, [`%${search}%`, limit, offset]);

    const [[{ total }]] = await db.query(`
      SELECT COUNT(*) as total 
      FROM products 
      WHERE name LIKE ?
    `, [`%${search}%`]);

    return { rows, total };
  },

  // 🔹 PRODUCT DETAILS
  getProductDetails: async (id) => {

    const [products] = await db.query(`
      SELECT 
        p.*,
        c.name AS category_name,
        s.name AS subcategory_name
      FROM products p
      LEFT JOIN product_categories c ON c.id = p.category_id
      LEFT JOIN product_subcategories s ON s.id = p.subcategory_id
      WHERE p.id = ?
    `, [id]);

    const product = products[0];
    if (!product) return null;

    const [variants] = await db.query(`
      SELECT * 
      FROM product_variants 
      WHERE product_id = ?
    `, [id]);

    for (let v of variants) {

      const [attributes] = await db.query(`
        SELECT 
          pa.name AS attribute_name,
          pav.value AS attribute_value
        FROM product_variant_attributes pva
        LEFT JOIN product_attributes pa ON pa.id = pva.attribute_id
        LEFT JOIN product_attribute_values pav ON pav.id = pva.attribute_value_id
        WHERE pva.product_variant_id = ?
      `, [v.id]);

      const [images] = await db.query(`
        SELECT image 
        FROM product_variant_images
        WHERE product_variant_id = ?
      `, [v.id]);

      v.attributes = attributes;
      v.images = images.map(img => img.image);
    }

    product.variants = variants;

    return product;
  },
  softDelete: async (id) => {
      await db.query(`
        UPDATE products 
        SET is_deleted = '1'
        WHERE id = ?
      `, [id]);
  },

};

export default Product;