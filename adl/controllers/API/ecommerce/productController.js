import * as productModel from '../../../models/ecommerce/productModel.js';
import db from '../../../config/db.js';

export const createProduct = async (req, res) => {
  try {
    const data = req.body;

    // 🔥 Validation
    if (!data.name || !data.categoryId || !data.subcategoryId) {
      return res.status(400).json({
        success: false,
        message: "Required fields missing"
      });
    }

    // 🔥 Validate Subcategory belongs to Category
    const [check] = await db.query(
      `SELECT id FROM product_subcategories 
       WHERE id = ? AND category_id = ?`,
      [data.subcategoryId, data.categoryId]
    );

    if (check.length === 0) {
      return res.status(400).json({
        success: false,
        message: "Invalid category/subcategory"
      });
    }

    const result = await productModel.createProduct(data);

    res.status(201).json({
      success: true,
      message: "Product created successfully",
      productId: result.productId
    });

  } catch (error) {
    console.error(error);
    res.status(500).json({
      success: false,
      message: "Server Error"
    });
  }
};
export const getProductListing = async (req, res) => {
  try {
    const { categoryId, subcategoryId, search, page, limit } = req.query;

    // 🔹 Top Rated
    const topRated = await productModel.getTopRatedProducts();

    // 🔹 Top Selling
    const topSelling = await productModel.getTopSellingProducts();

    // 🔹 Extract IDs
    const excludeIds = [
      ...topRated.map(p => p.id),
      ...topSelling.map(p => p.id)
    ];

    // 🔹 Remaining Products
    const { products, total } = await productModel.getProducts({
      categoryId,
      subcategoryId,
      search,
      page,
      limit,
      excludeIds
    });

    res.json({
      success: true,
      data: {
        topRated,
        topSelling,
        products,
        pagination: {
          page: parseInt(page) || 1,
          limit: parseInt(limit) || 10,
          total
        }
      }
    });

  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false });
  }
};

export const getProductDetails = async (req, res) => {
  try {
    const { productId } = req.params;
    const userId = req.query.userId || null;

    const product = await productModel.getProductDetails(productId,userId);

    if (!product) {
      return res.status(404).json({
        success: false,
        message: "Product not found"
      });
    }

    res.json({
      success: true,
      data: product
    });

  } catch (error) {
    console.error(error);
    res.status(500).json({
      success: false,
      message: "Server Error"
    });
  }
};