# Barangay-to-LGU support request

## Intent

Let barangay staff flag an issue they cannot handle and notify LGU administrators, while keeping the report visible and active for both teams.

## Selected approach

Add a **Request LGU support** action to the issue detail modal for barangay staff. On the first request, record who requested support and when, then create an in-app notification for each `lgu` and `admin` account. The notification identifies the report and opens its details when selected. The action then displays **LGU notified** and cannot send duplicate requests.

The report status and assigned team remain unchanged. No email, push, automatic reassignment, or second request flow is included.

## Alternatives considered

- Send a notification without recording the request: simpler, but allows duplicates and leaves no durable handoff record.
- Track the request and notify LGU: selected because it prevents duplicate alerts and records who initiated the handoff.

## Constraints

- Only barangay staff may create a support request, and only for a report they can access.
- LGU administrators retain access to all reports and receive the linked in-app notification.
- A report can have at most one active LGU support request; repeated submissions do not create more notifications.
- Existing report status and assignment workflows are unchanged.

## Remaining implementation decisions

Use the existing notifications table and API patterns. Add nullable request timestamp/requestor fields to reports using the server's startup migration pattern. Surface the notification type in the admin notification list and refresh the report after a successful request.
