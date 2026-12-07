// @ts-check
import { defineConfig, fontProviders } from "astro/config";
import { satteri } from "@astrojs/markdown-satteri";

import sitemap from "@astrojs/sitemap";
import githubDark from "shiki/themes/github-dark.mjs";

import tailwindcss from "@tailwindcss/vite";
import { satteriTableScroll } from "@/plugins/satteri-table-scroll.mjs";
import { satteriFigure } from "@/plugins/satteri-figure.mjs";

const myTheme = {
  ...githubDark,
  name: "my-github-dark",
  colors: {
    ...githubDark.colors,
    "editor.background": "#1e1e1e",
  },
};

export default defineConfig({
  experimental: {
    incrementalBuild: true,
  },

  cacheDir: "./.cache/astro",

  site: "https://smitmistry.com",

  prefetch: { prefetchAll: true },
  fonts: [
    {
      provider: fontProviders.google(),
      name: "Geist Mono",
      cssVariable: "--font-mono",
      weights: ["400"],
      styles: ["normal"],
      fallbacks: ["Consolas", "Monaco", "Lucida Console", "Courier New", "monospace"],
    },
    {
      provider: fontProviders.local(),
      name: "Geist Serif",
      cssVariable: "--font-serif",
      options: {
        variants: [
          {
            weight: "400 500",
            style: "normal",
            src: ["./src/assets/fonts/GeistSerifVF.woff2"],
          },
        ],
      },
      featureSettings: "'ss01' 1, 'ss05' 1",
      variationSettings: "'ELSH' 50",
      fallbacks: ["Georgia", "Times New Roman", "serif"],
    },
  ],

  markdown: {
    processor: satteri({ hastPlugins: [satteriTableScroll, satteriFigure] }),
    shikiConfig: {
      theme: myTheme,
    },
  },

  image: {
    layout: "constrained",
    responsiveStyles: true,
    service: {
      entrypoint: "astro/assets/services/sharp",
      config: {
        webp: {
          alphaQuality: 80,
          effort: 6,
        },
      },
    },
  },

  integrations: [sitemap()],

  vite: {
    plugins: [tailwindcss()],
  },
});
