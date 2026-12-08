import * as cartModel from '../../../models/ecommerce/cartModel.js';

export const addOrUpdateCart = async (req, res) => {
  try {
    const { userId, productId, variantId, quantity } = req.body;
    console.log(userId,productId,variantId,quantity,'get all details');

    if (!userId || !productId || !variantId || !quantity) {
      return res.status(400).json({
        success: false,
        message: "All fields required"
      });
    }
    const result = await cartModel.addOrUpdateCart({
      userId,
      productId,
      variantId,
      quantity
    });

    res.json({
      success: true,
      message: result.message
    });

  } catch (error) {
    console.error(error);
    res.status(500).json({
      success: false,
      message: error.message || "Server Error"
    });
  }
};
export const getCartDetails = async (req, res) => {
  try {
    const { userId } = req.params;

    const data = await cartModel.getCartDetails(userId);

    res.json({
      success: true,
      data
    });

  } catch (error) {
    console.error(error);
    res.status(500).json({
      success: false,
      message: "Server Error"
    });
  }
};