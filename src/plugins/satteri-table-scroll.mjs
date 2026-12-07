import { defineHastPlugin } from "satteri";

export const satteriTableScroll = defineHastPlugin({
  name: "table-scroll",
  element: {
    filter: ["table"],
    visit(node, ctx) {
      ctx.wrapNode(node, {
        type: "element",
        tagName: "div",
        properties: { className: ["typeset-scroll"] },
        children: [],
      });
    },
  },
});
