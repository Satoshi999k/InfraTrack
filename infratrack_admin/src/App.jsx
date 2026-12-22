import { useEffect, useMemo, useRef, useState } from "react";
import "leaflet/dist/leaflet.css";
import {
  Activity,
  AlertTriangle,
  BarChart3,
  Bell,
  Camera,
  CalendarDays,
  CheckCircle2,
  ChevronLeft,
  ChevronDown,
  ChevronRight,
  ClipboardList,
  CircleAlert,
  FileText,
  Flag,
  HelpCircle,
  LayoutDashboard,
  LogOut,
  Map as MapIcon,
  MapPin,
  Menu,
  Megaphone,
  Monitor,
  Moon,
  Palette,
  Search,
  Settings,
  Star,
  ScrollText,
  Sun,
  ShieldAlert,
  TriangleAlert,
  Layers3,
  X,
  UserRoundX,
  UserRound,
  Users,
  Wrench,
} from "lucide-react";

import { Modal } from "./components/Modals";
import IssueQueuePage from "./pages/IssueQueuePage";
import MapPage, { LeafletInfrastructureMap } from "./pages/MapPage";
import { BrandMark } from "./components/BrandMark";
import UsersPage from "./pages/UsersPage";
import AdvisoryPage from "./pages/AdvisoryPage";
import CommentReportsPage from "./pages/CommentReportsPage";
import SettingsPage from "./pages/SettingsPage";
import Login from "./Login";
import { API_BASE, apiFetch, SESSION_EXPIRED_EVENT } from "./api";
import { countIssueQueueStatuses } from "./issueQueue";
import {
  clearAuthSession,
  getStoredAuthSession,
  updateStoredAuthUser,
} from "./authSession";
import {
  getAdminViewState,
  getInitialAuthStatus,
  shouldRevokeAdminSession,
  validateAdminSession,
} from "./sessionValidation.js";
import { canAccessAdminPage, getNavigationGroups } from "./roleNavigation";
import { startVisiblePolling } from "./visiblePolling";
import {
  initializeAppearance,
  readAppearance,
  saveAppearance,
} from "./appearance";
import { getDashboardSummary } from "../dashboardSummary.js";
import {
  formatAnalyticsTrendLabel,
  getAnalyticsCategoryRows,
} from "./analyticsDisplay.js";
import { getSidebarToggle } from "./sidebarToggle.js";
import {
  getNewestResidentId,
  getResidentBadgeCursor,
  getVisibleNewResidentCount,
  saveResidentBadgeCursor,
} from "./newResidentBadge.js";
import {
  getCommentReportReasonLabel,
  getCommentReportReviewTarget,
} from "../advisoryCommentModeration.js";

const navIcons = {
  overview: LayoutDashboard,
  queue: ClipboardList,
  map: MapIcon,
  analytics: BarChart3,
  users: Users,
  announce: Megaphone,
  published: FileText,
  logs: ScrollText,
  "comment-moderation": Flag,
};

function Icon({ icon: IconComponent, size = 18 }) {
  return (
    <IconComponent
      size={size}
      strokeWidth={IconComponent === Megaphone ? 2.4 : 2}
    />
  );
}

export default function App() {
  useEffect(() => initializeAppearance(), []);

  const [storedSession] = useState(getStoredAuthSession);
  const [sessionStatus, setSessionStatus] = useState(() =>
    getInitialAuthStatus(storedSession),
  );
  const [sessionCheckError, setSessionCheckError] = useState("");
  const [sessionCheckAttempt, setSessionCheckAttempt] = useState(0);
  const [currentUser, setCurrentUser] = useState(() => {
    return getInitialAuthStatus(storedSession) === "checking"
      ? storedSession.user
      : null;
  });

  useEffect(() => {
    const handleSessionExpired = () => setSessionStatus("expired");
    window.addEventListener(SESSION_EXPIRED_EVENT, handleSessionExpired);
    return () =>
      window.removeEventListener(SESSION_EXPIRED_EVENT, handleSessionExpired);
  }, []);

  useEffect(() => {
    if (sessionStatus !== "checking") return undefined;
    let active = true;

    validateAdminSession()
      .then((status) => {
        if (!active) return;
        setSessionCheckError("");
        setSessionStatus(status);
      })
      .catch((error) => {
        if (!active) return;
        console.error("Unable to verify saved admin session:", error);
        setSessionCheckError(
          "We couldn't verify your saved session. Check your connection and try again.",
        );
        setSessionStatus("error");
      });

    return () => {
      active = false;
    };
  }, [sessionCheckAttempt, sessionStatus]);

  const handleLogin = (user) => {
    setSessionStatus("active");
    setCurrentUser(user);
  };

  const handleLogout = () => {
    if (shouldRevokeAdminSession(sessionStatus)) {
      apiFetch("/auth/logout", { method: "POST" }).catch(() => {});
    }
    clearAuthSession();
    setSessionStatus("signed-out");
    setSessionCheckError("");
    setCurrentUser(null);
  };

  const handleSessionCheckRetry = () => {
    setSessionCheckError("");
    setSessionStatus("checking");
    setSessionCheckAttempt((attempt) => attempt + 1);
  };

  const handleUserUpdated = (user) => {
    updateStoredAuthUser(user);
    setCurrentUser(user);
  };

  const viewState = getAdminViewState(sessionStatus, Boolean(currentUser));
  if (viewState === "verification-error") {
    return (
      <SessionCheckScreen
        error={sessionCheckError}
        onRetry={handleSessionCheckRetry}
        onSignIn={handleLogout}
      />
    );
  }

  if (viewState === "expired") {
    return <SessionExpiredDialog onConfirm={handleLogout} />;
  }

  if (viewState === "login") {
    return <Login onLogin={handleLogin} />;
  }

  return (
    <>
      <Dashboard
        user={currentUser}
        onLogout={handleLogout}
        onUserUpdated={handleUserUpdated}
        sessionExpired={viewState === "dashboard-expired"}
      />
      {viewState === "dashboard-expired" && (
        <SessionExpiredDialog onConfirm={handleLogout} />
      )}
    </>
  );
}

function SessionCheckScreen({ error, onRetry, onSignIn }) {
  return (
    <main className="session-bootstrap-screen">
      <section className="session-bootstrap-card" role="alert">
        <h1>Couldn't verify your session</h1>
        <p>{error}</p>
        <button
          className="primary-button session-bootstrap-action"
          type="button"
          onClick={onRetry}
        >
          Try again
        </button>
        <button
          className="secondary-button session-bootstrap-sign-in"
          type="button"
          onClick={onSignIn}
        >
          Sign in instead
        </button>
      </section>
    </main>
  );
}

function SessionExpiredDialog({ onConfirm }) {
  return (
    <div className="modal-backdrop session-expired-backdrop">
      <section
        className="session-expired-dialog"
        role="alertdialog"
        aria-modal="true"
        aria-labelledby="session-expired-title"
        aria-describedby="session-expired-description"
      >
        <button
          className="session-expired-close"
          type="button"
          aria-label="Close and sign in again"
          onClick={onConfirm}
        >
          <X size={15} aria-hidden="true" />
        </button>
        <h2 id="session-expired-title">Session expired</h2>
        <p id="session-expired-description">
          Your session has expired. Sign in to return to your work.
        </p>
        <button
          className="primary-button session-expired-confirm"
          type="button"
          onClick={onConfirm}
          autoFocus
        >
          Sign in
        </button>
      </section>
    </div>
  );
}

function getAdminBadge(userName, role) {
  if (role === "admin" || role === "administrator") return "AD";
  if (role === "barangay_staff") return "LG";

  const words = (userName || "Operations Team")
    .trim()
    .split(/\s+/)
    .filter(Boolean);
  if (words.length === 0) return "AD";
  if (words.length === 1) return words[0].slice(0, 2).toUpperCase();

  return words
    .slice(0, 2)
    .map((word) => word[0])
    .join("")
    .toUpperCase();
}

async function fetchUserReports(residentId) {
  const response = await apiFetch(`/users/${residentId}/reports`);
  const data = await response.json();
  if (!response.ok) {
    throw new Error(data.error || "Could not load recent reports.");
  }
  return data.reports ?? [];
}

async function fetchUserActivity(residentId) {
  const response = await apiFetch(`/users/${residentId}/activity`);
  const data = await response.json();
  if (!response.ok) {
    throw new Error(data.error || "Could not load resident activity.");
  }
  return data.activity ?? [];
}

async function fetchCommentReports() {
  const response = await apiFetch("/advisory-comment-reports");
  const data = await response.json();
  if (!response.ok) {
    throw new Error(data.error || "Could not load comment reports.");
  }
  return data.reports ?? [];
}

