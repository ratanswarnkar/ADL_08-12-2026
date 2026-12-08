import express from 'express';
import http from "http";
import path from "path";
import { fileURLToPath } from "url";
import { Server as SocketIOServer } from 'socket.io';
import { createAdapter } from "@socket.io/redis-adapter";
 import cors from 'cors';
import dotenv from 'dotenv';
import socketRoutes from "./socket/socket.js";
import apiRoutes from "./routes/apiRoutes.js";
import { baishunMerchantRouter, baishunAppRouter } from "./routes/baishunRoutes.js";
import liveRoutes from "./routes/liveRoutes.js";
import adminRoutes from "./routes/adminRoutes.js";
import "./cron/roomRewardCron.js";
dotenv.config();
const app = express();
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

global.connectedUsers = new Map();
const PORT = process.env.PORT || 6656;
const ORIGIN = process.env.ALLOWED_ORIGIN || '*';
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
app.use(cors({ origin: ORIGIN, credentials: true }));
app.set("view engine", "ejs");
app.set("views", path.join(__dirname, "views"));
const server = http.createServer(app);
const io = new SocketIOServer(server, {
  cors: { origin: ORIGIN, methods: ['GET', 'POST'] },
  // Heartbeat: 25s ping (default) and 30s timeout (default 20s) to tolerate
  // slow mobile networks without extra traffic. Room membership survives
  // short drops via the grace period in socket/roomPresence.js.
  pingInterval: 25000,
  pingTimeout: 30000,
});
app.use((req, res, next) => {
  req.io = io;
  next();
});
app.use("/api", apiRoutes);
app.use("/api/baishun", baishunAppRouter);
app.use("/v1/api", baishunMerchantRouter);
app.use("/api/live", liveRoutes);
app.use("/admin", adminRoutes);
app.use(express.static(path.join(__dirname, "public")));

app.set("io", io);

socketRoutes(io);
server.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});



// import express from "express";
// import http from "http";
// import path from "path";
// import { fileURLToPath } from "url";
// import { Server } from "socket.io";

// // small apiRoutes stub so app.use('/api', ...) won't fail
// import apiRoutes from "./routes/apiRoutes.js";

// // __dirname for ES modules
// const __filename = fileURLToPath(import.meta.url);
// const __dirname = path.dirname(__filename);

// const app = express();
// const PORT = process.env.PORT || 5105;

// // parse JSON
// app.use(express.json());

// // serve public folder
// app.use(express.static(path.join(__dirname, "public")));

// // mount API routes (stub)
// app.use("/api", apiRoutes);

// // default route
// app.get("/", (req, res) => {
//   res.sendFile(path.join(__dirname, "public", "test-call.html"));
// });

// // create server & socket.io
// const server = http.createServer(app);
// const io = new Server(server, {
//   cors: { origin: "*", methods: ["GET", "POST"] },
// });

// // Signaling logic
// io.on("connection", (socket) => {
//   console.log("Socket connected:", socket.id);

//   socket.on("join_room", (roomId) => {
//     socket.join(roomId);
//     console.log(`${socket.id} joined ${roomId}`);
//     socket.to(roomId).emit("user_joined", { peerId: socket.id });
//   });

//   socket.on("offer", (payload) => {
//     if (!payload || !payload.room) return;
//     socket
//       .to(payload.room)
//       .emit("offer", { from: socket.id, sdp: payload.sdp });
//   });

//   socket.on("answer", (payload) => {
//     if (!payload || !payload.room) return;
//     socket
//       .to(payload.room)
//       .emit("answer", { from: socket.id, sdp: payload.sdp });
//   });

//   socket.on("candidate", (payload) => {
//     if (!payload || !payload.room) return;
//     socket
//       .to(payload.room)
//       .emit("candidate", { from: socket.id, candidate: payload.candidate });
//   });

//   socket.on("leave_room", (roomId) => {
//     socket.leave(roomId);
//     socket.to(roomId).emit("user_left", { peerId: socket.id });
//     console.log(`${socket.id} left ${roomId}`);
//   });

//   socket.on("disconnect", () => {
//     console.log("Socket disconnected:", socket.id);
//   });
// });

// // start server
// server.listen(PORT, () => {
//   console.log(`Server running at http://localhost:${PORT}`);
//   console.log(`Serving static files from ${path.join(__dirname, "public")}`);
// });


// const rooms = new Map();

// io.on('connection', (socket) => {
//   const socketState = { userId: null, roomId: null };

//   const broadcastRoomState = (roomId) => {
//     const room = rooms.get(roomId);
//     if (!room) return;
//     const payload = {
//       id: room.id,
//       createdBy: room.createdBy,
//       createdAt: room.createdAt,
//       participants: Array.from(room.participants.values()),
//       status: room.status.value,
//       statusUpdatedBy: room.status.updatedBy,
//       statusUpdatedAt: room.status.updatedAt,
//     };
//     io.to(roomId).emit('room-updated', payload);
//   };

