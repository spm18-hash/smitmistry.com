import { defineHastPlugin } from "satteri";

const toPlain = (n) =>
  n.type === "text"
    ? { type: "text", value: n.value }
    : {
        type: "element",
        tagName: n.tagName,
        properties: { ...n.properties },
        children: (n.children ?? []).map(toPlain),
      };

export const satteriFigure = defineHastPlugin({
  name: "figure-images",
  element: {
    filter: ["p"],
    visit(node, ctx) {
      const kids = (node.children ?? []).filter((c) => !(c.type === "text" && !c.value.trim()));

      const [img, cap] = kids;
      if (!img || img.type !== "element" || img.tagName !== "img") return;
      if (kids.length > 2) return;
      if (cap && !(cap.type === "element" && cap.tagName === "em")) return;

      ctx.replaceNode(node, {
        type: "element",
        tagName: "figure",
        properties: {},
        children: [
          {
            type: "element",
            tagName: "img",
            properties: {
              ...img.properties,
              sizes: "(min-width: 800px) 800px, 100vw",
            },
            children: [],
          },
          ...(cap
            ? [
                {
                  type: "element",
                  tagName: "figcaption",
                  properties: {},
                  children: (cap.children ?? []).map(toPlain),
                },
              ]
            : []),
        ],
      });
    },
  },
});
