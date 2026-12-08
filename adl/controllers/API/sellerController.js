import db from "../../config/db.js";
import { SellerModel } from "../../models/sellerModel.js";

export const SellerController = {
    
  async requestSellerPanel(req, res) {

    const { user_id, name,email, phone,address,payment_type } = req.body;

    if (!user_id || !name) {
      return res.status(400).json({
        status: false,
        message: "Required fields missing"
      });
    }

    try {

      await SellerModel.createSellerRequest({
        user_id,
        name,
        email,phone,
        address,
        payment_type
      });

      return res.json({
        status: true,
        message: "Seller request submitted successfully"
      });

    } catch (err) {

      return res.status(400).json({
        status: false,
        message: err.message
      });

    }
  },
  // 🔹 Admin approve
  async approveSeller(req, res) {

    const { seller_id } = req.body;

    const connection = await db.getConnection();
    await connection.beginTransaction();

    try {

      await SellerModel.approveSeller(connection, seller_id);

      await connection.commit();

      return res.json({
        status: true,
        message: "Seller approved successfully"
      });

    } catch (err) {

      await connection.rollback();

      return res.status(400).json({
        status: false,
        message: err.message
      });

    } finally {
      connection.release();
    }
  },
  async getAllSeller(req,res){
      const sellerList= await SellerModel.getAllSeller();
       return res.json({
        status: true,
        message: "Seller list successfully",
        sellerList
      });
  },
  // 🔹 Admin reject
  async rejectSeller(req, res) {

    const { seller_id, remark } = req.body;

    try {

      await SellerModel.rejectSeller(seller_id, remark);

      return res.json({
        status: true,
        message: "Seller rejected"
      });

    } catch (err) {

      return res.status(400).json({
        status: false,
        message: err.message
      });

    }
  },

  async selfTopup(req, res) {

  const { seller_id, gold_amount } = req.body;

  if (!seller_id || !gold_amount || gold_amount <= 0) {
    return res.status(400).json({
      status: false,
      message: "Invalid input"
    });
  }

  const connection = await db.getConnection();
  await connection.beginTransaction();

  try {

    // Lock seller wallet
    const seller = await SellerModel.getSellerForUpdate(connection, seller_id);

    if (!seller)
      throw new Error("Seller not found");
    const orderNumber = "SELL" + Date.now();
    // Directly add original gold
   

    // Insert transaction (no exchange_rate, no usdt)
    await connection.query(
      `INSERT INTO seller_transactions
       (seller_id, type, gold_amount, order_number)
       VALUES (?, 'self_topup', ?, ?)`,
      [seller_id, gold_amount, orderNumber]
    );

    await connection.commit();
    return res.json({
      status: true,
      message: "Coins added successfully",
      data: { gold_amount, orderNumber }
    });

  } catch (err) {

    await connection.rollback();

    return res.status(400).json({
      status: false,
      message: err.message
    });

  } finally {
    connection.release();
  }
},


  // 🔹 2️⃣ Charge for User
  async transferToUser(req, res) {

    const { seller_id, user_id, gold_amount } = req.body;

    if (!seller_id || !user_id || !gold_amount || gold_amount <= 0) {
      return res.status(400).json({
        status: false,
        message: "Invalid input"
      });
    }
    const [[user]] = await db.query(
          "SELECT * FROM users WHERE userid = ?",
          [user_id]
        );
        
    const user_ids = user?.id;
    const connection = await db.getConnection();
    await connection.beginTransaction();
    try {
      const seller = await SellerModel.getSellerForUpdate(connection, seller_id);

      if (!seller) throw new Error("Seller not found");

      if (seller.wallet_gold < gold_amount)
        throw new Error("Insufficient balance");

      const orderNumber = "SELL" + Date.now();

      await SellerModel.deductSellerGold(
        connection,
        seller_id,
        gold_amount
      );

      await SellerModel.creditUser(
        connection,
        user_ids,
        gold_amount
      );

      await SellerModel.insertTransaction(connection, {
        seller_id,
        user_ids,
        type: "user_transfer",
        gold_amount,
        order_number: orderNumber
      });

      await connection.commit();

      return res.json({
        status: true,
        message: "Transfer successful",
        data: { orderNumber }
      });

    } catch (err) {

      await connection.rollback();

      return res.status(400).json({
        status: false,
        message: err.message
      });

    } finally {
      connection.release();
    }
  },


  // 🔹 3️⃣ History API
  async getHistory(req, res) {

    const { seller_id } = req.params;

    try {

      const history = await SellerModel.getHistory(seller_id);

      return res.json({
        status: true,
        data: history
      });

    } catch (err) {

      return res.status(400).json({
        status: false,
        message: err.message
      });

    }
  }

};