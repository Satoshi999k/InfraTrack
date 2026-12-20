import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import postcss from "postcss";

const stylesheet = postcss.parse(
  await readFile(new URL("./styles.css", import.meta.url), "utf8"),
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

test("expired session uses the InfraTrack artwork as a full-screen background", async () => {
  const backdrop = getStyles(".session-expired-backdrop");

  assert.match(
    backdrop["background-image"] ?? "",
    /url\(["']?\/session-expired-background\.png/,
  );
  assert.equal(backdrop["background-size"], "cover");
  assert.match(backdrop["background-position"] ?? "", /center$/);
  assert.equal(backdrop["background-repeat"], "no-repeat");

  const image = await readFile(
    new URL("../public/session-expired-background.png", import.meta.url),
  );
  assert.equal(image.subarray(1, 4).toString("ascii"), "PNG");
});
