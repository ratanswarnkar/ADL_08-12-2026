import db from "../config/db.js";
import { boolToInt,intToBool } from "../helpers/boolToInt.js";
import { getUserById } from "../models/usersModel.js";

export const createPostService = async (body) => {
  const {
      user_id,
    description,
    location,
    visibility,
    is_comment_enabled,
    is_liked_count_visible,
    images = [],
    tags = []
  } = body;

  // Start transaction
  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();

    // 1️⃣ INSERT POST
    const [postResult] = await conn.query(
      `INSERT INTO posts 
        (user_id, description, visibity,location, is_comment_enabled, is_liked_count_visible)
       VALUES (?, ?,?, ?, ?, ?)`,
      [
        user_id,
        description || null,
        visibility || null,
        location || null,
        boolToInt(is_comment_enabled ?? 1),
        boolToInt(is_liked_count_visible ?? 1)
      ]
    );

    const post_id = postResult.insertId;

    // 2️⃣ INSERT MULTIPLE IMAGES
    if (images.length > 0) {
      for (let i = 0; i < images.length; i++) {
        const img = images[i];
        await conn.query(
          `INSERT INTO post_images (post_id, media_url, media_type, thumbnail_url, position)
           VALUES (?, ?, ?, ?, ?)`,
          [
            post_id,
            img.media_url,
            img.media_type || "image",
            img.thumbnail_url || null,
            i + 1
          ]
        );
      }
    }

    // 3️⃣ INSERT TAGS
    for (const tagName of tags) {
      // Check if tag exists
      let [tag] = await conn.query(
        "SELECT id FROM tags WHERE name = ?",
        [tagName]
      );

      let tag_id;

      if (tag.length === 0) {
        // Insert new tag
        const [tagInsert] = await conn.query(
          "INSERT INTO tags (name) VALUES (?)",
          [tagName]
        );
        tag_id = tagInsert.insertId;
      } else {
        tag_id = tag[0].id;
      }

      // Insert mapping
      await conn.query(
        "INSERT INTO post_tags (post_id, tag_id) VALUES (?, ?)",
        [post_id, tag_id]
      );
    }

    await conn.commit();

    return { post_id };

  } catch (err) {
    await conn.rollback();
    throw err;
  } finally {
    conn.release();
  }
};

export const getPostsByUserService = async (user_id) => {
  const [posts] = await db.query(
    `SELECT p.*
     FROM posts p
     WHERE p.user_id = ?
     ORDER BY p.id DESC`,
    [user_id]
  );
  for (const post of posts) {
    const [images] = await db.query(
      `SELECT id, media_url, media_type, thumbnail_url, position 
       FROM post_images 
       WHERE post_id = ? 
       ORDER BY position ASC`,
      [post.id]
    );
    const [tags] = await db.query(
      `SELECT t.name
       FROM post_tags pt
       JOIN tags t ON pt.tag_id = t.id
       WHERE pt.post_id = ?`,
      [post.id]
    );
    const [comments] = await db.query(
      `SELECT 
            c.id,
            c.user_id,
            c.comment,
            c.created_at,
            u.name AS user_name,
            u.avatar_url AS user_profile
       FROM comments c
       LEFT JOIN users u ON u.id = c.user_id
       WHERE c.post_id = ?
       ORDER BY c.id DESC`,
      [post.id]
    );
    const [[commentCount]] = await db.query(
      `SELECT COUNT(*) AS total_comments 
       FROM comments 
       WHERE post_id = ?`,
      [post.id]
    );
    const [likes] = await db.query(
      `SELECT 
            l.user_id,
            u.name AS user_name,
            u.avatar_url AS user_profile
       FROM likes l
       LEFT JOIN users u ON u.id = l.user_id
       WHERE l.post_id = ?`,
      [post.id]
    );
     const [[likeCount]] = await db.query(
      `SELECT COUNT(*) AS total_likes 
       FROM likes 
       WHERE post_id = ?`,
      [post.id]
    );
     const [[liked]] = await db.query(
      `SELECT id 
       FROM likes
       WHERE post_id = ? AND user_id = ?
       LIMIT 1`,
      [post.id, user_id]
    );

    post.images = images;
    post.tags = tags.map(t => t.name);
    post.comments = comments;
    post.comment_count = commentCount.total_comments;
    post.likes = likes;
    post.like_count = likeCount.total_likes;
    post.is_liked = intToBool(liked ? 1 : 0);
  }

  return posts;
};

