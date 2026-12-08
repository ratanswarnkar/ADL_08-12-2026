import db from '../../config/db.js';

// 🔹 Get All Categories
export const getAllCategories = async () => {
  const [rows] = await db.query(
    "SELECT * FROM product_categories WHERE status = 1 ORDER BY id DESC"
  );
  return rows;
};
export const getSubcategories = async () => {
  const [rows] = await db.query(
    "SELECT * FROM product_subcategories WHERE status = 1 ORDER BY id DESC"
  );
  return rows;
};

// 🔹 Get Categories with Subcategories
export const getCategoriesWithSubcategories = async () => {
  const [rows] = await db.query(`
    SELECT 
      c.id AS category_id,
      c.name AS category_name,
      c.slug AS category_slug,
      c.image AS category_image,

      s.id AS subcategory_id,
      s.name AS subcategory_name,
      s.slug AS subcategory_slug,
      s.image AS subcategory_image

    FROM categories c
    LEFT JOIN subcategories s 
      ON c.id = s.category_id
    WHERE c.status = 1
  `);

  return rows;
};

// 🔹 Get Subcategories by Category
