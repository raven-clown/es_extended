<script module>
  let next = 0;

  // The shapes of raven_gangsystem
  const SHAPES = {
    shield: "M60 6 108 20V58C108 86 88 104 60 114 32 104 12 86 12 58V20z",
    hex: "M60 5 109 32V88L60 115 11 88V32z",
    diamond: "M60 4 116 60 60 116 4 60z",
    disc: "M60 6a54 54 0 1 1 0 108 54 54 0 0 1 0-108z",
    flag: "M12 10H108V84L60 112 12 84z",
    cut: "M30 8H90L112 30V90L90 112H30L8 90V30z",
  };
</script>

<script>
  import { toneOf } from "../lib/rules.js";
  import { ui } from "../lib/ui.svelte.js";

  let { gang, size = 48 } = $props();

  const id = `badge${++next}`;
  let broken = $state(null);

  const path = $derived(SHAPES[gang.shape] ?? SHAPES.shield);
  const tone = $derived(toneOf(gang.color));
  const dark = $derived(tone.split(", ").map((v) => Math.round(v * 0.56)).join(", "));
  const tag = $derived(String(gang.tag ?? ""));
  const logo = $derived(gang.logo && gang.logo !== broken ? (gang.logo.includes("://") ? gang.logo : `${ui.logos}${gang.logo}`) : null);
</script>

{#if logo}
  <img src={logo} alt="" style="--size:{size}" referrerpolicy="no-referrer" onerror={() => (broken = gang.logo)} />
{:else if gang.id === 0}
  <svg viewBox="0 0 120 120" style="--size:{size}" aria-hidden="true">
    <circle cx="60" cy="60" r="54" fill="#242b3b" stroke="rgba(255,255,255,.2)" stroke-width="2.5" />
    <circle cx="60" cy="49" r="16" fill="#cfd6e4" />
    <path d="M29 90c4-16 16-23 31-23s27 7 31 23a45 45 0 0 1-62 0z" fill="#cfd6e4" />
  </svg>
{:else}
  <svg viewBox="0 0 120 120" style="--size:{size}" aria-hidden="true">
    <defs>
      <linearGradient id="{id}a" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0" stop-color="rgb({tone})" />
        <stop offset="1" stop-color="rgb({dark})" />
      </linearGradient>
    </defs>
    <path d={path} fill="#12151e" />
    <path d={path} transform="translate(60 60) scale(.93) translate(-60 -60)" fill="url(#{id}a)" />
    <path d={path} transform="translate(60 60) scale(.83) translate(-60 -60)" fill="none" stroke="rgba(255,255,255,.62)" stroke-width="1.8" stroke-dasharray="5 3.2" stroke-linecap="round" />
    <text x="60" y={gang.shape === "shield" || gang.shape === "flag" ? 56 : 61} dy=".35em" text-anchor="middle" font-size={tag.length > 3 ? 26 : tag.length > 2 ? 32 : 42}>{tag}</text>
  </svg>
{/if}

<style>
  img,
  svg {
    display: block;
    flex-shrink: 0;
    width: calc(var(--size) * var(--u));
    height: calc(var(--size) * var(--u));
    object-fit: contain;
  }
  text {
    fill: #ffffff;
    font-family: var(--font-head);
    font-weight: 600;
  }
</style>
