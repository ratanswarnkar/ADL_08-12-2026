import * as reviewModel from '../../../models/ecommerce/productReviewModel.js';

export const addReview = async (req, res) => {
  try {
    const { productId, userId, rating, review } = req.body;

    if (!productId || !userId || !rating) {
      return res.status(400).json({
        success: false,
        message: "Required fields missing"
      });
    }

    if (rating < 1 || rating > 5) {
      return res.status(400).json({
        success: false,
        message: "Rating must be between 1 to 5"
      });
    }

    const result = await reviewModel.addOrUpdateReview({
      productId,
      userId,
      rating,
      review
    });

    res.json({
      success: true,
      message: result.message
    });

  } catch (error) {
    console.error(error);
    res.status(500).json({
      success: false,
      message: "Server Error"
    });
  }
};