import db from '../../config/db.js';
import { SellerModel } from "../../models/admin/seller.model.js";

export const getCoinPurchases = async (req, res) => {
  try {
    const user = req.session.user;

    const page = parseInt(req.query.page) || 1;
    const limit = 20;
    const offset = (page - 1) * limit;

    /* =========================
       GET SELLER
    ========================= */
    const [sellerRows] = await db.query(
      'SELECT * FROM sellers WHERE id = ? AND is_deleted = 0 LIMIT 1',
      [user.id]
    );

    if (sellerRows.length === 0) {
      return res.status(404).render('error', { message: 'Seller not found' });
    }

    const seller = sellerRows[0];

 
    /* =========================
       PURCHASE DATA (admin_credit)
    ========================= */
    const [purchaseRows] = await db.query(`
      SELECT
        st.id,
        st.gold_amount,
        st.inr_amount,
        st.txn_hash,
        st.remark,
        st.type,
        st.status,
        st.created_at,
        u.name AS user_name,
        u.email AS user_email
      FROM seller_transactions st
      LEFT JOIN sellers u ON u.id = st.seller_id
      WHERE st.seller_id = ?
      AND (st.type = 'admin_credit' OR st.type = 'self_topup')
      ORDER BY st.created_at DESC
      LIMIT ? OFFSET ?
    `, [seller.id, limit, offset]);

    /* =========================
       COUNT FOR PAGINATION
    ========================= */
    const [countRows] = await db.query(`
      SELECT COUNT(*) as total
      FROM seller_transactions
      WHERE seller_id = ?
      AND type = 'admin_credit'
    `, [seller.id]);

    const totalPurchases = countRows[0].total;
    const totalPages = Math.ceil(totalPurchases / limit);

    /* =========================
       RENDER
    ========================= */
    res.render('agency/coin-purchases', {
      title: 'Purchase History',
      activePage: 'purchase',
      purchases: purchaseRows,
      currentPage: page,
      totalPages,
      seller
    });

  } catch (error) {
    console.error('Error fetching purchases:', error);
    res.status(500).render('error', { message: 'Internal server error' });
  }
};

export const coinPurchase = async (req, res) => {
  try {
    const user = req.session.user;
    res.render('agency/purchase-coin', {
      title: 'Purchase coin'
    });

  } catch (error) {
    console.error('Error fetching purchases:', error);
    res.status(500).render('error', { message: 'Internal server error' });
  }
};

export const storeCoinRequest = async (req, res) => {
//   try {
    const {
      gold_amount,
      inr_amount,
      exchange_rate,
      txn_hash,
      remark
    } = req.body;
    const seller_id = req.session.user.id;
    const order_number =
      'ORD' + Date.now();
    await SellerModel.insertTransaction({
      seller_id,
      type: 'self_topup',
      gold_amount,
      inr_amount,
      exchange_rate,
      txn_hash,
      remark,
      order_number,
      status: 'pending'
    });
    res.redirect('/agency/coin-purchases');
//   } catch (error) {

//     console.log(error);

//     res.status(500).send(
//       'Something Went Wrong'
//     );

//   }

};
