import * as orderModel from '../../../models/ecommerce/orderModel.js';

export const placeOrder = async (req, res) => {
  try {
    const { userId, addressId, paymentMethod } = req.body;

    if (!userId || !addressId) {
      return res.status(400).json({
        success: false,
        message: "userId and addressId required"
      });
    }

    const result = await orderModel.placeOrder({
      userId,
      addressId,
      paymentMethod
    });

    res.json({
      success: true,
      message: "Order placed successfully",
      data: result
    });

  } catch (error) {
    console.error(error);

    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};
export const getOrderList = async (req, res) => {
  try {
    const { userId } = req.params;
    const { page = 1, limit = 10 } = req.query;

    const { orders, total } = await orderModel.getOrderList({
      userId,
      page,
      limit
    });

    res.json({
      success: true,
      data: {
        orders,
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
export const getOrderDetails = async (req, res) => {
  try {
    const { orderId } = req.params;
    const { userId } = req.query;

    const data = await orderModel.getOrderDetails(orderId, userId);

    res.json({
      success: true,
      data
    });

  } catch (error) {
    console.error(error);

    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};