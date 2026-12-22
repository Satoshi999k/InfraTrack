import test from "node:test";
import assert from "node:assert/strict";

import {
  getCommentReportReviewTarget,
  formatPublicAdvisoryComment,
  getCommentReportReasonLabel,
  normalizeCommentModerationAction,
  normalizeCommentReportReason,
} from "../../advisoryCommentModeration.js";

test("comment report review targets the reported advisory comment", () => {
  assert.deepEqual(
    getCommentReportReviewTarget({
      id: 12,
      comment_id: 47,
      advisory_id: 9,
      advisory_title: "Road closure update",
    }),
    {
      type: "advisory-engagement",
      advisoryId: 9,
      advisoryTitle: "Road closure update",
      focusCommentId: "47",
      reportId: 12,
    },
  );
});

test("comment report review target rejects incomplete report data", () => {
  assert.equal(getCommentReportReviewTarget({ id: 1 }), null);
});

test("comment reports accept only supported reason codes", () => {
  assert.equal(normalizeCommentReportReason("hate_or_slurs"), "hate_or_slurs");
  assert.equal(normalizeCommentReportReason("custom"), null);
  assert.equal(normalizeCommentReportReason(""), null);
});

test("comment report reasons have a readable label and safe fallback", () => {
  assert.equal(
    getCommentReportReasonLabel("hate_or_slurs"),
    "Hate speech or slurs",
  );
  assert.equal(getCommentReportReasonLabel("unexpected"), "Other");
});

test("comment moderation accepts only remove or dismiss actions", () => {
  assert.equal(normalizeCommentModerationAction("remove"), "remove");
  assert.equal(normalizeCommentModerationAction("dismiss"), "dismiss");
  assert.equal(normalizeCommentModerationAction("ban"), null);
});

test("removed public comments show a general guidelines notice, not their text", () => {
  const comment = formatPublicAdvisoryComment({
    id: 8,
    author_name: "Resident",
    body: "private offensive text",
    is_removed: 1,
  });

  assert.equal(
    comment.body,
    "This comment was removed for violating community guidelines.",
  );
  assert.equal(comment.is_removed, true);
  assert.equal(comment.id, 8);
  assert.equal(comment.author_name, "Resident");
});

test("active public comments retain their original text", () => {
  const comment = formatPublicAdvisoryComment({
    id: 9,
    body: "A useful update",
    is_removed: 0,
  });

  assert.equal(comment.body, "A useful update");
  assert.equal(comment.is_removed, false);
});
