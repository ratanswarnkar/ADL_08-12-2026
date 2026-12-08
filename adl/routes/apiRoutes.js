import express from "express";
import upload from "../middleware/upload.js";
import { ConfigController } from "../controllers/API/ConfigController.js";
import { addMultipleBackgrounds,sendOtp,verifyOtp,loginWithPassword,register,googleSignIn,updateUser,getUserProfile,updateUserSpecis,saveUserAnswers,getAlluserList,gettypeList } from "../controllers/API/AuthController.js";
import { uploadAvatar } from "../controllers/uploadController.js";
import { authProviders, googleLogin, facebookLogin, whatsappRequestOtp, whatsappVerifyOtp } from "../controllers/API/secureAuthController.js";
import { createPayment, capturePayment } from "../controllers/paypalController.js";
import { updateUserSettingsController } from "../controllers/API/UserSettingController.js";
import { createPostController,getPostsByUserController,getSinglePostController,deletePostController } from "../controllers/API/postController.js";
import commentController from "../controllers/API/commentController.js";
import HomeController from "../controllers/API/HomeController.js";
import {PersonalityTestController} from "../controllers/API/PersonalityTestController.js";
import { chatController } from "../controllers/API/chatController.js";
import { toggleLikeController } from "../controllers/API/likeController.js";
import * as reportController from "../controllers/API/ReportController.js";
import { toggleFollowController,getFollowersWithName,getFollowingWithName } from "../controllers/API/followController.js";
import { addVisitorController,getVisitorsController } from "../controllers/API/visitorController.js";
import { createRoom } from "../controllers/API/roomController.js";
import { VoiceMatchlist,VoiceMatchStore} from "../controllers/API/VoiceMatchController.js";
import { VoiceTextController } from "../controllers/API/VoiceTextController.js";
import { RoomMediaController } from "../controllers/API/RoomMediaController.js";
import RoomMusicController from "../controllers/API/RoomMusicController.js";
import { RoomFollowerController } from "../controllers/API/RoomFollowerController.js";
import { newMessageNotify,newTopicMessageNotify } from "../controllers/NotificationController.js";
import { buyDiamondPackageController,buyGoldPackageController,goldPurchaseHistoryController,convertDiamondToGoldController,diamondToGoldHistoryController} from "../controllers/API/DiamondController.js";
import { purchaseGift,sendGiftController,applyItem ,getGiftHistory,getUserSuperbeans,getSuperbeansHistory} from "../controllers/API/giftController.js";
import { searchDetails } from "../controllers/API/SearchController.js";
import {
    getAgencyLevelData,
    getAllAgencyTargets,
  registerAgency,
  getAllAgency,
  getAgencyDetails,
  updateAgencyProfile,
  getAgencies,
  requestJoinAgency,
  approveJoinRequest,
  rejectJoinRequest,
  cancelJoinRequest,
  getAgencyDashboard,
  getAgencyMembers,
  leaveAgency,
  removeMember,
  getAgencyEarnings,
  getHostEarnings,
  getAgencyStatistics,
  upsertAgencyTarget,
  saveAgencyTargetProgress,
  getAgencyWallet,
  getAgencyWalletTransactions,
  createAgencyWithdrawal,
  getAgencyWithdrawals,
  getAgencyRewards,
  getAgencyRankings,
  getAgencyLeaderboard,
} from "../controllers/API/agencyController.js";
import { insertRoomReport } from "../controllers/API/roomReportController.js";
import { vipLevelPurchase } from "../controllers/API/LevelPurchaseController.js";
import { SellerController } from "../controllers/API/sellerController.js";
import RoomRewardController from "../controllers/API/roomRewardController.js";
import LevelController from "../controllers/API/userLevelController.js";
import {getFamilyMembers,removeFamilyMember,changeMemberRole, createFamily,updateFamily, sendGift,addFamilyMember, getFamilyListController,quitFamily,updateStatusFamilyMember} from "../controllers/API/familyController.js";
import { createFamilyPost,getFamilyPosts,deleteFamilyPost,toggleLikePost,addComment,getComments,getPostDetails} from "../controllers/API/familyTrendController.js";
import { getFamilyHistory } from "../controllers/API/familyHistoryController.js";
import { getAllCommonData
} from '../controllers/API/ecommerce/CommonController.js';
import { createProduct,getProductListing,getProductDetails } from '../controllers/API/ecommerce/productController.js';
import { addOrUpdateCart,getCartDetails } from '../controllers/API/ecommerce/cartController.js';
import { addOrUpdateAddress,getAllAddresses,deleteAddress } from '../controllers/API/ecommerce/addressController.js';
import { placeOrder,getOrderList,getOrderDetails} from '../controllers/API/ecommerce/orderController.js';
import { addReview } from '../controllers/API/ecommerce/productReviewController.js';
import { toggleFavourite,getFavourites } from '../controllers/API/ecommerce/favouriteController.js';
import { createLudoRoom, joinLudoRoom, cancelLudoRoom ,getCoinsValues} from '../controllers/API/ludoGames/gamesController.js';
import {
  getLeaderboard,
  getPlayerRank
} from "../controllers/API/gameLeaderBoardController.js";
import {
    addBankAccount,
    getBankAccounts,
    deleteBankAccount
} from "../controllers/API/BankController.js";
import {
    createWithdrawal,
    withdrawalHistory
} from "../controllers/API/WithdrawalController.js";
  const router = express.Router();
