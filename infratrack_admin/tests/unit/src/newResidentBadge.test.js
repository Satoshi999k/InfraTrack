import test from "node:test";
import assert from "node:assert/strict";

import {
  countNewResidentAccounts,
  getNewestResidentId,
  getResidentBadgeCursor,
  getVisibleNewResidentCount,
  saveResidentBadgeCursor,
} from "../../../src/newResidentBadge.js";

function createStorage() {
  const values = new Map();
  return {
    getItem: (key) => values.get(key) ?? null,
    setItem: (key, value) => values.set(key, String(value)),
  };
}

test("counts only resident accounts newer than the saved cursor", () => {
  const residents = [{ id: 12 }, { id: 13 }, { id: "14" }];

  assert.equal(countNewResidentAccounts(residents, 12), 2);
  assert.equal(countNewResidentAccounts(residents, 14), 0);
  assert.equal(countNewResidentAccounts(residents, null), 0);
});

test("hides the resident badge while User Management is open", () => {
  const residents = [{ id: 12 }, { id: 13 }, { id: 14 }];

  assert.equal(getVisibleNewResidentCount(residents, 12, false), 2);
  assert.equal(getVisibleNewResidentCount(residents, 12, true), 0);
});

test("opening User Management saves the newest resident as seen per admin", () => {
  const storage = createStorage();
  const residents = [{ id: 31 }, { id: "34" }];

  assert.equal(getNewestResidentId(residents), 34);
  assert.equal(saveResidentBadgeCursor(storage, 7, 34), 34);
  assert.equal(getResidentBadgeCursor(storage, 7), 34);
  assert.equal(
    countNewResidentAccounts(residents, getResidentBadgeCursor(storage, 7)),
    0,
  );
  assert.equal(getResidentBadgeCursor(storage, 8), null);
});

test("advancing the seen cursor never makes an earlier resident appear unread again", () => {
  const storage = createStorage();

  saveResidentBadgeCursor(storage, 7, 40);
  assert.equal(saveResidentBadgeCursor(storage, 7, 38), 40);
  assert.equal(getResidentBadgeCursor(storage, 7), 40);
});

test("invalid saved cursors are treated as unread state not yet initialized", () => {
  const storage = {
    getItem: () => "not-a-number",
    setItem() {},
  };

  assert.equal(getResidentBadgeCursor(storage, 7), null);
});
