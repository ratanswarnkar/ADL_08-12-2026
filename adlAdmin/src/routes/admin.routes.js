import express from "express";

import {
  loginPage,
  login,
  logout,
  changePasswordPage,
  changePassword
} from "../controllers/admin/auth.controller.js";

import {
  permissionsPage,
  updatePermissions,createRolePage,createRole,rolePermissionListPage,updateRole,editRolePage
} from "../controllers/admin/permission.controller.js";
import {
  medalListPage,
  medalCreatePage,
  medalCreateProcess,
  medalStatusUpdate,
  medalDelete,
  medalEditPage,
  medalUpdateProcess
} from "../controllers/admin/medal.controller.js";
import {
  tagListPage,
  tagCreatePage,
  tagCreateProcess,
  tagEditPage,
  tagUpdateProcess,
  tagStatusUpdate,
  tagDelete
} from "../controllers/admin/tag.controller.js";

import {
  userTagPage,
  assignTag,
  removeTag
} from "../controllers/admin/tagAssign.controller.js";


import { settingsPage, updateSettings } from "../controllers/admin/settings.controller.js";
import levelMasterController from "../controllers/admin/levelMasterController.js";
import agencyTargetMasterController from "../controllers/admin/agencyTargetMaster.controller.js";


/* TAGS */



import { dashboard } from "../controllers/admin/dashboard.controller.js";
import * as TeamController from "../controllers/admin/team.controller.js";

import AdminNoticeController from "../controllers/admin/adminNotice.controller.js";
import * as FamilyController from "../controllers/admin/family.controller.js";
import * as AgenciesController from "../controllers/admin/agencies.controller.js";
import * as LiveStreamController from "../controllers/admin/livestream.controller.js";
import * as SellerController from "../controllers/admin/seller.controller.js";
import * as UsersController from "../controllers/admin/users.controller.js";
import * as GiftController from "../controllers/admin/gift.controller.js";
import * as RoomGiftController from "../controllers/admin/roomgift.controller.js";
import * as DiamondController from "../controllers/admin/diamond.controller.js";
import * as RoomController from "../controllers/admin/room.controller.js";
import * as BannerController from "../controllers/admin/banner.controller.js";
import * as FeedbackController from "../controllers/admin/Feedback.controller.js";
import * as OccupationController from "../controllers/admin/occupation.controller.js";
import * as InterestsController from "../controllers/admin/interests.controller.js";
import * as EducationController from "../controllers/admin/education.controller.js";
import * as GoldController from "../controllers/admin/golds.controller.js";
import * as vipLevel from "../controllers/admin/vipLevel.controller.js";
import {
    createFamilyRulesAdmin,
    addFamilyRules,
    deleteFamilyRuleAdmin,
    updateFamilyRulesAdmin,
    editFamilyRules,
  getFamilyListAdmin,
  getFamilyRulesAdmin,
  updateFamilyStatusAdmin,
  deleteFamilyAdmin,
  getFamilyDetailsAdmin,
  getFamilyLevelsAdmin,
  createFamilyLevelAdmin,
  updateFamilyLevelAdmin,
  deleteFamilyLevelAdmin,
  getFamilyExpLogsAdmin
} from "../controllers/admin/adminFamilyController.js";

import {
  index,
  createPage,
  store,
  editPage,
  update,
  deleteCategory,
  managesubcategory,subcategory_edit,subcategory_create,subcategories_save
} from '../controllers/admin/ecommerce/categoryController.js';

import * as Productcontroller from '../controllers/admin/ecommerce/productController.js';
import * as Ordercontroller from '../controllers/admin/ecommerce/orderController.js';
import { getReviews } from "../controllers/admin/ecommerce/ProductReviewController.js";
import * as CouponsController from '../controllers/admin/coupons.controller.js';
import * as WithdrawalsController from '../controllers/admin/withdrawals.controller.js';
import * as BaishunAdminController from "../controllers/admin/baishunAdmin.controller.js";






/* ======================
   MIDDLEWARES
====================== */

import adminAuth from "../middlewares/auth.middleware.js";
import { can } from "../middlewares/can.js";
import upload from "../middlewares/upload.memory.js";
import guestOnly from "../middlewares/guest.middleware.js";

const router = express.Router();

/* ======================
   AUTH
====================== */

