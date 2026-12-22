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
    if (rule.parent.type !== "root") return;
    if (!rule.selectors?.includes(selector)) return;
    rule.walkDecls((declaration) => {
      styles[declaration.prop] = declaration.value;
    });
  });
  return styles;
}

test("advisory header divider has clear space before the author icon", () => {
  const body = getStyles(".advisory-engagement-body");

  assert.equal(body.padding, "14px 24px 24px");
});