function Dashboard({ user, onLogout, onUserUpdated, sessionExpired }) {
  const userName = user.name || "Operations Team";
  const isBarangayStaff = user.role === "barangay_staff";
  const navGroups = getNavigationGroups(user.role);
  const adminBadge = getAdminBadge(userName, user.role);
  const [page, setPage] = useState("overview");
  const [drawer, setDrawer] = useState(false);
  const [sidebarCollapsed, setSidebarCollapsed] = useState(false);
  const [query, setQuery] = useState("");
  const [modal, setModal] = useState(null);
  const [issues, setIssues] = useState([]);
  const [advisoryActivity, setAdvisoryActivity] = useState([]);
  const [commentReports, setCommentReports] = useState([]);
  const [commentReportsLoading, setCommentReportsLoading] = useState(true);
  const [commentReportsError, setCommentReportsError] = useState("");
  const [applicationNotifications, setApplicationNotifications] = useState([]);
  const [users, setUsers] = useState([]);
  const [residentsLoaded, setResidentsLoaded] = useState(false);
  const [lastSeenResidentId, setLastSeenResidentId] = useState(() =>
    getResidentBadgeCursor(localStorage, user.id),
  );
  const [teams, setTeams] = useState([]);
  const [overviewData, setOverviewData] = useState(null);
  const [isLoading, setIsLoading] = useState(true);
  const [apiError, setApiError] = useState("");
  const [toast, setToast] = useState(null);
  const [notificationsOpen, setNotificationsOpen] = useState(false);
  const [profileOpen, setProfileOpen] = useState(false);
  const [appearance, setAppearance] = useState(readAppearance);
  const [photoUploading, setPhotoUploading] = useState(false);
  const [profileMenuError, setProfileMenuError] = useState("");
  const [readNotificationIds, setReadNotificationIds] = useState(() => {
    try {
      return JSON.parse(
        localStorage.getItem("infratrack.readNotifications") || "[]",
      );
    } catch {
      return [];
    }
  });
  const notificationRef = useRef(null);
  const profileMenuRef = useRef(null);
  const profilePhotoInputRef = useRef(null);
  const toastSequence = useRef(0);
  const showToast = (message, tone = "success") =>
    setToast({ id: ++toastSequence.current, message, tone });

  useEffect(() => {
    if (sessionExpired) return undefined;
    let active = true;

    const refreshDashboard = async () => {
      try {
        const scope = `?userId=${encodeURIComponent(user.id)}`;
        const [userResponse, teamResponse, activityResponse] = await Promise.all([
          apiFetch(`/users${scope}`),
          apiFetch("/teams"),
          apiFetch("/advisory-activity"),
        ]);
        if (!userResponse.ok || !teamResponse.ok || !activityResponse.ok) {
          throw new Error(
            `API request failed (${userResponse.status}/${teamResponse.status}/${activityResponse.status})`,
          );
        }
        const [userData, teamData, activityData] = await Promise.all([
          userResponse.json(),
          teamResponse.json(),
          activityResponse.json(),
        ]);
        const overviewResponse = await apiFetch(`/overview${scope}`);
        if (!overviewResponse.ok)
          throw new Error(`API request failed (${overviewResponse.status})`);
        const overviewData = await overviewResponse.json();
        if (active) {
          setUsers(userData.users ?? []);
          setResidentsLoaded(true);
          setTeams(teamData.teams ?? []);
          setAdvisoryActivity(activityData.activity ?? []);
          setOverviewData(overviewData);
          setApiError("");
        }
      } catch (error) {
        if (active) {
          setApiError(
            error instanceof Error
              ? error.message
              : "Could not connect to the API",
          );
        }
      } finally {
        if (active) setIsLoading(false);
      }
    };

    const refreshIssues = async () => {
      try {
        const response = await apiFetch(
          `/issues?userId=${encodeURIComponent(user.id)}`,
        );
        if (!response.ok) {
          throw new Error(`Issue refresh failed (${response.status})`);
        }
        const data = await response.json();
        if (active) setIssues(data.issues ?? []);
      } catch (error) {
        if (active) {
          setApiError(
            error instanceof Error
              ? error.message
              : "Could not refresh the issue queue",
          );
        }
      }
    };

    const refreshApplicationNotifications = async () => {
      try {
        const response = await apiFetch("/mobile/notifications");
        if (!response.ok) {
          throw new Error(
            `Notification refresh failed (${response.status})`,
          );
        }
        const data = await response.json();
        if (active) {
          setApplicationNotifications(data.notifications ?? []);
        }
      } catch (error) {
        if (active) {
          setApiError(
            error instanceof Error
              ? error.message
              : "Could not refresh application notifications",
          );
        }
      }
    };

    const refreshCommentReports = async () => {
      try {
        const reports = await fetchCommentReports();
        if (active) {
          setCommentReports(reports);
          setCommentReportsError("");
        }
      } catch (error) {
        if (active) {
          setCommentReportsError(
            error instanceof Error
              ? error.message
              : "Could not load comment reports",
          );
        }
      } finally {
        if (active) setCommentReportsLoading(false);
      }
    };

    const stopPolling = startVisiblePolling(refreshDashboard, {
      documentRef: document,
      intervalMs: 30_000,
    });
    const stopIssuePolling = startVisiblePolling(refreshIssues, {
      documentRef: document,
      intervalMs: 5_000,
    });
    const stopNotificationPolling = startVisiblePolling(
      refreshApplicationNotifications,
      {
        documentRef: document,
        intervalMs: 15_000,
      },
    );
    const stopCommentReportPolling = startVisiblePolling(
      refreshCommentReports,
      {
        documentRef: document,
        intervalMs: 15_000,
      },
    );
    return () => {
      active = false;
      stopPolling();
      stopIssuePolling();
      stopNotificationPolling();
      stopCommentReportPolling();
    };
  }, [isBarangayStaff, sessionExpired, user.id]);

  useEffect(() => {
    if (!residentsLoaded) return;

    const newestResidentId = getNewestResidentId(users);
    if (
      lastSeenResidentId === null ||
      (page === "users" && newestResidentId > lastSeenResidentId)
    ) {
      const cursor = saveResidentBadgeCursor(
        localStorage,
        user.id,
        newestResidentId,
      );
      setLastSeenResidentId(cursor);
    }
  }, [lastSeenResidentId, page, residentsLoaded, user.id, users]);

  useEffect(() => {
    if (!toast) return undefined;
    const timeoutId = window.setTimeout(() => setToast(null), 3000);
    return () => window.clearTimeout(timeoutId);
  }, [toast?.id]);

  const pageMeta = {
    overview: [
      isBarangayStaff ? user.barangay : "Local Government Unit",
      "Overview",
    ],
    queue: [isBarangayStaff ? user.barangay : "Operations", "Issue Queue"],
    map: [isBarangayStaff ? user.barangay : "Operations", "Infrastructure Map"],
    analytics: [
      isBarangayStaff ? user.barangay : "Operations",
      "Analytics & Reports",
    ],
    users: [
      isBarangayStaff ? user.barangay || "Barangay" : "Administration",
      isBarangayStaff ? "Residents" : "User Management",
    ],
    announce: [
      isBarangayStaff ? user.barangay : "Administration",
      "Public Advisory",
    ],
    published: [
      isBarangayStaff ? user.barangay : "Administration",
      "Published Advisories",
    ],
    "comment-moderation": [
      isBarangayStaff ? user.barangay : "Administration",
      "Comment Reports",
    ],
    settings: [
      isBarangayStaff ? "Account" : "Administration",
      isBarangayStaff ? "Account settings" : "Settings",
    ],
    logs: [isBarangayStaff ? user.barangay : "Administration", "Activity Logs"],
  };

  const filteredIssues = useMemo(
    () =>
      issues.filter((issue) =>
        `${issue.title ?? ""} ${issue.location ?? ""} ${issue.id ?? ""} ${issue.public_id ?? ""}`
          .toLowerCase()
          .includes(query.trim().toLowerCase()),
      ),
    [issues, query],
  );
  const pendingIssueCount = useMemo(
    () => countIssueQueueStatuses(issues).pending,
    [issues],
  );
  const newResidentCount = getVisibleNewResidentCount(
    users,
    lastSeenResidentId,
    page === "users",
  );

  const notifications = useMemo(() => {
    const alertNotifications = applicationNotifications
      .filter((notification) =>
        [
          "new_report",
          "duplicate_issue",
          "priority_escalation",
          "lgu_support_request",
        ].includes(notification.type),
      )
      .map((notification) => ({
        ...notification,
        activity_type: "application",
        notification_id: `application:${notification.id}`,
        database_notification_id: notification.id,
        notification_title: notification.title,
        notification_message: notification.message,
      }));
    const alertReportIds = new Set(
      alertNotifications
        .map((notification) => Number(notification.report_id))
        .filter(Number.isSafeInteger),
    );

    return [
      ...issues
        .filter((issue) => !alertReportIds.has(Number(issue.id)))
        .map((issue) => ({
          ...issue,
          activity_type: "issue",
          notification_id: issue.public_id,
          notification_title: issue.title,
          notification_message: `${issue.status} · ${issue.location}`,
        })),
      ...alertNotifications,
      ...advisoryActivity.map((activity) => ({
        ...activity,
        notification_id: activity.id,
        notification_title:
          activity.activity_type === "comment"
            ? `${activity.actor_name} commented`
            : `${activity.actor_name} liked an advisory`,
        notification_message:
          activity.activity_type === "comment"
            ? `${activity.advisory_title} · ${activity.body}`
            : activity.advisory_title,
      })),
      ...commentReports.slice(0, 4).map((report) => ({
        ...report,
        activity_type: "comment-report",
        notification_id: `comment-report:${report.id}`,
        notification_title: "Reported comment",
        notification_message: `${getCommentReportReasonLabel(report.reason)} · ${report.advisory_title}`,
      })),
    ]
      .sort(
        (a, b) =>
          new Date(b.created_at).getTime() - new Date(a.created_at).getTime(),
      )
      .slice(0, 8);
  }, [advisoryActivity, applicationNotifications, commentReports, issues]);
  const unreadNotificationCount = notifications.filter(
    (notification) =>
      !notification.read_at &&
      !readNotificationIds.includes(notification.notification_id),
  ).length;

  useEffect(() => {
    const closeNotifications = (event) => {
      if (
        notificationRef.current &&
        !notificationRef.current.contains(event.target)
      ) {
        setNotificationsOpen(false);
      }
    };
    document.addEventListener("mousedown", closeNotifications);
    return () => document.removeEventListener("mousedown", closeNotifications);
  }, []);

  useEffect(() => {
    const closeProfileMenu = (event) => {
      if (
        profileMenuRef.current &&
        !profileMenuRef.current.contains(event.target)
      ) {
        setProfileOpen(false);
      }
    };
    const closeOnEscape = (event) => {
      if (event.key === "Escape") setProfileOpen(false);
    };
    document.addEventListener("mousedown", closeProfileMenu);
    document.addEventListener("keydown", closeOnEscape);
    return () => {
      document.removeEventListener("mousedown", closeProfileMenu);
      document.removeEventListener("keydown", closeOnEscape);
    };
  }, []);

  const markNotificationsRead = async () => {
    const ids = notifications.map(
      (notification) => notification.notification_id,
    );
    const persistedNotifications = notifications.filter(
      (notification) => notification.database_notification_id,
    );
    try {
      const responses = await Promise.all(
        persistedNotifications.map((notification) =>
          apiFetch(
            `/mobile/notifications/${notification.database_notification_id}/read`,
            { method: "PATCH" },
          ),
        ),
      );
      const failedResponse = responses.find((response) => !response.ok);
      if (failedResponse) {
        throw new Error(
          `Could not mark notifications as read (${failedResponse.status})`,
        );
      }
      const readAt = new Date().toISOString();
      setApplicationNotifications((current) =>
        current.map((notification) =>
          persistedNotifications.some(
            (item) =>
              Number(item.database_notification_id) === Number(notification.id),
          )
            ? { ...notification, read_at: readAt }
            : notification,
        ),
      );
    } catch (error) {
      setApiError(
        error instanceof Error
          ? error.message
          : "Could not mark notifications as read",
      );
      return;
    }
    setReadNotificationIds((current) => {
      const next = [...new Set([...current, ...ids])];
      localStorage.setItem(
        "infratrack.readNotifications",
        JSON.stringify(next),
      );
      return next;
    });
  };

  const markNotificationRead = async (notification) => {
    if (notification.database_notification_id && !notification.read_at) {
      try {
        const response = await apiFetch(
          `/mobile/notifications/${notification.database_notification_id}/read`,
          { method: "PATCH" },
        );
        if (!response.ok) {
          throw new Error(
            `Could not mark notification as read (${response.status})`,
          );
        }
        setApplicationNotifications((current) =>
          current.map((item) =>
            Number(item.id) ===
            Number(notification.database_notification_id)
              ? { ...item, read_at: new Date().toISOString() }
              : item,
          ),
        );
      } catch (error) {
        setApiError(
          error instanceof Error
            ? error.message
            : "Could not mark notification as read",
        );
        return;
      }
    }
    const notificationId = notification.notification_id;
    setReadNotificationIds((current) => {
      if (current.includes(notificationId)) return current;
      const next = [...current, notificationId];
      localStorage.setItem(
        "infratrack.readNotifications",
        JSON.stringify(next),
      );
      return next;
    });
  };

  const navigate = (next) => {
    if (!canAccessAdminPage(user.role, next)) return;
    if (next === "users") {
      setLastSeenResidentId(
        saveResidentBadgeCursor(
          localStorage,
          user.id,
          getNewestResidentId(users),
        ),
      );
    }
    setPage(next);
    setDrawer(false);
  };

  const openResidentProfile = (residentId) => {
    const resident = users.find(
      (item) => Number(item.id) === Number(residentId),
    );
    if (!resident) {
      showToast(
        "This resident profile is not available in your access area.",
        "error",
      );
      return;
    }
    setModal({ type: "user", user: resident, presentation: "drawer" });
  };

  const moderateCommentReport = async (reportId, action) => {
    const response = await apiFetch(
      `/advisory-comment-reports/${encodeURIComponent(reportId)}`,
      {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ action }),
      },
    );
    const result = await response.json();
    if (!response.ok) {
      throw new Error(result.error || "Could not update the comment report.");
    }

    try {
      setCommentReports(await fetchCommentReports());
      setCommentReportsError("");
    } catch (error) {
      setCommentReportsError(
        error instanceof Error
          ? error.message
          : "The action was saved, but reports could not be refreshed.",
      );
    }

    showToast(
      action === "remove"
        ? "Comment removed for violating community guidelines."
        : "Comment report dismissed.",
    );
  };

  const handleSearch = (event) => {
    const nextQuery = event.target.value;
    setQuery(nextQuery);
    if (nextQuery.trim() && page !== "queue") {
      setPage("queue");
    }
  };

  const handleLogout = () => {
    setDrawer(false);
    onLogout();
  };

  const openSettings = (focusAppearance = false) => {
    navigate("settings");
    setProfileOpen(false);
    if (focusAppearance) {
      window.setTimeout(() => {
        document.getElementById("appearance-title")?.scrollIntoView({
          behavior: "smooth",
          block: "start",
        });
      }, 0);
    }
  };

  const updateProfileTheme = (theme, transitionOrigin) => {
    const next = saveAppearance(
      { ...appearance, theme },
      undefined,
      undefined,
      window.matchMedia("(prefers-color-scheme: dark)").matches,
      true,
      transitionOrigin,
    );
    setAppearance(next);
  };

  const uploadProfilePhoto = async (event) => {
    const file = event.target.files?.[0];
    event.target.value = "";
    if (!file) return;

    if (!["image/jpeg", "image/png", "image/webp"].includes(file.type)) {
      setProfileMenuError("Choose a JPG, PNG, or WebP profile photo.");
      return;
    }
    if (file.size > 8 * 1024 * 1024) {
      setProfileMenuError("Profile photos must be 8 MB or smaller.");
      return;
    }

    setPhotoUploading(true);
    setProfileMenuError("");
    try {
      const body = new FormData();
      body.append("photo", file);
      const response = await apiFetch("/mobile/profile/photo", {
        method: "POST",
        body,
      });
      const data = await response.json();
      if (!response.ok) {
        throw new Error(data.error || "Could not save the profile photo.");
      }
      onUserUpdated(data.user);
    } catch (error) {
      setProfileMenuError(error.message || "Could not save the profile photo.");
    } finally {
      setPhotoUploading(false);
    }
  };

  return (
    <div
      className={`app-shell ${sidebarCollapsed ? "sidebar-collapsed" : ""}`}
      inert={sessionExpired}
      aria-hidden={sessionExpired}
    >
      <aside className={`sidebar ${drawer ? "open" : ""}`}>
        <div className="sidebar-heading">
          <div className="brand">
            <div className="brand-mark">
              <BrandMark className="brand-mark-icon" />
            </div>
            <div className="brand-copy">
              <strong className="brand-wordmark">
                <span>Infra</span>
                <span className="brand-wordmark-accent">Track</span>
              </strong>
              <small>
                {isBarangayStaff
                  ? `${user.barangay || "Barangay"} Staff Portal`
                  : "Admin Portal · Mati"}
              </small>
            </div>
          </div>
          <button
            type="button"
            className="sidebar-toggle"
            aria-label={getSidebarToggle(sidebarCollapsed).label}
            aria-expanded={!sidebarCollapsed}
            onClick={() =>
              setSidebarCollapsed(
                getSidebarToggle(sidebarCollapsed).nextCollapsed,
              )
            }
          >
            <Icon
              icon={sidebarCollapsed ? ChevronRight : ChevronLeft}
              size={16}
            />
          </button>
        </div>

        {navGroups.map((group) => (
          <div className="nav-group" key={group.label}>
            <span className="nav-label">{group.label}</span>
            {group.items.map(([id, label]) => (
              <button
                className={`nav-link ${page === id ? "active" : ""}`}
                data-tour-target={`nav-${id}`}
                key={id}
                title={sidebarCollapsed ? label : undefined}
                aria-label={
                  id === "comment-moderation" && commentReports.length > 0
                    ? `${label}, ${commentReports.length} open comment reports`
                    : id === "users" && newResidentCount > 0
                    ? `${label}, ${newResidentCount} new resident sign-ups`
                    : sidebarCollapsed
                      ? id === "queue" && pendingIssueCount > 0
                        ? `${label}, ${pendingIssueCount} pending reports`
                        : label
                      : undefined
                }
                onClick={() => navigate(id)}
              >
                <Icon icon={navIcons[id]} />
                <span>{label}</span>
                {id === "comment-moderation" && commentReports.length > 0 && (
                  <b>{commentReports.length}</b>
                )}
                {id === "queue" && <b>{pendingIssueCount}</b>}
                {id === "users" && newResidentCount > 0 && (
                  <b>{newResidentCount}</b>
                )}
              </button>
            ))}
          </div>
        ))}

        <div className="sidebar-spacer" />
        <button
          className="nav-link"
          type="button"
          title={
            sidebarCollapsed
              ? isBarangayStaff
                ? "Account settings"
                : "Settings"
              : undefined
          }
          aria-label={
            sidebarCollapsed
              ? isBarangayStaff
                ? "Account settings"
                : "Settings"
              : undefined
          }
          onClick={() => navigate("settings")}
        >
          <Icon icon={Settings} />
          <span>{isBarangayStaff ? "Account settings" : "Settings"}</span>
        </button>
        <button
          className="nav-link"
          type="button"
          title={sidebarCollapsed ? "Log out" : undefined}
          aria-label={sidebarCollapsed ? "Log out" : undefined}
          onClick={handleLogout}
        >
          <Icon icon={LogOut} />
          <span>Log out</span>
        </button>
      </aside>

      {drawer && (
        <button
          className="scrim"
          aria-label="Close menu"
          onClick={() => setDrawer(false)}
        />
      )}

      <main className="main-content">
        <header className="topbar">
          <button
            className="icon-button menu-button"
            onClick={() => setDrawer(true)}
          >
            <Icon icon={Menu} />
          </button>
          <div>
            <div className="eyebrow">{pageMeta[page][0]}</div>
            <h1>{pageMeta[page][1]}</h1>
          </div>
          <label className="search">
            <Icon icon={Search} size={17} />
            <input
              value={query}
              onChange={handleSearch}
              placeholder="Search infrastructure ID, street, or barangay…"
            />
          </label>
          <div className="top-actions">
            <button
              data-tour-target="walkin-report"
              className="primary-button"
              onClick={() =>
                setModal({
                  type: "walkin",
                })
              }
            >
              <Icon icon={Flag} size={17} /> Log walk-in report
            </button>
            <div
              className="notification-menu"
              data-tour-target="notifications"
              ref={notificationRef}
            >
              <button
                className={`icon-button notification ${notificationsOpen ? "active" : ""}`}
                type="button"
                aria-label={`Notifications${unreadNotificationCount ? `, ${unreadNotificationCount} unread` : ""}`}
                aria-expanded={notificationsOpen}
                onClick={() => setNotificationsOpen((open) => !open)}
              >
                <Icon icon={Bell} />
                {unreadNotificationCount > 0 && <i />}
              </button>
              {notificationsOpen && (
                <div
                  className="notification-dropdown"
                  role="dialog"
                  aria-label="Notifications"
                >
                  <div className="notification-heading">
                    <div>
                      <strong>Notifications</strong>
                      <span>
                        {unreadNotificationCount
                          ? `${unreadNotificationCount} unread`
                          : "All caught up"}
                      </span>
                    </div>
                    {unreadNotificationCount > 0 && (
                      <button type="button" onClick={markNotificationsRead}>
                        Mark all read
                      </button>
                    )}
                  </div>
                  <div className="notification-list">
                    {notifications.map((notification) => {
                      const unread =
                        !notification.read_at &&
                        !readNotificationIds.includes(
                          notification.notification_id,
                        );
                      return (
                        <button
                          className={`notification-item ${unread ? "unread" : ""}`}
                          type="button"
                          key={`${notification.activity_type}:${notification.notification_id}`}
                          onClick={async () => {
                            await markNotificationRead(notification);
                            if (notification.activity_type === "issue") {
                              setModal({ type: "issue", ...notification });
                            } else if (
                              notification.activity_type === "comment-report"
                            ) {
                              const target = getCommentReportReviewTarget(
                                notification,
                              );
                              if (target) setModal(target);
                              else
                                showToast(
                                  "This comment report could not be opened.",
                                  "error",
                                );
                            } else if (
                              notification.activity_type === "application"
                            ) {
                              const issue = issues.find(
                                (item) =>
                                  Number(item.id) ===
                                  Number(notification.report_id),
                              );
                              if (issue) setModal({ type: "issue", ...issue });
                              else navigate("queue");
                            } else {
                              setModal({
                                type: "advisory-engagement",
                                advisoryId: notification.advisory_id,
                                advisoryTitle: notification.advisory_title,
                              });
                            }
                            setNotificationsOpen(false);
                          }}
                        >
                          <span
                            className={`notification-status ${notification.activity_type}`}
                          />
                          <span className="notification-copy">
                            <strong>{notification.notification_title}</strong>
                            <small>{notification.notification_message}</small>
                            <em>
                              {new Date(notification.created_at).toLocaleString()}
                            </em>
                          </span>
                          {unread && <b aria-label="Unread" />}
                        </button>
                      );
                    })}
                    {!notifications.length && (
                      <p className="notification-empty">
                        No new reports, app alerts, or advisory activity.
                      </p>
                    )}
                  </div>
                  <button
                    className="notification-footer"
                    type="button"
                    onClick={() => {
                      navigate("queue");
                      setNotificationsOpen(false);
                    }}
                  >
                    View published advisories <ChevronRight size={15} />
                  </button>
                </div>
              )}
            </div>
            <button
              type="button"
              className="icon-button"
              data-tour-target="help"
              aria-label="Help"
              onClick={() => setModal({ type: "help" })}
            >
              <Icon icon={HelpCircle} />
            </button>
            <div className="profile-menu" ref={profileMenuRef}>
              <button
                className={`profile-menu-trigger ${profileOpen ? "active" : ""}`}
                type="button"
                aria-label={`Profile menu for ${userName}`}
                aria-haspopup="dialog"
                aria-expanded={profileOpen}
                onClick={() => {
                  if (!profileOpen) setAppearance(readAppearance());
                  setProfileMenuError("");
                  setProfileOpen((open) => !open);
                }}
              >
                <span className="admin-avatar">
                  {user.avatar_url ? (
                    <img src={user.avatar_url} alt="" />
                  ) : (
                    adminBadge
                  )}
                </span>
                <ChevronDown size={14} aria-hidden="true" />
              </button>
              {profileOpen && (
                <div
                  className="profile-dropdown"
                  role="dialog"
                  aria-label="Profile and appearance"
                >
                  <div className="profile-dropdown-identity">
                    <span className="profile-dropdown-avatar">
                      {user.avatar_url ? (
                        <img src={user.avatar_url} alt="" />
                      ) : (
                        adminBadge
                      )}
                    </span>
                    <span className="profile-dropdown-user">
                      <strong>{userName}</strong>
                      <small>
                        {user.email ||
                          (isBarangayStaff
                            ? user.barangay
                            : "Mati City administrator")}
                      </small>
                    </span>
                  </div>
                  <button
                    className="profile-dropdown-item"
                    type="button"
                    onClick={() => openSettings()}
                  >
                    <UserRound size={16} aria-hidden="true" />
                    <span>Account settings</span>
                  </button>
                  <button
                    className="profile-dropdown-item"
                    type="button"
                    disabled={photoUploading}
                    onClick={() => profilePhotoInputRef.current?.click()}
                  >
                    <Camera size={16} aria-hidden="true" />
                    <span>
                      {photoUploading ? "Uploading photo…" : "Change photo"}
                    </span>
                  </button>
                  <input
                    ref={profilePhotoInputRef}
                    className="profile-photo-input"
                    type="file"
                    accept="image/jpeg,image/png,image/webp"
                    aria-label="Choose a profile photo"
                    onChange={uploadProfilePhoto}
                  />
                  {profileMenuError && (
                    <p className="profile-menu-error" role="alert">
                      {profileMenuError}
                    </p>
                  )}
                  <div className="profile-dropdown-divider" />
                  <div className="profile-theme-picker">
                    {[
                      ["light", "Light", Sun],
                      ["dark", "Dark", Moon],
                      ["system", "System", Monitor],
                    ].map(([theme, label, ThemeIcon]) => (
                      <button
                        key={theme}
                        className={`profile-theme-option ${appearance.theme === theme ? "selected" : ""}`}
                        type="button"
                        aria-pressed={appearance.theme === theme}
                        onClick={(event) =>
                          updateProfileTheme(theme, event.currentTarget)
                        }
                      >
                        <ThemeIcon size={15} aria-hidden="true" />
                        <span>{label}</span>
                      </button>
                    ))}
                  </div>
                  <button
                    className="profile-dropdown-item profile-appearance-link"
                    type="button"
                    onClick={() => openSettings(true)}
                  >
                    <Palette size={16} aria-hidden="true" />
                    <span>Appearance settings</span>
                    <ChevronRight size={15} aria-hidden="true" />
                  </button>
                </div>
              )}
            </div>
          </div>
        </header>

        <section className="content">
          {apiError && (
            <div
              role="alert"
              style={{
                display: "flex",
                alignItems: "center",
                justifyContent: "space-between",
                gap: 16,
                marginBottom: 20,
                padding: "12px 16px",
                borderRadius: 12,
                background: "#fff1ed",
                color: "#9f351e",
                border: "1px solid #f2c2b5",
              }}
            >
              <span>
                API unavailable at {API_BASE}: {apiError}
              </span>
              <button
                type="button"
                className="secondary-button"
                onClick={() => window.location.reload()}
              >
                Retry
              </button>
            </div>
          )}
          <PageContent
            page={page}
            issues={filteredIssues}
            users={users}
            commentReports={commentReports}
            commentReportsLoading={commentReportsLoading}
            commentReportsError={commentReportsError}
            isLoading={isLoading}
            onOpenIssue={(issue) =>
              setModal({ type: "issue", ...issue, teams })
            }
            onOpenUser={(resident) =>
              setModal({ type: "user", user: resident })
            }
            onOpenResident={openResidentProfile}
            onReviewCommentReport={(report) => {
              const target = getCommentReportReviewTarget(report);
              if (target) setModal(target);
              else showToast("This comment report could not be opened.", "error");
            }}
            onDismissCommentReport={(report) =>
              moderateCommentReport(report.id, "dismiss")
            }
            onNavigate={navigate}
            onViewEngagement={(advisory) =>
              setModal({
                type: "advisory-engagement",
                advisoryId: advisory.id,
                advisoryTitle: advisory.title,
              })
            }
            onNotify={showToast}
            overviewData={overviewData}
            user={user}
          />
        </section>
      </main>

      {modal && (
        <Modal
          data={modal}
          user={user}
          onClose={() => setModal(null)}
          onOpenResident={openResidentProfile}
          onModerateCommentReport={moderateCommentReport}
          onRequestLguSupport={async (reportId) => {
            const response = await apiFetch(
              `/issues/${encodeURIComponent(reportId)}/lgu-support-request`,
              { method: "POST" },
            );
            const result = await response.json();
            if (!response.ok) {
              throw new Error(result.error || "Could not notify LGU.");
            }
            const supportRequest = result.supportRequest;
            if (!supportRequest?.requestedAt) {
              throw new Error("Could not confirm the LGU support request.");
            }
            const requestMetadata = {
              lgu_support_requested_at: supportRequest.requestedAt,
              lgu_support_requested_by: supportRequest.requestedBy,
            };
            setIssues((current) =>
              current.map((issue) =>
                Number(issue.id) === Number(reportId)
                  ? { ...issue, ...requestMetadata }
                  : issue,
              ),
            );
            setModal((current) =>
              current?.type === "issue" &&
              Number(current.id) === Number(reportId)
                ? { ...current, ...requestMetadata }
                : current,
            );
            return result;
          }}
          onUserVerification={async (decision) => {
            const response = await apiFetch(
              `/users/${modal.user.id}/verification`,
              {
                method: "PATCH",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ decision }),
              },
            );
            const data = await response.json();
            if (!response.ok) {
              throw new Error(
                data.error || "Could not update identity verification.",
              );
            }
            const usersResponse = await apiFetch(
              `/users?userId=${encodeURIComponent(user.id)}`,
            );
            if (!usersResponse.ok)
              throw new Error(
                "Verification was saved, but users could not be refreshed.",
              );
            setUsers((await usersResponse.json()).users ?? []);
            setModal(null);
            if (decision === "approve") {
              const emailSent = data.emailNotification?.sent === true;
              showToast(
                emailSent
                  ? "ID approved. The verification email was sent."
                  : data.emailNotification?.configured
                    ? "ID approved, but the verification email could not be sent. Check the server logs."
                    : "ID approved, but email notifications are not configured.",
                emailSent ? "success" : "error",
              );
            } else {
              showToast("ID verification rejected.");
            }
          }}
          onFetchUserReports={fetchUserReports}
          onFetchUserActivity={fetchUserActivity}
          onUserSave={async (changes) => {
            const response = await apiFetch(
              `/users/${modal.user.id}/moderation`,
              {
                method: "PATCH",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ ...changes, adminId: user.id }),
              },
            );
            const data = await response.json();
            if (!response.ok)
              throw new Error(
                data.error || "Could not save moderation action.",
              );
            const usersResponse = await apiFetch(
              `/users?userId=${encodeURIComponent(user.id)}`,
            );
            if (!usersResponse.ok)
              throw new Error("Could not refresh user accounts.");
            setUsers((await usersResponse.json()).users ?? []);
            setModal(null);
          }}
          onSave={async (changes) => {
            if (modal.type === "walkin") {
              const response = await apiFetch(`/reports`, {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify(changes),
              });
              const data = await response.json();
              if (!response.ok)
                throw new Error(data.error || "Could not save walk-in report.");
              const issueResponse = await apiFetch(
                `/issues?userId=${encodeURIComponent(user.id)}`,
              );
              if (!issueResponse.ok)
                throw new Error(
                  "Report was saved, but the report list could not be refreshed.",
                );
              setIssues((await issueResponse.json()).issues ?? []);
              setModal(null);
              return;
            }
            if (
              modal.type === "issue" &&
              modal.id &&
              modal.id !== "Walk-in report"
            ) {
              const updateResponse = await apiFetch(`/issues/${modal.id}`, {
                method: "PATCH",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ ...changes, adminId: user.id }),
              });
              const updateData = await updateResponse.json();
              if (!updateResponse.ok) {
                throw new Error(updateData.error || "Could not update report.");
              }
              const response = await apiFetch(
                `/issues?userId=${encodeURIComponent(user.id)}`,
              );
              if (!response.ok)
                throw new Error(
                  "Report was saved, but the report list could not be refreshed.",
                );
              setIssues((await response.json()).issues ?? []);
              const previousStatus =
                modal.status === "New report" ? "Reported" : modal.status;
              showToast(
                changes.status === "Archived"
                  ? "Report archived."
                  : changes.status !== previousStatus
                    ? `Report status changed to ${changes.status}.`
                    : "Report changes saved.",
              );
            }
            setModal(null);
          }}
        />
      )}
      {toast && (
        <div
          className="action-toast"
          data-tone={toast.tone}
          role="status"
          aria-live={toast.tone === "error" ? "assertive" : "polite"}
        >
          {toast.tone === "error" ? (
            <CircleAlert size={18} />
          ) : (
            <CheckCircle2 size={18} />
          )}
          <span>{toast.message}</span>
        </div>
      )}
    </div>
  );
}