export const getSinglePostService = async (post_id, user_id) => {
  const socketUserId=user_id;
  const [rows] = await db.query(
    `SELECT p.*
     FROM posts p
     WHERE p.id = ?`,
    [post_id]
  );

  if (rows.length === 0) return null;

  const post = rows[0];
 

  // ============= 1. IMAGES =============
  const [images] = await db.query(
    `SELECT id, media_url, media_type, thumbnail_url, position
     FROM post_images 
     WHERE post_id = ? 
     ORDER BY position ASC`,
    [post_id]
  );

  // ============= 2. TAGS =============
  const [tags] = await db.query(
    `SELECT t.name 
     FROM post_tags pt
     JOIN tags t ON pt.tag_id = t.id
     WHERE pt.post_id = ?`,
    [post_id]
  );

  // ============= 3. COMMENTS LIST =============
  const [rawComments] = await db.query(
  `SELECT 
      c.id,
      c.user_id,
      c.comment,
      c.parent_id,
      c.tagged_user_id,
      c.created_at,
      
      u.name AS comment_username,
      u.avatar_url AS comment_avatar,

      tu.name AS tagged_username,
      tu.avatar_url AS tagged_avatar

   FROM comments c
   LEFT JOIN users u ON u.id = c.user_id
   LEFT JOIN users tu ON tu.id = c.tagged_user_id
   WHERE c.post_id = ?
   ORDER BY c.id ASC`,
  [post.id]
);

// Parent comments
const parents = rawComments.filter(c => c.parent_id === null);

// Replies
const replies = rawComments.filter(c => c.parent_id !== null);

// Build nested structure
const formattedComments = parents.map(parent => {
  const childReplies = replies
    .filter(r => r.parent_id === parent.id)
    .map(r => ({
      id: r.id,
      user_id: r.user_id,
      comment: r.comment,
      created_at: r.created_at,

      reply_user: {
        id: r.user_id,
        username: r.comment_username,
        avatar_url: r.comment_avatar
      },

      tag_user: r.tagged_user_id
        ? {
            id: r.tagged_user_id,
            username: r.tagged_username,
            avatar_url: r.tagged_avatar
          }
        : null
    }));

  return {
    id: parent.id,
    user_id: parent.user_id,
    comment: parent.comment,
    created_at: parent.created_at,
    username: parent.comment_username,
    avatar_url: parent.comment_avatar,
    subcomments: childReplies
  };
});

  // ============= 4. COMMENT COUNT =============
  const [[commentCount]] = await db.query(
    `SELECT COUNT(*) AS total_comments
     FROM comments
     WHERE post_id = ?`,
    [post_id]
  );

  // ============= 5. LIKES LIST =============
  const [likes] = await db.query(
    `SELECT 
        l.user_id,
        u.name AS user_name,
        u.avatar_url AS user_profile
     FROM likes l
     LEFT JOIN users u ON u.id = l.user_id
     WHERE l.post_id = ?`,
    [post_id]
  );

  // ============= 6. LIKE COUNT =============
  const [[likeCount]] = await db.query(
    `SELECT COUNT(*) AS total_likes
     FROM likes
     WHERE post_id = ?`,
    [post_id]
  );

  // ============= 7. IS LIKED BY CURRENT USER =============
  const [[liked]] = await db.query(
    `SELECT id
     FROM likes
     WHERE post_id = ? AND user_id = ?
     LIMIT 1`,
    [post_id, socketUserId]
  );
  const [[user]] = await db.query(
      `SELECT id, name, avatar_url 
       FROM users 
       WHERE id = ?`,
      [post.user_id]
    );
     let is_following = 0;
    if (socketUserId) {
      const [[follow]] = await db.query(
        `SELECT id FROM followers 
         WHERE user_id = ? AND follower_id = ? LIMIT 1`,
        [socketUserId, post.user_id]
      );
      is_following = follow ? 1 : 0;
    }
  post.userDetail= user;
  post.images = images;
  post.tags = tags.map(t => t.name);
  post.comments = formattedComments;
  post.comment_count = commentCount.total_comments;
  post.likes = likes;
  post.like_count = likeCount.total_likes;
  post.is_liked = liked ? true : false;
  post.is_following= !!is_following;
  return post;
};

