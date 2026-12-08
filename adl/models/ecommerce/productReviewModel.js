import db from '../../config/db.js';

export const addOrUpdateReview = async ({ productId, userId, rating, review }) => {

  // 🔹 Insert or Update
  await db.query(`
    INSERT INTO product_reviews (product_id, user_id, rating, review)
    VALUES (?, ?, ?, ?)
    ON DUPLICATE KEY UPDATE 
      rating = VALUES(rating),
      review = VALUES(review)
  `, [productId, userId, rating, review]);

  // 🔥 Update product avg rating
  const [rows] = await db.query(`
    SELECT 
      AVG(rating) as avgRating,
      COUNT(*) as total
    FROM product_reviews
    WHERE product_id = ?
  `, [productId]);

  await db.query(`
    UPDATE products 
    SET avg_rating = ?, total_reviews = ?
    WHERE id = ?
  `, [rows[0].avgRating || 0, rows[0].total || 0, productId]);

  return { message: "Review submitted successfully" };
};