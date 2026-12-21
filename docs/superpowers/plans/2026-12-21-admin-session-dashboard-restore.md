# Admin Session Dashboard Restore Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restore the dashboard immediately for a saved administrator login and show a centered, non-dimming expired-session modal when verification returns 401.

**Architecture:** Keep the existing server session check running in the background while using a small pure session-view helper to decide whether to show the dashboard, login screen, verification error, or expired-session state. Keep the dashboard rendered but inert under the expired modal, pause its polling, and use a transparent full-screen modal backdrop so the dashboard is not dimmed.

**Tech Stack:** React 19, JavaScript ES modules, CSS, Node.js built-in test runner.

**Spec:** `docs/superpowers/specs/2026-12-21-session-dashboard-restore-design.md`

## Global Constraints

- Keep server validation and show the modal on an expired-session response.
- Preserve the existing retry/sign-in recovery screen for network or server verification errors.
- Do not weaken server-side authorization or remove session validation.
- Keep the dashboard visible but inactive behind the blocking modal.
- Do not dim the dashboard or add a background image to the expired-session backdrop.

## Review Focus

- A saved user with a session status of `checking` must see the dashboard immediately: test `getAdminViewState("checking", true) === "dashboard"`.
- An expired saved session must retain the dashboard behind the modal: test `getAdminViewState("expired", true) === "dashboard-expired"`.
- A missing saved user must not show the dashboard: test `getAdminViewState("signed-out", false) === "login"`.
- A server or network verification failure must remain a recovery state, not be mistaken for expiry: retain the existing 503 and network-error tests.
- The expired dialog must not dim or replace the dashboard: assert a transparent backdrop with no image, and render the dashboard inert while expired.

---

### Task 1: Restore dashboard while validating saved sessions

**Files:**
- Modify: `infratrack_admin/src/sessionValidation.js`
- Test: `infratrack_admin/src/sessionValidation.test.js`
- Modify: `infratrack_admin/src/App.jsx`
- Modify: `infratrack_admin/src/styles.css`
- Test: `infratrack_admin/src/sessionExpiredStyles.test.js`

**Interfaces:**
- Produces: `getAdminViewState(sessionStatus, hasCurrentUser)`, returning `verification-error`, `expired`, `login`, `dashboard`, or `dashboard-expired`.
- Consumes: Existing `validateAdminSession`, `clearAuthSession`, and `SessionExpiredDialog` callback behavior.

- [x] **Step 1: Write failing session-view and modal-style tests**

In `sessionValidation.test.js`, add tests that assert:

```js
getAdminViewState("checking", true) === "dashboard"
getAdminViewState("expired", true) === "dashboard-expired"
getAdminViewState("expired", false) === "expired"
getAdminViewState("error", true) === "verification-error"
getAdminViewState("signed-out", false) === "login"
```

In `sessionExpiredStyles.test.js`, replace the artwork test with assertions that the expired backdrop is transparent, has no background image or blur, and the dialog uses a compact width.

- [x] **Step 2: Run the focused tests and verify they fail**

Run from `infratrack_admin`:

```powershell
node --test src/sessionValidation.test.js src/sessionExpiredStyles.test.js
```

Expected: FAIL because the helper is not implemented and the old CSS still dims the background and uses the artwork.

- [x] **Step 3: Implement the view-state helper and update `App.jsx`**

Use the helper to remove the blocking render for `checking`. Keep the retry/sign-in error view. Render the saved user's dashboard during validation; for `dashboard-expired`, render the dashboard with `inert` and `aria-hidden`, pause its refresh/polling effect, and render `SessionExpiredDialog` as its sibling overlay. Keep the existing validation request and logout cleanup. Both the close control and sign-in button must invoke the same logout handler.

- [x] **Step 4: Restyle the expired dialog**

In `App.jsx`, make the dialog compact and centered with a close button, the title “Session expired,” short sign-in guidance, and a “Sign in” action. In `styles.css`, override the shared dimmed backdrop with a transparent backdrop that still blocks pointer input; retain the existing dashboard brightness and don't remove the background asset.

- [x] **Step 5: Run focused tests and build**

Run from `infratrack_admin`:

```powershell
node --test src/sessionValidation.test.js src/sessionExpiredStyles.test.js
npm run build
```

Expected: all selected tests pass and Vite completes a production build.

- [x] **Step 6: Run the admin test suite**

Run from `infratrack_admin`: `npm test`
Expected: all tests pass, including the existing validation error, token storage, and session expiry tests.