function PageContent({
  page,
  issues,
  users,
  commentReports,
  commentReportsLoading,
  commentReportsError,
  isLoading,
  onOpenIssue,
  onOpenUser,
  onOpenResident,
  onReviewCommentReport,
  onDismissCommentReport,
  onNavigate,
  onViewEngagement,
  onNotify,
  overviewData,
  user,
}) {
  if (isLoading) return <DashboardLoading />;

  let pageView;
  if (!canAccessAdminPage(user?.role, page)) {
    pageView = (
      <Overview
        issues={issues}
        overviewData={overviewData}
        onOpenIssue={onOpenIssue}
        onNavigate={onNavigate}
        user={user}
      />
    );
  } else if (page === "queue") {
    pageView = <IssueQueuePage issues={issues} onOpenIssue={onOpenIssue} />;
  } else if (page === "map") {
    pageView = (
      <MapPage issues={issues} onOpenIssue={onOpenIssue} user={user} />
    );
  } else if (page === "analytics") {
    pageView = <AnalyticsLive user={user} />;
  } else if (page === "users") {
    pageView = <UsersPage users={users} onOpenUser={onOpenUser} user={user} />;
  } else if (page === "comment-moderation") {
    pageView = (
      <CommentReportsPage
        reports={commentReports}
        isLoading={commentReportsLoading}
        error={commentReportsError}
        onReviewReport={onReviewCommentReport}
        onDismissReport={onDismissCommentReport}
        onOpenResident={onOpenResident}
      />
    );
  } else if (page === "announce") {
    pageView = (
      <AdvisoryPage
        user={user}
        onNotify={onNotify}
        onViewEngagement={onViewEngagement}
        onViewAll={() => onNavigate("published")}
      />
    );
  } else if (page === "published") {
    pageView = (
      <AdvisoryPage
        user={user}
        onNotify={onNotify}
        onViewEngagement={onViewEngagement}
        publishedOnly
      />
    );
  } else if (page === "logs") {
    pageView = <SettingsPage user={user} logsOnly />;
  } else if (page === "settings") {
    pageView = <SettingsPage user={user} />;
  } else {
    pageView = (
      <Overview
        issues={issues}
        overviewData={overviewData}
        onOpenIssue={onOpenIssue}
        onNavigate={onNavigate}
        user={user}
      />
    );
  }

  return (
    <div className="page-transition" key={page}>
      {pageView}
    </div>
  );
}

