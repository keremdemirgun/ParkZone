import path from "node:path";
import { fileURLToPath } from "node:url";
import express from "express";
import "dotenv/config";

import { initDatabase } from "./src/config/db.js";
import apiRouter from "./src/routes/index.js";

const app = express();
const port = process.env.PORT || 3000;

app.set("trust proxy", 1);

const allowedOrigins = (process.env.CORS_ORIGIN || "*")
  .split(",")
  .map((origin) => origin.trim())
  .filter(Boolean);

app.use((req, res, next) => {
  const requestOrigin = req.headers.origin;
  if (allowedOrigins.includes("*")) {
    res.setHeader("Access-Control-Allow-Origin", "*");
  } else if (requestOrigin && allowedOrigins.includes(requestOrigin)) {
    res.setHeader("Access-Control-Allow-Origin", requestOrigin);
    res.setHeader("Vary", "Origin");
  }
  res.setHeader(
    "Access-Control-Allow-Methods",
    "GET, POST, PUT, PATCH, DELETE, OPTIONS"
  );
  res.setHeader("Access-Control-Allow-Headers", "Content-Type, Authorization");

  if (req.method === "OPTIONS") {
    return res.sendStatus(204);
  }
  return next();
});

app.use(express.json());

app.get("/", (req, res) => {
  res.json({
    service: "ParkZone API",
    status: "running",
    health: "/api/health",
  });
});

app.use("/api", apiRouter);

app.use((req, res) => {
  res.status(404).json({
    message: "İstek yapılan uç nokta bulunamadı.",
  });
});

app.use((error, req, res, next) => {
  if (error instanceof SyntaxError && error.status === 400 && "body" in error) {
    return res.status(400).json({
      message: "Geçersiz JSON gövdesi.",
    });
  }

  console.error("Unhandled API error:", error);
  return res.status(500).json({
    message: "Sunucu hatası oluştu.",
  });
});

export const startServer = async () => {
  try {
    await initDatabase();

    return app.listen(port, () => {
      console.log(`ParkZone API listening on port ${port}`);
    });
  } catch (error) {
    console.error("Unable to connect to PostgreSQL:", error);
    process.exitCode = 1;
    return null;
  }
};

const isDirectExecution =
  process.argv[1] &&
  path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);

if (isDirectExecution) {
  startServer();
}

export default app;
