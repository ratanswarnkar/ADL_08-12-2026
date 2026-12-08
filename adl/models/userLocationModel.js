import pool from "../config/db.js";
const saveLocationLog = async (user_id, location) => {
  const sql = `
    INSERT INTO user_location_logs 
    (user_id, ip, network, city, region, region_code, country_code, country_calling_code, country_id, latitude, longitude, timezone, utc_offset, postal)
    VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `;
  const params = [
    user_id,
    location.ip || null,
    location.network || null,
    location.city || null,
    location.region || null,
    location.region_code || null,
    location.country_code || null,
    location.country_calling_code || null,
    location.country_id || null,
    location.latitude || null,
    location.longitude || null,
    location.timezone || null,
    location.utc_offset || null,
    location.postal || null
  ];

  await pool.query(sql, params);
};

export const storeUserLocation = async (user_id, locationData) => {
  try {
    if (locationData) {
      await saveLocationLog(user_id, locationData);
    }
  } catch (err) {
    console.log("Location store error:", err.message);
  }
};

 export const getLocationLogs = async (user_id) => {
  const [rows] = await pool.query(
    "SELECT * FROM user_location_logs WHERE user_id = ? ORDER BY id ASC",
    [user_id]
  );
   return rows.length > 0 ? rows[0] : null;
};
