import test from "node:test";
import assert from "node:assert/strict";
import {
  isValidEmail,
  isValidPlate,
  isValidUsername,
  isValidUuid,
  normalizePlate,
} from "../src/utils/validation.js";

test("normalizePlate strips spaces and dashes and uppercases", () => {
  assert.equal(normalizePlate(" 34 abc-123 "), "34ABC123");
  assert.equal(normalizePlate("06ank99"), "06ANK99");
  assert.equal(normalizePlate(null), "");
});

test("isValidPlate accepts standard Turkish plates and rejects invalid ones", () => {
  assert.equal(isValidPlate("34ABC123"), true);
  assert.equal(isValidPlate("06A1234"), true);
  assert.equal(isValidPlate("123"), false);
  assert.equal(isValidPlate("34-ABC-123"), false);
});

test("isValidEmail and isValidUsername validate inputs properly", () => {
  assert.equal(isValidEmail("kerem@example.com"), true);
  assert.equal(isValidEmail("invalid-email"), false);
  assert.equal(isValidUsername("kerem_01"), true);
  assert.equal(isValidUsername("ab"), false);
  assert.equal(isValidUsername("kerem space"), false);
});

test("isValidUuid validates v4 UUID strings", () => {
  assert.equal(isValidUuid("550e8400-e29b-41d4-a716-446655440000"), true);
  assert.equal(isValidUuid("not-a-uuid"), false);
});
