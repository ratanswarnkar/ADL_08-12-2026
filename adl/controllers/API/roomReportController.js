import { getRoomReportType,insertRoomReports } from "../../models/RoomReportModel.js";

export const insertRoomReport = async (req, res) => {
  try {
    const { user_id, room_id, report_type, remarks } = req.body;

    if (!user_id || !room_id || !report_type) {
      return res.status(400).json({
        status: false,
        message: "user_id, room_id and report_type are required"
      });
    }
    await insertRoomReports({
      user_id,
      room_id,
      report_type,
      remarks
    });
    return res.status(200).json({
      status: true,
      message: "Room reported successfully"
    });

  } catch (err) {
    console.error("insertRoomReport error:", err);

    return res.status(500).json({
      status: false,
      message: "Something went wrong. Please try again later."
    });
  }
};