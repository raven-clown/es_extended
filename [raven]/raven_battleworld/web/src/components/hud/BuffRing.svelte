<script module>
  const ICONS = {
    speed: "M13.500 3 5 13.500h5.500L9.500 21 19 10h-6z",
    shield: "M12 2.500 20 5.500v6c0 5-3.400 8.200-8 10-4.600-1.800-8-5-8-10v-6z",
    health: "M9.500 4h5v5.500H20v5h-5.500V20h-5v-5.500H4v-5h5.500z",
    power: "M12 2.500c1 4 5.500 6 5.500 11.500a5.500 5.500 0 0 1-11 0c0-2 1-3.500 2-4.500.300 1.500 1 2.300 2 2.500-.500-3.500.300-6.500 1.500-9.500z",
  };
  const COLORS = { speed: "#ffd54a", shield: "#9fd2ff", health: "#58d59b", power: "#ffa27a" };
  const ROUND = 2 * Math.PI * 17;
</script>

<script>
  import { app } from "../../lib/store.svelte.js";

  // The ring runs out by itself, nothing counts for it. x and y place it inside of another svg
  let { buff, data, size = 20, x, y } = $props();

  const icon = $derived(app.config.buffs[buff - 1]?.icon ?? "power");
  const color = $derived(COLORS[icon] ?? "#dfe7f4");
  const inner = $derived(x !== undefined);
  const began = $derived(data.from - performance.now());
</script>

<svg class="buff" class:inner viewBox="0 0 40 40" style="--s:{size}" {x} {y} width={inner ? size : undefined} height={inner ? size : undefined} aria-hidden="true">
  <circle cx="20" cy="20" r="18.500" fill="#0b0e16" />
  <circle cx="20" cy="20" r="17" fill="none" stroke="rgba(255,255,255,.18)" stroke-width="4" />
  {#key data.till}
    <circle
      class="run clock" cx="20" cy="20" r="17" fill="none" stroke={color} stroke-width="4" stroke-dasharray={ROUND} transform="rotate(-90 20 20)"
      style="animation-duration:{data.till - data.from}ms;animation-delay:{began}ms;--round:{ROUND}"
    />
  {/key}
  {#if ICONS[icon]}<path d={ICONS[icon]} fill={color} transform="translate(8 8)" />{:else}<image href={icon} x="9" y="9" width="22" height="22" />{/if}
</svg>

<style>
  .buff {
    display: block;
    flex: none;
  }
  .buff:not(.inner) {
    width: calc(var(--s) * var(--u));
    height: calc(var(--s) * var(--u));
  }
  .run {
    animation: run linear both;
  }
  @keyframes run {
    to {
      stroke-dashoffset: var(--round);
    }
  }
</style>
