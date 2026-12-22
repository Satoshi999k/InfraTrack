import test from "node:test";
import assert from "node:assert/strict";

import {
  createLguSupportRequest,
  notifyLguSupportAdmins,
} from "../../lguSupportRequest.js";

function createFakePool(initialReport) {
  let report = { ...initialReport };
  let transactionSnapshot = null;
  const transaction = {
    committed: false,
    rolledBack: false,
    released: false,
  };

  const connection = {
    async beginTransaction() {
      transactionSnapshot = { ...report };
    },
    async query(sql, params) {
      if (sql.trimStart().startsWith("UPDATE reports")) {
        assert.match(sql, /WHERE id = \? AND lgu_support_requested_at IS NULL/);
        const [requesterId, reportId] = params;
        if (report.id !== reportId || report.lgu_support_requested_at) {
          return [{ affectedRows: 0 }, []];
        }
        report.lgu_support_requested_at = "2026-12-05 13:15:00";
        report.lgu_support_requested_by = requesterId;
        return [{ affectedRows: 1 }, []];
      }

      if (sql.includes("FROM reports WHERE id = ?")) {
        return [[{ ...report }], []];
      }

      throw new Error(`Unexpected query: ${sql}`);
    },
    async commit() {
      transaction.committed = true;
      transactionSnapshot = null;
    },
    async rollback() {
      transaction.rolledBack = true;
      report = transactionSnapshot;
    },
    release() {
      transaction.released = true;
    },
  };

  return {
    pool: {
      async getConnection() {
        return connection;
      },
    },
    connection,
    transaction,
    getReport: () => ({ ...report }),
  };
}

function reportFixture(overrides = {}) {
  return {
    id: 73,
    public_id: "RPT-73",
    title: "Blocked drainage",
    status: "Reported",
    assigned_team: "Brgy. Central",
    lgu_support_requested_at: null,
    lgu_support_requested_by: null,
    ...overrides,
  };
}

test("LGU support request records the first requester and notifies once", async () => {
  const database = createFakePool(reportFixture());
  let notificationCount = 0;

  const result = await createLguSupportRequest({
    pool: database.pool,
    reportId: 73,
    requesterId: 28,
    notify: async (connection, report) => {
      assert.equal(connection, database.connection);
      assert.equal(report.public_id, "RPT-73");
      notificationCount += 1;
    },
  });

  assert.deepEqual(result, {
    alreadyRequested: false,
    requestedAt: "2026-12-05 13:15:00",
    requestedBy: 28,
  });
  assert.equal(notificationCount, 1);
  assert.equal(database.getReport().status, "Reported");
  assert.equal(database.getReport().assigned_team, "Brgy. Central");
  assert.equal(database.transaction.committed, true);
  assert.equal(database.transaction.released, true);
});

test("LGU support request leaves an existing request unchanged", async () => {
  const database = createFakePool(
    reportFixture({
      lgu_support_requested_at: "2026-12-04 10:00:00",
      lgu_support_requested_by: 19,
    }),
  );
  let notificationCount = 0;

  const result = await createLguSupportRequest({
    pool: database.pool,
    reportId: 73,
    requesterId: 28,
    notify: async () => {
      notificationCount += 1;
    },
  });

  assert.deepEqual(result, {
    alreadyRequested: true,
    requestedAt: "2026-12-04 10:00:00",
    requestedBy: 19,
  });
  assert.equal(notificationCount, 0);
  assert.equal(database.getReport().lgu_support_requested_by, 19);
});

test("LGU support request rolls back when notification creation fails", async () => {
  const database = createFakePool(reportFixture());

  await assert.rejects(
    createLguSupportRequest({
      pool: database.pool,
      reportId: 73,
      requesterId: 28,
      notify: async () => {
        throw new Error("notification insert failed");
      },
    }),
    /notification insert failed/,
  );

  assert.equal(database.getReport().lgu_support_requested_at, null);
  assert.equal(database.getReport().lgu_support_requested_by, null);
  assert.equal(database.transaction.rolledBack, true);
  assert.equal(database.transaction.released, true);
});

test("LGU support request notifies every LGU administrator in-app", async () => {
  let inserted;
  const connection = {
    async query(sql, params) {
      inserted = { sql, params };
      return [{ affectedRows: 2 }, []];
    },
  };

  await notifyLguSupportAdmins(connection, reportFixture());

  assert.match(inserted.sql, /INSERT INTO notifications/);
  assert.match(
    inserted.sql,
    /SELECT id, \?, NULL, 'lgu_support_request', \?, \?, 'in_app' FROM users WHERE role IN \('lgu', 'admin'\)/,
  );
  assert.deepEqual(inserted.params, [
    73,
    "LGU support requested",
    'Barangay staff requested support for "Blocked drainage" (RPT-73).',
  ]);
});
