import { Bell, ChevronRight, Users, Video } from "lucide-react";
import { getIssueMediaPreview } from "../issuePreview.js";
import IssueAddress from "./IssueAddress.jsx";

export default function IssueTable({
  issues,
  onOpenIssue,
  showAddress = true,
}) {
  return (
    <div className="card table-card queue-issue-table">
      <div className="table-wrap">
        <table>
          <thead>
            <tr>
              <th>Issue</th>
              <th>Severity</th>
              <th className="queue-status-heading">Status</th>
              <th>Reported by</th>
              <th>Filed</th>
              <th>Assigned team</th>
              <th aria-hidden="true" />
            </tr>
          </thead>
          <tbody>
            {issues.map((issue) => {
              const automationFlags = [];
              if (issue.same_reporter_duplicate)
                automationFlags.push("Duplicate");
              if (issue.escalated_at) automationFlags.push("Escalated");
              const createdAt = issue.created_at
                ? new Date(issue.created_at)
                : null;
              const filedDate =
                createdAt && !Number.isNaN(createdAt.getTime())
                  ? createdAt.toLocaleDateString()
                  : "Not provided";
              const assignedTeam = issue.assigned_team || issue.assignedTeam;
              const { isVideo, thumbnailUrl } = getIssueMediaPreview(issue);

              return (
                <tr key={issue.id} onClick={() => onOpenIssue?.(issue)}>
                  <td>
                    <div className="issue-title">
                      {thumbnailUrl && isVideo ? (
                        <span
                          className="issue-thumb-video-preview"
                          aria-label="Video attachment"
                        >
                          <img
                            className="issue-thumb issue-thumb-video-image"
                            src={thumbnailUrl}
                            alt=""
                            loading="lazy"
                            onError={(event) => {
                              event.currentTarget.style.visibility = "hidden";
                            }}
                          />
                          <span className="issue-thumb-play" aria-hidden="true">
                            <Video size={13} />
                          </span>
                        </span>
                      ) : thumbnailUrl ? (
                        <img
                          className="issue-thumb"
                          src={thumbnailUrl}
                          alt=""
                          loading="lazy"
                        />
                      ) : isVideo ? (
                        <span
                          className="issue-thumb issue-thumb-video"
                          aria-label="Video attachment"
                        >
                          <Video size={18} aria-hidden="true" />
                        </span>
                      ) : (
                        <span
                          className={`issue-thumb ${(issue.category || "").toLowerCase()}`}
                          aria-hidden="true"
                        />
                      )}
                      <span>
                        <button
                          type="button"
                          className="issue-row-open"
                          aria-label={`Open report: ${issue.title}`}
                          onClick={(event) => {
                            event.stopPropagation();
                            onOpenIssue?.(issue);
                          }}
                        >
                          {issue.title}
                        </button>
                        <small>
                          #{issue.public_id || issue.id} · {issue.location}
                        </small>
                        {showAddress && <IssueAddress issue={issue} />}
                        {issue.lgu_support_requested_at && (
                          <small className="queue-support-request">
                            <Bell size={12} aria-hidden="true" />
                            LGU support requested
                          </small>
                        )}
                        {!!automationFlags.length && (
                          <small className="queue-automation-flags">
                            {automationFlags.map((flag) => (
                              <span
                                key={flag}
                                className={`status ${flag === "Escalated" ? "critical" : "medium"}`}
                              >
                                {flag}
                              </span>
                            ))}
                          </small>
                        )}
                      </span>
                    </div>
                  </td>
                  <td data-label="Severity">
                    <span
                      className={`status ${(issue.severity || "").toLowerCase()}`}
                    >
                      {issue.severity || "Not set"}
                    </span>
                  </td>
                  <td data-label="Status">
                    <div className="queue-status">
                      <span
                        className={`status ${(issue.status || "").toLowerCase().replace(" ", "-")}`}
                      >
                        {issue.status || "Unknown"}
                      </span>
                      {issue.status === "In progress" && (
                        <div
                          className="queue-progress"
                          aria-label={`${Number(issue.progress_percentage) || 0}% complete`}
                        >
                          <div className="progress-track">
                            <span
                              style={{
                                width: `${Math.min(100, Math.max(0, Number(issue.progress_percentage) || 0))}%`,
                              }}
                            />
                          </div>
                          <small>
                            {Number(issue.progress_percentage) || 0}% complete
                          </small>
                        </div>
                      )}
                    </div>
                  </td>
                  <td data-label="Reported by">
                    {issue.reporter || "Not provided"}
                  </td>
                  <td data-label="Filed">{filedDate}</td>
                  <td data-label="Assigned team">
                    {assignedTeam ? (
                      <span className="assignee">
                        <i className="assignee-avatar teal">
                          <Users size={13} />
                        </i>
                        {assignedTeam}
                      </span>
                    ) : (
                      <span className="unassigned">
                        <i className="assignee-avatar empty">
                          <Users size={14} />
                        </i>
                        Not assigned
                      </span>
                    )}
                  </td>
                  <td className="queue-row-chevron" aria-hidden="true">
                    <ChevronRight size={17} />
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    </div>
  );
}
