import express from "express";
const router = express.Router();
import { dashboard } from "../controllers/Admin/HomeController.js";
import { users } from "../controllers/Admin/UsersController.js";
import { rooms } from "../controllers/Admin/RoomController.js";
import { packages } from "../controllers/Admin/PackageController.js";

router.get("/", dashboard);
router.get("/manage-users", users);
router.get("/manage-rooms", rooms);
router.get("/manage-package",packages);

export default router;
