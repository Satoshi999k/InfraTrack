export async function notifyLguSupportAdmins(connection, report) {
  await connection.query(
    "INSERT INTO notifications (user_id, report_id, advisory_id, type, title, message, channel) SELECT id, ?, NULL, 'lgu_support_request', ?, ?, 'in_app' FROM users WHERE role IN ('lgu', 'admin')",
    [
      report.id,
      "LGU support requested",
      `Barangay staff requested support for "${report.title}" (${report.public_id}).`,
    ],
  );
}

export async function createLguSupportRequest({
  pool,
  reportId,
  requesterId,
  notify,
}) {
  const connection = await pool.getConnection();
  let transactionStarted = false;

  try {
    await connection.beginTransaction();
    transactionStarted = true;

    const [claim] = await connection.query(
      `UPDATE reports
       SET lgu_support_requested_at = CURRENT_TIMESTAMP,
           lgu_support_requested_by = ?
       WHERE id = ? AND lgu_support_requested_at IS NULL`,
      [requesterId, reportId],
    );
    const [rows] = await connection.query(
      `SELECT id, public_id, title, status, assigned_team,
              lgu_support_requested_at, lgu_support_requested_by
       FROM reports WHERE id = ?`,
      [reportId],
    );
    const report = rows[0];
    if (!report) throw new Error("Report not found");

    const alreadyRequested = claim.affectedRows === 0;
    if (!alreadyRequested) await notify(connection, report);

    await connection.commit();
    transactionStarted = false;
    return {
      alreadyRequested,
      requestedAt: report.lgu_support_requested_at,
      requestedBy: report.lgu_support_requested_by,
    };
  } catch (error) {
    if (transactionStarted) await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
}
