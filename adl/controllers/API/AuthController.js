import { verifyRegistrationToken } from "../../services/auth/authHelpers.js";
import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import dotenv from "dotenv";
import { RoomService } from "../../models/roomModel.js";
import { SellerModel } from "../../models/sellerModel.js";
import Family from "../../models/familyModel.js";
import { sendOtpService,verifyOtpService } from "../../services/otpService.js";
import {  createWalletIfNotExists, getWalletByUser
} from "../../models/UserWalletModel.js";
dotenv.config();
import messages from "../../config/messages.js";

import { addMultipleBackgroundsService,getUserByMobile,getUserByEmail ,registerUserService,getUserById,updateUserService,getUserProfileService, getAllUsers,getUserByMobileActive} from "../../models/usersModel.js";
import { generateToken } from "../../utils/jwt.js";
import pool from "../../config/db.js";
import { updateUserSettings,getUserSettingsService } from "../../models/userSettingModel.js";
import { getFollowersCount, getFollowingCount,getProfileFollowingCount} from "../../models/followModel.js";
import { calculateAge,getRashiByName } from "../../helpers/datehelper.js";
import { intToBool,boolToInt } from "../../helpers/boolToInt.js";
import { saveUserSpecis,getUserSpecis } from "../../models/userSpecisModel.js";
import { insertAnswer, updateAnswer, getAnswersByUserId,getAnswersByUserIdQuestion } from "../../models/questionAnswerModel.js";
import { storeUserLocation,getLocationLogs } from "../../models/userLocationModel.js";
import { createPostService,getPostsByUserService ,getSinglePostService} from "../../models/postModel.js";
import { sendPushNotification,sendTopicNotification } from "../../helpers/notification.helper.js";
import { parseNotificationTemplate } from "../../helpers/notificationTemplateParser.js";
import { NotificationTemplateModel } from "../../models/NotificationTemplateModel.js";
import { addVisitorService,getVisitorCountService,getVisitorsService } from "../../models/visitorModel.js";
import { insertGiftPurchase, insertGiftTransaction,getGiftTransactionsByUser,getRoomGiftTransactionsByUser } from "../../models/GiftTransactionModel.js";
import Agency from "../../models/agencyModel.js";
import ShopModel from "../../models/shopModel.js";
import Medal from "../../models/MedalModel.js";
import Tag from "../../models/TagModel.js";

