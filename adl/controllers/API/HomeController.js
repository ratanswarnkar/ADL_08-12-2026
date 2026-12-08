import { updateUserStatus, getActiveUsers } from "../../models/usersModel.js";
import { getTabPostsService, getSinglePostService } from "../../models/postModel.js";
import { RoomService } from "../../models/roomModel.js";
import { getHomeBanner } from "../../models/sliderModel.js";
import RoomMusicModel from "../../models/RoomMusicModel.js";

class HomeController {
  static async subscribe(socket, data, io) {
    try {
      const { userId } = data;
      console.log(userId,'get user id ');
      socket.userId = userId;
      await updateUserStatus(userId, 1);
      const users = await getActiveUsers();
      io.emit("home:active_users", users);
    } catch (err) {
      console.error("Subscribe Error:", err);
    }
  }

  // =======================
  // GET BANNER
  // =======================
  static async getBanner(socket) {
    try {
      const banners = await getHomeBanner();
      socket.emit("home:active_banner", {
        status: true,
        banners
      });
    } catch (err) {
      console.error("Banner Error:", err);
    }
  }
  
  

  // =======================
  // FETCH TAB POSTS
  // =======================
  static async fetchTab(socket, data) {
    try {
      const { tab, page } = data;
      const viewer_user_id = socket.userId; // Auto detect user ID
      const posts = await getTabPostsService(tab, page, viewer_user_id);
      socket.emit("home:tab_data", {
        tab,
        page,
        posts
      });
    } catch (err) {
      console.error("Tab Fetch Error:", err);
    }
  }
  
    static async fetchActiveRooms(socket, io) {
      try {
        const rooms = await RoomService.getActiveRooms();
         socket.emit("room:activeRooms", {
          status: true,
          rooms
        });
      } catch (err) {
        console.error("Banner Error:", err);
      }
    }
  // =======================
  // NEW POST EVENT
  // =======================
      static async onNewPost(io, socket, post_id) {
        try {
          const user_id = socket.userId;
          const post = await getSinglePostService(post_id, user_id);
          io.emit("home:new_post", {
            status: true,
            post
          });
    
        } catch (err) {
          console.error("New Post Error:", err);
        }
      }
      
      static async onNewRoom(io, socket, post_id) {
        try {
          const user_id = socket.userId;
          const rooms = await RoomService.getRoomState(post_id, user_id);
           console.log(rooms,'get new rooms');
          io.emit("room:new_room", {
            status: true,
            rooms
          });
    
        } catch (err) {
          console.error("New Post Error:", err);
        }
      }
      
      static async onupdateNewRoom(io, socket, post_id) {
        try {
          const user_id = socket.userId;
          const rooms = await RoomService.getRoomState(post_id, user_id);
          io.emit("room:update_new_room", {
            status: true,
            rooms
          });
    
        } catch (err) {
          console.error("New Post Error:", err);
        }
      }
  
     static async LatestPostDetails(socket, data, io) {
      try {
        const postSubscribers = {};
        const { post_id } = data;
        const user_id = socket.userId;
        if (!postSubscribers[post_id]) {
          postSubscribers[post_id] = [];
        }
        if (!postSubscribers[post_id].includes(socket.id)) {
          postSubscribers[post_id].push(socket.id);
        }
        const post = await getSinglePostService(post_id, user_id);
        socket.emit("home:postIdwise", {
          status: true,
          post
        });
      } catch (err) {
        console.error("Post Details Error:", err);
      }
    }
    static async forceLogoutUserApi (req, res){
  try {
    const { user_id, reason } = req.body;

    if (!user_id) {
      return res.status(400).json({
        status: false,
        message: "user_id is required"
      });
    }

    const logoutReason =
      reason || "Your account has been blocked by admin";

    // Get Socket.IO instance
    const io = req.app.get("io");

    if (!io) {
      return res.status(500).json({
        status: false,
        message: "Socket.IO instance not available"
      });
    }

    let logoutSent = false;
    let socketCount = 0;

    // Find all connected sockets
    const sockets = await io.fetchSockets();

    for (const socket of sockets) {
  console.log("Connected Socket:", {
    socketId: socket.id,
    userId: socket.userId
  });

  if (String(socket.userId) === String(user_id)) {

    console.log("Force logout event sending:", {
      socketId: socket.id,
      userId: socket.userId
    });

    socket.emit("auth:force_logout", {
      status: true,
      logout: true,
      user_id,
      reason: logoutReason
    });

    console.log("Force logout event emitted");

    socket.disconnect(true);

    logoutSent = true;
    socketCount++;
  }
}

    return res.status(200).json({
      status: true,
      message: logoutSent
        ? "User force logout successfully"
        : "User is not currently connected",
      user_id,
      socket_count: socketCount
    });

  } catch (error) {
    console.error("Force Logout API Error:", error);

    return res.status(500).json({
      status: false,
      message: "Something went wrong"
    });
  }
}
    
     

   static async disconnect(socket, io) {
    try {
      if (socket.userId) {
        await updateUserStatus(socket.userId, 0);
      }

      const users = await getActiveUsers();
      io.emit("home:active_users", users);

    } catch (err) {
      console.error("Disconnect Error:", err);
    }
  }
}

export default HomeController;
