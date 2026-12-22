import test from "node:test";
import assert from "node:assert/strict";
import React from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { createServer } from "vite";

const vite = await createServer({
  root: process.cwd(),
  configFile: false,
  logLevel: "silent",
  optimizeDeps: { noDiscovery: true, include: [] },
  server: { middlewareMode: true },
  appType: "custom",
});

const { default: CommentReportsPage } = await vite.ssrLoadModule(
  "/src/pages/CommentReportsPage.jsx",
);

test.after(async () => {
  await vite.close();
});

test("empty comment queue reads as a calm, actionable clear state", () => {
  const html = renderToStaticMarkup(
    React.createElement(CommentReportsPage, {
      reports: [],
      isLoading: false,
      error: "",
      onReviewReport: () => {},
      onDismissReport: async () => {},
      onOpenResident: () => {},
    }),
  );

  assert.match(html, /Resident reports/);
  assert.match(html, /Review comments reported on public advisories/);
  assert.match(html, /0 open comment reports/);
  assert.match(html, /No comments need review/);
  assert.match(html, /New resident reports will appear here/);
  assert.doesNotMatch(html, /Reported comments/);
});

test("a single open comment report is announced with singular grammar", () => {
  const html = renderToStaticMarkup(
    React.createElement(CommentReportsPage, {
      reports: [
        {
          id: 8,
          reason: "harassment",
          created_at: "2026-12-22T10:00:00.000Z",
          advisory_title: "Road safety update",
          body: "A reported comment.",
          reporter_id: 3,
          reporter_name: "Resident",
          author_id: 4,
          author_name: "Another resident",
        },
      ],
      isLoading: false,
      error: "",
      onReviewReport: () => {},
      onDismissReport: async () => {},
      onOpenResident: () => {},
    }),
  );

  assert.match(html, /aria-label="1 open comment report"/);
  assert.match(
    html,
    /<time class="comment-report-time" dateTime="2026-12-22T10:00:00\.000Z">/,
  );
  assert.match(
    html,
    /<blockquote aria-label="Reported comment">A reported comment\.<\/blockquote>/,
  );
  assert.match(
    html,
    /<h3 class="comment-report-advisory">[\s\S]*?<span class="comment-report-advisory-label">Comment on advisory<\/span>[\s\S]*?Road safety update[\s\S]*?<\/h3>/,
  );
  assert.match(html, /Comment on advisory/);
});
