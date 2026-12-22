import test from 'node:test';
import assert from 'node:assert/strict';
import { createLoginAttemptLimiter } from '../../loginAttemptLimiter.js';

test('attempts for one account do not block another account on the same IP', () => {
  const limiter = createLoginAttemptLimiter({
    maxAttemptsPerIdentity: 2,
    maxAttemptsPerIp: 5,
  });

  limiter.record('203.0.113.10', 'resident@example.test');
  limiter.record('203.0.113.10', 'resident@example.test');

  assert.equal(limiter.isBlocked('203.0.113.10', 'resident@example.test'), true);
  assert.equal(limiter.isBlocked('203.0.113.10', 'neighbor@example.test'), false);
});

test('keeps an IP-wide ceiling for abuse across many account names', () => {
  const limiter = createLoginAttemptLimiter({
    maxAttemptsPerIdentity: 3,
    maxAttemptsPerIp: 3,
  });

  limiter.record('203.0.113.10', 'first@example.test');
  limiter.record('203.0.113.10', 'second@example.test');
  limiter.record('203.0.113.10', 'third@example.test');

  assert.equal(limiter.isBlocked('203.0.113.10', 'fourth@example.test'), true);
});

test('expires attempt counts after the configured window', () => {
  const limiter = createLoginAttemptLimiter({
    maxAttemptsPerIdentity: 1,
    maxAttemptsPerIp: 5,
    windowMs: 100,
  });

  limiter.record('203.0.113.10', 'resident@example.test', 0);

  assert.equal(limiter.isBlocked('203.0.113.10', 'resident@example.test', 99), true);
  assert.equal(limiter.isBlocked('203.0.113.10', 'resident@example.test', 100), false);
});

test('normalizes email casing and whitespace for the account limit', () => {
  const limiter = createLoginAttemptLimiter({
    maxAttemptsPerIdentity: 1,
    maxAttemptsPerIp: 5,
  });

  limiter.record('203.0.113.10', ' Resident@Example.Test ');

  assert.equal(limiter.isBlocked('203.0.113.10', 'resident@example.test'), true);
});
