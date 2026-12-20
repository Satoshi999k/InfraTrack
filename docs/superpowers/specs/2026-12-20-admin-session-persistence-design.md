# Admin Session Persistence Design

## Intent

Keep government staff signed in when they close and reopen the admin app, while limiting sessions to one day without activity.

## Goals and non-goals

- Restore the dashboard directly when a saved session is still valid.
- Keep “Remember me” meaningful: checked sessions persist across tabs/browser restarts; unchecked sessions remain tab-scoped.
- Expire admin web sessions after 24 hours without authenticated admin API activity, extending the deadline when activity occurs.
- Let the browser’s password manager save and autofill credentials through standard login-form semantics.
- Do not store passwords in InfraTrack-managed browser storage.
- Do not change mobile session behavior, role permissions, or login verification.

## Approaches

- **Chosen — checkbox-controlled persistence with a rolling 24-hour admin idle timeout.** Reuses the existing localStorage/sessionStorage split and server-side session tokens. It keeps active staff signed in while retaining the checkbox’s normal meaning.
- **Fixed 24-hour expiry.** Rejected because active users could be signed out after 24 hours even while using the app.
- **Persist passwords in app storage.** Rejected because storing raw passwords in localStorage/sessionStorage exposes credentials to script access; the browser password manager is the safer mechanism.

## Behavior and constraints

- Admin sessions start with a 24-hour expiry and are extended to 24 hours after each authenticated admin API request. Mobile sessions retain their existing eight-hour rolling expiry.
- A remembered token is restored and validated at app startup. A valid token opens the dashboard; an expired token returns the user to sign-in.
- The remembered email and checkbox preference remain available after session expiry or logout. The login form uses browser-recognized username/current-password autocomplete and field names; actual password saving/autofill remains controlled by browser settings and user consent.
- Authenticated API polling counts as activity, including any background refreshes while the admin app is open.
- Existing sessions can be renewed on their next authenticated request while their current token remains unexpired; expired tokens require sign-in again.

## Verification

Add focused regression tests for checked versus unchecked storage, preserving the checkbox preference after clearing a session, login-form password-manager semantics, and rolling admin expiry without changing mobile expiry. Run the admin test suite and the relevant server tests.
