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

test("issue queue status filters wrap on narrow screens so every status is visible", () => {
  const mobileStyles = getStyles(".queue-filters", 390);

  assert.equal(mobileStyles.display, "flex");
  assert.equal(mobileStyles["flex-wrap"], "wrap");
  assert.equal(mobileStyles["overflow-x"], "visible");
  assert.equal(mobileStyles["overflow-y"], "visible");
  assert.equal(mobileStyles.width, "100%");
  assert.equal(mobileStyles["max-width"], "100%");
  assert.equal(getStyles(".queue-filters .filter", 390).flex, "0 0 auto");
});

test("issue queue status filters remain horizontally scrollable on wide screens", () => {
  const desktopStyles = getStyles(".queue-filters", 1024);

  assert.equal(desktopStyles.display, "flex");
  assert.equal(desktopStyles["flex-wrap"], "nowrap");
  assert.equal(desktopStyles["overflow-x"], "auto");
  assert.equal(desktopStyles["max-width"], "100%");
});

test("issue queue status filters hide the scrollbar without losing scrolling", () => {
  const filterStyles = getStyles(".queue-filters", 1024);

  assert.equal(filterStyles["overflow-x"], "auto");
  assert.equal(filterStyles["scrollbar-width"], "none");
  assert.equal(
    getStyles(".queue-filters::-webkit-scrollbar", 1024).display,
    "none",
  );
});
