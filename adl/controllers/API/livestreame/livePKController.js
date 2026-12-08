import { LivePKModel } from "../../../models/livestreame/livePkModel.js";
 import db from "../../../config/db.js";
const pendingPK = new Map();
const activePK = new Map();

const PK_WAIT_SECONDS = 120;

export const LivePKController = {

  // =========================
  // 🔥 REQUEST PK
  // =========================
  async request1v1(io, socket, data) {

    if (!data.live_id || !data.userA || !data.userB) {
      throw new Error("Invalid PK data");
    }

    const pk_uid = `PK_${Date.now()}`;

    const [res] = await LivePKModel.createPK({
      pk_uid,
      live_id: data.live_id,
      mode: "1v1",
      duration: data.duration,
      created_by: socket.userId
    });

    await LivePKModel.addParticipants(res.insertId, [
      { user_id: data.userA, team: "red" },
      { user_id: data.userB, team: "blue" }
    ]);

    // ⏳ WAIT TIMER
    let secondsLeft = PK_WAIT_SECONDS;

    const waitTimer = setInterval(async () => {

      secondsLeft--;

      io.to(`live_${data.live_id}`).emit("pk:wait_tick", {
        pk_uid,
        seconds_left: secondsLeft
      });

      if (secondsLeft <= 0) {
        clearInterval(waitTimer);
        pendingPK.delete(pk_uid);

        io.to(`live_${data.live_id}`).emit("pk:timeout", {
          pk_uid,
          message: "PK expired"
        });
      }

    }, 1000);

    pendingPK.set(pk_uid, {
      pk_id: res.insertId,
      live_id: data.live_id,
      duration: data.duration,
      accepted: {
        [data.userA]: false,
        [data.userB]: false
      },
      timer: waitTimer
    });

    io.to(`live_${data.live_id}`).emit("pk:invite", {
      pk_uid,
      pk_id: res.insertId,
      live_id: data.live_id,
      userA: data.userA,
      userB: data.userB,
      duration: data.duration
    });

    return { pk_uid };
  },

  // =========================
  // ✅ ACCEPT
  // =========================
  async accept1v1(io, socket, pk_uid) {
    const pk = pendingPK.get(pk_uid);
    if (!pk) throw new Error("PK expired");
    pk.accepted[socket.userId] = true;
    await LivePKModel.markAccepted(pk.pk_id, socket.userId);
    const acceptedCount = Object.values(pk.accepted).filter(Boolean).length;
     if (acceptedCount === 2 || acceptedCount === 1) {
      clearInterval(pk.timer);
      pendingPK.delete(pk_uid);
      await this.startPK(io, pk_uid, pk);
    }
    return { pk_uid };
  },
  async reject1v1(io, socket, pk_uid) {

    const pk = pendingPK.get(pk_uid);
    if (!pk) throw new Error("Invalid PK");

    clearInterval(pk.timer);
    pendingPK.delete(pk_uid);

    io.to(`live_${pk.live_id}`).emit("pk:rejected", {
      pk_uid,
      rejected_by: socket.userId
    });

    return { pk_uid };
  },

  // =========================
  // 🚀 START PK
  // =========================
  async startPK(io, pk_uid, pk) {

    const start = new Date();
    const end = new Date(start.getTime() + pk.duration * 1000);

    await LivePKModel.startPK(pk.pk_id, start, end);

    let secondsLeft = pk.duration;

    const interval = setInterval(async () => {

      secondsLeft--;

      io.to(`live_${pk.live_id}`).emit("pk:running_tick", {
        pk_uid,
        seconds_left: secondsLeft
      });

      if (secondsLeft <= 0) {
        clearInterval(interval);
        await this.endPK(io, pk_uid);
      }

    }, 1000);

    activePK.set(pk_uid, {
      pk_id: pk.pk_id,
      live_id: pk.live_id,
      scores: { red: 0, blue: 0 },
      timer: interval
    });

    io.to(`live_${pk.live_id}`).emit("pk:start", {
      pk_uid,
      end_time: end
    });
  },

  // =========================
  // 🎁 GIFT SCORE
  // =========================
 async gift(io, data) {

  const {
    live_id,
    team,
    gift_value,
    sender_id,
    receiver_id,
    gift_id
  } = data;

  // ==============================
  // SAVE GIFT HISTORY
  // ==============================

  const insertQuery = `
    INSERT INTO pk_live_history
    (
      live_id,
      sender_id,
      receiver_id,
      gift_id,
      gift_value,
      team,
      created_at
    )
    VALUES (?, ?, ?, ?, ?, ?, NOW())
  `;

  await db.query(insertQuery, [
    live_id,
    sender_id,
    receiver_id,
    gift_id,
    gift_value,
    team
  ]);
  const historyQuery = `
    SELECT
      ph.*,
      u.name AS sender_name,
      u.avatar_url AS sender_image,
      g.name AS gift_name,
      g.image AS gift_image

    FROM pk_live_history ph

    LEFT JOIN users u
      ON u.id = ph.sender_id

    LEFT JOIN room_gifts g
      ON g.id = ph.gift_id

    WHERE ph.live_id = ?

    ORDER BY ph.id DESC
  `;

  const [history] = await db.query(historyQuery, [live_id]);
  let updatedScores = {};
  for (const [pk_uid, pk] of activePK.entries()) {
    if (pk.live_id === live_id) {
      if (!pk.scores[team]) {
        pk.scores[team] = 0;
      }
      pk.scores[team] += Number(gift_value);
      updatedScores = pk.scores;
      io.to(`live_${live_id}`).emit("pk:score_update", {
        pk_uid,
        scores: pk.scores,
        history
      });

      break;
    }
  }
  return {
    message: "Gift sent successfully",
    history,
    scores: updatedScores
  };
},

  // =========================
  // 🏁 END PK
  // =========================
  async endPK(io, pk_uid) {

    const pk = activePK.get(pk_uid);
    if (!pk) return;

    clearInterval(pk.timer);

    const winner =
      pk.scores.red > pk.scores.blue ? "red" :
      pk.scores.blue > pk.scores.red ? "blue" : "draw";

    await LivePKModel.endPK(pk.pk_id, winner);

    io.to(`live_${pk.live_id}`).emit("pk:end", {
      pk_uid,
      winner,
      scores: pk.scores
    });

    activePK.delete(pk_uid);
  }

};