router.get("/login", guestOnly, loginPage);
router.post("/login", guestOnly, login);
router.get("/logout", logout);

/* ======================
   DASHBOARD
====================== */

router.get("/dashboard", adminAuth, dashboard);

/* ======================
   CHANGE PASSWORD
====================== */

router.get("/change-password", adminAuth, changePasswordPage);

router.post("/change-password", adminAuth, changePassword);

/* ======================
   FAMILY
====================== */

router.get("/family", adminAuth, FamilyController.familyListPage);
// router.get("/family-levels", adminAuth, can("family_levels","view"), FamilyController.familyLevelListPage);
router.get("/family-page", adminAuth, FamilyController.familyPageList);
router.get("/contribution-page", adminAuth, FamilyController.contributionPageList);

/* ======================
   AGENCIES
====================== */

router.get("/agencies", adminAuth, AgenciesController.agenciesListPage);
router.get("/agencies/:id/users",adminAuth, AgenciesController.getAgencyUsersPage);

router.get("/agency-target-master", adminAuth, agencyTargetMasterController.index);
router.get("/agency-target-master/add", adminAuth, agencyTargetMasterController.addPage);
router.post("/agency-target-master/create", adminAuth, agencyTargetMasterController.create);
router.get("/agency-target-master/edit/:id", adminAuth, agencyTargetMasterController.editPage);
router.post("/agency-target-master/update/:id", adminAuth, agencyTargetMasterController.update);
router.post("/agency-target-master/status", adminAuth, agencyTargetMasterController.updateStatus);
router.post("/agency-target-master/delete/:id", adminAuth, agencyTargetMasterController.delete);

router.get("/sellers", adminAuth, SellerController.sellerList);
router.post(
  "/sellers-create",
  adminAuth,
  SellerController.createSeller
);

router.post("/sellers/toggle-status", adminAuth, SellerController.toggleSellerStatus);

router.get("/sellers/:id/transactions", adminAuth, SellerController.transactionHistory);

router.post("/sellers/transaction/update-status", adminAuth, SellerController.updateTransactionStatus);

router.post("/sellers/update-gold", adminAuth, SellerController.updateGoldBalance);

router.post("/sellers/delete/:id", adminAuth, SellerController.deleteSeller);

router.get("/agencies/create", adminAuth, AgenciesController.agenciesCreatePage);

router.post("/agencies/create", adminAuth, AgenciesController.agenciesCreateProcess);

router.post("/agencies/toggle-status", adminAuth, AgenciesController.toggleAgencyStatus);

router.get("/transfer-logs", adminAuth, AgenciesController.agencyTransferLogsPage);

router.get("/announcements", adminAuth, AgenciesController.agencyAnnouncementsPage);

router.get("/announcements/create", adminAuth, AgenciesController.agencyAnnouncementAddPage);

router.get("/live-stream", adminAuth, LiveStreamController.index);
router.get("/live-pk", adminAuth, LiveStreamController.getlivepk);

/* ======================
   PERMISSIONS
====================== */

router.get("/permissions", adminAuth, permissionsPage);

router.post("/permissions/update", adminAuth, updatePermissions);

router.get("/roles/create",adminAuth,can("role_permissions","view"), createRolePage);
router.post("/roles/create",adminAuth, createRole);
router.get("/role-permissions",adminAuth,can("role_permissions","view"), rolePermissionListPage);
router.get("/roles/edit/:role",adminAuth, editRolePage);
router.post("/roles/update",adminAuth, updateRole);
/* ======================
   USERS
====================== */

router.get("/users", adminAuth, UsersController.usersListPage);
router.post('/users/check-userid', UsersController.checkUserId);
router.post("/users/update-wallet", adminAuth, UsersController.updateWallet);

router.post("/users/toggle-coin-seller", adminAuth, UsersController.toggleCoinSeller);

router.post("/users/delete/:id", adminAuth, UsersController.deleteUser);

router.post("/users/restore/:id", adminAuth, UsersController.UserRestore);

router.post("/users/toggle-status", adminAuth, UsersController.toggleUserStatus);

router.get("/users/:id", adminAuth, UsersController.userViewPage);

router.post(
  "/users/update-profile",
  upload.fields([
    { name: "avatar", maxCount: 1 }
  ]),adminAuth,
  UsersController.updateUserProfile
);

