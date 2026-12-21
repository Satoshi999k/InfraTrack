import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import postcss from "postcss";

const stylesheet = postcss.parse(
  await readFile(new URL("./styles.css", import.meta.url), "utf8"),
);

function getStyles(selector, viewportWidth) {
  const styles = {};

  stylesheet.walkRules(selector, (rule) => {
    let parent = rule.parent;
    while (parent && parent.type !== "root") {
      if (parent.type === "atrule" && parent.name === "media") {
        const maxWidth = parent.params.match(/max-width:\s*(\d+)px/);
        const minWidth = parent.params.match(/min-width:\s*(\d+)px/);
        if (maxWidth && viewportWidth > Number(maxWidth[1])) return;
        if (minWidth && viewportWidth < Number(minWidth[1])) return;
      }
      parent = parent.parent;
    }

    rule.walkDecls((declaration) => {
      styles[declaration.prop] = declaration.value;
    });
  });

  return styles;
}

test("issue queue status filters wrap instead of clipping at narrow container widths", () => {
  for (const viewportWidth of [390, 580, 1024]) {
    const filterStyles = getStyles(".queue-filters", viewportWidth);

    assert.equal(filterStyles.display, "flex");
    assert.equal(filterStyles["flex-wrap"], "wrap");
    assert.equal(filterStyles["overflow-x"], "visible");
    assert.equal(filterStyles["overflow-y"], "visible");
    assert.equal(filterStyles["min-width"], "0");
    assert.equal(filterStyles["max-width"], "100%");
    assert.equal(
      getStyles(".queue-filters .filter", viewportWidth).flex,
      "0 0 auto",
    );
  }

  assert.equal(getStyles(".queue-filters", 390).width, "100%");
});

test("issue queue filters never hide clipped status pills behind a scrollbar", () => {
  assert.equal(
    getStyles(".queue-filters::-webkit-scrollbar", 1024).display,
    undefined,
  );
});
