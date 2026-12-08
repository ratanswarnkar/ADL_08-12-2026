import * as categoryModel from '../../../models/ecommerce/categoryModel.js';
import { appConfigModel } from "../../../models/appConfigModel.js";

// 🔹 Get All Categories
export const getAllCommonData = async (req, res) => {
  try {
    const category = await categoryModel.getAllCategories();
     const subcategory = await categoryModel.getSubcategories();
      const getEcommerceBanner= await appConfigModel.getEcommeceBanner();

    res.json({
      success: true,
      category,subcategory,getEcommerceBanner
    });

  } catch (error) {
    res.status(500).json({ success: false, message: "Server Error" });
  }
};

// 🔹 Get Categories with Subcategories (Nested Format)
export const getCategoriesWithSubcategories = async (req, res) => {
  try {
    const rows = await categoryModel.getCategoriesWithSubcategories();

    const result = [];

    rows.forEach(row => {
      let category = result.find(c => c.id === row.category_id);

      if (!category) {
        category = {
          id: row.category_id,
          name: row.category_name,
          slug: row.category_slug,
          image: row.category_image,
          subcategories: []
        };
        result.push(category);
      }

      if (row.subcategory_id) {
        category.subcategories.push({
          id: row.subcategory_id,
          name: row.subcategory_name,
          slug: row.subcategory_slug,
          image: row.subcategory_image
        });
      }
    });

    res.json({
      success: true,
      data: result
    });

  } catch (error) {
    res.status(500).json({ success: false, message: "Server Error" });
  }
};

// 🔹 Get Subcategories by Category
export const getSubcategoriesByCategory = async (req, res) => {
  try {
    const { categoryId } = req.params;

    const data = await categoryModel.getSubcategoriesByCategory(categoryId);

    res.json({
      success: true,
      data
    });

  } catch (error) {
    res.status(500).json({ success: false, message: "Server Error" });
  }
};