router.get("/users/:id/family",adminAuth, UsersController.getUserFamily);
router.get("/users/:id/gift-transactions",adminAuth, UsersController.getGiftTransactions);
router.get("/users/:id/vip",adminAuth, UsersController.getVIPAndBackpack);
router.get("/users/:id/backpack",adminAuth, UsersController.getVIPAndBackpack);

/* ======================
   USER AJAX TABS
====================== */

router.get("/users/:id/posts", UsersController.userPostsAjax);
router.get("/users/:id/rooms", adminAuth, UsersController.userRoomsAjax);
router.get("/users/:id/likes", adminAuth, UsersController.userLikesAjax);
router.get("/users/:id/followers", adminAuth, UsersController.userFollowersAjax);

router.get("/posts/:id", adminAuth, UsersController.postViewPage);

router.get("/posts/:id/comments", adminAuth, UsersController.postCommentsAjax);

/* ======================
   GIFTS
====================== */

router.get("/gifts", adminAuth, GiftController.giftsListPage);

router.get("/gifts/create", adminAuth, GiftController.giftCreatePage);

router.post("/gifts/create",
  adminAuth,
  upload.fields([
    { name:"thumbnail_image",maxCount:1 },
    { name:"animation",maxCount:1 }
  ]),
  GiftController.giftCreateProcess
);

router.get("/gifts/edit/:id", adminAuth, GiftController.giftEditPage);

router.post("/gifts/edit/:id",
  adminAuth,
  upload.fields([
    { name:"thumbnail_image",maxCount:1 },
    { name:"animation",maxCount:1 }
  ]),
  GiftController.giftUpdateProcess
);

router.post("/gifts/toggle-status", adminAuth, GiftController.toggleGiftStatus);

router.get("/gifts/subcategories/:categoryId", adminAuth, GiftController.getSubcategoriesAjax);

router.post("/gifts/delete", adminAuth, GiftController.deleteGift);
router.post("/assign-gift",adminAuth, GiftController.assignGift);

/* ======================
   ROOM GIFTS
====================== */

router.get("/room-gifts", adminAuth, RoomGiftController.RoomgiftsListPage);
/* ======================
   ROOM GIFTS
====================== */

router.get(
  "/room-gifts",
  adminAuth,
  RoomGiftController.RoomgiftsListPage
);

router.get(
  "/room-gifts/create",
  adminAuth,
  RoomGiftController.showRoomGiftCreate
);

router.post(
  "/room-gifts/create",
  upload.fields([
    { name: "thumbnail_image", maxCount: 1 },
    { name: "animation", maxCount: 1 }
  ]),
  adminAuth,
  RoomGiftController.roomGiftCreateProcess
);

router.get(
  "/room-gifts/subcategories/:categoryId",
  adminAuth,
  RoomGiftController.getRoomSubcategories
);

router.post(
  "/room-gifts-status",
  adminAuth,
  RoomGiftController.RoomGiftupdateGiftStatus
);

router.post(
  "/room-gifts-delete",
  adminAuth,
  RoomGiftController.RoomGiftdeleteGift
);


/* ======================
   LUCKY GIFTS
====================== */

router.get(
  "/lucky-gifts",
  adminAuth,
  RoomGiftController.luckygiftsListPage
);

router.get(
  "/lucky-gifts/create",
  adminAuth,
  RoomGiftController.showLuckyGiftCreate
);

router.post(
  "/lucky-gifts/create",
  upload.fields([
    { name: "thumbnail_image", maxCount: 1 },
    { name: "animation", maxCount: 1 }
  ]),
  adminAuth,
  RoomGiftController.luckyGiftCreateProcess
);

router.get(
  "/luckygifts/edit/:id",
  adminAuth,
  RoomGiftController.luckyGiftEditPage
);

router.post(
  "/luckygifts/edit/:id",
  upload.fields([
    { name: "thumbnail_image", maxCount: 1 },
    { name: "animation", maxCount: 1 }
  ]),
  adminAuth,
  RoomGiftController.luckyGiftUpdateProcess
);

router.post(
  "/lucky-gifts-status",
  adminAuth,
  RoomGiftController.LuckyGiftupdateGiftStatus
);

router.post(
  "/lucky-gifts-delete",
  adminAuth,
  RoomGiftController.LuckyGiftdeleteGift
);


/* ======================
   LUCKY SETTINGS
====================== */

