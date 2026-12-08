import pool from '../../../config/db.js';

export const dashboard = async (req, res) => {
  let totalCategories = 0;
  let totalProducts = 0;
  let totalOrders = 0;
  let todayOrders = 0;
  let totalReviews = 0;

  try {
    console.log('📊 Ecommerce Dashboard - Loading stats...');
    
    // Fetch all statistics in parallel
    const results = await Promise.allSettled([
      // Total Categories
      pool.query(`SELECT COUNT(*) as total FROM product_categories WHERE status='1'`),
      // Total Products
      pool.query(`SELECT COUNT(*) as total FROM products WHERE is_deleted = 0`),
      // Total Orders
      pool.query(`SELECT COUNT(*) as total FROM orders`),
      // Today Orders
      pool.query(`SELECT COUNT(*) as total FROM orders WHERE DATE(created_at) = CURDATE()`),
      // Total Reviews
      pool.query(`SELECT COUNT(*) as total FROM product_reviews`)
    ]);

    // Extract results safely
    if (results[0].status === 'fulfilled' && results[0].value[0][0]) {
      totalCategories = results[0].value[0][0].total;
    }
    if (results[1].status === 'fulfilled' && results[1].value[0][0]) {
      totalProducts = results[1].value[0][0].total;
    }
    if (results[2].status === 'fulfilled' && results[2].value[0][0]) {
      totalOrders = results[2].value[0][0].total;
    }
    if (results[3].status === 'fulfilled' && results[3].value[0][0]) {
      todayOrders = results[3].value[0][0].total;
    }
    if (results[4].status === 'fulfilled' && results[4].value[0][0]) {
      totalReviews = results[4].value[0][0].total;
    }

    console.log('✅ Stats loaded:', { totalCategories, totalProducts, totalOrders, todayOrders, totalReviews });

  } catch (error) {
    console.error('❌ Dashboard error:', error);
  }

  res.render('ecommerce/dashboard', {
    pageTitle: 'Ecommerce Dashboard',
    activePage: 'dashboard',
    totalCategories,
    totalProducts,
    totalOrders,
    todayOrders,
    totalReviews
  });
};
