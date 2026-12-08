import { PKModel } from "../../models/pkModel.js";
import { startPKTimer } from "../../utils/pkTimer.js";

const pendingPK = new Map();
const activePK = new Map();

const PK_WAIT_SECONDS = 120; // 2 minutes

export const PKController = {

  async request1v1(io, socket, data) {
    if (!data.room_id || !data.userA || !data.userB) {
      throw new Error("Invalid PK data");
    }

    const pk_uid = `PK_${Date.now()}`;

    const [res] = await PKModel.createPK({
      pk_uid,
      room_id: data.room_id,
      mode: "1v1",
      duration: data.duration,
      created_by: socket.userId
    });

    await PKModel.addParticipants(res.insertId, [
      { user_id: data.userA, team: "red" },
      { user_id: data.userB, team: "blue" }
    ]);

    // ⏳ START SERVER-SIDE WAIT TIMER
    let secondsLeft = PK_WAIT_SECONDS;

    const waitTimer = setInterval(async () => {
      secondsLeft--;

      io.to(`room:${data.room_id}`).emit("pk:wait_tick", {
        pk_uid,
        seconds_left: secondsLeft
      });

      if (secondsLeft <= 0) {
        clearInterval(waitTimer);
        pendingPK.delete(pk_uid);

        if (PKModel.expirePK) {
          await PKModel.expirePK(res.insertId);
        }

        io.to(`room:${data.room_id}`).emit("pk:timeout", {
          pk_uid,
          room_id: data.room_id,
          message: "PK request expired"
        });
      }
    }, 1000);

    pendingPK.set(pk_uid, {
      pk_id: res.insertId,
      room_id: data.room_id,
      duration: data.duration,
      accepted: {
        [data.userA]: false,
        [data.userB]: false
      },
      timer: waitTimer
    });

    io.to(`room:${data.room_id}`).emit("pk:invite", {
      pk_uid,
      pk_id: res.insertId,
      room_id: data.room_id,
      from: socket.userId,
      userA: data.userA,
      userB: data.userB,
      duration: data.duration,
      wait_seconds: PK_WAIT_SECONDS
    });

    return {
      pk_uid,
      pk_id: res.insertId,
      room_id: data.room_id
    };
  },
  async accept1v1(io, socket, pk_uid) {
    const pk = pendingPK.get(pk_uid);
    if (!pk) {
      throw new Error("PK expired or invalid");
    }

    pk.accepted[socket.userId] = true;
    await PKModel.markAccepted(pk.pk_id, socket.userId);

    const acceptedCount = Object.values(pk.accepted).filter(Boolean).length;

    if (acceptedCount === 2) {
      clearInterval(pk.timer);
      pendingPK.delete(pk_uid);
      await this.startPK(io, pk_uid, pk);
    }

    return {
      pk_uid,
      room_id: pk.room_id,
      accepted_by: socket.userId
    };
  },
  async reject1v1(io, socket, pk_uid) {
      const pk = pendingPK.get(pk_uid);
      if (!pk) {
        throw new Error("PK already expired or invalid");
      }
    
       if (pk.timer) {
        clearInterval(pk.timer);
      }
    
      pendingPK.delete(pk_uid);
       if (PKModel.rejectPK) {
        await PKModel.rejectPK(pk.pk_id, socket.userId);
      }
      io.to(`room:${pk.room_id}`).emit("pk:rejected", {
        pk_uid,
        room_id: pk.room_id,
        rejected_by: socket.userId,
        message: "PK invite rejected"
      });
      return {
        pk_uid,
        room_id: pk.room_id,
        rejected_by: socket.userId
      };
    },
  async startPK(io, pk_uid, pk) {
      const start = new Date();
      const end = new Date(start.getTime() + pk.duration * 1000);
    
      await PKModel.startPK(pk.pk_id, start, end);
    
      let secondsLeft = pk.duration;
    
      // ⏱️ START SECOND-WISE PK TIMER
      const pkInterval = setInterval(async () => {
        secondsLeft--;
    
        io.to(`room:${pk.room_id}`).emit("pk:running_tick", {
          pk_uid,
          seconds_left: secondsLeft
        });
    
        // ⛔ Time finished
        if (secondsLeft <= 0) {
          clearInterval(pkInterval);
          await this.endPK(io, pk_uid);
        }
      }, 1000);
    
      activePK.set(pk_uid, {
        pk_id: pk.pk_id,
        room_id: pk.room_id,
        scores: { red: 0, blue: 0 },
        timer: pkInterval
      });
    
      io.to(`room:${pk.room_id}`).emit("pk:start", {
        pk_uid,
        end_time: end,
        duration: pk.duration
      });
    },
  
  gift(io, data) {
    const { room_id, team, gift_value } = data;

    for (const pk of activePK.values()) {
      if (pk.room_id === room_id) {
        pk.scores[team] =
          (pk.scores[team] || 0) + gift_value;

        io.to(`room:${room_id}`).emit("pk:score", pk.scores);
      }
    }
  },
  async endPK(io, pk_uid) {
   const pk = activePK.get(pk_uid);
   if (!pk) return;
    if (pk.timer) {
     clearInterval(pk.timer);
    }
    const winner =
      pk.scores.red > pk.scores.blue ? "red" :
      pk.scores.blue > pk.scores.red ? "blue" : "draw";

      await PKModel.endPK(pk.pk_id, winner);
      io.to(`room:${pk.room_id}`).emit("pk:end", {
        pk_uid,
        winner,
        scores: pk.scores
      });
      activePK.delete(pk_uid);
    }

};