function DashboardLoading({ message = "Loading your workspace…" }) {
  return (
    <div
      className="dashboard-loading"
      role="status"
      aria-label="Loading dashboard data"
    >
      <span className="loading-status">{message}</span>
      <div className="loading-kpis" aria-hidden="true">
        {Array.from({ length: 4 }, (_, index) => (
          <div className="card loading-kpi" key={index}>
            <i className="skeleton-block" />
            <i className="skeleton-line" />
            <i className="skeleton-value" />
          </div>
        ))}
      </div>
      <div className="card loading-table" aria-hidden="true">
        <i className="skeleton-line loading-table-heading" />
        {Array.from({ length: 5 }, (_, index) => (
          <i className="skeleton-line loading-table-row" key={index} />
        ))}
      </div>
    </div>
  );
}

function Overview({ issues, overviewData, onOpenIssue, onNavigate, user }) {
  const summary = getDashboardSummary(issues);

  return (
    <div className="dashboard-overview">
      <div className="dashboard-overview-main">
        <div className="kpi-grid">
          <Kpi
            icon={FileText}
            label="All reports"
            value={summary.totalCount}
            helper="In your work area"
            tone="teal"
          />
          <Kpi
            icon={Activity}
            label="Open reports"
            value={summary.activeCount}
            helper="Still need follow-up"
            tone="clay"
          />
          <Kpi
            icon={Wrench}
            label="Being worked on"
            value={summary.inProgressIssues.length}
            helper="Work is underway"
            tone="green"
          />
          <Kpi
            icon={CheckCircle2}
            label="Completed"
            value={summary.completedCount}
            helper="Marked as resolved"
            tone="amber"
          />
        </div>

        <div className="two-column overview-map-calendar-row">
          <MapCard issues={issues} onOpenIssue={onOpenIssue} user={user} />
          <OverviewCalendar issues={issues} onOpenIssue={onOpenIssue} />
        </div>

        <div className="two-column overview-latest-category-row">
          <LatestReportsCard
            issues={issues}
            onOpenIssue={onOpenIssue}
            onNavigate={onNavigate}
          />
          <CategoryCard categories={overviewData?.categories ?? []} />
        </div>
      </div>
      <div className="dashboard-overview-team">
        <TeamCard teams={overviewData?.teams ?? []} />
      </div>
    </div>
  );
}

