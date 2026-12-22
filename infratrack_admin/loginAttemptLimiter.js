const defaultWindowMs = 15 * 60 * 1000;

function activeAttempt(attempts, key, now, windowMs) {
  const attempt = attempts.get(key);
  if (!attempt || now >= attempt.resetAt) {
    return { count: 0, resetAt: now + windowMs };
  }
  return attempt;
}

function normalizeEmail(email) {
  return String(email ?? '').trim().toLowerCase();
}

export function createLoginAttemptLimiter({
  maxAttemptsPerIdentity = 10,
  maxAttemptsPerIp = 100,
  windowMs = defaultWindowMs,
} = {}) {
  for (const [name, value] of Object.entries({
    maxAttemptsPerIdentity,
    maxAttemptsPerIp,
    windowMs,
  })) {
    if (!Number.isInteger(value) || value < 1) {
      throw new TypeError(`${name} must be a positive integer`);
    }
  }

  const identityAttempts = new Map();
  const ipAttempts = new Map();

  function identityKey(ip, email) {
    return JSON.stringify([ip, normalizeEmail(email)]);
  }

  return {
    isBlocked(ip, email, now = Date.now()) {
      return (
        activeAttempt(
          identityAttempts,
          identityKey(ip, email),
          now,
          windowMs,
        ).count >= maxAttemptsPerIdentity ||
        activeAttempt(ipAttempts, ip, now, windowMs).count >= maxAttemptsPerIp
      );
    },
    record(ip, email, now = Date.now()) {
      const key = identityKey(ip, email);
      const identityAttempt = activeAttempt(
        identityAttempts,
        key,
        now,
        windowMs,
      );
      identityAttempts.set(key, {
        count: identityAttempt.count + 1,
        resetAt: identityAttempt.resetAt,
      });

      const ipAttempt = activeAttempt(ipAttempts, ip, now, windowMs);
      ipAttempts.set(ip, {
        count: ipAttempt.count + 1,
        resetAt: ipAttempt.resetAt,
      });
    },
    reset(ip, email) {
      identityAttempts.delete(identityKey(ip, email));
      ipAttempts.delete(ip);
    },
  };
}