export const sendOtp = async (req, res) => {
  try {
    const { mobile } = req.body;

    if (!mobile) {
      return res.status(400).json({
        status: false,
        message: messages.errors.mobileRequired
      });
    }
    const result = await sendOtpService(mobile);
    if (!result.success) {
      return res.status(500).json({
        status: false,
        message: messages.errors.sendOtpFailed,
        error: result.error
      });
    }
    const otp = result.data.otp;
    const expires_at = new Date(Date.now() + 5 * 60 * 1000);
    const [rows] = await pool.query(
      `SELECT id, otp_count FROM user_otps WHERE mobile = ?`,
      [mobile]
    );

    if (rows.length > 0) {
      // ✅ UPDATE + increment count
      await pool.query(
        `UPDATE user_otps 
         SET otp = ?, 
             expires_at = ?, 
             otp_count = otp_count + 1
         WHERE mobile = ?`,
        [otp, expires_at, mobile]
      );
    } else {
      // ✅ INSERT with count = 1
      await pool.query(
        `INSERT INTO user_otps (mobile, otp, expires_at, otp_count) 
         VALUES (?, ?, ?, ?)`,
        [mobile, otp, expires_at, 1]
      );
    }
    return res.status(200).json({
      status: true,
      message: messages.success.otpSent,
      otp: result.data.otp
    });

  } catch (error) {
    return res.status(500).json({
      status: false,
      message: messages.errors.serverError,
      error: error.message
    });
  }
};
export const verifyOtp = async (req, res) => {
  try {
    const { mobile, otp,fcm_token } = req.body || {};

    if (!mobile || !otp || !fcm_token) {
      return res.status(400).json({
        status: false,
        message: messages.errors.otpRequired
      });
    }

    const result = await verifyOtpService(mobile, otp);
    const errorCode = parseInt(
      result?.data?.error ||
      result?.data?.code ||
      result?.errorCode ||
      result?.code ||
      null
    );

    // ❌ Wrong OTP
    if (!result.success || errorCode === 400) {
      return res.status(400).json({
        status: false,
        register: false,
        message: messages.errors.verifyOtpFailed
      });
    }

    // ✔ OTP Correct — check user
    const user = await getUserByMobile(mobile);

    // ❌ User does NOT exist → return register:false
    // if (user && user.is_deleted != 0) {
    //   return res.status(400).json({
    //     status: false,
    //     register: false,
    //     message: "Your account has been deleted by admin. Please contact support."
    //   });
    // }
    if(user && user.is_deleted != 0){
      return res.status(200).json({
        status: true,
        register: false,
        message: messages.success.otpVerified
      });   
    }
    else if (!user ) {
      return res.status(200).json({
        status: true,
        register: false,
        message: messages.success.otpVerified
      });
    }

    // ✔ User Exists → Generate Token
    const access_token = generateToken({
      id: user.id,
      phone: user.phone,
      email: user.email
    });
    const user_id=user.id;
    const updateData = {};
    if (fcm_token !== undefined) updateData.fcm_token = fcm_token;
    const updatedUser = await updateUserService(user_id, updateData);
        const userData=await getUserById(user_id);
        const fullname=userData.username;
        const fcm_tokens=userData.fcm_token;
        const template_key='login_welcome';
        const template = await NotificationTemplateModel.getByTemplateKey(template_key);
        const { titles, descriptions } = parseNotificationTemplate(template, {
              username:fullname
            });
            const template_title = titles;
            const template_description = descriptions;
            await sendPushNotification({
                    token: fcm_tokens,
                    title: template_title,
                    body: template_description,
                    data: {
                      type: "login_welcome",
                      follower_id:"Login"
                    }
                  });
   
    return res.status(200).json({
      status: true,
      register: true,
      message: messages.success.otpVerified,
      access_token: access_token,
      token_type: "Bearer",
      data: user
    });

  } catch (error) {
    return res.status(500).json({
      status: false,
      message: messages.errors.serverError,
      error: error.message
    });
  }
};
export const loginWithPassword = async (req, res) => {
  try {
    const { mobile, password, fcm_token } = req.body || {};

    // ✅ Validation
    if (!mobile || !password) {
      return res.status(400).json({
        status: false,
        message: "Mobile number and password are required"
      });
    }

    // ✅ Check User
    const user = await getUserByMobileActive(mobile);

    if (!user) {
      return res.status(400).json({
        status: false,
        register: false,
        message: "User not found. Please register first."
      });
    }

    // ❌ Deleted User
    if (user.is_deleted != 0) {
      return res.status(400).json({
        status: false,
        register: false,
        message: "Your account has been deleted. Contact support."
      });
    }
     if (user.status == 0) {
      return res.status(400).json({
        status: false,
        register: false,
        message: "Your account blocked by admin. Please Contact support."
      });
    }

    // ❌ Password Check
    const isMatch = await bcrypt.compare(password, user.password);

    if (!isMatch) {
      return res.status(400).json({
        status: false,
        message: "Invalid password"
      });
    }

    // ✅ Generate Token
    const access_token = generateToken({
      id: user.id,
      phone: user.phone,
      email: user.email
    });

    // ✅ Update FCM Token
    const updateData = {};
    if (fcm_token !== undefined) updateData.fcm_token = fcm_token;

    await updateUserService(user.id, updateData);

    // ✅ Get Updated User
    const userData = await getUserById(user.id);

    // ✅ Send Notification
    const template_key = 'login_welcome';
    const template = await NotificationTemplateModel.getByTemplateKey(template_key);

    const { titles, descriptions } = parseNotificationTemplate(template, {
      username: userData.username
    });

    await sendPushNotification({
      token: userData.fcm_token,
      title: titles,
      body: descriptions,
      data: {
        type: "login_welcome",
        follower_id: "Login"
      }
    });

    // ✅ Response
    return res.status(200).json({
      status: true,
      register: true,
      message: "Login successful",
      access_token: access_token,
      token_type: "Bearer",
      data: userData
    });

  } catch (error) {
    return res.status(500).json({
      status: false,
      message: "Server error",
      error: error.message
    });
  }
};
export const register = async (req, res) => {
//   try {
    let userid;
    let isExists = true;

    while (isExists) {
      userid = Math.floor(100000 + Math.random() * 900000);
      const [rows] = await pool.query(
        "SELECT id FROM users WHERE userid = ? LIMIT 1",
        [userid]
      );

      if (rows.length === 0) {
        isExists = false;
      }
    }
    const {
      username,
      email: clientEmail,
      name,
      phone: clientPhone,
      password,
      gender,
      dob,
      avatar_url,
      interested_in,
      content_language,
      fcm_token,
      location_data
    } = req.body;

    // A WhatsApp-verified sign-up carries a short-lived signed registration token.
    // When present, the account phone MUST be the verified number (client value
    // cannot override it). Requests without a token keep the existing behaviour.
    let phone = clientPhone;
    let email = clientEmail;
    if (req.body?.registration_token) {
      let claims;
      try {
        claims = verifyRegistrationToken(String(req.body.registration_token));
      } catch {
        return res.status(401).json({
          status: false,
          code: "REGISTRATION_EXPIRED",
          message: "Your verification has expired. Please sign in again."
        });
      }
      if (claims.provider === "whatsapp" && claims.phone) {
        const sent = String(clientPhone ?? "").replace(/[^\d]/g, "");
        if (sent && sent !== String(claims.phone)) {
          return res.status(400).json({
            status: false,
            code: "PHONE_MISMATCH",
            message: "The mobile number does not match the verified number."
          });
        }
        phone = String(claims.phone);
      }
      // Google-verified sign-up: the account email MUST be the verified Google
      // email (taken from the signed token, never from the client).
      if (claims.provider === "google" && claims.email) {
        const sentEmail = String(clientEmail ?? "").trim().toLowerCase();
        if (sentEmail && sentEmail !== String(claims.email).toLowerCase()) {
          return res.status(400).json({
            status: false,
            code: "EMAIL_MISMATCH",
            message: "The email does not match the verified Google account."
          });
        }
        email = String(claims.email).toLowerCase();
      }
    }

    // Basic required fields
    if (!username || !gender || !dob ) {
      return res.status(400).json({
        status: false,
        message: "Username, dob and gender are required."
      });
    }

    // At least email OR phone is required
    if (!email && !phone) {
      return res.status(400).json({
        status: false,
        message: messages.errors.phoneEmailRequired
      });
    }
    
    // CHECK PHONE EXISTS
    if (phone) {
      const phoneExists = await getUserByMobile(phone);
      
      if (phoneExists) {
          if (phoneExists.is_deleted == 1) {
            return res.status(400).json({
              status: false,
              message: "This account was deleted by admin. Please contact support."
            });
          }else  if (phoneExists.is_deleted == 2) {
            
          }else{
            return res.status(400).json({
              status: false,
              message: messages.errors.phoneAlreadyExits
            });
          }
      }
    }

    // CHECK EMAIL EXISTS
    if (email) {
      const emailExists = await getUserByEmail(email);
      if(emailExists){
        if (emailExists.is_deleted == 2) {
            
          }
       else if (emailExists) {
        return res.status(400).json({
          status: false,
          message: messages.errors.emailAlreadyExits
         });
        }
      }
    }
   const hashedPassword = password 
    ? await bcrypt.hash(password, 10) 
    : null;
    const getrashi=await getRashiByName(username);
    const age = await calculateAge(dob);
    const user = await registerUserService({
        userid,
      username,
      email: email || null,
      name,
      phone: phone || null,
      password: hashedPassword|| null,
      gender: gender || null,
      dob: dob || null,
      age: age || null,
      avatar_url,
      interested_in: Array.isArray(interested_in) ? JSON.stringify(interested_in) : "[]",
      content_language: content_language || null,
      fcm_token,
      rashi:getrashi,
    });

    if (!user) {
      return res.status(500).json({
        status: false,
        message: messages.errors.userCreateFailed
      });
    }

    // Generate token
     const access_token = generateToken(user);
     const user_id=user.id;
      await pool.query(
        `INSERT INTO user_wallets (user_id, golds) 
         VALUES (?, ?)`,
        [user_id, 0]
      );
     await storeUserLocation(user_id, location_data);
        const userData=await getUserById(user_id);
        const fullname=userData.username;
        const fcm_tokens=userData.fcm_token;
        const template_key='welcome';
        const template = await NotificationTemplateModel.getByTemplateKey(template_key);
        const { titles, descriptions } = parseNotificationTemplate(template, {
              username:fullname
            });
        const template_title = titles;
        const template_description = descriptions;
        await sendPushNotification({
                token: fcm_tokens,
                title: template_title,
                body: template_description,
                data: {
                  type: "postlike",
                  follower_id:"postlike"
                }
              });

    return res.status(200).json({
      status: true,
      message: messages.success.registerSuccess,
      access_token,
      token_type: "Bearer",
      data: user
    });

//   } catch (error) {
//     return res.status(500).json({
//       status: false,
//       message: messages.errors.serverError,
//       error: error.message
//     });
//   }
};
export const googleSignIn = async (req, res) => {
  try {
    const { email } = req.body;

    // 1️⃣ Validate input
    if (!email) {
      return res.status(400).json({
        status: false,
        message: messages.errors.EmailRequired
      });
    }

    // 2️⃣ Check user in database
    const user = await getUserByEmail(email);

    // 3️⃣ User does NOT exist → return not found
    if (!user) {
      return res.status(404).json({
        status: false,
        message: messages.errors.userNotFound,
        register: false
      });
    }

    // 4️⃣ If user exists → generate access token
    const access_token = generateToken({
      id: user.id,
      email: user.email,
      phone: user.phone
    });

    // 5️⃣ Return success response
    return res.status(200).json({
      status: true,
      message: messages.success.loginSuccess,
      register: true,
      access_token: access_token,
      token_type: "Bearer",
      data: user
    });

  } catch (error) {
    return res.status(500).json({
      status: false,
      message: messages.errors.serverError,
      error: error.message
    });
  }
};
export const updateUser = async (req, res) => {
  try {
    const { user_id } = req.params;
    const {
      // Main user fields
      username,
      email,
      name,
      phone,
      gender,
      dob,
      avatar_url,
      interested_in,
      content_language,
      verify_audio,
      fcm_token,
      education,
      school,
      occupation,
      spoken_language,
      about_me,
      question,
      answers
    } = req.body;

 
    const existingUser = await getUserById(user_id);
    if (!existingUser) {
      return res.status(404).json({
        status: false,
        message: "User not found"
      });
    }
     if (phone) {
      const phoneExists = await getUserByMobile(phone);
      if (phoneExists && phoneExists.id !== Number(user_id)) {
        return res.status(400).json({
          status: false,
          message: messages.errors.phoneAlreadyExits
        });
      }
    }

    if (email) {
      const emailExists = await getUserByEmail(email);
      if (emailExists && emailExists.id !== Number(user_id)) {
        return res.status(400).json({
          status: false,
          message: messages.errors.emailAlreadyExits
        });
      }
    }

    // ------------------------------------
    // 3️⃣ PREPARE UPDATE DATA FOR USER TABLE
    // ------------------------------------
    const updateData = {};

    if (username !== undefined) updateData.username = username;
    if (email !== undefined) updateData.email = email;
    if (name !== undefined) updateData.name = name;
    if (phone !== undefined) updateData.phone = phone;
    if (gender !== undefined) updateData.gender = gender;
    if (dob !== undefined) updateData.dob = dob;
    if (avatar_url !== undefined) updateData.avatar_url = avatar_url;
    if (content_language !== undefined) updateData.content_language = content_language;
    if (fcm_token !== undefined) updateData.fcm_token = fcm_token;
    if (verify_audio !== undefined) {
        if (verify_audio !== null && verify_audio !== "") {
             updateData.verify_audio_url = verify_audio;
            updateData.is_verified = 1;
        } else {
             updateData.is_verified = 0;
        }
    }

    if (interested_in!='' || (interested_in !== undefined)) {
      updateData.interested_in = Array.isArray(interested_in)
        ? JSON.stringify(interested_in)
        : "[]";
    }
    const updatedUser = await updateUserService(user_id, updateData);
    await saveUserSpecis({
      user_id,
      education,
      school,
      occupation,
      spoken_language,
      about_me
    });
    if (question && answers) {
      if (!Array.isArray(answers)) {
        return res.status(400).json({
          status: false,
          message: "Answers must be array"
        });
      }

      const answerString = answers.join(",");  // convert array → "1,2,3"

      const existingId = await getAnswersByUserIdQuestion(user_id, question);

      if (!existingId) {
        await insertAnswer(user_id, question, answerString);
      } else {
        await updateAnswer(existingId, user_id, question, answerString);
      }
    }

    const updatedAnswers = await getAnswersByUserId(user_id);
    return res.status(200).json({
      status: true,
      message: "User updated successfully",
      user: updatedUser,
      specis: {
        education,
        school,
        occupation,
        spoken_language,
        about_me
      },
      answers: updatedAnswers
    });

  } catch (error) {
    return res.status(500).json({
      status: false,
      message:error.message
    });
  }
};


