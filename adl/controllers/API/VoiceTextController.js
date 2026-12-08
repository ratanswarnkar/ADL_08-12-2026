import { UserVoiceQuestionModel } from "../../models/UserVoiceQuestionModel.js";
import { getProfileMatchPercent } from "../../services/profileMatch.js";
import { ChatModel } from "../../models/messageModel.js";
import { getUserById } from "../../models/usersModel.js";
import { sendFriendRequest } from "../../models/friendModel.js";
export const VoiceTextController = {

  async insertUserVoiceQuestion(req, res) {
    try {
      const {
        userId,
        questionId,
        preferredAnswer,
        voiceUrl
      } = req.body;

      // 🔹 Validation
      if (!userId || !questionId || !voiceUrl) {
        return res.status(400).json({
          status: false,
          message: "userId, questionId and voiceUrl are required"
        });
      }

      // 🔹 Save to DB
      const savedData = await UserVoiceQuestionModel.InsertUserQuestionOption(questionId, preferredAnswer , userId, voiceUrl );

      return res.status(200).json({
        status: true,
        message: "Voice answer saved successfully",
        data: savedData
      });

    } catch (err) {
      console.error("Voice register error:", err);
      return res.status(500).json({
        status: false,
        message: err.message
      });
    }
  },
  async getRandomUserVoiceProfiles(req, res) {
  try {
    const limit = parseInt(req.query.limit) || 10;
    const { userId } = req.params;

    if (!userId) {
      return res.status(400).json({
        status: false,
        message: "userId is required"
      });
    }

    // 🔹 Random users
    const rows =
      await UserVoiceQuestionModel.getRandomUsersWithQuestions(limit,userId);

    // 🔹 Self user questions
    const selfRows =
      await UserVoiceQuestionModel.getUsersWithQuestionsByUserId(userId);

    if (!rows || rows.length === 0) {
      return res.status(404).json({
        status: false,
        message: "No users found"
      });
    }

    // ============================
    // 🔹 Group RANDOM users
    // ============================
    const usersMap = {};

    rows.forEach(row => {
      if (!usersMap[row.user_id]) {
        usersMap[row.user_id] = {
          id: row.user_id,
          name: row.name,
          rashi:row.rashi,
          age:row.age,
          gender: row.gender,
          avatar: row.avatar,
          questions: []
        };
      }

      usersMap[row.user_id].questions.push({
        question_id: row.question_id,
        question: row.question,
        question_option_id: row.question_option_id,
        voice_url: row.voice_url,
        status: row.status,
        created_at: row.created_at
      });
    });

    // ============================
    // 🔹 Group SELF user
    // ============================
    let selfProfile = null;

    if (selfRows && selfRows.length > 0) {
      selfProfile = {
        id: selfRows[0].user_id,
        name: selfRows[0].name,
        gender: selfRows[0].gender,
        avatar: selfRows[0].avatar,
        questions: selfRows.map(row => ({
          question_id: row.question_id,
          question: row.question,
          question_option_id: row.question_option_id,
          voice_url: row.voice_url,
          status: row.status,
          created_at: row.created_at
        }))
      };
    }

    // ============================
    // ✅ FINAL RESPONSE
    // ============================
    return res.json({
      status: true,
      message: "User voice profiles fetched successfully",
      data: {
        selfProfile,
        users: Object.values(usersMap)
      }
    });

  } catch (err) {
    console.error("Get random user voice profiles error:", err);
    return res.status(500).json({
      status: false,
      message: err.message
    });
  }
},
  async profileMatch(req, res) {
  try {
    const { userId, opponentId } = req.params;

    // 🔹 Validation
    if (!userId || !opponentId) {
      return res.status(400).json({
        status: false,
        message: "userId and opponentId are required"
      });
    }

    // 🔹 Sort IDs to generate stable conversationId
    const ids = [
      parseInt(userId),
      parseInt(opponentId)
    ].sort((a, b) => a - b);

    const conversationId = `conv_${ids[0]}_${ids[1]}`;
    
     await sendFriendRequest(userId, opponentId);
     await sendFriendRequest(opponentId,userId);

    // 🔹 Ensure conversation exists
    await ChatModel.createConversationIfNotExists(
      conversationId,
      ids[0],
      ids[1]
    );

    // 🔹 Fetch both users
    const user = await getUserById(ids[0]);
    const opponent = await getUserById(ids[1]);

    if (!user || !opponent) {
      return res.status(404).json({
        status: false,
        message: "User not found"
      });
    }

    // 🎯 Random match percent (75–100)
    const matchPercent =
      Math.floor(Math.random() * (100 - 75 + 1)) + 75;

    // ✅ Final Response
    return res.status(200).json({
      status: true,
      message: "Profile match calculated successfully",
      data: {
        conversationId,
        matchPercent:String(matchPercent),
        users: {
          user: {
            id: user.id,
            name: user.name,
            gender: user.gender,
            avatar: user.avatar_url
          },
          opponent: {
            id: opponent.id,
            name: opponent.name,
            gender: opponent.gender,
            avatar: opponent.avatar_url
          }
        }
      }
    });

  } catch (err) {
    console.error("Profile match error:", err);
    return res.status(500).json({
      status: false,
      message: err.message
    });
  }
}


  

};