router.get(
  "/lucky-settings",
  adminAuth,
  RoomGiftController.luckySettingsPage
);

// router.post(
//   "/lucky-ranges/update",
//   adminAuth,
//   can("lucky_settings", "update"),
//   RoomGiftController.updateluckySettingsRanges
// );

router.post(
  "/lucky-settings/update",
  adminAuth,
  RoomGiftController.updateLuckySettings
);


/* ======================
   ROOM GIFT CATEGORY
====================== */

router.get(
  "/room-gift-category",
  adminAuth,
  RoomGiftController.RoomGiftCategory
);

router.post(
  "/room-gift-delete",
  adminAuth,
  RoomGiftController.deleteCategory
);

router.post(
  "/room-gift-category-status",
  adminAuth,
  RoomGiftController.updateCategoryStatus
);


/* ======================
   ROOM GIFT SUBCATEGORY
====================== */

router.get(
  "/room-gift-subcategory",
  adminAuth,
  RoomGiftController.RoomGiftSubcategory
);

router.post(
  "/room-gift-subcategory-status",
  adminAuth,
  RoomGiftController.updateSubcategoryStatus
);

router.post(
  "/room-gift-subcategory-delete",
  adminAuth,
  RoomGiftController.deleteSubcategory
);

router.get("/lucky-gifts", adminAuth, RoomGiftController.luckygiftsListPage);

router.get("/room-gifts/create", adminAuth, RoomGiftController.showRoomGiftCreate);

router.post("/room-gifts/create",
  upload.fields([
    { name:"thumbnail_image",maxCount:1 },
    { name:"animation",maxCount:1 }
  ]),
  adminAuth,
  RoomGiftController.roomGiftCreateProcess
);

router.get("/room-gifts/subcategories/:categoryId", adminAuth, RoomGiftController.getRoomSubcategories);

router.post("/room-gifts-status", adminAuth, RoomGiftController.RoomGiftupdateGiftStatus);

router.post("/room-gifts-delete", adminAuth, RoomGiftController.RoomGiftdeleteGift);

/* ======================
   GOLD
====================== */

router.get("/golds/packages", adminAuth, GoldController.goldListPage);

router.post("/golds/packages/status", adminAuth, GoldController.toggleGoldStatus);

router.post("/golds/packages/popular", adminAuth, GoldController.toggleGoldPopular);

router.get("/golds/purchases", adminAuth, GoldController.goldPurchaseListPage);

router.get("/golds/transactions", adminAuth, GoldController.goldTransactionListPage);

router.get("/golds/create", adminAuth, GoldController.goldCreatePage);

router.post("/golds/create", adminAuth, GoldController.goldCreateProcess);

router.get("/golds/edit/:id", adminAuth, GoldController.goldEditPage);

router.post("/golds/edit/:id", adminAuth, GoldController.goldUpdateProcess);

/* ======================
   DIAMONDS
====================== */

router.get("/diamonds/packages", adminAuth, DiamondController.diamondListPage);

router.get("/diamonds/purchases", adminAuth, DiamondController.diamondPurchaseListPage);

router.get("/diamonds/transactions", adminAuth, DiamondController.diamondTransactionListPage);

router.post("/diamonds/toggle-status", adminAuth, DiamondController.toggleDiamondStatus);

router.post("/diamonds/toggle-popular", adminAuth, DiamondController.toggleDiamondPopular);

/* ======================
   ROOMS
====================== */

router.get("/rooms", adminAuth, RoomController.roomsListPage);

router.get("/rooms/ajax", adminAuth, RoomController.roomsListAjax);

router.get("/rooms/:id", adminAuth, RoomController.roomsViewPage);

router.get("/rooms/:id/members", adminAuth, RoomController.membersAjax);

router.get("/rooms/:id/messages", adminAuth, RoomController.messagesAjax);

router.get("/rooms/:id/media", adminAuth, RoomController.mediaAjax);

router.get("/rooms/:id/music", adminAuth, RoomController.musicAjax);

router.get("/rooms/:id/actions", adminAuth, RoomController.actionsAjax);

router.get("/rooms/:id/reports", adminAuth, RoomController.reportsAjax);

router.post("/rooms/status/:id", adminAuth, RoomController.changeRoomStatus);
router.get("/check-roomcode", RoomController.checkRoomCode);