export const getUserProfile = async (req, res) => {
  try {
    const { user_id,following_id } = req.params;
    const user = await getUserProfileService(user_id);
    const usersetting=await getUserSettingsService(user_id);
    const followers= await getFollowersCount(user_id);
    const following=await getFollowingCount(user_id);
    const getAnswersByUserIds=await getAnswersByUserId(user_id);
    const getUserSpecises=await getUserSpecis(user_id);
    const getLocationLogses=await getLocationLogs(user_id);
    const posts = await getPostsByUserService(user_id);
    const ProfileFollowingCount=await getProfileFollowingCount(user_id,following_id);
    const Visitcount = await getVisitorCountService(user_id);
    const WalletData = await getWalletByUser(user_id);
    const diamondBalance = WalletData?.diamonds ?? 0;
    const goldBalance = WalletData?.golds ?? 0;
    const getGiftTransactions=await getRoomGiftTransactionsByUser(user_id);
    const roomId = await RoomService.getUserRoomID({ host_id: user_id });
    const chrismaScore = await RoomService.getRoomChrishmaByUserId({ user_id });
    const my_agency = await Agency.findByOwnerUserId(user_id);
    const sellerProfile=await SellerModel.getSellerprofile(user_id);
    const allAppliedEffect= await ShopModel.getAllApplyItem(user_id);
    const FamilyDetails= await Family.getUserFamilyDetails(user_id);
    const MyFamilyDetails= await Family.getFamilyDetailsByHead(user_id);
    const MedalDetails= await Medal.getUserMedals(user_id);
    const TagDetails= await Tag.getUserTags(user_id);
    let is_followingCount=1;
    if(user_id!=following_id){
        is_followingCount=ProfileFollowingCount
    }
    if (!user) {
      return res.status(404).json({
        status: false,
        message: "User not found"
      });
    }

    return res.status(200).json({
      status: true,
      message: "Profile fetched successfully",
      profileData: user,
      chrisma_score:chrismaScore.chrisma_score,
      FamilyDetails:FamilyDetails,
      MyFamilyDetails:MyFamilyDetails,
      Medals:MedalDetails,
      Tags:TagDetails,
      userSetting:usersetting,
      followers:followers,
      following:following,
      VisitorCount:Visitcount,
      getQuestionAnswers:getAnswersByUserIds,
      userSpecis:getUserSpecises,
      userLocation:getLocationLogses,
      post:posts,
      is_following: intToBool(is_followingCount),
      diamonds:diamondBalance,
      golds:goldBalance,
      GiftTransactions:getGiftTransactions,
      my_room: roomId,
      my_agency,
      sellerProfile,
      allAppliedEffect
    });

  } catch (error) {
    return res.status(500).json({
      status: false,
      message: "Server error",
      error: error.message
    });
  }
};
export const addMultipleBackgrounds = async (req, res) => {
  try {

    const { user_id, images } = req.body;

    if (!user_id || !Array.isArray(images) || images.length === 0) {
      return res.json({
        success: false,
        message: "user_id and images array required"
      });
    }

    const result = await addMultipleBackgroundsService(user_id, images);
    return res.json({
      success: true,
      message: "Backgrounds added successfully",
      data: result
    });

  } catch (error) {
    console.error(error);
    return res.json({
      success: false,
      message: "Server error"
    });
  }
};


