import "dotenv/config";
import test, { after, before } from "node:test";
import assert from "node:assert/strict";
import app from "../app.js";
import pool, { initDatabase, query } from "../src/config/db.js";

let server;
let baseUrl;
const createdUserIds = [];
const suffix = `${Date.now()}_${Math.floor(Math.random() * 10000)}`;

const request = async (path, { method = "GET", token, body } = {}) => {
  const headers = {};
  if (body !== undefined) {
    headers["Content-Type"] = "application/json";
  }
  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }

  const response = await fetch(`${baseUrl}${path}`, {
    method,
    headers,
    body: body !== undefined ? JSON.stringify(body) : undefined,
  });

  const data = await response.json().catch(() => null);
  return { status: response.status, data };
};

before(async () => {
  await initDatabase();
  await new Promise((resolve) => {
    server = app.listen(0, () => {
      const { port } = server.address();
      baseUrl = `http://127.0.0.1:${port}`;
      resolve();
    });
  });
});

after(async () => {
  if (createdUserIds.length > 0) {
    await query(`DELETE FROM users WHERE id = ANY($1::uuid[])`, [createdUserIds]);
  }
  if (server) {
    await new Promise((resolve) => server.close(resolve));
  }
  await pool.end();
});

test("Full ParkZone API flow: register, login, vehicles, anonymous notifications", async () => {
  const root = await request("/");
  assert.equal(root.status, 200);
  assert.equal(root.data.status, "running");

  const health = await request("/api/health");
  assert.equal(health.status, 200);
  assert.equal(health.data.status, "ok");

  const ownerPlate = `34PZ${String(Date.now()).slice(-4)}`;
  const secondPlate = `06PZ${String(Date.now()).slice(-4)}`;

  // 1. Register user 1 (owner with initial plate)
  const reg1 = await request("/api/auth/register", {
    method: "POST",
    body: {
      username: `owner_${suffix}`,
      email: `owner_${suffix}@parkzone.test`,
      password: "Password123!",
      firstName: "Kerem",
      lastName: "Yilmaz",
      plate: ownerPlate.toLowerCase(),
      vehicleLabel: "Gri Sedan",
    },
  });
  assert.equal(reg1.status, 201);
  assert.ok(reg1.data.token);
  assert.equal(reg1.data.user.password_hash, undefined);
  assert.equal(reg1.data.vehicle.plate, ownerPlate);
  createdUserIds.push(reg1.data.user.id);

  // 2. Duplicate registration returns 409
  const dupReg = await request("/api/auth/register", {
    method: "POST",
    body: {
      username: `owner_${suffix}`,
      email: `other_${suffix}@parkzone.test`,
      password: "Password123!",
      firstName: "Ali",
      lastName: "Demir",
    },
  });
  assert.equal(dupReg.status, 409);

  // 3. Login user 1 with email
  const login1 = await request("/api/auth/login", {
    method: "POST",
    body: {
      username: `owner_${suffix}@parkzone.test`,
      password: "Password123!",
    },
  });
  assert.equal(login1.status, 200);
  assert.ok(login1.data.token);
  const ownerToken = login1.data.token;

  // 3b. Invalid password login returns 401
  const badLogin = await request("/api/auth/login", {
    method: "POST",
    body: {
      username: `owner_${suffix}`,
      password: "WrongPassword!",
    },
  });
  assert.equal(badLogin.status, 401);

  // 3c. Profile (/me) and FCM token update
  const me = await request("/api/auth/me", { token: ownerToken });
  assert.equal(me.status, 200);
  assert.equal(me.data.user.username, `owner_${suffix}`);
  assert.equal(me.data.vehicles.length, 1);

  const fcmUpdate = await request("/api/auth/fcm-token", {
    method: "PATCH",
    token: ownerToken,
    body: { fcmToken: "test_fcm_token_123" },
  });
  assert.equal(fcmUpdate.status, 200);

  // 4. Add second vehicle & list my vehicles
  const addVehicle = await request("/api/vehicles/add", {
    method: "POST",
    token: ownerToken,
    body: { plate: secondPlate, label: "Yedek Arac" },
  });
  assert.equal(addVehicle.status, 201);
  const secondVehicleId = addVehicle.data.vehicle.id;

  const myVehicles = await request("/api/vehicles/my-vehicles", {
    token: ownerToken,
  });
  assert.equal(myVehicles.status, 200);
  assert.equal(myVehicles.data.vehicles.length, 2);

  // 5. Register user 2 (sender)
  const reg2 = await request("/api/auth/register", {
    method: "POST",
    body: {
      username: `sender_${suffix}`,
      email: `sender_${suffix}@parkzone.test`,
      password: "Password123!",
      firstName: "Ayse",
      lastName: "Kaya",
    },
  });
  assert.equal(reg2.status, 201);
  createdUserIds.push(reg2.data.user.id);
  const senderToken = reg2.data.token;

  // 6. Privacy-safe plate check
  const checkPlate = await request(`/api/vehicles/check/${ownerPlate}`, {
    token: senderToken,
  });
  assert.equal(checkPlate.status, 200);
  assert.equal(checkPlate.data.registered, true);
  assert.equal(checkPlate.data.user, undefined);

  // 7. Send anonymous notification from user 2 to user 1's vehicle
  const sendNotif = await request("/api/notifications/send", {
    method: "POST",
    token: senderToken,
    body: {
      plate: ownerPlate,
      type: "BLOCKING",
      locationNote: "B Blok cikisi",
    },
  });
  assert.equal(sendNotif.status, 201);
  assert.equal(sendNotif.data.notification.direction, "sent");
  assert.equal(sendNotif.data.notification.plate, ownerPlate);
  assert.equal(sendNotif.data.notification.owner, undefined);
  const notifId = sendNotif.data.notification.id;

  // 8. Cooldown blocks immediate duplicate notification
  const spamNotif = await request("/api/notifications/send", {
    method: "POST",
    token: senderToken,
    body: { plate: ownerPlate, type: "BLOCKING" },
  });
  assert.equal(spamNotif.status, 429);

  // 9. Owner cannot notify own vehicle
  const selfNotif = await request("/api/notifications/send", {
    method: "POST",
    token: ownerToken,
    body: { plate: ownerPlate, type: "BLOCKING" },
  });
  assert.equal(selfNotif.status, 400);

  // 10. Owner sees received notification without sender PII and acknowledges it
  const ownerHistory = await request("/api/notifications/history?direction=received", {
    token: ownerToken,
  });
  assert.equal(ownerHistory.status, 200);
  assert.equal(ownerHistory.data.received.length, 1);
  assert.equal(ownerHistory.data.received[0].sender, undefined);
  assert.equal(ownerHistory.data.received[0].senderId, undefined);

  const ack = await request(`/api/notifications/${notifId}/status`, {
    method: "PATCH",
    token: ownerToken,
    body: { status: "ACKNOWLEDGED" },
  });
  assert.equal(ack.status, 200);
  assert.equal(ack.data.notification.status, "ACKNOWLEDGED");
  assert.ok(ack.data.notification.acknowledgedAt);

  // 11. Delete second vehicle
  const delVehicle = await request(`/api/vehicles/${secondVehicleId}`, {
    method: "DELETE",
    token: ownerToken,
  });
  assert.equal(delVehicle.status, 200);
});
