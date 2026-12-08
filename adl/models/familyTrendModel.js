import db from "../config/db.js";

class FamilyTrend {

  static async createPost(data) {

      const { family_id, user_id, post_type, content } = data;
    
      const [result] = await db.query(
        `INSERT INTO family_posts
         (family_id,user_id,post_type,content)
         VALUES (?,?,?,?)`,
        [family_id,user_id,post_type,content]
      );
    
      return result.insertId;
    }
  static async addPostMedia(post_id, media_urls) {

      const values = media_urls.map(url => [post_id, url]);
    
      await db.query(
        `INSERT INTO family_post_media (post_id,media_url)
         VALUES ?`,
        [values]
      );

  }

  static async getFamilyPosts(family_id) {

      const [rows] = await db.query(
        `SELECT 
            p.id,
            p.family_id,
            p.user_id,
            p.content,
            p.post_type,
            p.likes_count,
            p.comments_count,
            p.created_at,
    
            u.username,
            u.avatar_url,
    
            GROUP_CONCAT(m.media_url) AS media_urls
    
         FROM family_posts p
         JOIN users u ON u.id = p.user_id
         LEFT JOIN family_post_media m ON m.post_id = p.id
    
         WHERE p.family_id = ?
    
         GROUP BY p.id
    
         ORDER BY p.created_at DESC`,
        [family_id]
      );
    
      /* convert media string to array */
    
      rows.forEach(post => {
        post.media_urls = post.media_urls
          ? post.media_urls.split(',')
          : [];
      });
    
      return rows;
    }

  static async deletePost(post_id) {

    const [result] = await db.query(
      `DELETE FROM family_posts WHERE id = ?`,
      [post_id]
    );

    return result;
  }
  
  static async toggleLike(post_id, user_id) {
      const [rows] = await db.query(
        `SELECT id 
         FROM family_post_likes
         WHERE post_id=? AND user_id=?`,
        [post_id, user_id]
      );
      if (rows.length > 0) {
    
        await db.query(
          `DELETE FROM family_post_likes
           WHERE post_id=? AND user_id=?`,
          [post_id, user_id]
        );
    
        await db.query(
          `UPDATE family_posts
           SET likes_count = IF(likes_count>0,likes_count-1,0)
           WHERE id=?`,
          [post_id]
        );
    
        return {
          status: "unliked"
        };
    
      }
      await db.query(
        `INSERT INTO family_post_likes (post_id,user_id)
         VALUES (?,?)`,
        [post_id, user_id]
      );
      await db.query(
        `UPDATE family_posts
         SET likes_count = likes_count + 1
         WHERE id=?`,
        [post_id]
      );
      return {
        status: "liked"
      };

  }
  /* ADD COMMENT */
  static async addComment(post_id,user_id,comment){

    const [result] = await db.query(
      `INSERT INTO family_post_comments
       (post_id,user_id,comment)
       VALUES (?,?,?)`,
      [post_id,user_id,comment]
    );

    await db.query(
      `UPDATE family_posts
       SET comments_count = comments_count + 1
       WHERE id=?`,
      [post_id]
    );

    return result.insertId;

  }
  /* GET COMMENTS */
  static async getComments(post_id){

    const [rows] = await db.query(
      `SELECT 
        c.id,
        c.comment,
        c.created_at,
        u.username,
        u.avatar
       FROM family_post_comments c
       JOIN users u ON u.id = c.user_id
       WHERE c.post_id=?
       ORDER BY c.created_at ASC`,
      [post_id]
    );

    return rows;

  }
  static async getPostDetails(post_id) {

  /* POST DETAILS */

  const [post] = await db.query(
    `SELECT 
        p.id,
        p.family_id,
        p.content,
        p.post_type,
        p.likes_count,
        p.comments_count,
        p.created_at,
        u.id AS user_id,
        u.username,
        u.avatar_url
     FROM family_posts p
     JOIN users u ON u.id = p.user_id
     WHERE p.id = ?`,
    [post_id]
  );

  if (!post.length) {
    return null;
  }

  /* POST MEDIA */

  const [media] = await db.query(
    `SELECT 
        media_url
     FROM family_post_media
     WHERE post_id = ?`,
    [post_id]
  );

  /* LIKE USERS */

  const [likes] = await db.query(
    `SELECT 
        u.id,
        u.username,
        u.avatar_url
     FROM family_post_likes l
     JOIN users u ON u.id = l.user_id
     WHERE l.post_id = ?`,
    [post_id]
  );

  /* COMMENTS */

  const [comments] = await db.query(
    `SELECT 
        c.id,
        c.comment,
        c.created_at,
        u.id AS user_id,
        u.username,
        u.avatar_url
     FROM family_post_comments c
     JOIN users u ON u.id = c.user_id
     WHERE c.post_id = ?
     ORDER BY c.created_at ASC`,
    [post_id]
  );

  return {
    post: {
      ...post[0],
      media: media
    },
    likes: likes,
    comments: comments
  };

}

}

export default FamilyTrend;