// router.post("/rooms/edit/:id", adminAuth, can("rooms","update"), RoomController.updateRoom);
router.post(
  "/rooms/update",
  upload.fields([{ name: "cover", maxCount: 1 }]),
  RoomController.updateRoom
);

router.post("/rooms/delete/:id", adminAuth, RoomController.deleteRoom);

router.post("/rooms/restore/:id", adminAuth, RoomController.restoreRoom);

/* ======================
   VIP LEVELS
====================== */

router.get("/vip-levels", adminAuth, vipLevel.vipLevelListPage);

router.get("/vip-level-add", adminAuth, vipLevel.vipLevelCreatePage);

router.post("/vip-level-create",upload.fields([
    { name:"level_image",maxCount:1 },
    { name:"level_bg",maxCount:1 }
  ]), adminAuth, vipLevel.vipLevelCreateProcess);

router.post("/vip-levels-status", adminAuth, vipLevel.vipLevelToggleStatus);

router.post("/vip-levels-delete", adminAuth, vipLevel.vipLevelDelete);

router.get("/vip-level-edit/:id", adminAuth, vipLevel.editVipLevel);



router.post("/vip-level-update/:id",
  upload.fields([
    { name:"level_image",maxCount:1 },
    { name:"level_bg",maxCount:1 }
  ]),
  adminAuth,
  vipLevel.vipLevelUpdateProcessnew
);

router.get(
  "/vip-level-identification/:id",adminAuth,
  vipLevel.vipLevelIdentificationPage
);

router.get(
  "/vip-level-privileges/:id",adminAuth,
  vipLevel.vipLevelPrivilegesPage
);

router.post(
  "/vip-identification-status",adminAuth,
  vipLevel.vipIdentificationToggleStatus
);

router.post(
  "/vip-privilege-status",adminAuth,
  vipLevel.vipPrivilegeToggleStatus
);

router.get(
  "/vip-identification-add/:level_id",
  vipLevel.vipIdentificationCreatePage
);

/* CREATE */
router.post(
  "/vip-identification-create",
  upload.fields([{ name: "icon", maxCount: 1 }]),
  vipLevel.vipIdentificationCreateProcess
);

/* EDIT PAGE */
router.get(
  "/vip-identification-edit/:id",
  vipLevel.editVipIdentification
);

/* UPDATE */
router.post(
  "/vip-identification-update/:id",
  upload.fields([{ name: "icon", maxCount: 1 }]),
  vipLevel.vipIdentificationUpdateProcess
);

/* STATUS TOGGLE */
router.post(
  "/vip-identification-toggle",
  vipLevel.vipIdentificationToggleStatus
);

/* SOFT DELETE */
router.post("/vip-identification-delete", vipLevel.vipIdentificationDelete);
router.post("/assign-vip-level", vipLevel.assignVipLevel);





router.get(
  "/vip-privilege-add/:level_id",
  vipLevel.vipPrivilegeCreatePage
);

router.post(
  "/vip-privilege-create",
  upload.fields([{ name: "icon", maxCount: 1 }]),
  vipLevel.vipPrivilegeCreateProcess
);

router.get(
  "/vip-privilege-edit/:id",
  vipLevel.editVipPrivilege
);

router.post(
  "/vip-privilege-update/:id",
  upload.fields([{ name: "icon", maxCount: 1 }]),
  vipLevel.vipPrivilegeUpdateProcess
);

router.post(
  "/vip-privilege-status",
  vipLevel.vipPrivilegeToggleStatus
);

router.post(
  "/vip-privilege-delete",
  vipLevel.vipPrivilegeDelete
);
/* ======================
   TOPICS
====================== */

router.get("/topics", adminAuth, AdminNoticeController.listTopics);

router.get("/topics/create", adminAuth, AdminNoticeController.createForm);

router.post("/topics/create", adminAuth, AdminNoticeController.createTopic);

router.get("/topics/:id/messages", adminAuth, AdminNoticeController.viewMessages);

router.post("/topics/:id/message", adminAuth, AdminNoticeController.sendMessage);

router.post("/topics/delete", adminAuth, AdminNoticeController.deleteTopic);

router.get("/team",adminAuth,TeamController.teamListPage);

router.get("/team/create",adminAuth,TeamController.teamCreatePage);

router.post("/team/create",adminAuth,TeamController.teamCreateProcess);

