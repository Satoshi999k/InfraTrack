# Admin Session Persistence Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Keep the InfraTrack admin web app signed in across browser restarts when “Remember me” is checked, with admin sessions expiring after 24 hours without authenticated activity.

**Architecture:** Keep the existing localStorage/sessionStorage split and startup server validation. Use one tested session-expiry policy for login-time expiry and authenticated-request renewal: 24 hours for admin web sessions and the existing 8 hours for mobile sessions. Let the browser password manager handle passwords through standard login-form semantics.

**Tech Stack:** React 19, Node.js, Express 5, MySQL, Node’s built-in `node:test`.

**Spec:** `docs/superpowers/specs/2026-12-20-admin-session-persistence-design.md`

## Global Constraints

- Admin web sessions expire after 24 hours without authenticated admin API activity, extending the deadline when activity occurs.
- Mobile sessions retain their existing eight-hour rolling expiry.
- Checked sessions persist across tabs/browser restarts; unchecked sessions remain tab-scoped.
- Do not store passwords in InfraTrack-managed browser storage.
- The browser password manager controls whether it saves or autofills credentials.
- Do not change mobile session behavior, role permissions, or login verification.

## Review Focus

- A checked session must survive tab/browser closure and its checkbox preference must survive logout or expiry; test in Task 1.
- An unchecked session must remain tab-scoped and must not leak its token into localStorage; retain and run the existing storage test in Task 1.
- Admin session expiry must roll forward by 24 hours while mobile expiry remains eight hours; test the shared policy in Task 2.
- Login fields must expose username/current-password semantics without storing a password; test the JSX attributes in Task 3.
- A valid stored session must still be checked by the server before restoring the dashboard; retain and run `src/sessionValidation.test.js` in Task 4.

---

### Task 1: Preserve Remember-Me Preference

**Files:**
- Modify: `infratrack_admin/src/authSession.js`
- Test: `infratrack_admin/src/authSession.test.js`

**Interfaces:**
- Consumes: `clearAuthSession()`, `STORAGE_KEYS.rememberMe`, and `STORAGE_KEYS.rememberedEmail`.
- Produces: `clearAuthSession()` clears session tokens and user data but retains the last Remember me choice and any remembered email.

- [ ] **Step 1: Write the failing test**

Add a test that saves a remembered session, calls `clearAuthSession()`, then asserts localStorage no longer contains the token/user but still contains `infratrack.adminRememberMe === "true"` and the remembered email.

- [ ] **Step 2: Run the test to verify it fails**

Run from `infratrack_admin`: `node --test src/authSession.test.js`

Expected: the new test fails because `clearAuthSession()` currently removes the Remember me preference.

- [ ] **Step 3: Preserve the preference while clearing auth data**

Update `clearAuthSession()` to clear token and user keys from both storage areas without removing the local Remember me preference or remembered email.

- [ ] **Step 4: Run the test to verify it passes**

Run from `infratrack_admin`: `node --test src/authSession.test.js`

Expected: all auth-session tests pass, including the existing unchecked-session storage behavior.

### Task 2: Add Rolling Admin Idle Expiry

**Files:**
- Create: `infratrack_admin/sessionExpiry.js`
- Create: `infratrack_admin/sessionExpiry.test.js`
- Modify: `infratrack_admin/server.js`

**Interfaces:**
- Produces: `getSessionExpiryHours(sessionType)` in `sessionExpiry.js`, where `"admin"` returns `24` and `"mobile"` returns `8`.
- Consumes: the helper for login-time expiry and authenticated-session renewal.

- [ ] **Step 1: Write failing policy tests**

Add Node tests asserting `getSessionExpiryHours("admin") === 24` and `getSessionExpiryHours("mobile") === 8`.

- [ ] **Step 2: Run the tests to verify they fail**

Run from `infratrack_admin`: `node --test sessionExpiry.test.js`

Expected: FAIL because the policy helper does not exist yet.

- [ ] **Step 3: Implement the expiry policy**

Create `getSessionExpiryHours(sessionType)` with only the `"admin"` and `"mobile"` values used by the server. Keep the 24-hour and 8-hour values centralized in this helper.

- [ ] **Step 4: Run the policy tests to verify they pass**

Run from `infratrack_admin`: `node --test sessionExpiry.test.js`

Expected: both policy tests pass.

- [ ] **Step 5: Use the policy for session creation and renewal**

In `server.js`, pass `"admin"` for `/api/auth/login` and `"mobile"` for `/api/mobile/auth/login`; use the policy for initial `admin_sessions.expires_at`. On valid authenticated admin API requests, extend expiry by 24 hours. Keep `/api/mobile/*` requests on the existing eight-hour refresh. Do not refresh based on unauthenticated or expired tokens.

- [ ] **Step 6: Run focused expiry and server-policy tests**

Run from `infratrack_admin`: `node --test sessionExpiry.test.js`

Expected: PASS. Confirm the login insertion and middleware renewal both consume the shared policy; do not introduce a database schema change.

### Task 3: Enable Browser Password-Manager Semantics

**Files:**
- Modify: `infratrack_admin/src/Login.jsx`
- Create: `infratrack_admin/src/Login.test.js`

**Interfaces:**
- Consumes: the existing controlled login form, Remember me preference, and browser-managed credential storage.
- Produces: a username field named `username` with `autoComplete="username"` and a password field named `password` with `autoComplete="current-password"`.

- [ ] **Step 1: Write the failing form-semantics test**

Add a Node test that reads `Login.jsx` and asserts the email and password inputs have their expected `name` and `autoComplete` attributes. Assert the form does not add application-managed password persistence.

- [ ] **Step 2: Run the test to verify it fails**

Run from `infratrack_admin`: `node --test src/Login.test.js`

Expected: FAIL because the inputs currently lack `name` attributes and the email autocomplete value is not `username`.

- [ ] **Step 3: Add browser-recognized field names and autocomplete values**

Update the email input to use `name="username"` and `autoComplete="username"`; update the password input to use `name="password"` while retaining `autoComplete="current-password"`. Do not add password storage or attempt to override browser password-manager settings.

- [ ] **Step 4: Run the test to verify it passes**

Run from `infratrack_admin`: `node --test src/Login.test.js`

Expected: PASS for both login fields.

### Task 4: Verify Admin Session Restore and Full Admin Suite

**Files:**
- Test: `infratrack_admin/src/sessionValidation.test.js`
- Test: all existing `infratrack_admin` tests

**Interfaces:**
- Consumes: Tasks 1–3.
- Produces: verified remembered-session bootstrap, policy behavior, and password-manager field semantics.

- [ ] **Step 1: Run auth and session regression tests**

Run from `infratrack_admin`: `node --test src/authSession.test.js sessionExpiry.test.js src/Login.test.js src/sessionValidation.test.js`

Expected: PASS; server validation is still required before restoring a stored dashboard session.

- [ ] **Step 2: Run the complete admin test suite**

Run from `infratrack_admin`: `npm test`

Expected: all tests pass.

- [ ] **Step 3: Build the admin frontend**

Run from `infratrack_admin`: `npm run build`

Expected: Vite completes successfully with no JSX/build errors.
