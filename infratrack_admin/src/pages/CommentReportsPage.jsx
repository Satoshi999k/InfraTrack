import { useState } from "react";
import { CalendarClock, Flag, MessageCircle, ShieldCheck } from "lucide-react";
import { getCommentReportReasonLabel } from "../../advisoryCommentModeration.js";

export default function CommentReportsPage({
  reports,
  isLoading,
  error,
  onReviewReport,
  onDismissReport,
  onOpenResident,
}) {
  const [busyReportId, setBusyReportId] = useState(null);
  const [actionError, setActionError] = useState("");

  const dismissReport = async (report) => {
    setBusyReportId(report.id);
    setActionError("");
    try {
      await onDismissReport(report);
    } catch (dismissError) {
      setActionError(
        dismissError instanceof Error
          ? dismissError.message
          : "Could not dismiss this comment report.",
      );
    } finally {
      setBusyReportId(null);
    }
  };

  return (
    <section className="comment-moderation-page">
      <header className="comment-moderation-heading">
        <div>
          <h2>Resident flags</h2>
          <p>Review comments residents report on public advisories.</p>
        </div>
        <div
          className={`comment-moderation-count ${reports.length ? "has-reports" : "is-clear"}`}
          role="status"
          aria-live="polite"
          aria-label={`${reports.length} open comment ${reports.length === 1 ? "report" : "reports"}`}
        >
          <span className="comment-moderation-count-dot" aria-hidden="true" />
          <strong>{reports.length}</strong>
          <span>open</span>
        </div>
      </header>

      {error ? (
        <div className="comment-moderation-state error" role="alert">
          <p>{error}</p>
        </div>
      ) : isLoading ? (
        <div className="comment-moderation-state" role="status">
          Loading comment reports...
        </div>
      ) : reports.length === 0 ? (
        <div
          className="comment-moderation-state empty"
          role="status"
          aria-label="Comment review queue is clear"
        >
          <span className="comment-moderation-empty-icon" aria-hidden="true">
            <ShieldCheck size={23} strokeWidth={1.8} />
          </span>
          <div className="comment-moderation-empty-copy">
            <strong>No comments need review</strong>
            <p>
              New resident reports will appear here when a comment is flagged.
            </p>
          </div>
        </div>
      ) : (
        <div className="comment-report-list">
          {actionError && (
            <p className="comment-moderation-action-error" role="alert">
              {actionError}
            </p>
          )}
          {reports.map((report) => (
            <article className="comment-report-card" key={report.id}>
              <div className="comment-report-topline">
                <span className="comment-report-reason">
                  <Flag size={14} />
                  {getCommentReportReasonLabel(report.reason)}
                </span>
                <span className="comment-report-time">
                  <CalendarClock size={14} />
                  {new Date(report.created_at).toLocaleString()}
                </span>
              </div>
              <p className="comment-report-advisory">
                <MessageCircle size={15} />
                {report.advisory_title}
              </p>
              <blockquote>{report.body}</blockquote>
              <div className="comment-report-people">
                <span>
                  Reported by{" "}
                  <button
                    type="button"
                    onClick={() => onOpenResident(report.reporter_id)}
                  >
                    {report.reporter_name}
                  </button>
                </span>
                <span>
                  Comment by{" "}
                  <button
                    type="button"
                    onClick={() => onOpenResident(report.author_id)}
                    disabled={!report.author_id}
                  >
                    {report.author_name}
                  </button>
                </span>
              </div>
              <div className="comment-report-actions">
                <button
                  type="button"
                  className="comment-report-review"
                  onClick={() => onReviewReport(report)}
                >
                  Review comment
                </button>
                <button
                  type="button"
                  className="comment-report-dismiss"
                  disabled={busyReportId === report.id}
                  onClick={() => dismissReport(report)}
                >
                  {busyReportId === report.id
                    ? "Dismissing..."
                    : "Dismiss report"}
                </button>
              </div>
            </article>
          ))}
        </div>
      )}
    </section>
  );
}
