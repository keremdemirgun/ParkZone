import { Router } from "express";
import { query } from "../config/db.js";
import authRoutes from "./auth/authRoutes.js";
import notificationRoutes from "./notifications/notificationRoutes.js";
import vehicleRoutes from "./vehicles/vehicleRoutes.js";

const router = Router();

router.get("/health", async (req, res, next) => {
  try {
    await query("SELECT 1");
    return res.json({
      status: "ok",
      database: "connected",
    });
  } catch (error) {
    return next(error);
  }
});

router.get("/test", (req, res) => {
  res.json({
    message: "Welcome to the API! This is a test endpoint.",
  });
});

router.use("/auth", authRoutes);
router.use("/vehicles", vehicleRoutes);
router.use("/notifications", notificationRoutes);

export default router;
