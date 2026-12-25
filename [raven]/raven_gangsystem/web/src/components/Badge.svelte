<script module>
  let next = 0;
</script>

<script>
  import { app } from "../lib/store.svelte.js";
  import { SHAPES, letterSize, logoAddress, onAccent, rgbOf } from "../lib/logic.js";

  // gang = { tag, color, shape, logo }. size is in units of the window
  let { gang, size = 52, lift = false } = $props();

  const id = `badge${++next}`;
  let broken = $state(null);

  const path = $derived(SHAPES[gang.shape] || SHAPES.shield);
  const tone = $derived(rgbOf(gang.color));
  const bright = $derived(onAccent(gang.color) !== "#ffffff");
  // The dark letters of a bright badge need a bright lower half as well
  const dark = $derived(tone.split(", ").map((v) => Math.round(v * (bright ? 0.72 : 0.56))).join(", "));
  const tag = $derived(gang.tag || "");
  const logo = $derived(gang.logo !== broken ? logoAddress(app.config, gang.logo, size <= 80) : null);
</script>

{#if logo}
  <img class="badge" class:lift src={logo} alt="" style="--size:{size}" referrerpolicy="no-referrer" onerror={() => (broken = gang.logo)} />
{:else}
  <svg class="badge" class:lift class:bright viewBox="0 0 120 120" style="--size:{size}" aria-hidden="true">
    <defs>
      <linearGradient id="{id}a" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0" stop-color="rgb({tone})" />
        <stop offset="1" stop-color="rgb({dark})" />
      </linearGradient>
      <pattern id="{id}b" width="3" height="3" patternUnits="userSpaceOnUse" patternTransform="rotate(35)">
        <rect width="1.1" height="3" fill="rgba(0,0,0,.13)" />
      </pattern>
    </defs>
    <path d={path} fill="#12151e" />
    <g transform="translate(60 60) scale(.93) translate(-60 -60)">
      <path d={path} fill="url(#{id}a)" />
      <path d={path} fill="url(#{id}b)" />
    </g>
    <path d={path} transform="translate(60 60) scale(.83) translate(-60 -60)" fill="none" stroke={bright ? "rgba(16,19,27,.5)" : "rgba(255,255,255,.62)"} stroke-width="1.8" stroke-dasharray="5 3.2" stroke-linecap="round" />
    <path d={path} fill="none" stroke="rgba(255,255,255,.2)" />
    <text x="60" y={gang.shape === "shield" || gang.shape === "flag" ? 56 : 61} dy=".35em" text-anchor="middle" font-size={letterSize(tag)}>{tag}</text>
  </svg>
{/if}
