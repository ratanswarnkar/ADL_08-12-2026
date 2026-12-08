import db from "../config/db.js";

export const toggleFollowService = async (user_id, follower_id) => {
  const [rows] = await db.query(
    `SELECT id FROM followers WHERE user_id = ? AND follower_id = ?`,
    [user_id, follower_id]
  );

  if (rows.length > 0) {
     await db.query(
      `DELETE FROM followers WHERE user_id = ? AND follower_id = ?`,
      [user_id, follower_id]
    );
    return { followed: false };
  }

  // follow
  await db.query(
    `INSERT INTO followers (user_id, follower_id) VALUES (?, ?)`,
    [user_id, follower_id]
  );

  return { followed: true };
};

export const getFollowersCount = async (user_id) => {
  const [[result]] = await db.query(
    `SELECT COUNT(*) AS count 
     FROM followers 
     WHERE follower_id = ?`,
    [user_id]
  );
  return result.count;
};

export const getProfileFollowingCount = async (user_id,following_id) => {
  const [[result]] = await db.query(
    `SELECT COUNT(*) AS count 
     FROM followers 
     WHERE user_id = ? AND follower_id= ?`,
    [following_id,user_id]
  );
  return result.count;
};
export const getFollowingCount = async (user_id) => {
  const [[result]] = await db.query(
    `SELECT COUNT(*) AS count 
     FROM followers 
     WHERE user_id = ?`,
    [user_id]
  );
  return result.count;
};
export const getFollowingWithNameService = async (user_id) => {
  const [rows] = await db.query(
    `SELECT 
        f.follower_id AS id,
        u.name,
         u.age,
        u.gender,
        u.username,
        u.avatar_url
     FROM followers f
     JOIN users u ON f.follower_id = u.id
     WHERE f.user_id = ?
     ORDER BY f.id DESC`,
    [user_id]
  );

  return rows;
};

export const getFollowersWithNameService = async (user_id) => {
  const [rows] = await db.query(
    `SELECT 
        f.follower_id AS id,
        u.name,
        u.age,
        u.gender,
        u.username,
        u.avatar_url
     FROM followers f
     JOIN users u ON f.user_id = u.id
     WHERE f.follower_id = ?
     ORDER BY f.id DESC`,
    [user_id]
  );

  return rows;
};


