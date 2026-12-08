import express from "express";
import { can } from "../middlewares/can.js";
import adminAuth from "../middlewares/auth.middleware.js";
import pool from "../config/db.js";

const router = express.Router();

// Import agency controllers
import * as AgenciesController from '../controllers/admin/agencies.controller.js';
import { dashboard } from '../controllers/agency/dashboard.controller.js';
import { getCoinPurchases,coinPurchase ,storeCoinRequest} from '../controllers/agency/coinPurchases.controller.js';
import { getCoinSales, lookupUserForSale, sellCoinToUser } from '../controllers/agency/coinSales.controller.js';

// Agency Dashboard
router.get('/dashboard', adminAuth, can('agency'), dashboard);

// Coin Purchase History (for agency users)
router.get('/coin-purchases', adminAuth, can('agency'), getCoinPurchases);
// router.get('/purchase-coin',adminAuth,can('agency'),coinPurchase);

router.post('/purchase-coin',adminAuth,can('agency'),storeCoinRequest);

router.get('/coin-sales', adminAuth, can('agency'), getCoinSales);
router.post('/lookup-user', adminAuth, can('agency'), lookupUserForSale);
router.post('/sell-coin', adminAuth, can('agency'), sellCoinToUser);

// Agency Management
router.get('/list', adminAuth, can('agency'), AgenciesController.agenciesListPage);
router.get('/create', adminAuth, can('agency'), AgenciesController.agenciesCreatePage);
router.post('/store', adminAuth, can('agency'), AgenciesController.agenciesCreateProcess);
router.post('/status/:id', adminAuth, can('agency'), AgenciesController.toggleAgencyStatus);
router.get('/transfer-logs', adminAuth, can('agency'), AgenciesController.agencyTransferLogsPage);
router.get('/announcements', adminAuth, can('agency'), AgenciesController.agencyAnnouncementsPage);
router.get('/announcements/add', adminAuth, can('agency'), AgenciesController.agencyAnnouncementAddPage);
router.get('/users/:id', adminAuth, can('agency'), AgenciesController.getAgencyUsersPage);

export default router;