router.post("/team/delete/:id", adminAuth, TeamController.deleteTeam);

/* ======================
   BANNERS
====================== */

router.get(
  "/banners",
  adminAuth,
  BannerController.bannersListPage
);

router.get(
  "/banners/add",
  adminAuth,
  BannerController.addBannerPage
);

router.post(
  "/banners/store",
  adminAuth,
  upload.single("image"),
  BannerController.bannerStoreProcess
);

router.get(
  "/banners/edit/:id",
  adminAuth,
  BannerController.bannerEditPage
);

router.post(
  "/banners/edit/:id",
  adminAuth,
  upload.single("image"),
  BannerController.bannerUpdateProcess
);

router.post(
  "/banners/toggle-status",
  adminAuth,
  BannerController.toggleBannerStatus
);

router.post(
  "/banners/delete",
  adminAuth,
  BannerController.bannerDeleteProcess
);


router.get("/family/list",adminAuth, getFamilyListAdmin);
router.post("/family/status",adminAuth, updateFamilyStatusAdmin);
router.post("/family/delete",adminAuth, deleteFamilyAdmin);
router.get("/family/:id",adminAuth, getFamilyDetailsAdmin);

router.get("/family-levels",adminAuth, getFamilyLevelsAdmin);
router.post("/family-levels-create",adminAuth, createFamilyLevelAdmin);
router.post("/family-levels-update",adminAuth, updateFamilyLevelAdmin);
router.post("/family-levels-delete",adminAuth, deleteFamilyLevelAdmin);
router.get("/family-exp-logs",adminAuth, getFamilyExpLogsAdmin);
router.get("/family-rules",adminAuth, getFamilyRulesAdmin);
router.get("/add-family-rules",adminAuth, addFamilyRules);
router.post("/family-rules-add",adminAuth, createFamilyRulesAdmin);
router.get("/edit-family-rules/:id",adminAuth, editFamilyRules);
router.post('/family-rules-edit/:id',adminAuth, updateFamilyRulesAdmin);
router.get('/family-rules-delete/:id',adminAuth, deleteFamilyRuleAdmin);
/* ======================
   DEBUG
====================== */

router.get("/medals", adminAuth, medalListPage);
router.get("/medals/create", adminAuth, medalCreatePage);
router.post(
  "/medals/create",
  adminAuth,
  upload.fields([{ name: "icon", maxCount: 1 }]),
  medalCreateProcess
);
router.post("/medals/status", adminAuth, medalStatusUpdate);
router.post("/medals/delete", adminAuth, medalDelete);
router.get(
  "/medals/edit/:id",
  adminAuth,
  medalEditPage
);
router.post(
  "/medals/edit/:id",
  adminAuth,
  upload.fields([{ name: "icon", maxCount: 1 }]),
  medalUpdateProcess
);

router.get("/tags", adminAuth, tagListPage);
router.get("/tags/create", adminAuth, tagCreatePage);
router.post(
  "/tags/create",
  adminAuth,
  upload.fields([{ name:"icon",maxCount:1 }]),
  tagCreateProcess
);
router.get("/tags/edit/:id", adminAuth, tagEditPage);
router.post(
  "/tags/edit/:id",
  adminAuth,
  upload.fields([{ name:"icon",maxCount:1 }]),
  tagUpdateProcess
);
router.post("/tags/status", adminAuth, tagStatusUpdate);
router.post("/tags/delete", adminAuth, tagDelete);

router.get(
  "/users/:id/tags",
  adminAuth,
  userTagPage
);

router.post(
  "/users/tags/assign",
  adminAuth,
  assignTag
);

router.post(
  "/users/tags/remove",
  adminAuth,
  removeTag
);

router.post(
"/users/medals/assign",
adminAuth,
UsersController.assignMedal
);

router.post(
"/users/medals/remove",
adminAuth,
UsersController.removeMedal
);

router.get(
  "/manage-feedback",
  adminAuth, 
  FeedbackController.manageFeedback
);
router.post("/report-reply",adminAuth, FeedbackController.replyReport);

/* ======================
   ECOMMERCE
====================== */

