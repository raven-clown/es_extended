<script>
  import { app } from "../lib/store.svelte.js";
  import { FIST, pictures, shapeOf } from "../lib/arms.svelte.js";

  // code is the place of the weapon, 0 are fists, or the name of one that is not in the config any more. width and height are the room it has
  let { code, width = 62, height = 24 } = $props();

  const weapon = $derived(typeof code === "string" ? { name: code, label: "" } : code > 0 ? app.config.weapons[code - 1] : null);
  const picture = $derived(weapon && pictures[weapon.name]);
</script>

<span class="arm" style="--w:{width};--h:{height}" title={weapon ? weapon.label : app.config.fists}>
  {#if picture}<img src={picture} alt="" />{:else}<svg viewBox="0 0 120 36" aria-hidden="true"><path d={weapon ? shapeOf(weapon.name) : FIST} fill="currentColor" fill-rule="evenodd" /></svg>{/if}
</span>

<style>
  .arm {
    display: inline-grid;
    flex: none;
    place-items: center;
    width: calc(var(--w) * var(--u));
    height: calc(var(--h) * var(--u));
  }
  svg,
  img {
    display: block;
    max-width: 100%;
    max-height: 100%;
  }
  svg {
    width: 100%;
  }
  img {
    height: 100%;
    object-fit: contain;
    filter: brightness(0) invert(1);
    opacity: 0.95;
  }
</style>
