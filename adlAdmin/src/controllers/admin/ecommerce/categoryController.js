import Category from '../../../models/admin/ecommerce/categoryModel.js';
import Subcategory from '../../../models/admin/ecommerce/Subcategory.js';
import { uploadToCloudinary } from "../../../utils/cloudinaryUpload.js";
import { deleteFromCloudinary } from "../../../utils/cloudinaryDelete.js";
import db from '../../../config/db.js';
// 👉 List Page
export const index = async (req, res) => {
  try {
    const categories = await Category.getAll();
    res.render('admin/ecommerce/manage-category', { categories, activePage: 'categories' });
  } catch (err) {
    console.error(err);
    res.send("Error fetching categories");
  }
};

// 👉 Add Page
export const createPage = (req, res) => {
  res.render('admin/ecommerce/category-add-edit', { category: null, activePage: 'categories' });
};

// 👉 Store
export const store = async (req, res) => {
  try {
    const { name, status } = req.body;

    // ✅ Generate slug in backend
    const generateSlug = (text) => {
      return text
        .toLowerCase()
        .trim()
        .replace(/[^\w\s-]/g, '')
        .replace(/\s+/g, '-')
        .replace(/--+/g, '-');
    };

    const slug = generateSlug(name);

    // ✅ Check file
    if (!req.file) {
      req.session.flash = {
        type: "error",
        message: "Image is required"
      };
      return res.redirect("/admin/ecommerce/categories/create");
    }

    // ✅ Validate file type
    const allowedTypes = ["image/jpeg", "image/png", "image/webp"];

    if (!allowedTypes.includes(req.file.mimetype)) {
      req.session.flash = {
        type: "error",
        message: "Only JPG, PNG, or WEBP images allowed"
      };
      return res.redirect("/admin/ecommerce/categories/create");
    }

    // ✅ Upload to Cloudinary
    const uploadResult = await uploadToCloudinary(
      req.file.buffer,
      "ecommerce/categories" // correct folder
    );

    const image = uploadResult.secure_url; // ✅ important

    // ✅ Save in DB
    await Category.create({
      name,
      slug,
      image,
      status
    });

    req.session.flash = {
      type: "success",
      message: "Category added successfully"
    };

    res.redirect('/admin/ecommerce/categories');

  } catch (err) {
    console.error(err);
    res.send("Error saving category");
  }
};

// 👉 Edit Page
export const editPage = async (req, res) => {
  try {
    const id = req.params.id;

    const category = await Category.getById(id);

    res.render('admin/ecommerce/category-add-edit', { category, activePage: 'categories' });
  } catch (err) {
    console.error(err);
    res.send("Error loading edit page");
  }
};

// 👉 Update
export const update = async (req, res) => {
  try {
    const id = req.params.id;
    const { name, status } = req.body;

    // ✅ Generate slug
    const generateSlug = (text) => {
      return text
        .toLowerCase()
        .trim()
        .replace(/[^\w\s-]/g, '')
        .replace(/\s+/g, '-')
        .replace(/--+/g, '-');
    };

    const slug = generateSlug(name);

    let image = req.body.old_image;

    // ✅ If new image uploaded
    if (req.file) {

      const allowedTypes = ["image/jpeg", "image/png", "image/webp"];

      if (!allowedTypes.includes(req.file.mimetype)) {
        req.session.flash = {
          type: "error",
          message: "Only JPG, PNG, WEBP allowed"
        };
        return res.redirect(`/admin/ecommerce/categories/edit/${id}`);
      }

      // 👉 Upload new image
      const uploadResult = await uploadToCloudinary(
        req.file.buffer,
        "ecommerce/categories"
      );

      image = uploadResult.secure_url;

      // 👉 Delete old image from Cloudinary
      if (req.body.old_image) {
        await deleteFromCloudinary(req.body.old_image);
      }
    }

    // ✅ Update DB
    await Category.update(id, {
      name,
      slug,
      image,
      status
    });

    req.session.flash = {
      type: "success",
      message: "Category updated successfully"
    };

    res.redirect('/admin/ecommerce/categories');

  } catch (err) {
    console.error(err);
    res.send("Error updating category");
  }
};
 

// 👉 Delete
export const deleteCategory = async (req, res) => {
  try {
    const id = req.params.id;

    await Category.delete(id);

    res.redirect('/admin/ecommerce/categories');
  } catch (err) {
    console.error(err);
    res.send("Error deleting category");
  }
};

// export const managesubcategory = async (req, res) => {
//   try {
//     const subcategories = await Subcategory.getAll();

//     res.render('admin/ecommerce/manage-subcategory', {
//       subcategories
//     });

//   } catch (err) {
//     console.error(err);
//     res.send('Error loading subcategories');
//   }
// };
 export const managesubcategory = async (req, res) => {
  try {
    const page = parseInt(req.query.page) || 1;
    const limit = 5; // items per page
    const offset = (page - 1) * limit;

    const category_id = req.query.category_id || '';

    // 🔹 WHERE condition
    let where = '';
    let params = [];

    if (category_id) {
      where = 'WHERE s.category_id = ?';
      params.push(category_id);
    }

    // 🔹 TOTAL COUNT
    const [countResult] = await db.query(
      `SELECT COUNT(*) as total FROM product_subcategories s ${where}`,
      params
    );

    const total = countResult[0].total;
    const totalPages = Math.ceil(total / limit);

    // 🔹 FETCH DATA
    const [rows] = await db.query(`
      SELECT 
        s.*, 
        c.name AS category_name
      FROM product_subcategories s
      LEFT JOIN product_categories c ON c.id = s.category_id
      ${where}
      ORDER BY s.id DESC
      LIMIT ? OFFSET ?
    `, [...params, limit, offset]);

    // 🔹 GET ALL CATEGORIES (for dropdown)
    const [categories] = await db.query(`SELECT * FROM product_categories WHERE status='1'`);

    res.render('admin/ecommerce/manage-subcategory', {
      subcategories: rows,
      categories,
      currentPage: page,
      totalPages,
      selectedCategory: category_id,
      activePage: 'categories'
    });

  } catch (err) {
    console.error(err);
    res.send('Error loading subcategories');
  }
};
 export const subcategory_create = async (req, res) => {
      const [categories] = await db.query(`SELECT * FROM product_categories WHERE status='1'`);
      res.render('admin/ecommerce/subcategroy-add-edit', {
        sub: null,
        categories,
        activePage: 'categories'
      });
    };
  export const subcategory_edit = async (req, res) => {
      const id = req.params.id;
      const sub = await Subcategory.getById(id);
      const [categories] = await db.query(`SELECT * FROM product_categories WHERE status='1'`);
      res.render('admin/ecommerce/subcategroy-add-edit', {
        sub,
        categories,
        activePage: 'categories'
      });
    };
 export const subcategories_save = async (req, res) => {
  try {
    const { id, category_id, name, slug, status, old_image } = req.body;

    let image = old_image || null;

    // 🔥 Upload to Cloudinary (if new file)
    if (req.file) {
      const uploadResult = await uploadToCloudinary(
        req.file.buffer,
        "ecommerce/subcategories" // ✅ correct folder
      );

      image = uploadResult.secure_url; // Cloudinary URL
    }

    // 🔥 UPDATE
    if (id) {
      await Subcategory.update(id, {
        category_id,
        name,
        slug,
        image,
        status
      });
    } 
    // 🔥 INSERT
    else {
      await Subcategory.create({
        category_id,
        name,
        slug,
        image,
        status
      });
    }

    res.redirect('/admin/ecommerce/sub-categories');

  } catch (err) {
    console.error(err);
    res.send('Error saving data');
  }
};

