import { VipLevelService } from "../../models/LevelModel.js";
export const vipLevelPurchase = async (req, res) => {
  try {
    const { user_id, vip_level_id, amount } = req.body;

    if (!user_id || !vip_level_id || !amount) {
      return res.status(400).json({
        success: false,
        message: "user_id, vip_level_id and amount are required"
      });
    }
    const result = await VipLevelService.purchaseVipLevel({
      user_id,
      vip_level_id,
      amount
    });
    return res.status(200).json({
      success: true,
      message: "VIP level purchased successfully",
      data: result
    });
  } catch (error) {
    console.error("❌ vipLevelPurchase error:", error.message);

    return res.status(500).json({
      success: false,
      message: error.message || "Internal server error"
    });
  }
};
