import bcrypt from "bcryptjs";
import jwt from "jsonwebtoken";
import dotenv from "dotenv";
dotenv.config();
import { InterestModel } from "../../models/interestModel.js";
import { appConfigModel } from "../../models/appConfigModel.js";
import { occupationsModel } from "../../models/occupationsModel.js";
import { educationModel } from "../../models/educationModel.js";
import { languageModel } from "../../models/languageModel.js";
import { getAvatars,getfemaleAvatars,getsplashImg } from "../../models/avatarModel.js";
import { countryModel }from "../../models/countryModel.js";
import { roomTypeModel }from "../../models/roomTypeModel.js";
import { getQuestionsWithOptions } from "../../models/questionsModel.js";
import { getUniversity } from "../../models/universityModel.js";
import { TestModel } from "../../models/testModel.js";
import { VoiceQuestionModel } from "../../models/VoiceQuestionModel.js";
import { VoiceTestQuestionsOptionModel } from "../../models/VoiceTestQuestionsOptionModel.js";
import { getHomeBanner } from "../../models/sliderModel.js";
import { GiftModel } from "../../models/giftsModel.js";
import { getAllPackages,getAllGoldPackages } from "../../models/DiamondPackageModel.js";
import { getRoomReportType } from "../../models/RoomReportModel.js";
import { VipLevelService } from "../../models/LevelModel.js";
import { getAllPkModes, getAllPkTimeOptions } from "../../models/PKModeModel.js";
 
export const ConfigController = {
  async config(req, res) {
    try {
      const interests = await InterestModel.getActiveInterests();
      const getAppConfig= await appConfigModel.getAppConfig();
      const getFamilyTask= await appConfigModel.getFamilyTask();
      const getFamilyRules= await appConfigModel.getFamilyRules();
      const getVoiceText= await appConfigModel.getVoiceTexts();
      const getOccupations= await occupationsModel.occupations();
      const education= await educationModel.education();
      const language= await languageModel.languages();
      const getAvtars= await getAvatars();
      const country= await countryModel.getcountry();
      const getQuestion= await getQuestionsWithOptions();
      const getUniversityss= await getUniversity();
      const gettags= await appConfigModel.getTag();
      const roomType= await roomTypeModel.getroomType();
      const roomTheme= await roomTypeModel.getroomTheme();
      const getfemaleAvatarss= await getfemaleAvatars();
      const getsplashImgs= await getsplashImg();
      const profileBg= await appConfigModel.getProfileBg();
      const getConnectedRequirement= await appConfigModel.getconnectedRequirment();
      const getallTest = await TestModel.getAllTests();
      const getVoiceTestQuestions= await VoiceQuestionModel.getVoiceQuestion();
      const getVoiceQuestionOption= await VoiceTestQuestionsOptionModel.getVoiceQuestionOption();
      const banners = await getHomeBanner();
      const giftCategory= await GiftModel.getCategories();
      const giftSubcategory= await GiftModel.getSubCategories();
      const getgift= await GiftModel.getGifts();
      const diamondPackages= await getAllGoldPackages();
      const RoomReportType= await getRoomReportType();
      const getAllViplevel= await VipLevelService.getAllVipLevel();
      const getAllVipLevelIdentification= await VipLevelService.getAllVipLevelIndetification();
      const getAllVipLevelPrivillages= await VipLevelService.getAllVipLevelPrevillages();
      const pk_modes = await getAllPkModes();
      const pk_times_option= await getAllPkTimeOptions();
      const roomgiftcategory=await GiftModel.getroomgiftCategories();
      const roomgiftSubcategory=await GiftModel.getroomgiftSubCategories();
      const roomGift=await GiftModel.getRoomGifts();
      const giftcombos= await GiftModel.giftCombos();
      const getPaymentType= await appConfigModel.getPaymentType();
      const info_descriptions = {
              vip_desc: [
                {
                  title: "",
                  content: "You can pay for VIP status and enjoy exclusive VIP privileges."
                },
                {
                  title: "",
                  content: "You can purchase a noble level with a higher VIP tier than your current one and enjoy higher-level privileges, but you cannot purchase a lower-level noble than your current one."
                },
                {
                  title: "",
                  content: "After your noble status expires, you can purchase any VIP level."
                }
              ]
     };
      const pk_config= {
         rules:{
          "pk_info": {
            "what_is_pk": "PK is a competition mode where users or teams compete by receiving gifts during a fixed time. The winner is decided based on the total gift value.",
            "who_can_start": "Only the room owner or room admin can start a PK."
          },
          "pk_modes": [
            {
              "mode": "1V1",
              "title": "One vs One PK (1V1)",
              "how_it_works": [
                "The room owner or admin selects two users from the room.",
                "Both users must accept the PK invitation to start.",
                "Once PK starts, both users receive gifts from audience members.",
                "The user who receives the higher total gift value wins the PK."
              ]
            },
            {
              "mode": "4V4",
              "title": "Four vs Four PK (4V4)",
              "how_it_works": [
                "The room owner or admin starts the PK.",
                "Participants are automatically divided into two teams: Red Team and Blue Team.",
                "Each team has 4 members.",
                "Once PK starts, teams receive gifts from audience members.",
                "The team with the higher total gift value wins the PK."
              ]
            }
          ],
          "additional_notes": [
            "PK results are decided only by gift value.",
            "PK mode works the same on all devices.",
            "PK mode has no relation to iPhone or Google platforms."
          ]
        },
         pk_modes,
         pk_times_option
         
     };
      return res.status(200).json({
            success: true,
            app_config:getAppConfig,
            interests:interests,
            occupations:getOccupations,
            education:education,
            languages:language,
            avatars: getAvtars,
            country: country,
            profileQuestion:getQuestion,
            university:getUniversityss,
            tags:gettags,
            roomTypes:roomType,
            roomThemes:roomTheme,
            femaleAvatars:getfemaleAvatarss,
            splashImg:getsplashImgs,
            voiceTexts:getVoiceText,
            profileBackground:profileBg,
            callConnectedRequirement:getConnectedRequirement,
            personalityTests:getallTest,
            VoiceTestQuestions:getVoiceTestQuestions,
            VoiceTestQuestionsOption:getVoiceQuestionOption,
            HomeBanner:banners,
            giftCategorys:giftCategory,
            giftsubcategory:giftSubcategory,
            gifts:getgift,
            goldPackages:diamondPackages,
            roomReportType:RoomReportType,
            info_descriptions,
            vipLevel:getAllViplevel,
            vipLevelIdentification:getAllVipLevelIdentification,
            vipLevelPrivillages:getAllVipLevelPrivillages,
            pk_config,
            roomGiftCategory:roomgiftcategory,
            roomGiftSubCategory:roomgiftSubcategory,
            roomGifts:roomGift,
            giftCombos:giftcombos,
            paymentType: getPaymentType,
            familyTask:getFamilyTask,
            familyRules:getFamilyRules
        });
    } catch (error) {
      return res.status(500).json({
        success: false,
        message: "Error fetching interests",
        error: error.message
      });
    }
  }
};
