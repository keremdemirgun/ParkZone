import { Router } from "express";
import { query } from "../../config/db.js";
import { authenticateToken } from "../../middleware/authMiddleware.js";
import { formatVehicle } from "../../utils/formatters.js";
import {
  cleanText,
  isValidPlate,
  isValidUuid,
  normalizePlate,
} from "../../utils/validation.js";

const router = Router();

router.use(authenticateToken);

router.post("/add", async (req, res, next) => {
  const plate = normalizePlate(req.body?.plate);
  const label = cleanText(req.body?.label) || null;

  if (!plate || !isValidPlate(plate)) {
    return res.status(400).json({
      message: "Geçerli bir araç plakası giriniz (5-12 karakter, harf ve rakam).",
    });
  }

  if (label && label.length > 100) {
    return res.status(400).json({
      message: "Araç etiketi en fazla 100 karakter olabilir.",
    });
  }

  try {
    const { rows } = await query(
      `INSERT INTO vehicles (user_id, plate, label)
       VALUES ($1, $2, $3)
       RETURNING id, plate, label, created_at`,
      [req.user.id, plate, label]
    );

    return res.status(201).json({
      message: "Araç başarıyla eklendi.",
      vehicle: formatVehicle(rows[0]),
    });
  } catch (error) {
    if (error.code === "23505") {
      return res.status(409).json({
        message: "Bu plaka zaten sistemde kayıtlı.",
      });
    }
    return next(error);
  }
});

router.get("/my-vehicles", async (req, res, next) => {
  try {
    const { rows } = await query(
      `SELECT id, plate, label, created_at
       FROM vehicles
       WHERE user_id = $1
       ORDER BY created_at DESC`,
      [req.user.id]
    );

    return res.json({
      vehicles: rows.map(formatVehicle),
    });
  } catch (error) {
    return next(error);
  }
});

router.get("/check/:plate", async (req, res, next) => {
  const plate = normalizePlate(req.params.plate);

  if (!plate || !isValidPlate(plate)) {
    return res.status(400).json({
      message: "Geçerli bir plaka giriniz.",
    });
  }

  try {
    // Only checks registration status; never exposes owner identity.
    const { rows } = await query(
      `SELECT EXISTS(SELECT 1 FROM vehicles WHERE plate = $1) AS registered`,
      [plate]
    );

    return res.json({
      plate,
      registered: rows[0].registered,
    });
  } catch (error) {
    return next(error);
  }
});

router.delete("/:id", async (req, res, next) => {
  const { id } = req.params;

  if (!isValidUuid(id)) {
    return res.status(400).json({
      message: "Geçersiz araç kimliği.",
    });
  }

  try {
    const { rows } = await query(
      `DELETE FROM vehicles
       WHERE id = $1 AND user_id = $2
       RETURNING id, plate`,
      [id, req.user.id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        message: "Araç bulunamadı veya silme yetkiniz yok.",
      });
    }

    return res.json({
      message: "Araç kaydı silindi.",
      deletedId: rows[0].id,
      plate: rows[0].plate,
    });
  } catch (error) {
    return next(error);
  }
});

export default router;
