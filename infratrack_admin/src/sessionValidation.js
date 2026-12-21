import { apiFetch } from "./api.js";

export function getInitialAuthStatus({ token, user }) {
  return token && user ? "checking" : "signed-out";
}

export function getAdminViewState(sessionStatus, hasCurrentUser) {
  if (sessionStatus === "error") return "verification-error";
  if (sessionStatus === "expired") {
    return hasCurrentUser ? "dashboard-expired" : "expired";
  }
  return hasCurrentUser ? "dashboard" : "login";
}

export function shouldRevokeAdminSession(status) {
  return status === "active" || status === "valid";
}

export async function validateAdminSession(apiRequest = apiFetch) {
  const response = await apiRequest("/auth/session", { cache: "no-store" });

  if (response.status === 401) return "expired";
  if (!response.ok) {
    throw new Error(
      `Session verification failed with status ${response.status}`,
    );
  }

  return "valid";
}
