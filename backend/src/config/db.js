import fs from "node:fs/promises";
import path from "node:path";
import { fileURLToPath } from "node:url";
import pg from "pg";

const { Pool } = pg;
const __dirname = path.dirname(fileURLToPath(import.meta.url));

const poolConfig = process.env.DATABASE_URL
  ? { connectionString: process.env.DATABASE_URL }
  : {
      host: process.env.DB_HOST || "localhost",
      port: Number(process.env.DB_PORT) || 5432,
      database: process.env.DB_NAME || "parkzone",
      user: process.env.DB_USER || "postgres",
      password: process.env.DB_PASSWORD,
    };

if (process.env.DATABASE_SSL === "true") {
  poolConfig.ssl = { rejectUnauthorized: false };
}

const pool = new Pool(poolConfig);

pool.on("error", (error) => {
  console.error("Unexpected PostgreSQL pool error:", error);
});

export const query = (text, params) => pool.query(text, params);

/**
 * Runs a callback inside a PostgreSQL transaction and manages commit/rollback.
 */
export const withTransaction = async (callback) => {
  const client = await pool.connect();

  try {
    await client.query("BEGIN");
    const result = await callback(client);
    await client.query("COMMIT");
    return result;
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
};

/**
 * Verifies the PostgreSQL connection and ensures required tables exist.
 */
export const initDatabase = async () => {
  const schemaPath = path.join(__dirname, "schema.sql");
  const schemaSql = await fs.readFile(schemaPath, "utf8");
  const client = await pool.connect();

  try {
    await client.query("SELECT 1");
    await client.query(schemaSql);
    console.log("PostgreSQL connection and schema verified");
  } finally {
    client.release();
  }
};

export const connectDatabase = initDatabase;

export default pool;
