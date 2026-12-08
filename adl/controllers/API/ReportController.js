import * as reportModel from "../../models/reportModel.js";

// ✅ Submit Report (JSON + FormData both supported)
export const submitReport = async (req, res) => {
  try {
    const { user_id, type, message,image } = req.body;

    // 🔴 Validation
    if (!user_id || !message) {
      return res.json({
        status: false,
        msg: "user_id and message are required"
      });
    }


    // ✅ Default type
    const reportType = type || "bug";
    await reportModel.createReport({
      user_id,
      type: reportType,
      message,
      image
    });

    return res.json({
      status: true,
      msg: "Report submitted successfully"
    });

  } catch (err) {
    console.error("Submit Report Error:", err);
    return res.status(500).json({
      status: false,
      msg: "Server error",
      error: err.message
    });
  }
};



// ✅ Get My Reports
export const myReports = async (req, res) => {
  try {
    const { user_id } = req.query;

    if (!user_id) {
      return res.json({
        status: false,
        msg: "user_id required"
      });
    }

    const data = await reportModel.getUserReports(user_id);

    return res.json({
      status: true,
      count: data.length,
      data
    });

  } catch (err) {
    console.error("My Reports Error:", err);
    return res.status(500).json({
      status: false,
      msg: "Server error"
    });
  }
};



// ✅ Admin: All Reports
export const adminReports = async (req, res) => {
  try {
    const data = await reportModel.getAllReports();

    return res.json({
      status: true,
      count: data.length,
      data
    });

  } catch (err) {
    console.error("Admin Reports Error:", err);
    return res.status(500).json({
      status: false,
      msg: "Server error"
    });
  }
};



// ✅ Admin: Reply + Status Update
export const replyReport = async (req, res) => {
  try {
    const { id, reply, status } = req.body;

    if (!id || !reply) {
      return res.json({
        status: false,
        msg: "id and reply are required"
      });
    }

    await reportModel.replyReport(
      id,
      reply,
      status || "resolved"
    );

    return res.json({
      status: true,
      msg: "Reply sent successfully"
    });

  } catch (err) {
    console.error("Reply Error:", err);
    return res.status(500).json({
      status: false,
      msg: "Server error"
    });
  }
};