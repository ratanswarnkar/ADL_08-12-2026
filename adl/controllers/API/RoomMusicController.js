import RoomMusicModel from "../../models/RoomMusicModel.js";
import { emitNewMusicById,emitDeleteMusicById } from "./roomController.js";

class RoomMusicController {
  static async addMusic(req, res) {
    try {
      const { room_id,title, media_url, media_type, status, time_duration } = req.body;

      if (!room_id || !title || !media_url || !media_type) {
        return res.status(400).json({
          status: false,
          message: "room_id, media_url and media_type are required"
        });
      }

      const data = await RoomMusicModel.create({
        room_id,
        title,
        media_url,
        media_type,
        status,
        time_duration
      });
      emitNewMusicById(req.io, data.id);
      return res.status(201).json({
        status: true,
        message: "Music added successfully",
        data
      });
    } catch (err) {
      return res.status(500).json({
        status: false,
        message: err.message
      });
    }
  }

  static async getMusicByRoom(req, res) {
    try {
      const { room_id } = req.params;

      if (!room_id) {
        return res.status(400).json({
          status: false,
          message: "room_id is required"
        });
      }

      const list = await RoomMusicModel.getByRoomId(room_id);

      return res.status(200).json({
        status: true,
        data: list
      });
    } catch (err) {
      return res.status(500).json({
        status: false,
        message: err.message
      });
    }
  }
  static async deleteMusic(req, res) {
      try {
        const { id } = req.params;
    
        if (!id) {
          return res.status(400).json({
            status: false,
            message: "music id is required"
          });
        }
    
        const deleted = await RoomMusicModel.deleteById(id);
         emitDeleteMusicById(req.io, id);
        if (!deleted) {
          return res.status(404).json({
            status: false,
            message: "Music not found"
          });
        }
    
        return res.status(200).json({
          status: true,
          message: "Music deleted successfully"
        });
      } catch (err) {
        return res.status(500).json({
          status: false,
          message: err.message
        });
      }
  }

  

}

export default RoomMusicController;