import { verifyToken } from "../utils/jwt.js";

router.get("/config", ConfigController.config);

//authetication section
router.post("/send-otp", sendOtp);
router.post("/verify-otp",verifyOtp);
router.post("/login",loginWithPassword);
router.post("/user-register", register);
// DISABLED: the legacy /google-signin trusted a client-supplied email without verifying
// a Google ID token (account-takeover risk). Use POST /api/auth/google instead.
router.post("/google-signin", (req, res) => res.status(410).json({
  status: false,
  code: "ENDPOINT_DISABLED",
  message: "This sign-in method is no longer supported. Please update the app.",
}));
// Verified sign-in (identity comes from the verified token / OTP only)
router.get("/auth/providers", authProviders);
router.post("/auth/google", googleLogin);
router.post("/auth/facebook", facebookLogin);
router.post("/auth/whatsapp/request-otp", whatsappRequestOtp);
router.post("/auth/whatsapp/verify-otp", whatsappVerifyOtp);
router.get("/get-all-user",getAlluserList);
router.put("/users-update/:user_id",verifyToken, updateUser);
router.get("/user-profile/:user_id/:following_id",getUserProfile);
router.post("/user-add-profile-backgrounds", addMultipleBackgrounds);
router.put("/update-user-setting/:user_id",verifyToken,updateUserSettingsController);
router.get("/get-testtype",gettypeList);
router.post("/payment-create",verifyToken, createPayment);
router.post("/payment-capture",verifyToken, capturePayment);

router.post("/post/create",verifyToken, createPostController);
router.get("/posts/user/:user_id",verifyToken,verifyToken, getPostsByUserController);
router.get("/posts/:post_id/:user_id",verifyToken, getSinglePostController);
router.post("/post/delete-post",verifyToken,deletePostController);

router.post("/comment-add",verifyToken, commentController.addComment);
router.get("/comment-list/:post_id",verifyToken, commentController.getComments);

router.post("/post-like",verifyToken,toggleLikeController);
router.post("/follow-user",verifyToken,toggleFollowController);
router.get("/get-followers-following/:user_id",getFollowersWithName);
router.get("/get-following/:user_id",verifyToken,verifyToken,getFollowingWithName);

router.post("/visitor-add",verifyToken,addVisitorController);
router.get("/visitor-get/:user_id",verifyToken,getVisitorsController);


