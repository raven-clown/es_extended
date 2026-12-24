import { readFileSync } from "node:fs";
import { resolve } from "node:path";
import { defineConfig } from "vite";
import { svelte } from "@sveltejs/vite-plugin-svelte";

const CONFIG = resolve(__dirname, "../config");
const MOCK = "virtual:mock-locale";
// Newer releases warn about these, the version range of package.json starts before their replacements
const QUIET = ["action_deprecated", "class_directive_deprecated", "const_tag_deprecated", "state_referenced_locally"];

// The texts of config.locale.lua for the page in a browser. PHONE_LOCALE may name another file
function mockLocale() {
  return {
    name: "mock-locale",
    resolveId: (id) => (id === MOCK ? `\0${MOCK}` : null),
    load(id) {
      if (id !== `\0${MOCK}`) return null;
      const file = process.env.PHONE_LOCALE || resolve(CONFIG, "config.locale.lua");
      const texts = {};
      for (const [, key, text] of readFileSync(file, "utf8").matchAll(/^\s+(\w+) = "((?:[^"\\]|\\.)*)",/gm)) texts[key] = JSON.parse(`"${text}"`);
      return `export default ${JSON.stringify(texts)}`;
    },
  };
}

export default defineConfig({
  plugins: [
    mockLocale(),
    svelte({
      onwarn(warning, handler) {
        if (warning.code.startsWith("a11y") || QUIET.includes(warning.code)) return;
        handler(warning);
      },
    }),
  ],
  base: "./",
  build: {
    outDir: "../html",
    emptyOutDir: true,
    assetsDir: "assets",
    target: "chrome103",
    modulePreload: false,
  },
});
