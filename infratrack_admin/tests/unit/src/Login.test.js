import test from 'node:test';
import assert from 'node:assert/strict';
import path from 'node:path';
import React from 'react';
import { renderToStaticMarkup } from 'react-dom/server';
import { createServer } from 'vite';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../../');

test('login fields expose username and current-password semantics to browsers', async (t) => {
  const originalLocalStorage = globalThis.localStorage;
  globalThis.localStorage = {
    getItem: () => null,
    setItem: () => {},
    removeItem: () => {},
  };
  t.after(() => {
    if (originalLocalStorage === undefined) {
      delete globalThis.localStorage;
    } else {
      globalThis.localStorage = originalLocalStorage;
    }
  });
  const vite = await createServer({
    root,
    server: { middlewareMode: true },
    appType: 'custom',
  });
  t.after(() => vite.close());

  const { default: Login } = await vite.ssrLoadModule('/src/Login.jsx');
  const markup = renderToStaticMarkup(
    React.createElement(Login, { onLogin: () => {} }),
  );

  assert.match(
    markup,
    /<input(?=[^>]*name="username")(?=[^>]*autoComplete="username")[^>]*>/,
  );
  assert.match(
    markup,
    /<input(?=[^>]*name="password")(?=[^>]*autoComplete="current-password")[^>]*>/,
  );
});