router.post("/upload", upload.single("avatar"), uploadAvatar);
router.put("/user-specis", updateUserSpecis);
router.put("/save-user-answers",saveUserAnswers);
router.post("/create-room", createRoom);
router.get("/get-match-list/:user_id",VoiceMatchlist);
router.post("/voice-match-store", VoiceMatchStore);
router.get("/get-all-tests",PersonalityTestController.getallTest);
router.get("/get-test/:testId",PersonalityTestController.getTest);
router.post("/test-submit",PersonalityTestController.submitTest);
router.get("/result-with-test/:userId",PersonalityTestController.getResultsWithTest);

// Chat API endpoints
router.get("/conversations/:userId", chatController.getConversations);
// router.get("/conversationschat/:chatId/:userId", chatController.getConversationsChatId);

router.get('/conversation-chat/:conversationId',chatController.getChatMessages);

router.post("/voice-question-create",VoiceTextController.insertUserVoiceQuestion);
router.get("/get-user-question/:userId",VoiceTextController.getRandomUserVoiceProfiles);
router.get("/get-match-profile/:userId/:opponentId",VoiceTextController.profileMatch);

router.post("/room-media", RoomMediaController.createRoom);
router.get("/room-media/:roomId", RoomMediaController.getMediaState);
// router.put("/room-media/:roomId", RoomMediaController.update);
router.post("/room-music-add", RoomMusicController.addMusic);
router.get("/room-music/:room_id", RoomMusicController.getMusicByRoom);

router.post("/create-follow", RoomFollowerController.follow);
router.post("/unfollow", RoomFollowerController.unfollow);
router.get("/room/:room_id", RoomFollowerController.getFollowers);
router.get("/user-rooms/:user_id", RoomFollowerController.getFollowedRooms);

router.post("/send-notification", newMessageNotify);
router.post("/send-topic-notification", newTopicMessageNotify);

router.post("/diamond-package-purchase", buyDiamondPackageController);

router.post("/gold-package-purchase", buyGoldPackageController);
router.post("/gift-purchase", purchaseGift);
router.post("/gift-send", sendGiftController);
router.post("/gift-history", getGiftHistory);
router.get("/get-user-superbeans/:userId", getUserSuperbeans);
router.get("/superbeans-history/:userId",getSuperbeansHistory);
router.post("/user/search", searchDetails);

router.post("/register-agency", verifyToken, registerAgency);
router.get("/fetch-all-agency", verifyToken, getAllAgency);
router.get("/agency/:agency_id", verifyToken, getAgencyDetails);
router.put("/agency/:agency_id", verifyToken, updateAgencyProfile);
router.get("/agencies", verifyToken, getAgencies);
router.post("/agency-join", verifyToken, requestJoinAgency);
router.post("/agency/approve-join", verifyToken, approveJoinRequest);
router.post("/agency/reject-join", verifyToken, rejectJoinRequest);
router.post("/agency/cancel-join", verifyToken, cancelJoinRequest);
router.get("/agency-dashboard", verifyToken, getAgencyDashboard);
router.get("/agency-members/:agency_id", verifyToken, getAgencyMembers);
router.post("/leave-agency", verifyToken, leaveAgency);
router.post("/agency/remove-member", verifyToken, removeMember);
router.get("/agency/earnings/:agency_id", verifyToken, getAgencyEarnings);
router.get("/agency/host-earnings/:agency_id", verifyToken, getHostEarnings);
router.get("/agency/statistics/:agency_id", verifyToken, getAgencyStatistics);
router.post("/agency/targets", verifyToken, upsertAgencyTarget);
router.post("/agency/target-progress", verifyToken, saveAgencyTargetProgress);
router.get("/agency/wallet/:agency_id", verifyToken, getAgencyWallet);
router.get("/agency/wallet-transactions/:agency_id", verifyToken, getAgencyWalletTransactions);
router.post("/agency/withdraw", verifyToken, createAgencyWithdrawal);
router.get("/agency/withdrawals/:agency_id", verifyToken, getAgencyWithdrawals);
router.get("/agency/rewards/:agency_id", verifyToken, getAgencyRewards);
router.get("/agency/rankings/:agency_id", verifyToken, getAgencyRankings);
router.get("/agency-leaderboard", verifyToken, getAgencyLeaderboard);
router.get("/agency-targets", verifyToken, getAllAgencyTargets);
router.get("/agency-level/:agencyId",verifyToken, getAgencyLevelData);