function calendarDateKey(date) {
  const year = date.getFullYear();
  const month = String(date.getMonth() + 1).padStart(2, "0");
  const day = String(date.getDate()).padStart(2, "0");
  return `${year}-${month}-${day}`;
}

function OverviewCalendar({ issues, onOpenIssue }) {
  const [visibleMonth, setVisibleMonth] = useState(() => {
    const today = new Date();
    return new Date(today.getFullYear(), today.getMonth(), 1);
  });
  const [selectedDate, setSelectedDate] = useState(() => new Date());
  const weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
  const calendarDays = useMemo(() => {
    const firstOfMonth = new Date(
      visibleMonth.getFullYear(),
      visibleMonth.getMonth(),
      1,
    );
    const mondayOffset = (firstOfMonth.getDay() + 6) % 7;
    const gridStart = new Date(
      firstOfMonth.getFullYear(),
      firstOfMonth.getMonth(),
      1 - mondayOffset,
    );

    return Array.from(
      { length: 42 },
      (_, index) =>
        new Date(
          gridStart.getFullYear(),
          gridStart.getMonth(),
          gridStart.getDate() + index,
        ),
    );
  }, [visibleMonth]);
  const reportsByDate = useMemo(() => {
    const grouped = new Map();
    issues.forEach((issue) => {
      if (!issue.created_at) return;
      const createdAt = new Date(issue.created_at);
      if (Number.isNaN(createdAt.getTime())) return;
      const key = calendarDateKey(createdAt);
      grouped.set(key, [...(grouped.get(key) || []), issue]);
    });
    return grouped;
  }, [issues]);
  const selectedDateKey = calendarDateKey(selectedDate);
  const selectedReports = reportsByDate.get(selectedDateKey) || [];
  const monthLabel = new Intl.DateTimeFormat(undefined, {
    month: "long",
    year: "numeric",
  }).format(visibleMonth);
  const selectedDateLabel = new Intl.DateTimeFormat(undefined, {
    weekday: "long",
    month: "long",
    day: "numeric",
  }).format(selectedDate);

  const changeMonth = (amount) => {
    const nextMonth = new Date(
      visibleMonth.getFullYear(),
      visibleMonth.getMonth() + amount,
      1,
    );
    setVisibleMonth(nextMonth);
    setSelectedDate(nextMonth);
  };

  const selectDate = (date) => {
    setSelectedDate(date);
    if (date.getMonth() !== visibleMonth.getMonth()) {
      setVisibleMonth(new Date(date.getFullYear(), date.getMonth(), 1));
    }
  };

  return (
    <section className="card overview-calendar" aria-label="Report calendar">
      <div className="overview-calendar-month">
        <div className="overview-calendar-heading">
          <div>
            <div className="overview-calendar-title">
              <CalendarDays size={18} aria-hidden="true" />
              <h2>Report calendar</h2>
            </div>
            <p>Track reports by date</p>
          </div>
          <div className="overview-calendar-controls">
            <button
              type="button"
              aria-label="Previous month"
              onClick={() => changeMonth(-1)}
            >
              <ChevronLeft size={16} aria-hidden="true" />
            </button>
            <strong aria-live="polite">{monthLabel}</strong>
            <button
              type="button"
              aria-label="Next month"
              onClick={() => changeMonth(1)}
            >
              <ChevronRight size={16} aria-hidden="true" />
            </button>
          </div>
        </div>
        <div className="overview-calendar-grid" aria-label={monthLabel}>
          {weekdays.map((weekday) => (
            <span className="overview-calendar-weekday" key={weekday}>
              {weekday}
            </span>
          ))}
          {calendarDays.map((date) => {
            const dateKey = calendarDateKey(date);
            const isCurrentMonth = date.getMonth() === visibleMonth.getMonth();
            const isToday = dateKey === calendarDateKey(new Date());
            const isSelected = dateKey === selectedDateKey;
            const reportCount = reportsByDate.get(dateKey)?.length || 0;
            return (
              <button
                type="button"
                className={[
                  "overview-calendar-day",
                  !isCurrentMonth && "outside-month",
                  isToday && "today",
                  isSelected && "selected",
                ]
                  .filter(Boolean)
                  .join(" ")}
                aria-label={`${new Intl.DateTimeFormat(undefined, {
                  weekday: "long",
                  month: "long",
                  day: "numeric",
                  year: "numeric",
                }).format(date)}${reportCount ? `, ${reportCount} ${reportCount === 1 ? "report" : "reports"}` : ""}`}
                aria-pressed={isSelected}
                key={dateKey}
                onClick={() => selectDate(date)}
              >
                <span>{date.getDate()}</span>
                {reportCount > 0 && <i aria-hidden="true" />}
              </button>
            );
          })}
        </div>
      </div>
      <aside className="overview-calendar-agenda" aria-live="polite">
        <div className="overview-calendar-agenda-heading">
          <div>
            <span>Report activity</span>
            <h3>{selectedDateLabel}</h3>
          </div>
          <strong>
            {selectedReports.length}{" "}
            {selectedReports.length === 1 ? "report" : "reports"}
          </strong>
        </div>
        {selectedReports.length ? (
          <div className="overview-calendar-reports">
            {selectedReports.slice(0, 4).map((issue) => (
              <button
                type="button"
                className="overview-calendar-report"
                key={issue.id}
                onClick={() => onOpenIssue(issue)}
              >
                <span className="overview-calendar-report-marker" />
                <span>
                  <strong>{issue.title || "Infrastructure report"}</strong>
                  <small>
                    {issue.category || "Report"} · {issue.location || "Mati City"}
                  </small>
                </span>
                <ChevronRight size={15} aria-hidden="true" />
              </button>
            ))}
            {selectedReports.length > 4 && (
              <p className="overview-calendar-more">
                +{selectedReports.length - 4} more reports on this date
              </p>
            )}
          </div>
        ) : (
          <p className="overview-calendar-empty">
            No reports recorded for this date.
          </p>
        )}
      </aside>
    </section>
  );
}

