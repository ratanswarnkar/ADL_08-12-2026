import express from "express";
import {
  startLive,
  endLive
} from "../controllers/API/livestreame/liveController.js";
 
 
const router = express.Router();

router.post("/start-live", startLive);
router.post("/end-live", endLive);


export default router;