import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import postcss from "postcss";

const stylesheet = postcss.parse(
  await readFile(new URL("../../../src/styles.css", import.meta.url), "utf8"),
);

function getStyles(selector) {
  const styles = {};
  stylesheet.walkRules((rule) => {
    if (!rule.selectors?.includes(selector)) return;
    rule.walkDecls((declaration) => {
      styles[declaration.prop] = declaration.value;
    });
  });
  return styles;
}

test("dark mode uses a neutral charcoal palette", () => {
  const theme = getStyles(':root[data-theme="dark"]');

  assert.equal(theme["--theme-page"], "#18191a");
  assert.equal(theme["--theme-surface"], "#242526");
  assert.equal(theme["--theme-control"], "#3a3b3c");
  assert.equal(theme["--theme-border"], "#3e4042");
  assert.equal(theme["--theme-text"], "#e4e6eb");
  assert.equal(theme["--theme-muted"], "#b0b3b8");
  assert.equal(theme["--deep"], "var(--theme-page)");
  assert.equal(theme["--ink"], "var(--theme-text)");
});

test("dark page, cards, and controls use distinct neutral surfaces", () => {
  assert.equal(
    getStyles(':root[data-theme="dark"] body').background,
    "var(--theme-page)",
  );
  assert.equal(
    getStyles(':root[data-theme="dark"] .topbar').background,
    "var(--theme-surface)",
  );
  assert.equal(
    getStyles(':root[data-theme="dark"] .search').background,
    "var(--theme-control)",
  );
  assert.equal(
    getStyles(':root[data-theme="dark"] .advisory-composer input')[
      "background-color"
    ],
    "var(--theme-control)",
  );
  assert.equal(
    getStyles(':root[data-theme="dark"] .user-detail-modal').background,
    "var(--theme-surface)",
  );
  assert.equal(
    getStyles(':root[data-theme="dark"] .map-legend').background,
    "var(--theme-surface)",
  );
});

test("dark modal backdrops leave page context visible", () => {
  const backdrop = getStyles(':root[data-theme="dark"] .modal-backdrop');
  const opacity = Number(
    backdrop.background?.match(/^rgba\(\s*0,\s*0,\s*0,\s*([\d.]+)\s*\)$/)?.[1],
  );

  assert.ok(
    Number.isFinite(opacity),
    "dark backdrop should use black with alpha",
  );
  assert.ok(
    opacity >= 0.35 && opacity <= 0.55,
    `dark backdrop opacity ${opacity} should keep the page visible`,
  );
});

test("dark sidebar is visually separated from the page surface", () => {
  const sidebar = getStyles(':root[data-theme="dark"] .sidebar');

  assert.equal(sidebar.background, "var(--theme-surface)");
  assert.equal(sidebar["border-right"], "1px solid var(--theme-border)");
});

test("dark high-contrast mode keeps the theme tokens high contrast", () => {
  const theme = getStyles(
    ':root[data-theme="dark"][data-contrast="high"]',
  );

  assert.equal(theme["--theme-border"], "#aebfc2");
  assert.equal(theme["--theme-text"], "#ffffff");
  assert.equal(theme["--theme-muted"], "#e2e8e9");
});