function Kpi({ icon, label, value, helper, tone }) {
  return (
    <article className={`kpi card dashboard-kpi ${tone}`}>
      <div className={`kpi-icon ${tone}`}>
        <Icon icon={icon} />
      </div>
      <p>{label}</p>
      <strong>{value}</strong>
      <small>{helper}</small>
    </article>
  );
}

function LatestReportsCard({ issues, onOpenIssue, onNavigate }) {
  const latestIssues = issues.slice(0, 4);

  return (
    <article className="card latest-reports-card">
      <div className="card-head">
        <div>
          <h2>Latest reports</h2>
          <p className="dashboard-card-hint">Newest reports first</p>
        </div>
        <button
          type="button"
          className="text-link"
          onClick={() => onNavigate("queue")}
        >
          View all reports <ChevronRight size={15} />
        </button>
      </div>
      {latestIssues.length ? (
        <div className="latest-reports-list">
          {latestIssues.map((issue) => (
            <button
              type="button"
              className="latest-report"
              key={issue.id}
              onClick={() => onOpenIssue(issue)}
              aria-label={`Open report: ${issue.title}`}
            >
              <span
                className={`latest-report-icon ${issue.severity?.toLowerCase() || "medium"}`}
              >
                <Flag size={16} />
              </span>
              <span className="latest-report-copy">
                <strong>{issue.title}</strong>
                <span>
                  {issue.status} · {issue.location}
                </span>
              </span>
              <ChevronRight size={16} className="latest-report-chevron" />
            </button>
          ))}
        </div>
      ) : (
        <div className="dashboard-empty-state">
          <CheckCircle2 size={21} />
          <strong>No reports yet</strong>
          <span>New reports will appear here.</span>
        </div>
      )}
    </article>
  );
}

function MapCard({ issues, onOpenIssue, user }) {
  const [filter, setFilter] = useState("all");

  const visibleIssues = useMemo(() => {
    if (filter === "all") return issues;
    return issues.filter((issue) => {
      if (filter === "unassigned") {
        const assignedTeam = String(
          issue.assigned_team || issue.assignedTeam || "",
        ).trim();
        return !assignedTeam || assignedTeam.toLowerCase() === "unassigned";
      }
      if (filter === "resolved") {
        return issue.status === "Resolved";
      }
      return issue.severity === filter || issue.status === filter;
    });
  }, [filter, issues]);

  const filterOptions = [
    { value: "all", label: "All", icon: Layers3 },
    { value: "Critical", label: "Critical", icon: ShieldAlert },
    { value: "High", label: "High", icon: TriangleAlert },
    { value: "Medium", label: "Medium", icon: CircleAlert },
    { value: "resolved", label: "Resolved", icon: CheckCircle2 },
    { value: "unassigned", label: "Unassigned", icon: UserRoundX },
  ];

  return (
    <article className="card map-card">
      <div className="card-head map-card-heading">
        <div>
          <h2>Report map</h2>
          <p className="dashboard-card-hint">
            Select a marker to see report details.
          </p>
        </div>
        <div className="filters" style={{ marginBottom: 0 }}>
          {filterOptions.map(({ value, label, icon: FilterIcon }) => (
            <button
              key={value}
              type="button"
              className={`filter map-overview-filter ${filter === value ? "active" : ""}`}
              aria-pressed={filter === value}
              onClick={() => setFilter(value)}
            >
              <FilterIcon size={13} strokeWidth={2} aria-hidden="true" />
              <span>{label}</span>
            </button>
          ))}
        </div>
      </div>
      <LeafletInfrastructureMap
        issues={visibleIssues}
        onOpenIssue={onOpenIssue}
        barangay={user?.barangay}
      />
    </article>
  );
}

