import * as liveChatModel from "../../../models/livestreame/liveChatModel.js";
 import db from "../../../config/db.js";

export const sendLiveMessageController = async (socket, data, io, ack) => {
  try {
    const { userId,liveId, message, type, custom_message } = data;
    

    // =========================
    // ✅ VALIDATION
    // =========================
    if (!liveId || !message || !message.trim()) {
      return socket.emit("livechat:send", {
        status: "failed",
        message: "Live ID or message is empty"
      });
    }

    // =========================
    // ✅ SAVE MESSAGE
    // =========================
    const saved = await liveChatModel.saveLiveMessage({
      liveId,
      userId,
      message,
      customMessage: custom_message,
      type
    });

    if (!saved) {
      return socket.emit("livechat:send", {
        status: "failed",
        message: "Message not saved"
      });
    }

    // =========================
    // ✅ GET USER
    // =========================
    const [[user]] = await db.query(
      `SELECT id, name, avatar_url FROM users WHERE id = ?`,
      [userId]
    );

    // =========================
    // ✅ PAYLOAD
    // =========================
    const payload = {
      status: "success",
      id: saved.id,
      liveId,
      userId,
      message,
      type,
      custom_message,
      created_at: saved.created_at,
      userdetails: {
        id: user.id,
        name: user.name,
        avatar_url: user.avatar_url
      }
    };

    // ✅ ACK FIX (corrected)
    if (typeof ack === "function") {
      ack(payload);
    }

    // =========================
    // 🚀 EMIT
    // =========================
    socket.emit("livechat:send", payload);
    socket.to(`live_${liveId}`).emit("livechat:send", payload);

  } catch (err) {
    console.error("Live chat error:", err);

    socket.emit("livechat:send", {
      status: "failed",
      message: "Internal server error"
    });
  }
};