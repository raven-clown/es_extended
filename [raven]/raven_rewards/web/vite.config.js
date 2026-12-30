import { fileURLToPath } from "node:url";
import { defineConfig } from "vite";
import { svelte } from "@sveltejs/vite-plugin-svelte";

export default defineConfig({
  plugins: [
    svelte({
      onwarn(warning, handler) {
        if (warning.code.startsWith("a11y")) return;
        handler(warning);
      },
    }),
  ],
  base: "./",
  resolve: {
    alias: [{ find: /^@locale/, replacement: process.env.REWARDS_LOCALE || fileURLToPath(new URL("../config/config.locale.lua", import.meta.url)) }],
  },
  server: { fs: { strict: false } },
  build: {
    outDir: "../html",
    emptyOutDir: true,
    assetsDir: "assets",
    target: "chrome103",
  },
});