function CategoryCard({ categories }) {
  const max = Math.max(...categories.map((item) => item.count), 1);
  return (
    <article className="card">
      <div className="card-head">
        <h2>Reports by category</h2>
        <span className="muted">All reports</span>
      </div>
      {categories.map((item, index) => (
        <div className="bar-row" key={item.name}>
          <span>{item.name}</span>
          <div className="bar">
            <i
              className={
                ["clay", "amber", "teal", "purple", "green"][index % 5]
              }
              style={{ width: `${(item.count / max) * 100}%` }}
            />
          </div>
          <b>{item.count}</b>
        </div>
      ))}
      {!categories.length && (
        <div className="dashboard-empty-state">
          <CheckCircle2 size={21} />
          <strong>No reports yet</strong>
          <span>New reports will appear here.</span>
        </div>
      )}
    </article>
  );
}

function TeamCard({ teams }) {
  return (
    <article className="card">
      <div className="card-head">
        <h2>Team workload</h2>
        <span className="muted">Open reports</span>
      </div>
      {teams.map((team) => (
        <div className="activity-item" key={team.name}>
          <div className="activity-icon assign">
            <Icon icon={team.name === "Unassigned" ? Flag : Wrench} />
          </div>
          <div>
            <b>{team.name}</b>
            <p>
              {team.activeCount} open{" "}
              {team.activeCount === 1 ? "report" : "reports"}
            </p>
          </div>
        </div>
      ))}
      {!teams.length && (
        <div className="dashboard-empty-state compact">
          <Users size={19} />
          <strong>No open assignments</strong>
          <span>Team workload will appear when reports are open.</span>
        </div>
      )}
    </article>
  );
}

function Analytics() {
  const sentimentBreakdown = [
    ["5", 61, "green"],
    ["4", 21, "green"],
    ["3", 9, "amber"],
    ["2", 6, "clay"],
    ["1", 3, "red"],
  ];

  const hotspotData = [
    ["Barangay Dawan Hall", "Public building repairs", 38],
    ["Rizal Street", "Road surface damage", 27],
    ["Public Market area", "Drainage blockage", 21],
    ["J.P. Laurel Ave.", "Electric pole inspection", 14],
  ];

  const teamEfficiency = [
    ["Team Alpha", 92, "clay"],
    ["Crew Delta", 88, "amber"],
    ["Electrician U4", 95, "purple"],
    ["Public Facilities Unit", 79, "teal"],
  ];

  return (
    <>
      <div className="analytics-grid">
        <article className="card analytics-panel">
          <div className="card-head">
            <h2>Sentiment analysis</h2>
            <span className="muted">From resolution ratings</span>
          </div>

          <div className="sentiment-gauge">
            <div className="sentiment-ring">
              <strong>4.4</strong>
              <span>AVG. STAR</span>
            </div>
          </div>

          <div className="rating-bars">
            {sentimentBreakdown.map(([star, pct, tone]) => (
              <div key={star} className="rating-row">
                <span>
                  {star} <b>★</b>
                </span>
                <div className="rating-track">
                  <i className={tone} style={{ width: `${pct}%` }} />
                </div>
                <em>{pct}%</em>
              </div>
            ))}
          </div>

          <p className="sentiment-note">
            940 residents rated a completed repair this quarter. 82% gave 4–5
            stars, read as <b>positive</b> sentiment; 9% neutral; 9% negative —
            negative ratings are auto-flagged for a follow-up review.
          </p>
        </article>

        <article className="card analytics-panel">
          <div className="card-head">
            <h2>Resolution time trend</h2>
            <span className="muted">Weeks</span>
          </div>

          <svg
            className="trend-chart"
            viewBox="0 0 260 120"
            preserveAspectRatio="none"
            aria-label="Resolution trend chart"
          >
            <polyline
              points="0,80 40,70 80,74 120,55 160,48 200,38 240,30"
              fill="none"
              stroke="var(--teal)"
              strokeWidth="3"
              strokeLinecap="round"
              strokeLinejoin="round"
            />
            <g fill="var(--teal)">
              <circle cx="240" cy="30" r="4" />
            </g>
            <line
              x1="0"
              y1="105"
              x2="260"
              y2="105"
              stroke="var(--line)"
              strokeWidth="1"
            />
          </svg>

          <p className="trend-caption">
            Avg. resolution improved from 5.1 to 3.2 days over 7 weeks.
          </p>
        </article>

        <article className="card analytics-panel">
          <div className="card-head">
            <h2>Recurring hotspots</h2>
          </div>

          {hotspotData.map(([place, detail, count], index) => (
            <div className="hotspot" key={place}>
              <b>{String(index + 1).padStart(2, "0")}</b>
              <span>
                <strong>{place}</strong>
                <small>{detail}</small>
              </span>
              <em>{count}</em>
            </div>
          ))}
        </article>
      </div>

      <div className="analytics-lower">
        <article className="card analytics-panel">
          <div className="card-head">
            <h2>Response efficiency by team</h2>
          </div>

          {teamEfficiency.map(([team, pct, tone]) => (
            <div key={team} className="rating-row team-efficiency-row">
              <span className="team-label">{team}</span>
              <div className="rating-track">
                <i className={tone} style={{ width: `${pct}%` }} />
              </div>
              <em>{pct}%</em>
            </div>
          ))}

          <p className="sentiment-note efficiency-note">
            Efficiency reflects on-time completion against assigned target
            dates, used for resource allocation planning.
          </p>
        </article>

        <article className="card analytics-panel">
          <div className="card-head">
            <h2>Generate printable report</h2>
          </div>

          <div className="report-generator">
            <div className="report-field">
              <label>Report type</label>
              <select defaultValue="Infrastructure summary">
                <option>Infrastructure summary</option>
                <option>Team performance</option>
                <option>Sentiment &amp; feedback</option>
                <option>Barangay hotspot summary</option>
              </select>
            </div>

            <div className="report-field">
              <label>Frequency</label>
              <select defaultValue="Monthly">
                <option>Daily</option>
                <option>Weekly</option>
                <option>Monthly</option>
                <option>Yearly</option>
              </select>
            </div>

            <button type="button" className="primary-button report-button">
              <Icon icon={FileText} size={16} /> Generate PDF
            </button>
          </div>

          <p className="sentiment-note">
            Printable summaries support recurring reporting to the City
            Engineering Office and CDRRMO for planning and budget review.
          </p>
        </article>
      </div>
    </>
  );
}

