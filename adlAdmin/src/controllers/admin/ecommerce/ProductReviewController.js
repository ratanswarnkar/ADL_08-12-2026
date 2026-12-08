import * as reviewModel from "../../../models/admin/ecommerce/ProductReviewModel.js";

export const getReviews = async (req, res) => {
  try {
    const page = Number(req.query.page) || 1;
    const limit = Number(req.query.limit) || 10;
    const offset = (page - 1) * limit;
    const search = req.query.search || "";
    const result = await reviewModel.getAllReviews({ search, limit, offset });
    res.render("admin/reviews", {
      reviews: result.rows,
      search,
      pagination: {
        page,
        limit
    },
      activePage: 'reviews'
    });

  } catch (err) {
    res.status(500).send(err.message);
  }
};