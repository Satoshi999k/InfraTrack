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

test("expired session popup leaves the dashboard undimmed", () => {
  const backdrop = getStyles(".session-expired-backdrop");

  assert.equal(backdrop.background, "transparent");
  assert.equal(backdrop["background-image"], "none");
  assert.equal(backdrop["backdrop-filter"], "none");

  const darkBackdrop = getStyles(
    ':root[data-theme="dark"] .session-expired-backdrop',
  );
  assert.equal(darkBackdrop.background, "transparent");

  const dialog = getStyles(".session-expired-dialog");
  assert.equal(dialog.width, "min(100%, 360px)");

  const confirm = getStyles(".session-expired-confirm");
  assert.equal(confirm.width, "max-content");
});