//   socket.on('identify', ({ userId }) => {
//     socketState.userId = userId ?? `user_${uuid()}`;
//     socket.emit('identified', { userId: socketState.userId });
//   });

//   socket.on('create-room', ({ roomId, userId }, ack) => {
//     const creatorId = userId ?? socketState.userId ?? `user_${uuid()}`;
//     const finalRoomId = roomId ?? `room_${Date.now()}`;
//     const now = new Date().toISOString();

//     rooms.set(finalRoomId, {
//       id: finalRoomId,
//       createdBy: creatorId,
//       createdAt: now,
//       participants: new Map([[socket.id, creatorId]]),
//       status: { value: 'ringing', updatedBy: creatorId, updatedAt: now },
//     });

//     socket.join(finalRoomId);
//     socketState.roomId = finalRoomId;
//     socketState.userId = creatorId;

//     broadcastRoomState(finalRoomId);
//     ack?.({ ok: true, roomId: finalRoomId, userId: creatorId });
//   });

//   socket.on('join-room', async ({ roomId, userId }, ack) => {
//     const targetRoomId = roomId;
//     if (!rooms.has(targetRoomId)) {
//       socket.emit('room-missing', { roomId: targetRoomId });
//       ack?.({ ok: false, error: 'ROOM_NOT_FOUND' });
//       return;
//     }

//     const room = rooms.get(targetRoomId);
//     const participantId = userId ?? socketState.userId ?? `user_${uuid()}`;

//     room.participants.set(socket.id, participantId);
//     room.status = {
//       value: 'connecting',
//       updatedBy: participantId,
//       updatedAt: new Date().toISOString(),
//     };

//     socket.join(targetRoomId);
//     socketState.roomId = targetRoomId;
//     socketState.userId = participantId;

//     socket.to(targetRoomId).emit('user-joined', { userId: participantId });
//     broadcastRoomState(targetRoomId);
//     ack?.({ ok: true, roomId: targetRoomId, userId: participantId });
//   });

//   socket.on('offer', ({ roomId, offer }, ack) => {
//     const room = rooms.get(roomId);
//     if (!room) return ack?.({ ok: false, error: 'ROOM_NOT_FOUND' });

//     const from = socketState.userId ?? room.participants.get(socket.id);
//     socket.to(roomId).emit('offer', {
//       type: 'offer',
//       from,
//       offer,
//       timestamp: Date.now()
//     });
//     ack?.({ ok: true });
//   });

//   socket.on('answer', ({ roomId, answer }, ack) => {
//     const room = rooms.get(roomId);
//     if (!room) return ack?.({ ok: false, error: 'ROOM_NOT_FOUND' });

//     const from = socketState.userId ?? room.participants.get(socket.id);
//     socket.to(roomId).emit('answer', {
//       type: 'answer',
//       from,
//       answer,
//       timestamp: Date.now()
//     });
//     ack?.({ ok: true });
//   });

//   socket.on('ice-candidate', ({ roomId, candidate }, ack) => {
//     const room = rooms.get(roomId);
//     if (!room) return ack?.({ ok: false, error: 'ROOM_NOT_FOUND' });

//     const from = socketState.userId ?? room.participants.get(socket.id);
//     socket.to(roomId).emit('ice-candidate', {
//       type: 'ice-candidate',
//       from,
//       candidate,
//       timestamp: Date.now()
//     });
//     ack?.({ ok: true });
//   });

//   socket.on('update-status', ({ roomId, status, extra }, ack) => {
//     const room = rooms.get(roomId);
//     if (!room) return ack?.({ ok: false, error: 'ROOM_NOT_FOUND' });

//     const updatedBy = socketState.userId ?? room.participants.get(socket.id);
//     room.status = {
//       value: status,
//       updatedBy,
//       updatedAt: new Date().toISOString(),
//       ...(extra ?? {}),
//     };

//     io.to(roomId).emit('call-status', {
//       status,
//       updatedBy,
//       updatedAt: room.status.updatedAt,
//       extra: extra ?? {},
//     });

//     broadcastRoomState(roomId);
//     ack?.({ ok: true });
//   });

//   const cleanUpRoom = (roomId, userId) => {
//     const room = rooms.get(roomId);
//     if (!room) return;

//     room.participants.delete(socket.id);

//     if (room.participants.size === 0) {
//       rooms.delete(roomId);
//     } else {
//       io.to(roomId).emit('user-left', { userId });
//       broadcastRoomState(roomId);
//     }
//   };

//   socket.on('leave-room', ({ roomId }, ack) => {
//     const room = rooms.get(roomId);
//     const userId = socketState.userId ?? room?.participants.get(socket.id);

//     socket.leave(roomId);
//     cleanUpRoom(roomId, userId);
//     ack?.({ ok: true });
//   });

//   socket.on('disconnect', () => {
//     const { roomId } = socketState;
//     if (!roomId) return;

//     const room = rooms.get(roomId);
//     const userId = socketState.userId ?? room?.participants.get(socket.id);

//     cleanUpRoom(roomId, userId);
//   });
// });




