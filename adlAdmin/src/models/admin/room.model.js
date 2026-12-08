import pool from "../../config/db.js";

/* ===============================
   COMMON PAGINATION HELPER
================================ */
const paginate = async ({
  table,
  where = "1=1",   // 👈 no WHERE keyword
  params = [],
  page = 1,
  limit = 20,
  orderBy = "created_at",
  orderDir = "DESC",
  columns = "*"
}) => {

  const offset = (page - 1) * limit;

  // ✅ total
  const [[{ total }]] = await pool.query(
    `SELECT COUNT(*) AS total FROM ${table} WHERE ${where}`,
    params
  );

  // ✅ data
  const [rows] = await pool.query(
    `
    SELECT ${columns}
    FROM ${table}
    WHERE ${where}
    ORDER BY ${orderBy} ${orderDir}
    LIMIT ? OFFSET ?
    `,
    [...params, limit, offset]
  );

  return {
    data: rows,
    meta: {
      page,
      limit,
      totalRecords: total,
      totalPages: Math.ceil(total / limit)
    }
  };
};

/* ===============================
   SEARCH CONDITION BUILDER
================================ */
const buildSearchCondition = ({ field, value, type }) => {
  if (!value) return { sql: "", params: [] };

  switch (type) {
    case "equals":
      return { sql: `AND ${field} = ?`, params: [value] };

    case "starts":
      return { sql: `AND ${field} LIKE ?`, params: [`${value}%`] };

    case "contains":
    default:
      return { sql: `AND ${field} LIKE ?`, params: [`%${value}%`] };
  }
};

/* ===============================
   ROOM MEMBERS
================================ */
export const getRoomMembers = async (roomId, options) => {
  const { page, limit, search, searchType } = options;

  const searchCond = buildSearchCondition({
    field: "user_id",
    value: search,
    type: searchType
  });

  return paginate({
    table: "room_members",
    where: `room_id = ? ${searchCond.sql}`,
    params: [roomId, ...searchCond.params],
    page,
    limit,
    orderBy: "joined_at"
  });
};

/* ===============================
   ROOM MESSAGES
================================ */
export const getRoomMessages = async (roomId, options) => {
  const { page, limit, search, searchType } = options;

  const searchCond = buildSearchCondition({
    field: "message",
    value: search,
    type: searchType
  });

  return paginate({
    table: "room_messages",
    where: `room_id = ? ${searchCond.sql}`,
    params: [roomId, ...searchCond.params],
    page,
    limit,
    orderBy: "created_at"
  });
};

/* ===============================
   ROOM MEDIA
================================ */
export const getRoomMedia = async (roomId, options) => {
  const { page, limit } = options;

  return paginate({
    table: "room_media",
    where: "room_id = ?",
    params: [roomId],
    page,
    limit,
    orderBy: "updated_at"
  });
};

/* ===============================
   ROOM MUSIC
================================ */
export const getRoomMusic = async (roomId, options) => {
  const { page, limit } = options;

  return paginate({
    table: "room_music",
    where: "room_id = ?",
    params: [roomId],
    page,
    limit,
    orderBy: "created_at"
  });
};

/* ===============================
   ROOM ACTIONS
================================ */
export const getRoomActions = async (roomId, options) => {
  const { page, limit } = options;

  return paginate({
    table: "room_actions",
    where: "room_id = ?",
    params: [roomId],
    page,
    limit,
    orderBy: "created_at"
  });
};

/* ===============================
   ROOM REPORTS
================================ */
export const getRoomReports = async (roomId, options) => {
  const { page, limit } = options;

  return paginate({
    table: "room_reports",
    where: "room_id = ?",
    params: [roomId],
    page,
    limit,
    orderBy: "created_at"
  });
};

 export const  updateRoom  = async (data)=>{

    const {
      id,
      title,
      description,
      roomType,
      themeId,
      status,
      password,
      roomcode,
      coverImage
    } = data;

    let query = `
      UPDATE rooms
      SET
        title = ?,room_code= ?,
        room_description = ?,
        roomType = ?,
        themeId = ?,
        status = ?,
        room_password = ?
    `;

    const params = [
      title,
      roomcode,
      description,
      roomType,
      themeId,
      status,
      password
    ];

    if (coverImage) {
      query += `, room_avtar_img = ?`;
      params.push(coverImage);
    }

    query += ` WHERE id = ?`;
    params.push(id);

    await pool.query(query, params);

  };


export const temporaryDeleteRoom = async (roomId) => {

  await pool.query(
    `
    UPDATE rooms
    SET is_deleted = 1
    WHERE id = ?
    `,
    [roomId]
  );

};



/* PERMANENT DELETE */

export const permanentDeleteRoom = async (roomId) => {

  await pool.query(
    `
    UPDATE rooms
    SET is_deleted = 2
    WHERE id = ?
    `,
    [roomId]
  );

};

