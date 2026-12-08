import db from '../../config/db.js';
export const toggleFavourite = async ({ userId, productId }) => {
  const [existing] = await db.query(
    `SELECT id FROM favourites WHERE user_id = ? AND product_id = ?`,
    [userId, productId]
  );

  if (existing.length > 0) {
    // ❌ Remove
    await db.query(
      `DELETE FROM favourites WHERE id = ?`,
      [existing[0].id]
    );

    return { message: "Removed from favourites", isFavourite: false };
  } else {
    // ✅ Add
    await db.query(
      `INSERT INTO favourites (user_id, product_id) VALUES (?, ?)`,
      [userId, productId]
    );

    return { message: "Added to favourites", isFavourite: true };
  }
};
export const getFavourites = async ({ userId, page = 1, limit = 10 }) => {

  const offset = (page - 1) * limit;

  // 🔹 Get Favourite Products
  const [rows] = await db.query(`
    SELECT 
      f.product_id,
      p.name,
      p.avg_rating,
      p.total_reviews,

      (
        SELECT pvi.image
        FROM product_variant_images pvi
        JOIN product_variants pv ON pv.id = pvi.product_variant_id
        WHERE pv.product_id = p.id
        ORDER BY pvi.is_primary DESC
        LIMIT 1
      ) as image

    FROM favourites f
    JOIN products p ON p.id = f.product_id

    WHERE f.user_id = ?
    ORDER BY f.id DESC
    LIMIT ? OFFSET ?
  `, [userId, parseInt(limit), parseInt(offset)]);

  // 🔹 Total Count
  const [count] = await db.query(`
    SELECT COUNT(*) as total 
    FROM favourites 
    WHERE user_id = ?
  `, [userId]);

  // 🔥 Add isFavourite flag (optional but useful)
  const favourites = rows.map(item => ({
    ...item,
    isFavourite: true
  }));

  return {
    favourites,
    total: count[0].total
  };
};