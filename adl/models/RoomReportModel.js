import pool from "../config/db.js";
export const getRoomReportType = async (package_id) => {
  const [rows] = await pool.query(
    `SELECT * FROM room_report_type WHERE status = 1`,
    [package_id]
  );
  return rows;
};
export const insertRoomReports = async ({
  user_id,
  room_id,
  report_type,
  remarks
}) => {
  const [result] = await pool.query(
    `INSERT INTO room_report 
     (user_id, room_id, report_type, remark, created)
     VALUES (?, ?, ?, ?, NOW())`,
    [
      user_id,
      room_id,
      report_type,
      remarks || null
    ]
  );

  return {
    id: result.insertId,
    user_id,
    room_id,
    report_type,
    remarks
  };
};