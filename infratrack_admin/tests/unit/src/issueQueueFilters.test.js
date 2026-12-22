import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import postcss from "postcss";

const stylesheet = postcss.parse(
  await readFile(new URL("../../../src/styles.css", import.meta.url), "utf8"),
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

test("issue queue status filters stay on one row at every viewport width", () => {
  for (const viewportWidth of [390, 580, 1024]) {
    const filterStyles = getStyles(".queue-filters", viewportWidth);

    assert.equal(filterStyles.display, "flex");
    assert.equal(filterStyles["flex-wrap"], "nowrap");
    assert.equal(filterStyles.flex, "0 0 auto");
    assert.equal(filterStyles["overflow-x"], "auto");
    assert.equal(filterStyles["overflow-y"], "hidden");
    assert.equal(filterStyles["max-width"], "100%");
  }

  assert.equal(getStyles(".queue-filters", 390).width, "100%");
});

test("issue queue status pills do not shrink and truncate their labels", () => {
  const filter = getStyles(".queue-filters .filter", 390);

  assert.equal(filter.flex, "0 0 auto");
  assert.equal(filter["white-space"], "nowrap");
});

test("print report stays alongside the queue dropdowns on wide screens", () => {
  const controls = getStyles(".queue-selects", 1280);
  const select = getStyles(".queue-selects select", 1280);
  const printButton = getStyles(".queue-selects .secondary-button", 1280);

  assert.equal(controls["flex-wrap"], "nowrap");
  assert.equal(controls.gap, "6px");
  assert.equal(controls["min-width"], "0");
  assert.equal(select.flex, "1 1 0");
  assert.equal(select["min-width"], "0");
  assert.equal(printButton.flex, "0 0 auto");
  assert.equal(printButton["white-space"], "nowrap");
});
