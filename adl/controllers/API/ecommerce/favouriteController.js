import * as favModel from '../../../models/ecommerce/favouriteModel.js';

export const toggleFavourite = async (req, res) => {
  try {
    const { userId, productId } = req.body;

    if (!userId || !productId) {
      return res.status(400).json({
        success: false,
        message: "userId and productId required"
      });
    }

    const result = await favModel.toggleFavourite({ userId, productId });

    res.json({
      success: true,
      message: result.message,
      isFavourite: result.isFavourite
    });

  } catch (error) {
    console.error(error);
    res.status(500).json({
      success: false,
      message: "Server Error"
    });
  }
};
export const getFavourites = async (req, res) => {
  try {
    const { userId } = req.params;
    const { page = 1, limit = 10 } = req.query;

    if (!userId) {
      return res.status(400).json({
        success: false,
        message: "userId required"
      });
    }

    const { favourites, total } = await favModel.getFavourites({
      userId,
      page,
      limit
    });

    res.json({
      success: true,
      data: {
        favourites,
        pagination: {
          page: parseInt(page),
          limit: parseInt(limit),
          total
        }
      }
    });

  } catch (error) {
    console.error(error);
    res.status(500).json({
      success: false,
      message: "Server Error"
    });
  }
};