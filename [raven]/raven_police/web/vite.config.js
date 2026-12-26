import { fileURLToPath } from "node:url";
import { defineConfig } from "vite";
import { svelte } from "@sveltejs/vite-plugin-svelte";

const config = (name) => fileURLToPath(new URL(`../config/${name}`, import.meta.url));

export default defineConfig({
  plugins: [svelte()],
  base: "./",
  resolve: {
    alias: [
      { find: /^@locale/, replacement: process.env.POLICE_LOCALE || config("config.locale.lua") },
      { find: /^@board/, replacement: process.env.POLICE_BOARD || config("config.board.lua") },
      { find: /^@charges/, replacement: process.env.POLICE_CHARGES || config("config.charges.lua") },
      { find: /^@jail/, replacement: process.env.POLICE_JAIL || config("config.jail.lua") },
    ],
  },
  server: { fs: { strict: false } },
  build: {
    outDir: "../html",
    emptyOutDir: true,
    assetsDir: "assets",
    target: "chrome103",
  },
});
