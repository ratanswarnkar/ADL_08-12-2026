import Product from '../../../models/admin/ecommerce/ProductModel.js';
import db from '../../../config/db.js';
import { uploadToCloudinary } from "../../../utils/cloudinaryUpload.js";
import { deleteFromCloudinary } from "../../../utils/cloudinaryDelete.js";


// 🔹 FORM (ADD + EDIT)
export const product_add = async (req, res) => {
  const id = req.params.id || null;

  const [categories] = await db.query(`SELECT * FROM product_categories WHERE status='1'`);
  const [subcategories] = await db.query(`SELECT * FROM product_subcategories WHERE status='1'`);
  const [attributes] = await db.query(`SELECT id, name FROM product_attributes`);
  const [attributeValues] = await db.query(`SELECT id, attribute_id, value FROM product_attribute_values`);

  let product = null;

  if (id) {

    // 🔥 PRODUCT
    const [rows] = await db.query(`SELECT * FROM products WHERE id=?`, [id]);
    product = rows[0];

    if (product) {

      // 🔥 VARIANTS
      const [variants] = await db.query(`SELECT * FROM product_variants WHERE product_id=?`, [id]);

      for (let v of variants) {

        // 🔥 ATTRIBUTES
        const [attrs] = await db.query(`
          SELECT attribute_id, attribute_value_id AS value_id
          FROM product_variant_attributes 
          WHERE product_variant_id=?
        `, [v.id]);

        // 🔥 IMAGES
        const [imgs] = await db.query(`
          SELECT image FROM product_variant_images 
          WHERE product_variant_id=?
        `, [v.id]);

        v.attributes = attrs;
        v.images = imgs.map(i => i.image);
      }

      product.variants = variants;
    }
  }

  res.render('admin/ecommerce/product-add-edit', {
    product,
    categories,
    subcategories,
    attributes,
    attributeValues,
    activePage: 'products'
  });
};


// 🔹 SAVE (ADD + UPDATE)
export const save = async (req, res) => {
  try {

    const { id, name, category_id, subcategory_id, description } = req.body;

    let variants = req.body.variants || [];

    if (typeof variants === "string") {
      variants = JSON.parse(variants);
    }

    let product_id;

    const hasNewImages = req.files && req.files.length > 0;

    // ✅ UPDATE PRODUCT
    if (id) {
      product_id = id;

      await Product.update(id, {
        name,
        category_id,
        subcategory_id,
        description
      });

    } else {
      product_id = await Product.create({
        name,
        category_id,
        subcategory_id,
        description
      });
    }

    // 🔥 GET OLD VARIANTS
    let oldVariants = [];
    if (id) {
      const [rows] = await db.query(
        `SELECT id FROM product_variants WHERE product_id=?`,
        [id]
      );
      oldVariants = rows;
    }

    // 🔥 IF NEW IMAGES → DELETE EVERYTHING
    if (id && hasNewImages) {
      await Product.deleteVariants(id, true);
      oldVariants = [];
    }

    // 🔥 UPLOAD IMAGES
    const uploadedImages = [];

    if (hasNewImages) {
      for (const file of req.files) {
        const uploadResult = await uploadToCloudinary(
          file.buffer,
          "ecommerce/products"
        );
        uploadedImages.push(uploadResult.secure_url);
      }
    }

    let imageIndex = 0;

    // ✅ LOOP VARIANTS
    for (let i = 0; i < variants.length; i++) {

      const v = variants[i];
      let variant_id;

      // 🔥 UPDATE EXISTING (NO IMAGE CASE)
      if (id && !hasNewImages && oldVariants[i]) {

        variant_id = oldVariants[i].id;

        // ✅ UPDATE VARIANT DATA (FIXED)
        await Product.updateVariant(variant_id, {
          price: v.price,
          discount: v.discount || 0,
          discounted_price: v.discounted_price || v.discountedPrice || v.price,
          stock: v.stock,
          sku: v.sku
        });

        // 🔥 DELETE OLD ATTRIBUTES
        await db.query(
          `DELETE FROM product_variant_attributes WHERE product_variant_id=?`,
          [variant_id]
        );

      } else {
        // 🔥 CREATE NEW
        variant_id = await Product.insertVariant(product_id, {
          price: v.price,
          discount: v.discount || 0,
          discounted_price: v.discounted_price || v.discountedPrice || v.price,
          stock: v.stock,
          sku: v.sku
        });
      }

      // 🔥 INSERT ATTRIBUTES
      if (v.attributes && v.attributes.length > 0) {
        for (let attr of v.attributes) {
          await Product.insertVariantAttribute(variant_id, {
            attribute_id: attr.attributeId,
            value_id: attr.valueId
          });
        }
      }

      // 🔥 IMAGE HANDLING
      if (hasNewImages) {

        let variantImages = [];

        if (variants.length === 1) {
          variantImages = uploadedImages;
        } else {
          const per = Math.ceil(uploadedImages.length / variants.length);

          for (let j = 0; j < per; j++) {
            if (uploadedImages[imageIndex]) {
              variantImages.push(uploadedImages[imageIndex]);
              imageIndex++;
            }
          }
        }

        for (let img of variantImages) {
          await Product.insertVariantImage(variant_id, img);
        }
      }
    }

    res.redirect('/admin/ecommerce/products-list');

  } catch (err) {
    console.error("ERROR:", err);
    res.send('Error saving product');
  }
};

export const productList = async (req, res) => {
  try {

    const page = parseInt(req.query.page) || 1;
    const limit = 10;
    const offset = (page - 1) * limit;

    const search = req.query.search || '';

    const { rows, total } = await Product.getProductsWithPagination(search, limit, offset);

    const totalPages = Math.ceil(total / limit);

    res.render('admin/ecommerce/product-list', {
      products: rows,
      currentPage: page,
      totalPages,
      search,
      activePage: 'products'
    });

  } catch (err) {
    console.error(err);
    res.send("Error loading products");
  }
};
export const viewProduct = async (req, res) => {
  try {
    const id = req.params.id;
    const product = await Product.getProductDetails(id);
    res.render('admin/ecommerce/product-view', { product, activePage: 'products' });

  } catch (err) {
    console.error(err);
    res.send("Error loading product");
  }
};
export const removeProduct = async (req, res) => {
  try {

    const id = req.params.id;

    await Product.softDelete(id);

    res.json({
      status: 200,
      message: "Product deleted successfully"
    });

  } catch (err) {
    console.error(err);
    res.status(500).json({ message: "Error deleting product" });
  }
};
export const updateStatus = async (req, res) => {
  try {
    const { id, status } = req.body;

    await db.query(`
      UPDATE products SET status=? WHERE id=?
    `, [status, id]);

    res.json({ success: true });

  } catch (err) {
    console.error(err);
    res.json({ success: false });
  }
};