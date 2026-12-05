import test from "node:test";
import assert from "node:assert/strict";
import {
  createAndroidPushMessage,
  splitFcmTokens,
} from "./fcmDelivery.js";

test("FCM tokens are split into Firebase multicast batches", () => {
  const tokens = Array.from({ length: 501 }, (_, index) => `token-${index}`);

  const batches = splitFcmTokens(tokens);

  assert.equal(batches.length, 2);
  assert.equal(batches[0].length, 500);
  assert.equal(batches[1].length, 1);
});

test("Android pushes show an alert and preserve its notification data", () => {
  const tokens = ["resident-token"];
  const data = {
    title: "Road maintenance",
    message: "Repairs begin today.",
    imageUrl: "https://example.com/image.jpg",
  };

  assert.deepEqual(createAndroidPushMessage(tokens, data), {
    tokens,
    notification: {
      title: "Road maintenance",
      body: "Repairs begin today.",
    },
    data,
    android: { priority: "high" },
  });
});
