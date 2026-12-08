import ShopModel from "../../models/shopModel.js";

export const purchaseItem = async (req, res) => {
  try {

    const userId = req.user.id;
    const { item_id } = req.body;

    const item = await ShopModel.getItemById(item_id);

    if (!item) {
      return res.json({ status:false, message:"Item not found" });
    }

    const purchased = await ShopModel.checkPurchased(userId,item_id);

    if (purchased) {
      return res.json({ status:false, message:"Item already purchased" });
    }

    const startDate = new Date();
    const expireDate = new Date();

    expireDate.setDate(expireDate.getDate() + item.validity);

    await ShopModel.purchaseItem({
      user_id:userId,
      item_id:item_id,
      start_date:startDate,
      expire_date:expireDate
    });

    res.json({
      status:true,
      message:"Item purchased successfully"
    });

  } catch (err) {

    console.error(err);

    res.json({
      status:false,
      message:"Purchase failed"
    });

  }
};
