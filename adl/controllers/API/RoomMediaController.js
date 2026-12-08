import { RoomMediaModel } from "../../models/RoomMediaModel.js";

export const RoomMediaController = {

  async getMediaState(req, res) {
    const { roomId } = req.params;
    const media = await RoomMediaModel.getByRoomId(roomId);
    if (!media) {
      return res.status(404).json({ success: false });
    }
    return res.json({
      success: true,
      data: media
    });
  },

  async createRoom(req, res) {
    const { room_id, media_type, media_url, host_user_id } = req.body;
    await RoomMediaModel.createRoomMedia({
      room_id,
      media_type,
      media_url,
      host_user_id
    });
    return res.json({ success: true });
  }
};
