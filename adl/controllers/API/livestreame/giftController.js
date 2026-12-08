import * as giftModel from "../../../models/livestreame/giftModel.js";
import * as liveModel from "../../../models/livestreame/liveModel.js";
import * as userModel from "../../../models/usersModel.js";
import * as agencyModel from "../../../models/agencyModel.js";

export const sendGift = async (req, res) => {
  try {
    const { liveId, senderId, giftId } = req.body;
    const user = await userModel.getUserById(senderId);
    if (!user) {
      return res.status(400).json({ error: "Invalid user" });
    }
    const live = await liveModel.getLiveById(liveId);
    if (!live || live.is_live !== 1) {
      return res.status(400).json({ error: "Live not active" });
    }

    const receiverId = live.host_id;
    const gift = await giftModel.getGiftById(giftId);
    if (!gift) {
      return res.status(400).json({ error: "Invalid gift" });
    }

    const amount = gift.coin_value;
    const balance = await giftModel.getUserBalance(senderId);
    if (balance < amount) {
      return res.status(400).json({ error: "Insufficient balance" });
    }
    const hostAmount = Math.floor(amount * 0.5);
    const platformAmount = amount - hostAmount;
    const deducted = await giftModel.safeDeductCoins(senderId, amount);
    if (!deducted) {
      return res.status(400).json({ error: "Balance update failed" });
    }
    const agency = await agencyModel.getAgencyByUser(receiverId);
    let agencyShare = 0;
    let hostFinalAmount = hostAmount;
    const today = new Date().toISOString().slice(0, 10);
    if (agency) {
      const agencyPercent = agency.commission_percent;
      agencyShare = Math.floor(hostAmount * agencyPercent / 100);
      hostFinalAmount = hostAmount - agencyShare;
      await agencyModel.updateAgencyEarning(
        agency.id,
        today,
        agencyShare
      );
      await agencyModel.updateHostEarning({
        userId: receiverId,
        agencyId: agency.id,
        date: today,
        totalGift: amount,
        agencyShare,
        hostShare: hostFinalAmount
      });
    }
    await giftModel.addCoins(receiverId, hostFinalAmount);
    await giftModel.saveGiftTransaction({
      liveId,
      senderId,
      receiverId,
      giftId,
      amount,
      hostAmount,
      platformAmount,
      agencyShare
    });
    return res.json({
      status: 200,
      message: "Gift sent successfully",
      data: {
        liveId,
        senderId,
        receiverId,
        giftId,
        giftName: gift.name,
        amount,
        hostAmount,
        platformAmount,
        agencyShare,
        hostFinalAmount
      }
    });
  } catch (err) {
    return res.status(500).json({ error: err.message });
  }
};