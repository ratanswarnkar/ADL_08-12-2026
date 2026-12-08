// app.js
import express from "express";
import http from "http";
import path from "path";
import { fileURLToPath } from "url";
import { Server } from "socket.io";
import apiRoutes from "./routes/apiRoutes.js";

// For ES Modules (__dirname replacement)
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const app = express();
const PORT = process.env.PORT || 5105;

// Middleware
app.use(express.json());

// Serve static files
app.use(express.static(path.join(__dirname, "public")));

// API routes
app.use("/api", apiRoutes);

// Default route
app.get("/", (req, res) => {
  res.sendFile(path.join(__dirname, "public", "test-group-call.html"));
});

// Create HTTP + Socket.IO server
const server = http.createServer(app);
const io = new Server(server, {
  cors: { origin: "*", methods: ["GET", "POST"] },
});


// ==============================
// 🔊 Group Audio Call Signaling
// ==============================
io.on("connection", (socket) => {
  console.log("🟢 User connected:", socket.id);

  // When a user joins a room
  socket.on("join_room", (roomId) => {
    socket.join(roomId);
    console.log(`👥 ${socket.id} joined room ${roomId}`);

    // Get all existing users already in this room
    const existingPeers = Array.from(io.sockets.adapter.rooms.get(roomId) || []).filter(
      (id) => id !== socket.id
    );

    // Send list of existing peers to the new user
    socket.emit("existing_peers", existingPeers);

    // Notify other peers in the room about the new user
    socket.to(roomId).emit("user_joined", socket.id);
  });

  // Handle SDP offer
  socket.on("offer", (data) => {
    // { to, sdp }
    if (!data?.to || !data?.sdp) return;
    io.to(data.to).emit("offer", { from: socket.id, sdp: data.sdp });
  });

  // Handle SDP answer
  socket.on("answer", (data) => {
    // { to, sdp }
    if (!data?.to || !data?.sdp) return;
    io.to(data.to).emit("answer", { from: socket.id, sdp: data.sdp });
  });

  // Handle ICE candidates
  socket.on("candidate", (data) => {
    // { to, candidate }
    if (!data?.to || !data?.candidate) return;
    io.to(data.to).emit("candidate", { from: socket.id, candidate: data.candidate });
  });

  // Handle leaving the room
  socket.on("leave_room", (roomId) => {
    socket.leave(roomId);
    socket.to(roomId).emit("user_left", socket.id);
    console.log(`🚪 ${socket.id} left room ${roomId}`);
  });

  socket.on("disconnect", () => {
    console.log("❌ Disconnected:", socket.id);
  });
});

// Start server
server.listen(PORT, () => {
  console.log(`🚀 Server running at http://localhost:${PORT}`);
  console.log(`📂 Serving static files from ${path.join(__dirname, "public")}`);
});
