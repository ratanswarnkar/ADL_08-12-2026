import * as liveModel from "../../../models/livestreame/liveModel.js";

export const startLive = async (req, res) => {
  try {
    const { userId } = req.body;

    const channelName = `live_${userId}_${Date.now()}`;
    const liveId = await liveModel.createLive(userId, channelName);

    res.json({
      status: 200,
      liveId,
      channelName
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

export const endLive = async (req, res) => {
  try {
    const { liveId } = req.body;

    await liveModel.endLive(liveId);

    res.json({
      status: 200,
      message: "Live ended"
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};