// import {
//   getAgencies,
//   createAgency,
//   updateAgencyStatus
// } from "../../models/agency.model.js";

import { SellerModel } from "../../models/admin/seller.model.js";
import pool from "../../config/db.js";
/* ======================
   AGENCIES LIST
====================== */
export const sellerList = async (req, res) => {
  try {
    const { page = 1, limit = 10, search = "" } = req.query;

    const pageNumber  = Number(page);
    const limitNumber = Number(limit);
    const offset = (pageNumber - 1) * limitNumber;

    const { data: agencies, total } =
      await SellerModel.getAllSeller(search, limitNumber, offset);

    return res.render("admin/pages/seller/seller_list", {
      pageTitle: "Seller list",
      activePage: "Coin Sellers",
      agencies,
      query: req.query,
      permissions: req.permissions,
      pagination: { page: pageNumber, limit: limitNumber, total }
    });

  } catch (err) {
    console.error("Agencies list error:", err);
    req.toast("error", "Unable to load agencies");
    return res.redirect("/admin/dashboard");
  }
};
export const createSeller = async (req, res) => {
  try {

    const { userids,name, email,password, mobile, address, payment_type } = req.body;


       console.log(req.body,'get all req body');
    if(!name || !email || !password || !mobile){
      return res.json({
        success:false,
        message:"Required fields missing"
      });
    }
  
     const sellerId = await SellerModel.createSellerRequest({
      name,
      email,
      password,
      mobile,
      address,
      payment_type
    });

    return res.json({
      success:true,
      message:"Seller created",
      seller_id: sellerId
    });

  } catch (error) {

    return res.json({
      success:false,
      message:error.message
    });

  }
};

export const toggleSellerStatus = async (req, res) => {
//   try {
    const { agency_id, status } = req.body;

    if (agency_id === undefined || status === undefined) {
      return res.status(400).json({
        success: false,
        message: "Invalid request"
      });
    }

    await SellerModel.updateSellerStatus(agency_id, status);

    const statusText = {
      pending: "marked as Pending",
      approved: "approved",
      rejected: "rejected"
    }[status] || "updated";

    return res.json({
      success: true,
      message: `Seller ${statusText} successfully`
    });

//   } catch (err) {
//     console.error("Toggle seller status error:", err);
//     return res.status(500).json({
//       success: false,
//       message: "Failed to update agency status"
//     });
//   }
};
export const deleteSeller= async (req,res) =>{
  try{
    const sellerId = req.params.id;
    await SellerModel.deleteSeller(sellerId);
    res.json({
      success:true,
      message:"Seller deleted successfully"
    });

  }catch(err){
    console.error(err);
    res.json({
      success:false,
      message:"Delete failed"
    });
  }

};

export const updateGoldBalance = async (req, res) => {
  try {
    const { agency_id, amount, type } = req.body;

    if (!agency_id || !amount || amount <= 0) {
      return res.json({
        success: false,
        message: "Invalid input"
      });
    }

    const seller = await SellerModel.getSellerById(agency_id);

    if (!seller) {
      return res.json({
        success: false,
        message: "Seller not found"
      });
    }

    const goldAmount = Number(amount);
    const orderNumber = "ADMIN" + Date.now();

    // 🟢 ADD GOLD
    if (type === "add") {

      await SellerModel.addGold(agency_id, goldAmount);

      await SellerModel.insertTransaction({
        seller_id: agency_id,
        type: "admin_credit",
        gold_amount: goldAmount,
        order_number: orderNumber
      });

    }

    // 🔴 DEDUCT GOLD
    else if (type === "deduct") {

      const success = await SellerModel.deductGold(agency_id, goldAmount);

      if (!success) {
        return res.json({
          success: false,
          message: "Insufficient gold balance"
        });
      }

      await SellerModel.insertTransaction({
        seller_id: agency_id,
        type: "admin_debit",
        gold_amount: goldAmount,
        order_number: orderNumber
      });

    } else {
      return res.json({
        success: false,
        message: "Invalid transaction type"
      });
    }

    return res.json({
      success: true,
      message:
        type === "add"
          ? "Gold added successfully"
          : "Gold deducted successfully"
    });

  } catch (err) {
    console.error("updateGoldBalance Error:", err);
    return res.json({
      success: false,
      message: "Something went wrong"
    });
  }
};

/* ======================
   ADD AGENCY (UI)
====================== */
export const agenciesCreatePage = async (req, res) => {
  try {
    return res.render("admin/pages/agencies/agencies_create", {
      pageTitle: "Add Agency",
      activePage: "agencies",
      user: req.session.user,
      permissions: req.permissions
    });
  } catch (error) {
    console.error("Add Agency Page Error:", error);
    return res.render("admin/pages/agencies/agencies_create", {
      pageTitle: "Add Agency",
      activePage: "agencies",
      user: req.session.user,
      permissions: req.permissions
    });
  }
};

