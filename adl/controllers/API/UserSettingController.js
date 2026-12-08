import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import dotenv from "dotenv";
dotenv.config();
import { updateUserSettings } from "../../models/userSettingModel.js";
export const updateUserSettingsController = async (req, res) => {
  try {
    const { user_id } = req.params;

    const updated = await updateUserSettings(user_id, req.body);

    return res.json({
      status: true,
      message: "User settings updated successfully"
     });

  } catch (err) {
    return res.status(500).json({
      status: false,
      message: err.message,
    });
  }
};