export const getTabPostsService = async (tab, page, viewer_user_id = null) => {
  const limit = 100;
  const offset = (page - 1) * limit;
  let query = "";

  if (tab === "for_you") {
    query = `
      SELECT p.*
      FROM posts p
      ORDER BY p.id DESC
      LIMIT ? OFFSET ?
    `;
  }

  else if (tab === "following") {
    query = `
      SELECT p.*
      FROM posts p
      JOIN followers f ON f.follower_id = p.user_id
      WHERE f.follower_id = ?
      ORDER BY p.id DESC
      LIMIT ? OFFSET ?
    `;
  }

  else if (tab === "trending") {
    query = `
      SELECT p.*
      FROM posts p
      LEFT JOIN likes l ON l.post_id = p.id
      GROUP BY p.id
      ORDER BY COUNT(l.id) DESC
      LIMIT ? OFFSET ?
    `;
  }

  else if (tab === "nearby") {
    query = `
      SELECT p.*
      FROM posts p
      ORDER BY p.id DESC
      LIMIT ? OFFSET ?
    `;
  }

  else {
    query = `
      SELECT p.*
      FROM posts p
      ORDER BY p.id DESC
      LIMIT ? OFFSET ?
    `;
  }

  let posts = [];

  if (tab === "following") {
    const [rows] = await db.query(query, [viewer_user_id, limit, offset]);
    posts = rows;
  } else {
    const [rows] = await db.query(query, [limit, offset]);
    posts = rows;
  }

  /*
  ======================================
      LOOP POSTS AND ADD FULL DETAILS
  ======================================
  */

  for (const post of posts) {

    // ⭐ GET USER DETAILS
    const [[user]] = await db.query(
          `SELECT id, name, avatar_url, online_status
           FROM users 
           WHERE id = ?`,
          [post.user_id]
        );

        if (user) {
          user.is_online = user.online_status === 1 ? true : false;
          delete user.online_status;
        }


    // IMAGES
    const [images] = await db.query(
      `SELECT id, media_url, media_type, thumbnail_url, position
       FROM post_images WHERE post_id = ? ORDER BY position ASC`,
      [post.id]
    );

    // TAGS
    const [tags] = await db.query(
      `SELECT t.name
       FROM post_tags pt
       JOIN tags t ON t.id = pt.tag_id
       WHERE pt.post_id = ?`,
      [post.id]
    );

    // COMMENTS
    const [comments] = await db.query(
      `SELECT 
          c.id, c.user_id, c.comment, c.created_at,
          u.name AS user_name, u.avatar_url AS user_profile
       FROM comments c
       LEFT JOIN users u ON u.id = c.user_id
       WHERE c.post_id = ?
       ORDER BY c.id DESC`,
      [post.id]
    );

    // COMMENT COUNT
    const [[commentCount]] = await db.query(
      `SELECT COUNT(*) AS total_comments FROM comments WHERE post_id = ?`,
      [post.id]
    );

    // LIKES
    const [likes] = await db.query(
      `SELECT l.user_id, u.name AS user_name, u.avatar_url AS user_profile
       FROM likes l
       LEFT JOIN users u ON u.id = l.user_id
       WHERE l.post_id = ?`,
      [post.id]
    );

    // LIKE COUNT
    const [[likeCount]] = await db.query(
      `SELECT COUNT(*) AS total_likes FROM likes WHERE post_id = ?`,
      [post.id]
    );

    // IS LIKED
    let is_liked = 0;
    if (viewer_user_id) {
      const [[liked]] = await db.query(
        `SELECT id FROM likes
         WHERE post_id = ? AND user_id = ? LIMIT 1`,
        [post.id, viewer_user_id]
      );
      is_liked = liked ? 1 : 0;
    }
    
    let is_following = 0;
    if (viewer_user_id) {
      const [[follow]] = await db.query(
        `SELECT id FROM followers 
         WHERE user_id = ? AND follower_id = ? LIMIT 1`,
        [viewer_user_id, post.user_id]
      );
      is_following = follow ? 1 : 0;
    }

 
    /*
    ======================================
         ADD NEW DATA TO POST OBJECT
    ======================================
    */

    post.user = user; // ⭐ ADD USER DATA HERE
    post.images = images;
    post.tags = tags.map(t => t.name);
    post.comments = comments;
    post.comment_count = commentCount.total_comments;
    post.likes = likes;
    post.like_count = likeCount.total_likes;
    post.is_liked = !!is_liked;
    post.is_following = !!is_following;
  }

  return posts;
};
export const deletePostService = async (post_id, user_id) => {
  const [result] = await db.query(
    `DELETE FROM posts
     WHERE id = ?
     AND user_id = ?`,
    [post_id, user_id]
  );

  return result;
};