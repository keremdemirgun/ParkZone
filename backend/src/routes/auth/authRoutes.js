import bcrypt from "bcryptjs";
import { Router } from "express";
import { query, withTransaction } from "../../config/db.js";
import {
  authenticateToken,
  formatUser,
  signAccessToken,
} from "../../middleware/authMiddleware.js";
import {
  cleanText,
  isValidEmail,
  isValidPlate,
  isValidUsername,
  normalizePlate,
} from "../../utils/validation.js";
import { formatVehicle } from "../../utils/formatters.js";

const router = Router();

const mapUniqueConflictMessage = (error) => {
  const detail = `${error.constraint || ""} ${error.detail || ""}`.toLowerCase();
  if (detail.includes("plate")) {
    return "Bu plaka zaten başka bir kullanıcıya kayıtlı.";
  }
  if (detail.includes("email")) {
    return "Bu e-posta adresi zaten kayıtlı.";
  }
  if (detail.includes("username")) {
    return "Bu kullanıcı adı zaten alınmış.";
  }
  return "Kayıt bilgileri mevcut bir kayıtla çakışıyor.";
};

router.post("/register", async (req, res, next) => {
  const username = cleanText(req.body?.username);
  const email = cleanText(req.body?.email).toLowerCase();
  const password = typeof req.body?.password === "string" ? req.body.password : "";
  const firstName = cleanText(req.body?.firstName);
  const lastName = cleanText(req.body?.lastName);
  const rawPlate = cleanText(req.body?.plate);
  const plateLabel = cleanText(req.body?.vehicleLabel) || null;
  const normalizedPlate = rawPlate ? normalizePlate(rawPlate) : "";

  if (!username || !email || !password || !firstName || !lastName) {
    return res.status(400).json({
      message: "Kullanıcı adı, e-posta, şifre, ad ve soyad alanları zorunludur.",
    });
  }

  if (!isValidUsername(username)) {
    return res.status(400).json({
      message:
        "Kullanıcı adı 3-50 karakter olmalı ve sadece harf, rakam, '.', '_', '-' içermelidir.",
    });
  }

  if (!isValidEmail(email)) {
    return res.status(400).json({
      message: "Geçerli bir e-posta adresi giriniz.",
    });
  }

  if (password.length < 6) {
    return res.status(400).json({
      message: "Şifre en az 6 karakter olmalıdır.",
    });
  }

  if (rawPlate && !isValidPlate(normalizedPlate)) {
    return res.status(400).json({
      message: "Geçerli bir araç plakası giriniz (5-12 karakter, harf ve rakam).",
    });
  }

  try {
    const passwordHash = await bcrypt.hash(password, 10);

    const { user, vehicle } = await withTransaction(async (client) => {
      const userResult = await client.query(
        `INSERT INTO users (username, email, password_hash, first_name, last_name)
         VALUES ($1, $2, $3, $4, $5)
         RETURNING id, username, email, first_name, last_name, created_at`,
        [username, email, passwordHash, firstName, lastName]
      );

      const createdUser = formatUser(userResult.rows[0]);
      let createdVehicle = null;

      if (normalizedPlate) {
        const vehicleResult = await client.query(
          `INSERT INTO vehicles (user_id, plate, label)
           VALUES ($1, $2, $3)
           RETURNING id, plate, label, created_at`,
          [createdUser.id, normalizedPlate, plateLabel]
        );
        createdVehicle = formatVehicle(vehicleResult.rows[0]);
      }

      return { user: createdUser, vehicle: createdVehicle };
    });

    const token = signAccessToken(user);

    return res.status(201).json({
      message: "Kayıt başarıyla tamamlandı.",
      token,
      user,
      vehicle,
    });
  } catch (error) {
    if (error.code === "23505") {
      return res.status(409).json({
        message: mapUniqueConflictMessage(error),
      });
    }
    return next(error);
  }
});

router.post("/login", async (req, res, next) => {
  const identifier = cleanText(
    req.body?.identifier || req.body?.username || req.body?.email
  );
  const password = typeof req.body?.password === "string" ? req.body.password : "";

  if (!identifier || !password) {
    return res.status(400).json({
      message: "Kullanıcı adı (veya e-posta) ve şifre zorunludur.",
    });
  }

  try {
    const { rows } = await query(
      `SELECT id, username, email, password_hash, first_name, last_name, created_at
       FROM users
       WHERE LOWER(username) = LOWER($1) OR LOWER(email) = LOWER($1)
       LIMIT 1`,
      [identifier]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        message: "Kullanıcı adı veya şifre hatalı.",
      });
    }

    const row = rows[0];
    const isPasswordValid = await bcrypt.compare(password, row.password_hash);
    if (!isPasswordValid) {
      return res.status(401).json({
        message: "Kullanıcı adı veya şifre hatalı.",
      });
    }

    const user = formatUser(row);
    const token = signAccessToken(user);

    return res.json({
      message: "Giriş başarılı.",
      token,
      user,
    });
  } catch (error) {
    return next(error);
  }
});

router.get("/me", authenticateToken, async (req, res, next) => {
  try {
    const { rows } = await query(
      `SELECT id, plate, label, created_at
       FROM vehicles
       WHERE user_id = $1
       ORDER BY created_at DESC`,
      [req.user.id]
    );

    return res.json({
      user: req.user,
      vehicles: rows.map(formatVehicle),
    });
  } catch (error) {
    return next(error);
  }
});

router.patch("/fcm-token", authenticateToken, async (req, res, next) => {
  const fcmToken = cleanText(req.body?.fcmToken);

  if (!fcmToken) {
    return res.status(400).json({
      message: "fcmToken alanı zorunludur.",
    });
  }

  try {
    await query(
      `UPDATE users
       SET fcm_token = $1, updated_at = NOW()
       WHERE id = $2`,
      [fcmToken, req.user.id]
    );

    return res.json({
      message: "Bildirim token'ı güncellendi.",
    });
  } catch (error) {
    return next(error);
  }
});

export default router;