/* ======================
   ADD AGENCY (PROCESS)
====================== */
export const agenciesCreateProcess = async (req, res) => {
  try {
    const {
      owner_user_id,
      agency_name,
      agency_contact_whatsapp,
      pay_mode,
      inviter_id
    } = req.body;

    if (!owner_user_id || !agency_name || !agency_contact_whatsapp || !pay_mode) {
      req.toast("error", "All required fields must be filled");
      return res.redirect("/admin/agencies/create");
    }

    await createAgency({
      owner_user_id,
      agency_name,
      agency_contact_whatsapp,
      pay_mode,
      inviter_id
    });

    req.toast("success", "Agency created successfully");
    return res.redirect("/admin/agencies");

  } catch (err) {
    console.error("Create agency error:", err);
    req.toast("error", "Failed to create agency");
    return res.redirect("/admin/agencies/create");
  }
};

/* ======================
   TOGGLE AGENCY STATUS (AJAX)
====================== */
export const toggleAgencyStatus = async (req, res) => {
  try {
    const { agency_id, status } = req.body;

    if (agency_id === undefined || status === undefined) {
      return res.status(400).json({
        success: false,
        message: "Invalid request"
      });
    }

    await updateAgencyStatus(agency_id, status);

    const statusText = {
      pending: "marked as Pending",
      approved: "approved",
      rejected: "rejected"
    }[status] || "updated";

    return res.json({
      success: true,
      message: `Agency ${statusText} successfully`
    });

  } catch (err) {
    console.error("Toggle agency status error:", err);
    return res.status(500).json({
      success: false,
      message: "Failed to update agency status"
    });
  }
};

/* ======================
   AGENCY TRANSFER LOGS (UI)
====================== */
export const agencyTransferLogsPage = async (req, res) => {
  const page  = Number(req.query.page) || 1;
  const limit = Number(req.query.limit) || 10;

  return res.render("admin/pages/agencies/agency_transfer_logs", {
    pageTitle: "Agency Transfer Logs",
    activePage: "agencies",
    user: req.session.user,
    permissions: req.permissions,
    query: req.query || {},
    logs: [],
    pagination: { page, limit, total: 0 }
  });
};

/* ======================
   AGENCY ANNOUNCEMENTS (UI)
====================== */
export const agencyAnnouncementsPage = async (req, res) => {
  const page  = Number(req.query.page) || 1;
  const limit = Number(req.query.limit) || 10;

  return res.render("admin/pages/agencies/agency_announcements", {
    pageTitle: "Agency Announcements",
    activePage: "agencies",
    user: req.session.user,
    permissions: req.permissions,
    query: req.query || {},
    announcements: [],
    pagination: { page, limit, total: 0 }
  });
};

/* ======================
   ADD ANNOUNCEMENT (UI)
====================== */
export const agencyAnnouncementAddPage = async (req, res) => {
  return res.render("admin/pages/agencies/agency_announcement_add", {
    pageTitle: "Add Announcement",
    activePage: "agencies",
    user: req.session.user,
    permissions: req.permissions
  });
};

// controllers/admin/seller.controller.js

export const transactionHistory = async (req, res) => {
  try {

    const sellerId = req.params.id;

    const page  = Number(req.query.page || 1);
    const limit = Number(req.query.limit || 10);
    const offset = (page - 1) * limit;

    const search = req.query.search || "";
    const status = req.query.status || "";

    const total =
      await SellerModel.getTransactionCount(
        sellerId,
        search,
        status
      );

    const transactions =
      await SellerModel.getSellerTransactions(
        sellerId,
        limit,
        offset,
        search,
        status
      );

    return res.render(
      "admin/pages/seller/sellerTransaction",
      {
        pageTitle: "Transaction History",
        activePage: "Coin Sellers",
        transactions,
        sellerId,
        permissions: req.permissions,

        // ✅ VERY IMPORTANT
        query: req.query,

        pagination: {
          page,
          limit,
          total
        }
      }
    );

  } catch (err) {
    console.error("Transaction history error:", err);
    req.toast("error", "Unable to load transactions");
    return res.redirect("/admin/sellers");
  }
};

export const updateTransactionStatus = async (req, res) => {
  try {

    const { transaction_id, status } = req.body;

    const result =
      await SellerModel.processTransactionStatus(
        transaction_id,
        status
      );

    if (!result.success) {
      return res.json(result);
    }

    return res.json({
      success: true,
      message: "Transaction updated successfully"
    });

  } catch (err) {
    console.error("Update transaction error:", err);
    return res.json({
      success: false,
      message: "Failed to update status"
    });
  }
};
