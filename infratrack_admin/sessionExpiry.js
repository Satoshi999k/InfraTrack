export function getSessionExpiryHours(sessionType) {
  if (sessionType === 'admin') return 24;
  if (sessionType === 'mobile') return 168;
  throw new TypeError(`Unsupported session type: ${sessionType}`);
}