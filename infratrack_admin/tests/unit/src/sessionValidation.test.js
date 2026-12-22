import test from "node:test";
import assert from "node:assert/strict";
import * as sessionValidation from "../../../src/sessionValidation.js";

const { validateAdminSession } = sessionValidation;

test("requires a server check before restoring a stored administrator session", () => {
  assert.equal(typeof sessionValidation.getInitialAuthStatus, "function");
  assert.equal(
    sessionValidation.getInitialAuthStatus({
      token: "saved-token",
      user: { id: 1, role: "admin" },
    }),
    "checking",
  );
});

test("does not restore a saved user without a stored session token", () => {
  assert.equal(typeof sessionValidation.getInitialAuthStatus, "function");
  assert.equal(
    sessionValidation.getInitialAuthStatus({
      token: "",
      user: { id: 1, role: "admin" },
    }),
    "signed-out",
  );
});

test("shows the saved dashboard while validating its session", () => {
  assert.equal(
    sessionValidation.getAdminViewState?.("checking", true),
    "dashboard",
  );
});

test("shows the saved dashboard behind an expired-session dialog", () => {
  assert.equal(
    sessionValidation.getAdminViewState?.("expired", true),
    "dashboard-expired",
  );
});

test("shows the expired-session dialog without a saved user", () => {
  assert.equal(
    sessionValidation.getAdminViewState?.("expired", false),
    "expired",
  );
});

test("keeps the session recovery screen when verification fails", () => {
  assert.equal(
    sessionValidation.getAdminViewState?.("error", true),
    "verification-error",
  );
});

test("shows login when there is no saved user", () => {
  assert.equal(
    sessionValidation.getAdminViewState?.("signed-out", false),
    "login",
  );
});

test("revokes server sessions for both newly logged-in and restored users", () => {
  assert.equal(typeof sessionValidation.shouldRevokeAdminSession, "function");
  assert.equal(sessionValidation.shouldRevokeAdminSession("active"), true);
  assert.equal(sessionValidation.shouldRevokeAdminSession("valid"), true);
  assert.equal(sessionValidation.shouldRevokeAdminSession("expired"), false);
  assert.equal(sessionValidation.shouldRevokeAdminSession("error"), false);
});

test("validates the saved administrator session through the lightweight endpoint", async () => {
  const requests = [];
  const result = await validateAdminSession(async (path, options) => {
    requests.push({ path, cache: options?.cache });
    return new Response(null, { status: 204 });
  });

  assert.deepEqual(requests, [{ path: "/auth/session", cache: "no-store" }]);
  assert.equal(result, "valid");
});

test("reports an expired session when the server rejects its token", async () => {
  const result = await validateAdminSession(
    async () => new Response(null, { status: 401 }),
  );

  assert.equal(result, "expired");
});

test("does not mistake server failures for expired sessions", async () => {
  await assert.rejects(
    validateAdminSession(async () => new Response(null, { status: 503 })),
    /503/,
  );
});

test("surfaces network errors from the session check", async () => {
  const networkError = new Error("Network unavailable");

  await assert.rejects(
    validateAdminSession(async () => {
      throw networkError;
    }),
    networkError,
  );
});
