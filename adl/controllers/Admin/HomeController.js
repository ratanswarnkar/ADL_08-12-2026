import {getTotalUserCount } from "../../models/usersModel.js";
import { RoomService } from "../../models/roomModel.js";

export const dashboard = async (req, res) => {
    const totalUser=await getTotalUserCount();
 
    const TotalRoomcounts = await RoomService.getRoomCounts();
   res.render("admin/index.ejs", {
    title: "Welcome to MVC Node.js",
    message: "This is EJS running with MVC pattern",
    users:totalUser,
    totalRooms:TotalRoomcounts
  });
};

