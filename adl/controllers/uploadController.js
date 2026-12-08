import { uploadToCloudinary } from "../utils/cloudinaryUpload.js";
import { insertAvatar } from "../models/avatarModel.js";

export const uploadAvatar = async (req, res) => {
  try {

    if (!req.file) {
      return res.status(400).json({ status: false, message: "No avatar uploaded" });
    }

    // Reusable global function used here
    const result = await uploadToCloudinary(req.file.buffer, "avatar");
     const avatarId = await insertAvatar(result.secure_url);

    return res.status(200).json({
      status: true,
      message: "Avatar uploaded successfully",
    //   avatar_id: avatarId,
      avatar_url: result.secure_url
    });

  } catch (err) {
    return res.status(500).json({
      status: false,
      message: "Server error",
      error: err.message
    });
  }
};
