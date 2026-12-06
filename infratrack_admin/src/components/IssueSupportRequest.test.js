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
  plugins: [
    {
      name: "test-issue-location-map",
      enforce: "pre",
      resolveId(source) {
        return source === "./IssueLocationMapModal.jsx"
          ? "\0test-issue-location-map"
          : null;
      },
      load(id) {
        return id === "\0test-issue-location-map"
          ? "export default function IssueLocationMapModal() { return null; }"
          : null;
      },
    },
  ],
});

const [{ default: IssueTable }, { IssueModal }] = await Promise.all([
  vite.ssrLoadModule("/src/components/IssueTable.jsx"),
  vite.ssrLoadModule("/src/components/Modals.jsx"),
]);

test.after(async () => {
  await vite.close();
});

const report = {
  id: 73,
  public_id: "RPT-73",
  title: "Blocked drainage",
  description: "Drainage is blocked and needs assistance.",
  category: "Drainage",
  location: "Brgy. Central",
  severity: "High",
  status: "In progress",
  reporter: "Margarita Griffin",
  created_at: "2026-12-05T13:15:00.000Z",
  lgu_support_requested_at: "2026-12-06T10:30:00.000Z",
  lgu_support_requested_by: 28,
};

test("issue queue identifies reports with a barangay support request", () => {
  const html = renderToStaticMarkup(
    React.createElement(IssueTable, { issues: [report] }),
  );

  assert.match(html, /LGU support requested/);
});

test("issue details show when barangay staff requested LGU support", () => {
  const html = renderToStaticMarkup(
    React.createElement(IssueModal, {
      data: report,
      user: { role: "lgu" },
      onClose: () => {},
    }),
  );

  assert.match(html, /LGU support requested/);
  assert.match(html, /12\/6\/2026/);
});
