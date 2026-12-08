import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import dotenv from "dotenv";
dotenv.config();
import { getUsersForMatch,getUserById } from "../../models/usersModel.js";
import { sendFriendRequest } from "../../models/friendModel.js";
import { UserVoiceMatchStore,checkMutualLike } from "../../models/UserVoiceMatch.js";
 import { sendPushNotification,sendTopicNotification } from "../../helpers/notification.helper.js";
import { parseNotificationTemplate } from "../../helpers/notificationTemplateParser.js";
import { NotificationTemplateModel } from "../../models/NotificationTemplateModel.js";
export const VoiceMatchlist = async (req, res) => {
  try {
    const { user_id } = req.params;
    const userlist = await getUsersForMatch(user_id);
    return res.json({
      status: true,
      userlist,
      message: "User list get successfully"
     });

  } catch (err) {
    return res.status(500).json({
      status: false,
      message: err.message,
    });
  }
};


 

export const VoiceMatchStore = async (req, res) => {
  try {
    const { user_id, match_user_id, status } = req.body;
     await UserVoiceMatchStore(user_id, match_user_id, status);
     if (status === "1") {
      const isMutual = await checkMutualLike(user_id, match_user_id);
       if (isMutual) {
        await sendFriendRequest(user_id, match_user_id);
        await sendFriendRequest(match_user_id, user_id); 
      }
    }

    return res.json({
      status: true,
      message: status === "1"
        ? "Profile liked successfully"
        : "Profile skipped"
    });

  } catch (err) {
    return res.status(500).json({
      status: false,
      message: err.message
    });
  }
};



