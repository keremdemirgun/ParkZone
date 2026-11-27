import { Router } from "express";
import { query } from "../../config/db.js";
import { authenticateToken } from "../../middleware/authMiddleware.js";
import {
  cleanText,
  isValidPlate,
  isValidUuid,
  normalizePlate,
  NOTIFICATION_STATUSES,
  NOTIFICATION_TYPES,
} from "../../utils/validation.js";

const router = Router();

router.use(authenticateToken);

const formatNotification = (row, direction) => ({
  id: row.id,
  direction,
  plate: row.plate,
  vehicleLabel: direction === "received" ? row.vehicle_label : undefined,
  type: row.type,
  message: row.message,
  locationNote: row.location_note,
  status: row.status,
  createdAt: row.created_at,
  acknowledgedAt: row.acknowledged_at,
});

router.post("/send", async (req, res, next) => {
  const plate = normalizePlate(req.body?.plate);
  const requestedType = cleanText(req.body?.type).toUpperCase() || "BLOCKING";
  const locationNote = cleanText(req.body?.locationNote) || null;
  const customMessage = cleanText(req.body?.message);

  if (!plate || !isValidPlate(plate)) {
    return res.status(400).json({
      message: "Geçerli bir plaka giriniz.",
    });
  }

  if (!Object.hasOwn(NOTIFICATION_TYPES, requestedType)) {
    return res.status(400).json({
      message: `Geçersiz bildirim tipi. İzin verilenler: ${Object.keys(NOTIFICATION_TYPES).join(", ")}`,
    });
  }

  const message = customMessage || NOTIFICATION_TYPES[requestedType];

  if (message.length > 500) {
    return res.status(400).json({
      message: "Mesaj en fazla 500 karakter olabilir.",
    });
  }

  if (locationNote && locationNote.length > 255) {
    return res.status(400).json({
      message: "Konum notu en fazla 255 karakter olabilir.",
    });
  }

  try {
    const vehicleResult = await query(
      `SELECT id, user_id, plate
       FROM vehicles
       WHERE plate = $1
       LIMIT 1`,
      [plate]
    );

    if (vehicleResult.rows.length === 0) {
      return res.status(404).json({
        message: "Bu plakaya kayıtlı bir araç bulunamadı.",
      });
    }

    const vehicle = vehicleResult.rows[0];

    if (vehicle.user_id === req.user.id) {
      return res.status(400).json({
        message: "Kendi aracınıza bildirim gönderemezsiniz.",
      });
    }

    const cooldownResult = await query(
      `SELECT id
       FROM notifications
       WHERE sender_id = $1
         AND vehicle_id = $2
         AND created_at > NOW() - INTERVAL '2 minutes'
       LIMIT 1`,
      [req.user.id, vehicle.id]
    );

    if (cooldownResult.rows.length > 0) {
      return res.status(429).json({
        message:
          "Aynı araca kısa süre içinde tekrar bildirim gönderemezsiniz. Lütfen biraz bekleyin.",
      });
    }

    const insertResult = await query(
      `INSERT INTO notifications (sender_id, vehicle_id, type, message, location_note)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING id, type, message, location_note, status, created_at, acknowledged_at`,
      [req.user.id, vehicle.id, requestedType, message, locationNote]
    );

    const created = {
      ...insertResult.rows[0],
      plate: vehicle.plate,
    };

    // Never return owner details to preserve driver anonymity.
    return res.status(201).json({
      message: "Anonim bildirim araç sahibine iletildi.",
      notification: formatNotification(created, "sent"),
    });
  } catch (error) {
    return next(error);
  }
});

router.get("/history", async (req, res, next) => {
  const direction = cleanText(req.query?.direction).toLowerCase() || "all";
  if (!["all", "sent", "received"].includes(direction)) {
    return res.status(400).json({
      message: "direction parametresi all, sent veya received olmalıdır.",
    });
  }

  try {
    let sent = [];
    let received = [];

    if (direction === "all" || direction === "sent") {
      const sentResult = await query(
        `SELECT n.id, v.plate, n.type, n.message, n.location_note,
                n.status, n.created_at, n.acknowledged_at
         FROM notifications n
         JOIN vehicles v ON v.id = n.vehicle_id
         WHERE n.sender_id = $1
         ORDER BY n.created_at DESC`,
        [req.user.id]
      );
      sent = sentResult.rows.map((row) => formatNotification(row, "sent"));
    }

    if (direction === "all" || direction === "received") {
      const receivedResult = await query(
        `SELECT n.id, v.plate, v.label AS vehicle_label, n.type, n.message,
                n.location_note, n.status, n.created_at, n.acknowledged_at
         FROM notifications n
         JOIN vehicles v ON v.id = n.vehicle_id
         WHERE v.user_id = $1
         ORDER BY n.created_at DESC`,
        [req.user.id]
      );
      received = receivedResult.rows.map((row) =>
        formatNotification(row, "received")
      );
    }

    const notifications = [...received, ...sent].sort(
      (a, b) => new Date(b.createdAt) - new Date(a.createdAt)
    );

    return res.json({
      notifications,
      sent,
      received,
    });
  } catch (error) {
    return next(error);
  }
});

router.patch("/:id/status", async (req, res, next) => {
  const { id } = req.params;
  const status = cleanText(req.body?.status).toUpperCase();

  if (!isValidUuid(id)) {
    return res.status(400).json({
      message: "Geçersiz bildirim kimliği.",
    });
  }

  if (!["READ", "ACKNOWLEDGED"].includes(status)) {
    return res.status(400).json({
      message: `Durum READ veya ACKNOWLEDGED olmalıdır. Mevcut tipler: ${NOTIFICATION_STATUSES.join(", ")}`,
    });
  }

  try {
    const { rows } = await query(
      `UPDATE notifications n
       SET status = $1::varchar,
           acknowledged_at = CASE WHEN $1::varchar = 'ACKNOWLEDGED' THEN NOW() ELSE n.acknowledged_at END
       FROM vehicles v
       WHERE n.vehicle_id = v.id
         AND n.id = $2
         AND v.user_id = $3
       RETURNING n.id, v.plate, v.label AS vehicle_label, n.type, n.message,
                 n.location_note, n.status, n.created_at, n.acknowledged_at`,
      [status, id, req.user.id]
    );

    if (rows.length === 0) {
      return res.status(404).json({
        message: "Bildirim bulunamadı veya güncelleme yetkiniz yok.",
      });
    }

    return res.json({
      message: "Bildirim durumu güncellendi.",
      notification: formatNotification(rows[0], "received"),
    });
  } catch (error) {
    return next(error);
  }
});

export default router;
