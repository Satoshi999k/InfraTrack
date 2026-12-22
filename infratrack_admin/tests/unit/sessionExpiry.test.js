import test from 'node:test';
import assert from 'node:assert/strict';

test('admin sessions use a 24-hour idle expiry', async () => {
  const { getSessionExpiryHours } = await import('../../sessionExpiry.js');

  assert.equal(typeof getSessionExpiryHours, 'function');
  assert.equal(getSessionExpiryHours('admin'), 24);
});

test('mobile sessions use a seven-day idle expiry', async () => {
  const { getSessionExpiryHours } = await import('../../sessionExpiry.js');

  assert.equal(typeof getSessionExpiryHours, 'function');
  assert.equal(getSessionExpiryHours('mobile'), 168);
});

test('rejects unknown session types instead of granting a default expiry', async () => {
  const { getSessionExpiryHours } = await import('../../sessionExpiry.js');

  assert.throws(() => getSessionExpiryHours('unknown'), /Unsupported session type/);
});