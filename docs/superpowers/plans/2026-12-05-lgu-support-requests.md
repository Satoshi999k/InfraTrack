# Barangay-to-LGU Support Requests Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Let barangay staff request LGU support for an issue once, notify LGU administrators, and retain the request history without changing the report workflow.

**Architecture:** Add an authenticated support-request endpoint backed by nullable request metadata on reports. Claim the request with an atomic conditional update inside a transaction, and create linked in-app notifications in that transaction. Pass the logged-in user and request handler to the issue modal, and include the new notification type in the existing application-alert flow.

**Tech Stack:** Node.js, Express, MySQL (`mysql2`), React 19, Vite, Node.js built-in test runner.

**Spec:** `docs/superpowers/specs/2026-12-05-barangay-lgu-handoff-design.md`

## Global Constraints

- Only barangay staff may create a support request, and only for a report they can access.
- LGU administrators retain access to all reports and receive the linked in-app notification.
- A report can have at most one active LGU support request; repeated submissions do not create more notifications.
- Existing report status and assignment workflows are unchanged.

## Review Focus

- A resident, LGU administrator, or out-of-scope barangay staff member tries to request help; reject the request without writes. Test the endpoint's role and report-scope guards in Task 1.
- Two submissions target the same report, including concurrent submissions; persist one request and emit one set of notifications. Test repeat submissions and the atomic `... IS NULL` claim in Task 1.
- Notification insertion fails after the request begins; roll back the request metadata so a retry can succeed. Test rollback in Task 1.
- A report already has a request when opened; show **LGU notified** and do not offer another request. Test the modal's existing-request state in Task 2.
- The new alert is selected from the notification list; open its linked issue without changing status or assignment. Test notification inclusion and linking in Task 2.

---

### Task 1: Persist and notify an LGU support request

**Files:**
- Create: `infratrack_admin/lguSupportRequest.js`
- Create: `infratrack_admin/lguSupportRequest.test.js`
- Modify: `infratrack_admin/server.js`
- Modify: `infratrack_admin/automation.test.js`

**Interfaces:**
- Produces `createLguSupportRequest({ pool, reportId, requesterId, notify })`, which returns `{ alreadyRequested, requestedAt, requestedBy }`. `notify(connection, report)` runs only for the first successful request and inside the database transaction.
- Exposes `POST /api/issues/:id/lgu-support-request`, returning HTTP 200 with `{ supportRequest: { requestedAt, requestedBy }, alreadyRequested }` for both first and repeated requests.
- The server notification callback inserts `lgu_support_request` notifications linked to the internal report ID for every `lgu` and `admin` account, using `channel = 'in_app'` and no push delivery.

- [ ] **Step 1: Add failing service tests** in `lguSupportRequest.test.js` for first request, repeated request, and notification failure. Assert the first call records requester/time and invokes `notify` once; a repeated call returns the original metadata and does not notify again; a notification error rolls back the transaction. Assert status and assigned team are unchanged.
- [ ] **Step 2: Run the focused tests and verify they fail** because `createLguSupportRequest` is not implemented.

  Run from `infratrack_admin\`: `npm test -- --test-name-pattern="LGU support request"`

- [ ] **Step 3: Implement `createLguSupportRequest`** in `lguSupportRequest.js`. Use a transaction and an update guarded by `lgu_support_requested_at IS NULL`; only the caller that updates a row may notify. Roll back on errors and release the connection in all cases.
- [ ] **Step 4: Add failing endpoint contract tests** in `automation.test.js`. Assert the route accepts only `barangay_staff`, enforces `getReportScope(req.auth).allows(report)`, calls the service with `req.auth.id`, targets only `lgu`/`admin` accounts, inserts in-app notifications, and does not update report status or assignment.
- [ ] **Step 5: Run the focused tests and verify the endpoint contract test fails** because the route is not implemented.

  Run from `infratrack_admin\`: `npm test -- --test-name-pattern="LGU support request"`

- [ ] **Step 6: Add nullable `lgu_support_requested_at` and `lgu_support_requested_by` report columns** using the existing startup `ALTER TABLE ... ADD COLUMN IF NOT EXISTS` migration pattern. Add the POST route and insert notification rows using the transaction connection so notification failures roll back the request. Include the report title and public ID in the notification text, and return the service result as the documented response.
- [ ] **Step 7: Run the focused service and endpoint tests** and verify first-request, repeat, rollback, authorization, scope, notification-recipient, and unchanged-workflow assertions pass.

  Run from `infratrack_admin\`: `npm test -- --test-name-pattern="LGU support request"`

### Task 2: Add the staff action and surface LGU alerts

**Files:**
- Modify: `infratrack_admin/src/App.jsx`
- Modify: `infratrack_admin/src/components/Modals.jsx`
- Modify: `infratrack_admin/automation.test.js`

**Interfaces:**
- Consumes the endpoint and response defined in Task 1.
- `Modal` receives the authenticated `user` and an `onRequestLguSupport` callback. `IssueModal` uses those to show the action only to barangay staff and to reflect persisted or newly created request metadata.
- Application notifications recognize `lgu_support_request`; the existing linked-report click behavior opens the report details.

- [ ] **Step 1: Add failing UI contract tests** in `automation.test.js` for the barangay-only **Request LGU support** action, the **LGU notified** state for existing requests, surfaced request errors, and inclusion of the notification type in the existing linked-issue flow.
- [ ] **Step 2: Run the focused tests and verify they fail** because the modal action and notification type are not wired.

  Run from `infratrack_admin\`: `npm test -- --test-name-pattern="LGU support"`

- [ ] **Step 3: Wire the request callback in `App.jsx`** to POST the selected report ID to `/issues/:id/lgu-support-request`, parse and surface API errors, and return the support request to the modal.
- [ ] **Step 4: Update `Modal` and `IssueModal` in `Modals.jsx`** to pass through the user and callback, show the action only for `barangay_staff`, disable it while submitting, show **LGU notified** when request metadata exists or the request succeeds, and display failures without marking the request successful.
- [ ] **Step 5: Add `lgu_support_request` to the application-alert filter** in `App.jsx`; retain the existing report-ID lookup and issue-modal opening behavior.
- [ ] **Step 6: Run focused tests and the production build**; verify the UI contract tests pass and Vite completes successfully.

  Run from `infratrack_admin\`: `npm test -- --test-name-pattern="LGU support"` and `npm run build`
