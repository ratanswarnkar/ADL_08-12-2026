import * as RoomModel from "../../models/admin/room.model.js";
import pool from "../../config/db.js";

/* ======================
   ROOMS LIST PAGE
====================== */
export const roomsListPage = async (req, res) => {
  try {

    const limit = Number(req.query.limit) || 10;
    const page = Math.max(Number(req.query.page) || 1, 1);
    const offset = (page - 1) * limit;

    const {
      search = "",
      room_code = "",
      title = "",
      status = ""
    } = req.query;

    let where = "WHERE r.is_deleted != 2";
    const params = [];

    // ✅ OLD SEARCH (unchanged)
    if (search && search.trim() !== "") {
      where += " AND (r.title LIKE ? OR r.room_code LIKE ?)";
      params.push(`%${search.trim()}%`, `%${search.trim()}%`);
    }

    // ✅ NEW: Room Code filter
    if (room_code && room_code.trim() !== "") {
      where += " AND r.room_code LIKE ?";
      params.push(`%${room_code.trim()}%`);
    }

    // ✅ NEW: Title filter
    if (title && title.trim() !== "") {
      where += " AND r.title LIKE ?";
      params.push(`%${title.trim()}%`);
    }

    // ✅ STATUS
    if (status && status !== "") {
      where += " AND r.status = ?";
      params.push(status);
    }

    // 🔍 Debug (optional)
    console.log("QUERY:", req.query);
    console.log("WHERE:", where);
    console.log("PARAMS:", params);

    /* =========================
       TOTAL COUNT
    ========================= */

    const [[{ total }]] = await pool.query(
      `
      SELECT COUNT(*) AS total
      FROM rooms r
      ${where}
      `,
      params
    );

    /* =========================
       ROOM LIST
    ========================= */

    const [rooms] = await pool.query(
      `
      SELECT
        r.*,
        rt.name AS room_type_name,
        u.name AS host_name,
        u.email AS host_email,
        t.name AS theme_name,
        t.image AS theme_image

      FROM rooms r

      LEFT JOIN roomType rt
        ON rt.id = r.roomType

      LEFT JOIN users u
        ON u.id = r.host_id

      LEFT JOIN roomTheme t
        ON t.id = r.themeId

      ${where}

      ORDER BY r.created_at DESC
      LIMIT ? OFFSET ?
      `,
      [...params, limit, offset]
    );

    /* =========================
       ROOM TYPES
    ========================= */

    const [roomTypes] = await pool.query(`
      SELECT id, name
      FROM roomType
      WHERE status = 1
      ORDER BY name
    `);

    /* =========================
       ROOM THEMES
    ========================= */

    const [roomThemes] = await pool.query(`
      SELECT id, name, image
      FROM roomTheme
      WHERE status = 1
      ORDER BY name
    `);

    /* =========================
       RESPONSE
    ========================= */

    res.render("admin/rooms/rooms_list", {
      pageTitle: "Rooms | LOCA Admin",
      rooms,
      roomTypes,
      roomThemes,
      query: req.query,
      pagination: {
        page,
        limit,
        total
      }
    });

  } catch (err) {

    console.error("roomsListPage error:", err);
    res.status(500).render("errors/500");

  }
};

/* ======================
   PAGINATION PARAMS
====================== */
const getOptions = (req) => ({
  page: Math.max(Number(req.query.page) || 1, 1),
  limit: Math.min(Number(req.query.limit) || 20, 100),
  search: req.query.search || "",
  searchType: req.query.searchType || "contains"
});

/* ======================
   MEMBERS
====================== */
export const membersAjax = async (req, res) => {
  try {
    const result = await RoomModel.getRoomMembers(
      req.params.id,
      getOptions(req)
    );

    res.status(200).json({ success: true, ...result });

  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, data: [], meta: {} });
  }
};

/* ======================
   MESSAGES
====================== */
export const messagesAjax = async (req, res) => {
  try {
    const result = await RoomModel.getRoomMessages(
      req.params.id,
      getOptions(req)
    );

    res.status(200).json({ success: true, ...result });

  } catch (err) {
    console.error(err);
    res.status(500).json({ success: false, data: [], meta: {} });
  }
};

/* ======================
   MEDIA
====================== */
export const mediaAjax = async (req, res) => {
  try {
    const result = await RoomModel.getRoomMedia(
      req.params.id,
      getOptions(req)
    );

    res.status(200).json({ success: true, ...result });

  } catch (err) {
    res.status(500).json({ success: false });
  }
};

/* ======================
   MUSIC
====================== */
export const musicAjax = async (req, res) => {
  try {
    const result = await RoomModel.getRoomMusic(
      req.params.id,
      getOptions(req)
    );

    res.status(200).json({ success: true, ...result });

  } catch (err) {
    res.status(500).json({ success: false });
  }
};

