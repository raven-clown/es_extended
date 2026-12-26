<script module>
  let next = 0;
</script>

<script>
  import { letterSize, lettersOf, logoOf, path } from "../lib/badge.js";

  // side = { name, tag, color, logo }, size in units of 1080
  let { side, size = 48, tone } = $props();

  const id = `badge${(next += 1)}`;
  let broken = $state(null);
  const logo = $derived(side.logo && side.logo !== broken ? logoOf(side.logo) : null);
  const text = $derived(side.bare ? "" : lettersOf(side));
  const color = $derived(tone ?? side.color ?? "#7d879c");
</script>

{#if logo}
  <img class="badge" src={logo} alt="" style="--s:{size}" referrerpolicy="no-referrer" onerror={() => (broken = side.logo)} />
{:else}
  <svg class="badge" viewBox="0 0 120 120" style="--s:{size}" aria-hidden="true">
    <defs>
      <linearGradient id="{id}a" x2="0" y2="1"><stop stop-color="#fff" stop-opacity=".16" /><stop offset="1" stop-color="#050a14" stop-opacity=".62" /></linearGradient>
      <linearGradient id="{id}b" x2="0" y2="1"><stop stop-color="#fff" /><stop offset="1" stop-color="#8493ab" /></linearGradient>
    </defs>
    <path d={path} fill="url(#{id}b)" />
    <g transform="translate(60 60) scale(.92) translate(-60 -60)"><path d={path} fill={color} /><path d={path} fill="url(#{id}a)" /></g>
    <text x="60" y="62" dy=".34em" text-anchor="middle" font-size={letterSize(text)}>{text}</text>
  </svg>
{/if}

<style>
  .badge {
    display: block;
    flex: none;
    width: calc(var(--s) * var(--u));
    height: calc(var(--s) * var(--u));
    object-fit: contain;
    filter: drop-shadow(0 calc(3 * var(--u)) calc(6 * var(--u)) rgba(0, 0, 0, 0.45));
  }
  text {
    font-family: var(--font-head);
    font-weight: 600;
    fill: #fff;
  }
</style>
