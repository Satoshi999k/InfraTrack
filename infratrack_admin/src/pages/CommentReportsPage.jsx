import { useState } from "react";
import { CalendarClock, Flag, MessageCircle, ShieldAlert } from "lucide-react";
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
          <span className="comment-moderation-eyebrow">
            <ShieldAlert size={15} /> Community safety
          </span>
          <h2>Reported comments</h2>
          <p>
            Review resident flags, open the comment in its advisory, and take
            action when needed.
          </p>
        </div>
        <div className="comment-moderation-count">
          <strong>{reports.length}</strong>
          <span>awaiting review</span>
        </div>
      </header>

      {error ? (
        <div className="comment-moderation-state error" role="alert">
          <p>{error}</p>
        </div>
      ) : isLoading ? (
        <div className="comment-moderation-state" role="status">
          Loading comment reports…
        </div>
      ) : reports.length === 0 ? (
        <div className="comment-moderation-state empty">
          <span className="comment-moderation-empty-icon">
            <ShieldAlert size={22} />
          </span>
          <strong>You’re all caught up</strong>
          <p>New resident comment reports will appear here.</p>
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