/* ======================
   ACTIONS
====================== */
export const actionsAjax = async (req, res) => {
  try {
    const result = await RoomModel.getRoomActions(
      req.params.id,
      getOptions(req)
    );

    res.status(200).json({ success: true, ...result });

  } catch (err) {
    res.status(500).json({ success: false });
  }
};

/* ======================
   REPORTS
====================== */
export const reportsAjax = async (req, res) => {
  try {
    const result = await RoomModel.getRoomReports(
      req.params.id,
      getOptions(req)
    );

    res.status(200).json({ success: true, ...result });

  } catch (err) {
    res.status(500).json({ success: false });
  }
};

export const roomsViewPage = async (req, res) => {
  try {
    const roomId = req.params.id;

    const [rows] = await pool.query(`
      SELECT
        r.id,
        r.room_code,
        r.title,
        r.host_id,
        r.roomTopicId,
        r.language,
        r.max_users,
        r.is_queue_mode,
        r.is_grp_chat_allowed,
        r.status,
        r.created_at,
        r.updated_at,
        rt.name AS room_type,
        th.name AS theme_name
      FROM rooms r
      LEFT JOIN roomType rt ON rt.id = r.roomType
      LEFT JOIN roomTheme th ON th.id = r.themeId
      WHERE r.id = ?
      LIMIT 1
    `, [roomId]);

    if (!rows.length) {
      return res.status(404).render("errors/404");
    }

    res.render("admin/rooms/rooms_view", {
      room: rows[0],
      pageTitle: `Room: ${rows[0].title}`
    });

  } catch (err) {
    console.error("roomsViewPage error:", err);
    res.status(500).render("errors/500");
  }
};

/* ======================
   ROOMS LIST AJAX
====================== */
export const roomsListAjax = async (req, res) => {
  try {
    const [rows] = await pool.query(`
      SELECT
        r.id,
        r.room_code,
        r.title,
        r.host_id,
        r.status,
        r.created_at,
        rt.name AS room_type
      FROM rooms r
      LEFT JOIN roomType rt ON rt.id = r.roomType
      ORDER BY r.created_at DESC
    `);

    res.json({
      success: true,
      data: rows
    });

  } catch (err) {
    console.error("roomsListAjax error:", err);
    res.status(500).json({ success: false, data: [] });
  }
};
export const changeRoomStatus = async (req,res)=>{
  try{

    const roomId = req.params.id;
    const {status} = req.body;

    await pool.query(
      "UPDATE rooms SET status=? WHERE id=?",
      [status,roomId]
    );

    res.json({success:true});

  }catch(err){
    console.log(err);
    res.json({success:false});
  }

};
export const updateRoom = async (req, res) => {
  try {
    const {
      room_id,
      title,
      description,
      roomType,
      themeId,
      status,
      password,
      roomcode
    } = req.body;

    let coverImage = null;

    /* COVER IMAGE UPLOAD */

    if (req.files?.cover?.length) {

      const result = await uploadToCloudinary(
        req.files.cover[0].buffer,
        "loca/rooms/covers"
      );

      coverImage = result.secure_url;

    }

    /* UPDATE ROOM */

    await RoomModel.updateRoom({

      id: room_id,
      title,
      description,
      roomType,
      themeId,
      status,
      password,
      roomcode,
      coverImage

    });

    res.json({
      success: true,
      message: "Room updated successfully"
    });

  } catch (err) {

    console.error("updateRoom error:", err);

    res.json({
      success: false,
      message: "Update failed"
    });

  }

};
export const deleteRoom = async (req, res) => {

  try {

    const roomId = req.params.id;
    const { delete_type } = req.body;

    if (delete_type === "temporary") {

      await RoomModel.temporaryDeleteRoom(roomId);

    }

    if (delete_type === "permanent") {

      await RoomModel.permanentDeleteRoom(roomId);

    }

    res.json({ success: true });

  } catch (err) {

    console.error(err);

    res.json({
      success: false,
      message: "Delete failed"
    });

  }

};
export const restoreRoom = async (req,res) => {
  try {

    const roomId = req.params.id;

    await pool.query(
      `UPDATE rooms
       SET is_deleted = 0
       WHERE id = ?`,
      [roomId]
    );

    res.json({ success:true });

  } catch(err){

    console.error(err);

    res.json({ success:false });

  }

};

// your mysql connection

export const checkRoomCode = async (req, res) => {
  try {
    const { roomcode, room_id } = req.query;

    // validation
    if (!roomcode) {
      return res.status(400).json({
        exists: false,
        message: "Room code is required"
      });
    }

    // query (ignore current room while editing)
    const [rows] = await pool.query(
      `SELECT id FROM rooms WHERE room_code = ? AND id != ? LIMIT 1`,
      [roomcode, room_id || 0]
    );

    if (rows.length > 0) {
      return res.json({
        exists: true,
        message: "Room code already exists"
      });
    }

    return res.json({
      exists: false,
      message: "Room code available"
    });

  } catch (error) {
    console.error("Check Room Code Error:", error);

    return res.status(500).json({
      exists: false,
      message: "Server error"
    });
  }
};
