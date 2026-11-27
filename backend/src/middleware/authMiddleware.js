import jwt from "jsonwebtoken";
import { query } from "../config/db.js";

export const getJwtSecret = () => {
  const secret = process.env.JWT_SECRET;
  if (!secret) {
    throw new Error("JWT_SECRET environment variable is not configured");
  }
  return secret;
};

/**
 * Formats a database user row into a safe API response object without secrets.
 */
export const formatUser = (row) => ({
  id: row.id,
  username: row.username,
  email: row.email,
  firstName: row.first_name,
  lastName: row.last_name,
  createdAt: row.created_at,
});

/**
 * Signs a JWT access token for an authenticated user.
 */
export const signAccessToken = (user) =>
  jwt.sign(
    {
      sub: user.id,
      username: user.username,
    },
    getJwtSecret(),
    { expiresIn: process.env.JWT_EXPIRES_IN || "7d" }
  );

/**
 * Express middleware that authenticates Bearer JWT tokens and attaches req.user.
 */
export const authenticateToken = async (req, res, next) => {
  const authHeader = req.headers.authorization;
  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return res.status(401).json({
      message: "Yetkilendirme token'ı gereklidir.",
    });
  }

  const token = authHeader.slice("Bearer ".length).trim();
  if (!token) {
    return res.status(401).json({
      message: "Geçersiz yetkilendirme başlığı.",
    });
  }

  let payload;
  try {
    payload = jwt.verify(token, getJwtSecret());
  } catch {
    return res.status(401).json({
      message: "Token geçersiz veya süresi dolmuş.",
    });
  }

  try {
    const { rows } = await query(
      `SELECT id, username, email, first_name, last_name, created_at
       FROM users
       WHERE id = $1`,
      [payload.sub]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        message: "Kullanıcı hesabı bulunamadı.",
      });
    }

    req.user = formatUser(rows[0]);
    return next();
  } catch (error) {
    return next(error);
  }
};
