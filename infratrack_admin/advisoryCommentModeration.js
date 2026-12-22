export const COMMENT_REPORT_REASONS = [
  { value: "harassment", label: "Harassment or bullying" },
  { value: "hate_or_slurs", label: "Hate speech or slurs" },
  { value: "threats", label: "Threats or violence" },
  { value: "sexual_content", label: "Sexual or graphic content" },
  { value: "spam", label: "Spam or scams" },
  { value: "other", label: "Other" },
];

export function normalizeCommentReportReason(reason) {
  if (typeof reason !== "string") return null;
  const normalized = reason.trim();
  return COMMENT_REPORT_REASONS.some((item) => item.value === normalized)
    ? normalized
    : null;
}

export function normalizeCommentModerationAction(action) {
  return action === "remove" || action === "dismiss" ? action : null;
}

export function getCommentReportReviewTarget(report) {
  const reportId = Number(report?.id);
  const commentId = Number(report?.comment_id);
  const advisoryId = Number(report?.advisory_id);
  if (
    !Number.isSafeInteger(reportId) ||
    reportId <= 0 ||
    !Number.isSafeInteger(commentId) ||
    commentId <= 0 ||
    !Number.isSafeInteger(advisoryId) ||
    advisoryId <= 0
  ) {
    return null;
  }
  return {
    type: "advisory-engagement",
    advisoryId,
    advisoryTitle: String(report.advisory_title ?? ""),
    focusCommentId: String(commentId),
    reportId,
  };
}

export function getCommentReportReasonLabel(reason) {
  return (
    COMMENT_REPORT_REASONS.find((item) => item.value === reason)?.label ??
    "Other"
  );
}

export function formatPublicAdvisoryComment(comment) {
  const isRemoved =
    comment.is_removed === true ||
    comment.is_removed === 1 ||
    comment.is_removed === "1";
  return {
    ...comment,
    is_removed: isRemoved,
    body: isRemoved
      ? "This comment was removed for violating community guidelines."
      : comment.body,
  };
}
