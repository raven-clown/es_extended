import { quintOut } from "svelte/easing";

// Old and new lie on top of each other while one fades into the other
export const swap = () => ({
  duration: matchMedia("(prefers-reduced-motion: reduce)").matches ? 0 : 250,
  easing: quintOut,
  css: (t) => `opacity:${t}`,
});
