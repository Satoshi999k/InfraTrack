# Session dashboard restore design

## Intent

When an administrator reopens InfraTrack Admin with a saved login, show the dashboard immediately instead of blocking on the “Checking your session” screen. If the server confirms the session has expired, show a compact session-ended modal in the center of the dashboard, matching the provided reference without dimming the dashboard behind it.

## Goals and constraints

- Restore the saved dashboard while validating its token in the background.
- Keep server validation and show the modal on an expired-session response.
- Keep the dashboard visible but inactive behind the blocking modal.
- Make both the close control and sign-in action clear the saved session and return to login.
- Preserve the existing retry/sign-in recovery screen for network or server verification errors.
- Do not weaken server-side authorization or remove session validation.

## Approaches

- **Optimistic dashboard restore (chosen):** Render the saved dashboard immediately, validate in the background, and overlay the expired-session modal when validation fails with 401. This meets the requested reopen behavior while retaining server-side expiry enforcement.
- **Keep the blocking startup screen:** Continue hiding the dashboard until validation finishes, changing only the modal styling. This does not meet the request to open directly to the dashboard.
- **Skip server validation:** Trust the saved token without checking it. This risks leaving expired sessions looking active and would break the required expiry modal.

## Implementation calls

- Keep the existing server validation request and handle only an expired response as an expired session; transient verification errors retain the retry/sign-in recovery screen.
- Match the reference with a compact centered dialog and a transparent, non-dimming backdrop; the dashboard must not remain interactive or continue its polling while the modal is open.
- Close and sign-in actions both clear local session data and return to login, so dismissing the modal cannot restore access to an expired session.
