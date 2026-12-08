import RoomRewardModel from "../../models/roomRewardModel.js";

class RoomRewardController {

  static async checkRoomMilestone(req, res) {
    const { room_id } = req.params;

    try {

      const total = await RoomRewardModel.getTodayRoomTotal(room_id);

      if (total <= 2000000) {
        return res.json({
          status: true,
          message: "Milestone not reached",
          total
        });
      }

      const alreadyGiven =
        await RoomRewardModel.isBonusGiven(room_id);

      if (alreadyGiven) {
        return res.json({
          status: true,
          message: "Bonus already given"
        });
      }

      const extra = total - 2000000;
      const bonus = Math.floor(extra * 0.35);

      const host =
        await RoomRewardModel.getRoomHost(room_id);

      if (!host) {
        return res.status(404).json({
          status: false,
          message: "Room not found"
        });
      }

      await RoomRewardModel.creditHostWallet(
        host.host_id,
        bonus
      );

      await RoomRewardModel.insertReward(
        room_id,
        total,
        bonus
      );

      return res.json({
        status: true,
        message: "Bonus credited successfully",
        bonus
      });

    } catch (err) {
      console.error("Milestone error:", err);
      return res.status(500).json({
        status: false,
        message: "Server error"
      });
    }
  }
  static async getRoomRewardHistory(req, res) {
  const { host_id } = req.params;

  try {

    const history =
      await RoomRewardModel.getRewardHistoryByHost(host_id);

    return res.json({
      status: true,
      total_records: history.length,
      data: history
    });

  } catch (err) {
    console.error("Reward history error:", err);
    return res.status(500).json({
      status: false,
      message: "Server error"
    });
  }
}
}

export default RoomRewardController;