function AnalyticsLive({ user }) {
  const [period, setPeriod] = useState("month");
  const [data, setData] = useState(null);
  const [error, setError] = useState("");
  const [isLoading, setIsLoading] = useState(true);
  const [reloadKey, setReloadKey] = useState(0);

  useEffect(() => {
    let active = true;
    setIsLoading(true);
    setError("");
    apiFetch(
      `/analytics?period=${period}&userId=${encodeURIComponent(user?.id || "")}`,
    )
      .then(async (response) => {
        const body = await response.json();
        if (!response.ok)
          throw new Error(body.error || "Could not load analytics");
        if (active) setData(body);
      })
      .catch((loadError) => {
        if (active) setError(loadError.message);
      })
      .finally(() => {
        if (active) setIsLoading(false);
      });
    return () => {
      active = false;
    };
  }, [period, reloadKey, user?.id]);

  if (!data && isLoading)
    return <DashboardLoading message="Loading analytics…" />;

  const currentData = data?.period === period ? data : null;
  const reportTotal = Number(currentData?.summary.total) || 0;
  const categoryRows = getAnalyticsCategoryRows(
    currentData?.categories ?? [],
    reportTotal,
  );
  const maxCategory = Math.max(...categoryRows.map((item) => item.count), 1);
  const trendItems = currentData?.trend ?? [];
  const maxTrend = Math.max(...trendItems.map((item) => Number(item.count)), 1);
  const trendCoordinates = trendItems.map((item, index) => {
    const x =
      trendItems.length === 1
        ? 130
        : 10 + (index / (trendItems.length - 1)) * 240;
    const y = 88 - (Number(item.count) / maxTrend) * 58;
    return { x, y, count: Number(item.count) };
  });
  const trendPoints = trendCoordinates.map(({ x, y }) => `${x},${y}`).join(" ");
  const periodOptions = [
    { value: "day", label: "Last 24 hours" },
    { value: "week", label: "Last 7 days" },
    { value: "month", label: "Last 30 days" },
    { value: "year", label: "Last 12 months" },
  ];
  const widerPeriod = { day: "week", week: "month", month: "year" }[period];
  const periodEmptyMessage = error
    ? "Analytics could not be loaded."
    : isLoading
      ? "Updating analytics…"
      : "No reports were submitted in this period.";
  const isAnalyticsPanelEmpty = !currentData || reportTotal === 0;

  return (
    <>
      <div className="card analytics-period-bar">
        <div
          className="analytics-period-controls"
          role="group"
          aria-label="Report date range"
        >
          <strong>Reports from</strong>
          {periodOptions.map(({ value, label }) => (
            <button
              key={value}
              type="button"
              className={`filter ${period === value ? "active" : ""}`}
              aria-pressed={period === value}
              onClick={() => setPeriod(value)}
            >
              {label}
            </button>
          ))}
        </div>
        <span className="muted" role={isLoading ? "status" : undefined}>
          {isLoading
            ? "Updating reports…"
            : currentData?.periodLabel || "Analytics unavailable"}
        </span>
        <button
          type="button"
          className="primary-button print-button"
          onClick={() => window.print()}
        >
          Print / Save PDF
        </button>
      </div>
      {error && (
        <div className="analytics-error" role="alert">
          <span>Could not load analytics: {error}</span>
          <button
            type="button"
            className="text-link"
            onClick={() => setReloadKey((key) => key + 1)}
          >
            Try again
          </button>
        </div>
      )}
      {currentData && reportTotal === 0 && (
        <div className="analytics-empty-notice" role="status">
          <span>
            No reports were recorded in the last{" "}
            {currentData.periodLabel?.replace(/^Last /, "") ||
              "selected period"}
            .
          </span>
          {widerPeriod && (
            <button
              type="button"
              className="text-link"
              onClick={() => setPeriod(widerPeriod)}
            >
              View{" "}
              {periodOptions
                .find((option) => option.value === widerPeriod)
                ?.label.toLowerCase()}
            </button>
          )}
        </div>
      )}
      <div className="kpi-grid">
        <Kpi
          icon={FileText}
          label="Reports in period"
          value={currentData?.summary.total ?? "—"}
          helper="In selected date range"
          tone="teal"
        />
        <Kpi
          icon={AlertTriangle}
          label="Reported"
          value={currentData?.summary.reported ?? "—"}
          helper="Awaiting action"
          tone="clay"
        />
        <Kpi
          icon={Activity}
          label="In progress"
          value={currentData?.summary.inProgress ?? "—"}
          helper="Work underway"
          tone="green"
        />
        <Kpi
          icon={CheckCircle2}
          label="Resolved"
          value={currentData?.summary.resolved ?? "—"}
          helper="Completed reports"
          tone="amber"
        />
      </div>
      <div className="analytics-grid">
        <article
          className={`card analytics-panel ${isAnalyticsPanelEmpty ? "is-empty" : ""}`}
        >
          <div className="card-head">
            <h2>Reports by category</h2>
            <span className="muted">{reportTotal} reports</span>
          </div>
          {categoryRows.map((item, index) => (
            <div className="bar-row analytics-category-row" key={item.name}>
              <span>{item.name}</span>
              <div
                className="bar"
                role="img"
                aria-label={`${item.name}: ${item.count} reports`}
              >
                <i
                  className={
                    ["clay", "amber", "teal", "purple", "green"][index % 5]
                  }
                  style={{ width: `${(item.count / maxCategory) * 100}%` }}
                />
              </div>
              <b>{item.count}</b>
            </div>
          ))}
          {!categoryRows.length && (
            <p className="analytics-empty-copy">{periodEmptyMessage}</p>
          )}
          {!!currentData &&
            reportTotal > 0 &&
            categoryRows.some((item) => item.name === "Other categories") && (
              <p className="analytics-chart-note">
                Includes reports saved under older or unlisted category names.
              </p>
            )}
        </article>
        <article
          className={`card analytics-panel ${isAnalyticsPanelEmpty ? "is-empty" : ""}`}
        >
          <div className="card-head">
            <h2>Report trend</h2>
            <span className="muted">
              {currentData?.periodLabel || "Selected period"}
            </span>
          </div>
          {trendItems.length ? (
            <>
              <svg
                className="trend-chart"
                viewBox="0 0 260 105"
                preserveAspectRatio="none"
                role="img"
                aria-labelledby="analytics-trend-title analytics-trend-description"
              >
                <title id="analytics-trend-title">Reports over time</title>
                <desc id="analytics-trend-description">
                  {trendItems
                    .map((item) => `${item.label}: ${item.count} reports`)
                    .join(". ")}
                </desc>
                <line
                  x1="8"
                  y1="30"
                  x2="252"
                  y2="30"
                  className="trend-grid-line"
                />
                <line
                  x1="8"
                  y1="59"
                  x2="252"
                  y2="59"
                  className="trend-grid-line"
                />
                <line
                  x1="8"
                  y1="88"
                  x2="252"
                  y2="88"
                  className="trend-grid-line"
                />
                {trendPoints && (
                  <polyline
                    points={trendPoints}
                    fill="none"
                    stroke="var(--teal)"
                    strokeWidth="3"
                    strokeLinecap="round"
                    strokeLinejoin="round"
                  />
                )}
                {trendCoordinates.map(({ x, y, count }, index) => (
                  <circle
                    key={`${trendItems[index].label}-${index}`}
                    cx={x}
                    cy={y}
                    r="3"
                    fill="var(--teal)"
                    aria-label={`${count} reports`}
                  />
                ))}
              </svg>
              <div className="trend-axis-labels" aria-hidden="true">
                <span>
                  {formatAnalyticsTrendLabel(trendItems[0].label, period)}
                </span>
                {trendItems.length > 1 && (
                  <span>
                    {formatAnalyticsTrendLabel(
                      trendItems[trendItems.length - 1].label,
                      period,
                    )}
                  </span>
                )}
              </div>
              <p className="trend-caption">
                {trendItems.length}{" "}
                {trendItems.length === 1
                  ? "reporting period"
                  : "reporting periods"}{" "}
                · {reportTotal} reports
              </p>
            </>
          ) : (
            <p className="analytics-empty-copy">
              {reportTotal > 0
                ? "No trend data is available for this period."
                : periodEmptyMessage}
            </p>
          )}
        </article>
        <article
          className={`card analytics-panel ${isAnalyticsPanelEmpty ? "is-empty" : ""}`}
        >
          <div className="card-head">
            <h2>Hotspots</h2>
            <span className="muted">Most reported locations</span>
          </div>
          {(currentData?.hotspots ?? []).map((item, index) => {
            const categories = String(item.categories ?? item.category ?? "")
              .split(",")
              .map((category) => category.trim())
              .filter(Boolean);
            const categorySummary =
              categories.length > 2
                ? `${categories.slice(0, 2).join(" · ")} +${categories.length - 2} more`
                : categories.join(" · ");

            return (
              <div className="hotspot" key={item.name}>
                <b>{String(index + 1).padStart(2, "0")}</b>
                <span>
                  <strong>{item.name}</strong>
                  {categorySummary && <small>{categorySummary}</small>}
                </span>
                <em>{item.count}</em>
              </div>
            );
          })}
          {!currentData?.hotspots?.length && (
            <p className="analytics-empty-copy">
              {reportTotal > 0
                ? "Location details are unavailable for these reports."
                : periodEmptyMessage}
            </p>
          )}
        </article>
      </div>
      <article
        className={`card analytics-panel resident-rating-panel ${!currentData || !Number(currentData.ratings?.total) ? "is-empty" : ""}`}
      >
        <div className="card-head">
          <h2>Resident ratings</h2>
          <span className="muted">Feedback received in this period</span>
        </div>
        {Number(currentData?.ratings?.total) > 0 ? (
          <>
            <div className="sentiment-gauge">
              <div
                className="sentiment-ring"
                style={{
                  "--rating-angle": `${Math.min(5, Math.max(0, Number(currentData.ratings.average) || 0)) * 72}deg`,
                }}
              >
                <strong>{currentData.ratings.average}</strong>
                <span>OUT OF 5</span>
              </div>
            </div>
            <p className="sentiment-note">
              Average from {currentData.ratings.total} resident{" "}
              {Number(currentData.ratings.total) === 1 ? "rating" : "ratings"}.
            </p>
          </>
        ) : (
          <div className="rating-empty-state">
            <Star size={20} aria-hidden="true" />
            <strong>No ratings yet</strong>
            <span>
              {currentData
                ? "No resident feedback was recorded for this period."
                : periodEmptyMessage}
            </span>
          </div>
        )}
      </article>
      <article
        className={`card analytics-panel thematic-analysis-panel ${isAnalyticsPanelEmpty ? "is-empty" : ""}`}
      >
        <div className="card-head">
          <h2>Thematic analysis</h2>
          <span className="muted">{reportTotal} reports analyzed</span>
        </div>
        <p className="thematic-analysis-note">
          Primary themes are identified from report categories, titles, and
          descriptions. Each report is counted once.
        </p>
        {(currentData?.themes ?? []).map((theme, index) => (
          <div className="thematic-row" key={theme.name}>
            <div className="thematic-row-heading">
              <strong>{theme.name}</strong>
              <span>
                {theme.count} · {theme.percentage}%
              </span>
            </div>
            <div
              className="thematic-track"
              aria-label={`${theme.name}: ${theme.count} reports, ${theme.percentage}%`}
            >
              <i
                className={
                  ["clay", "amber", "teal", "purple", "green"][index % 5]
                }
                style={{ width: `${theme.percentage}%` }}
              />
            </div>
            <small>{theme.description}</small>
          </div>
        ))}
        {!currentData?.themes?.length && (
          <p className="analytics-empty-copy">
            {reportTotal > 0
              ? "No report themes were identified for this period."
              : periodEmptyMessage}
          </p>
        )}
      </article>
    </>
  );
}
