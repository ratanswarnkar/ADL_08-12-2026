import { RoomFollowerModel } from "../../models/RoomFollowerModel.js";
import { getUserRecentRoomHistory} from "../../models/roomHistoryModel.js";
import { RoomService } from "../../models/roomModel.js";
export const RoomFollowerController = {

  async follow(req, res) {
    try {
      const { room_id, user_id } = req.body;

      if (!room_id || !user_id) {
        return res.status(400).json({
          status: false,
          message: "room_id and user_id are required"
        });
      }

      await RoomFollowerModel.followRoom(room_id, user_id);

      res.json({
        status: true,
        message: "Room followed successfully"
      });

    } catch (err) {
      res.status(500).json({ status: false, message: err.message });
    }
  },

  async unfollow(req, res) {
    try {
      const { room_id, user_id } = req.body;

      await RoomFollowerModel.unfollowRoom(room_id, user_id);

      res.json({
        status: true,
        message: "Room unfollowed successfully"
      });

    } catch (err) {
      res.status(500).json({ status: false, message: err.message });
    }
  },

  async getFollowers(req, res) {
    try {
      const { room_id } = req.params;

      const followers = await RoomFollowerModel.getRoomFollowers(room_id);

      res.json({
        status: true,
        count: followers.length,
        data: followers
      });

    } catch (err) {
      res.status(500).json({ status: false, message: err.message });
    }
  },

  async getFollowedRooms(req, res) {
    try {
      const { user_id } = req.params;
      const rooms = await RoomFollowerModel.getUserFollowedRooms(user_id);
      const getRecently=await getUserRecentRoomHistory(user_id);
       const roomss = await RoomService.getSingleRoomServiceByHostid(user_id);

      res.json({
        status: true,
        count: rooms.length,
        followUs: rooms,
        recently: getRecently,
        manageRoom:roomss
        
      });

    } catch (err) {
      res.status(500).json({ status: false, message: err.message });
    }
  }

};