router.post("/report-room-store", insertRoomReport);
router.post("/vip-level-purchase", vipLevelPurchase);
router.get("/wallet-history/:user_id", goldPurchaseHistoryController);
router.post("/convert-diamond-to-gold",convertDiamondToGoldController);
router.get("/diamond-to-gold-history/:user_id",diamondToGoldHistoryController);

router.delete("/room-music-delete/:id", RoomMusicController.deleteMusic);

router.post("/seller-request", SellerController.requestSellerPanel);
router.post("/seller-topup", SellerController.selfTopup);
router.post("/seller-transfer", SellerController.transferToUser);
router.get("/seller-history/:seller_id", SellerController.getHistory);
router.get("/seller-list",SellerController.getAllSeller);

router.get("/room-reward-history/:host_id",RoomRewardController.getRoomRewardHistory);
router.get("/user-level/:userId", LevelController.getLevelPage);


router.post("/effect-apply", applyItem);
router.post("/create-family", createFamily);
router.post("/family-update/:family_id", updateFamily);
router.post("/add-family-member", addFamilyMember);
router.get("/family-list", getFamilyListController);

// router.get("/family-member-list", getFamilyMembers);
router.get("/family-members/:family_id", getFamilyMembers);
router.post("/family/change-role", changeMemberRole);
router.post("/family/quit", quitFamily);
router.get("/family-history/:family_id", getFamilyHistory);
router.post("/family-remove-member", removeFamilyMember);
router.post("/family-members-approve",updateStatusFamilyMember);

router.post("/family/post", createFamilyPost);
router.get("/family-posts/:family_id", getFamilyPosts);
router.delete("/family/post/:id", deleteFamilyPost);
router.post("/family/post/like-toggle",toggleLikePost);
router.post("/family/post/comment",addComment);
router.get("/family/post/:post_id/comments",getComments);
router.get("/family/post-details/:post_id", getPostDetails);




router.post("/report/submit", reportController.submitReport);
router.get("/report/my", reportController.myReports);
router.get("/admin/reports", reportController.adminReports);
router.post("/admin/report/reply", reportController.replyReport);



// ecommerce section
router.get('/ecommerce/config', getAllCommonData);
router.post('/ecommerce/create-product', createProduct);
router.get('/ecommerce/products', getProductListing);
router.get('/ecommerce/product-details/:productId', getProductDetails);
router.post('/ecommerce/add-to-cart', addOrUpdateCart);
router.get('/ecommerce/view-cart/:userId', getCartDetails);
router.post('/ecommerce/add-edit-address', addOrUpdateAddress);
router.get('/ecommerce/get-all-addresses/:userId', getAllAddresses);
router.delete('/ecommerce/delete-address', deleteAddress);
router.post('/ecommerce/place-order', placeOrder);
router.get('/ecommerce/orders-history/:userId', getOrderList);
router.get('/ecommerce/order-details/:orderId', getOrderDetails);

router.post('/ecommerce/add-review', addReview);
router.post('/ecommerce/add-favourite', toggleFavourite);
router.get('/ecommerce/get-favourite/:userId', getFavourites);


 

router.post('/createLudoRoom', createLudoRoom);
router.post('/joinLudoRoom', joinLudoRoom);
router.post('/cancelLudoRoom', cancelLudoRoom);
router.get('/getCoinsValues', getCoinsValues);
router.get("/gameleaderboard",getLeaderboard);
router.post(
  "/users/force-logout",
  HomeController.forceLogoutUserApi
);


router.post("/add-bank-account", addBankAccount);
router.get("/bank-accounts/:user_id", getBankAccounts);
router.post("/delete-bank-account", deleteBankAccount);
router.post("/withdrawal/request",createWithdrawal);
router.get("/withdrawal/history/:user_id",withdrawalHistory);


export default router;