export const updateUserSpecis = async (req, res) => {
  try {
    const {
      user_id,
      education,
      school,
      occupation,
      spoken_language,
      about_me
    } = req.body;

    if (!user_id) {
      return res.status(400).json({
        status: false,
        message: "user_id is required"
      });
    }

    const result = await saveUserSpecis({
      user_id,
      education,
      school,
      occupation,
      spoken_language,
      about_me
    });
     return res.status(200).json({
      status: true,
      message: "Profile saved successfully"
    });

  } catch (error) {
    return res.status(500).json({
      status: false,
      message: "Server error",
      error: error.message
    });
  }
};
export const saveUserAnswers = async (req, res) => {
  try {
    const { user_id, question, answers } = req.body;

    if (!user_id) {
      return res.status(400).json({ status: false, message: "User_id is required" });
    }
    if (!question) {
      return res.status(400).json({ status: false, message: "Question is required" });
    }
    if (!answers || !Array.isArray(answers)) {
      return res.status(400).json({ status: false, message: "Answers array required" });
    }

    // Convert array to string: ["1","2"] → "1,2"
    const answerString = answers.join(",");
    
    // Check if already exists
    const existingId = await getAnswersByUserIdQuestion(user_id, question);

    // INSERT
    if (!existingId) {
      await insertAnswer(user_id, question, answerString);
    } 
    // UPDATE
    else {
      await updateAnswer(existingId, user_id, question, answerString);
    }

    const updatedData = await getAnswersByUserId(user_id);

    return res.status(200).json({
      status: true,
      message: "Answers saved successfully",
      data: updatedData
    });

  } catch (error) {
    return res.status(500).json({
      status: false,
      message: "Server error",
      error: error.message
    });
  }
};
export const getAlluserList= async (req, res)=>{
    const result = await getAllUsers();
    if (!result) {
      return res.status(500).json({
        status: false,
        error: result.error
      });
    }
    return res.status(200).json({
      status: true,
      message: "user fetch successfully",
      data: result
    });
}

export const gettypeList = async (req, res) => {
  try {
    const [[rows]] = await pool.query(
      "SELECT * FROM `testype` LIMIT 1"
    );

    return res.status(200).json({
      status: true,
      message: "Test type fetched successfully",
      data: rows
    });

  } catch (error) {
    console.error("gettypeList error:", error);

    return res.status(500).json({
      status: false,
      message: "Failed to fetch test type",
      error: error.message
    });
  }
};