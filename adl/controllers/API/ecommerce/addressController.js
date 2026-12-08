import * as addressModel from '../../../models/ecommerce/addressModel.js';

export const addOrUpdateAddress = async (req, res) => {
  try {
    const data = req.body;

    if (!data.userId || !data.name || !data.mobile || !data.address_line1) {
      return res.status(400).json({
        success: false,
        message: "Required fields missing"
      });
    }

    const result = await addressModel.addOrUpdateAddress(data);

    res.json({
      success: true,
      message: result.message,
      addressId: result.addressId || null
    });

  } catch (error) {
    console.error(error);
    res.status(500).json({
      success: false,
      message: "Server Error"
    });
  }
};
export const getAllAddresses = async (req, res) => {
  try {
    const { userId } = req.params;

    const data = await addressModel.getAllAddresses(userId);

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
export const deleteAddress = async (req, res) => {
  try {
    const { userId, addressId } = req.body;

    if (!userId || !addressId) {
      return res.status(400).json({
        success: false,
        message: "userId and addressId required"
      });
    }

    const result = await addressModel.deleteAddress(userId, addressId);

    res.json({
      success: true,
      message: result.message
    });

  } catch (error) {
    console.error(error);

    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};