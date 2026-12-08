import { searchUsers, getRoomsByUserIds } from "../../models/searchModel.js";

export const searchDetails = async (req, res) => {
  try {
    const { search } = req.body;

    if (!search) {
      return res.status(400).json({
        success: false,
        message: "search keyword is required"
      });
    }
    const users = await searchUsers(search);
   
    const rooms = await getRoomsByUserIds(search);

    return res.status(200).json({
      success: true,
      message: "Search results fetched successfully",
      users, 
      rooms  
    });

  } catch (error) {
    console.error("❌ searchDetails error:", error);
    return res.status(500).json({
      success: false,
      message: "Internal server error"
    });
  }
};