// Categories Management
router.get('/ecommerce/categories', adminAuth, index);
router.get('/ecommerce/categories/create', adminAuth, createPage);
router.post('/ecommerce/categories/store', adminAuth, upload.single('image'), store);
router.get('/ecommerce/categories/edit/:id', adminAuth, editPage);
router.post('/ecommerce/categories/update/:id', adminAuth, upload.single('image'), update);
router.get('/ecommerce/categories/delete/:id', adminAuth, deleteCategory);

// Sub-categories Management
router.get('/ecommerce/sub-categories', adminAuth, managesubcategory);
router.get('/ecommerce/sub-categories-create', adminAuth, subcategory_create);
router.get('/ecommerce/sub-categories-edit/:id', adminAuth, subcategory_edit);
router.post('/ecommerce/sub-categories-save', adminAuth, upload.single('image'), subcategories_save);

// Products Management
router.get('/ecommerce/products-list', adminAuth, Productcontroller.productList);
router.get('/ecommerce/products-view/:id', adminAuth, Productcontroller.viewProduct);
router.get('/ecommerce/products-create', adminAuth, Productcontroller.product_add);
router.get('/ecommerce/products-edit/:id', adminAuth, Productcontroller.product_add);
router.post('/ecommerce/products-delete/:id', adminAuth, Productcontroller.removeProduct);
router.post('/ecommerce/products-status', adminAuth, Productcontroller.updateStatus);
router.post('/ecommerce/products-save', adminAuth, upload.fields([{ name: 'images', maxCount: 10 }, { name: 'thumbnail', maxCount: 1 }]), Productcontroller.save);

// Orders Management
router.get('/ecommerce/orders', adminAuth, Ordercontroller.list);
router.get('/ecommerce/orders/:id', adminAuth, Ordercontroller.details);
router.post('/ecommerce/order-status', adminAuth, Ordercontroller.updateStatus);
router.post('/ecommerce/payment-status', adminAuth, Ordercontroller.updatePaymentStatus);

// Reviews
router.get('/ecommerce/reviews', adminAuth, getReviews);


// Reviews
router.get('/reviews', adminAuth, getReviews);

// Coupons
router.get('/coupons', adminAuth, CouponsController.index);
router.get('/coupons/create', adminAuth, CouponsController.createPage);
router.post('/coupons/store', adminAuth, CouponsController.store);




/* ======================
   SETTINGS
====================== */

router.get("/settings", adminAuth, settingsPage);
router.post("/settings/update", adminAuth, updateSettings);


router.get("/level-master", adminAuth, levelMasterController.index);

router.get("/level-master/add", adminAuth, levelMasterController.addPage);

router.post("/level-master/create",
  adminAuth,
  upload.fields([
    { name: "icon", maxCount: 1 },
    { name: "animation", maxCount: 1 }
  ]),
  levelMasterController.create
);

router.get("/level-master/edit/:id", adminAuth, levelMasterController.editPage);

router.post("/level-master/edit/:id",
  adminAuth,
  upload.fields([
    { name: "icon", maxCount: 1 },
    { name: "animation", maxCount: 1 }
  ]),
  levelMasterController.update
);

router.post("/level-master/status", adminAuth, levelMasterController.updateStatus);

router.post("/level-master/delete/:id", adminAuth, levelMasterController.delete);

router.get("/user-levels",
  levelMasterController.index
);

/* ======================
  WITHDRAWALS
====================== */

router.get("/withdrawals", adminAuth, WithdrawalsController.index);
router.get("/withdrawals/:id", adminAuth, WithdrawalsController.view);
router.post("/withdrawals/:id/status", adminAuth, WithdrawalsController.updateStatus);

router.get(
  "/user-level-add",
  levelMasterController.addPage
);


/* ======================
  BAISHUN GAMES PROVIDER
====================== */
router.get("/games/baishun", adminAuth, BaishunAdminController.baishunGamesPage);
router.post("/games/baishun/sync", adminAuth, BaishunAdminController.syncBaishunGames);
router.post("/games/baishun/game/update", adminAuth, BaishunAdminController.updateBaishunGame);
router.get("/games/baishun/settings", adminAuth, BaishunAdminController.baishunSettingsPage);
router.post("/games/baishun/settings/update", adminAuth, BaishunAdminController.updateBaishunConfig);
router.get("/games/baishun/transactions", adminAuth, BaishunAdminController.baishunTransactionsPage);

router.get("/__debug",(req,res)=>{
  res.send("ADMIN ROUTER WORKING");
});

export default router;