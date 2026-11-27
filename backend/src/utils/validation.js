const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
const USERNAME_REGEX = /^[a-zA-Z0-9_.-]{3,50}$/;
const PLATE_REGEX = /^[A-Z0-9]{5,12}$/;
const UUID_REGEX =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[1-5][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

export const NOTIFICATION_TYPES = Object.freeze({
  BLOCKING: "Aracınız çıkışımı engelliyor, lütfen müsait olduğunuzda hareket ettirir misiniz?",
  WRONG_PARK: "Aracınız hatalı park edilmiş görünüyor, kontrol edebilir misiniz?",
  LIGHTS_ON: "Aracınızın farları açık kalmış olabilir, bilginize.",
  EMERGENCY: "Acil durum: Aracınızın bulunduğu alandan acilen çekilmesi gerekiyor.",
  OTHER: "Aracınız hakkında bir bilgilendirme mesajınız var.",
});

export const NOTIFICATION_STATUSES = Object.freeze(["SENT", "READ", "ACKNOWLEDGED"]);

/**
 * Normalizes a license plate to uppercase alphanumeric format without spaces or dashes.
 */
export const normalizePlate = (plate) => {
  if (typeof plate !== "string") {
    return "";
  }
  return plate.trim().replace(/[\s-]+/g, "").toUpperCase();
};

export const isValidPlate = (plate) => PLATE_REGEX.test(plate);

export const isValidEmail = (email) =>
  typeof email === "string" && EMAIL_REGEX.test(email.trim());

export const isValidUsername = (username) =>
  typeof username === "string" && USERNAME_REGEX.test(username.trim());

export const isValidUuid = (value) =>
  typeof value === "string" && UUID_REGEX.test(value.trim());

export const cleanText = (value) =>
  typeof value === "string" ? value.trim() : "";
