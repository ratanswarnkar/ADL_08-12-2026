import pool from '../../config/db.js';

export const dashboard = async (req, res) => {
//   try {
    const user = req.session.user;
 
    if (user.role === 'COIN_SELLER') {
      const sellerUserId = user.id;

      /* =========================
         SELLER DETAILS
      ========================= */
      const [sellerRows] = await pool.query(`
        SELECT * FROM sellers 
        WHERE id = ? AND is_deleted = 0 
        LIMIT 1
      `, [sellerUserId]);

      const seller = sellerRows[0];

      if (!seller) {
        return res.render('agency/dashboard', {
          pageTitle: 'Dashboard',
          activePage: 'dashboard',
          isAgencyUser: false,
          error: 'Seller not found',
          stats: {},
          purchaseHistory: [],
          sellHistory: []
        });
      }

      /* =========================
         PURCHASE HISTORY (admin_credit)
      ========================= */
      const [purchaseHistory] = await pool.query(`
        SELECT 
          st.*,
          u.name AS user_name,
          u.email AS user_email
        FROM seller_transactions st
        LEFT JOIN sellers u ON u.id = st.seller_id
        WHERE st.seller_id = ?
        AND (st.type = 'admin_credit' || st.type = 'self_topup')
        ORDER BY st.created_at DESC
        LIMIT 10
      `, [seller.id]);

      /* =========================
         SELL HISTORY (user_transfer)
      ========================= */
      const [sellHistory] = await pool.query(`
        SELECT 
          st.*,
          u.name AS user_name,
          u.email AS user_email
        FROM seller_transactions st
        LEFT JOIN users u ON u.id = st.user_id
        WHERE st.seller_id = ?
        AND st.type = 'user_transfer'
        ORDER BY st.created_at DESC
        LIMIT 10
      `, [seller.id]);
      const [statsRows] = await pool.query(`
        SELECT
          IFNULL(SUM(CASE WHEN type = 'admin_credit' OR type = 'self_topup' THEN gold_amount END), 0) AS total_gold_purchased,
          IFNULL(SUM(CASE WHEN type = 'user_transfer' THEN gold_amount END), 0) AS total_gold_sold
        FROM seller_transactions
        WHERE seller_id = ? AND status='success'
      `, [seller.id]);

      const stats = statsRows[0];
 
      stats.remaining_balance =
        parseFloat(stats.total_gold_purchased || 0) -
        parseFloat(stats.total_gold_sold || 0);

      return res.render('agency/dashboard', {
        pageTitle: 'Dashboard',
        activePage: 'dashboard',
        isAgencyUser: true,
        agency: seller, // 👈 reuse variable in EJS
        stats,
        purchaseHistory,
        sellHistory
      });
    }

    /* =========================
       ADMIN DASHBOARD (OPTIONAL)
    ========================= */
    const [rows] = await pool.query(`
      SELECT 
        COUNT(*) AS total_sellers
      FROM sellers 
      WHERE is_deleted = 0
    `);

    return res.render('agency/dashboard', {
      pageTitle: 'Dashboard',
      activePage: 'dashboard',
      isAgencyUser: false,
      totalAgencies: rows[0].total_sellers || 0,
      totalAgents: 0,
      totalEarnings: 0
    });

//   } catch (error) {
//     console.error('Dashboard Error:', error);

//     return res.render('agency/dashboard', {
//       pageTitle: 'Dashboard',
//       activePage: 'dashboard',
//       isAgencyUser: false,
//       error: 'Something went wrong',
//       totalAgencies: 0,
//       totalAgents: 0,
//       totalEarnings: 0
//     });
//   }
};