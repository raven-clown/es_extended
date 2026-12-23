<script>
  import Art from "../Art.svelte";
  import Mark from "../Mark.svelte";
  import { toneOf } from "../../lib/state.svelte.js";
  import { picturesOf } from "../../lib/rules.js";
  import { ui } from "../../lib/state.svelte.js";

  let { set, size = 150 } = $props();

  const best = $derived(set.best ?? []);
  const tone = $derived(set.color ?? (best[0] ? toneOf(best[0]) : "var(--accent)"));
  const own = $derived(set.image ? picturesOf({ kind: "item", name: null, image: set.image }, ui.images, ui.vehicles)[0] : null);
</script>

<span class="art" style="--s:{size};--own:{tone}">
  <span class="glow"></span>
  {#if own}
    <img src={own} alt="" />
  {:else if best.length > 0}
    {#if best[1]}<span class="l"><Art prize={best[1]} size={size * 0.56} /></span>{/if}
    {#if best[2]}<span class="r"><Art prize={best[2]} size={size * 0.56} /></span>{/if}
    <span class="m"><Art prize={best[0]} size={size * 0.9} /></span>
  {:else}
    {#each [-1, 1, 0] as side (side)}<span class="card" style="--k:{side}"><Mark icon={set.icon ?? "gift"} size={size * 0.24} /></span>{/each}
  {/if}
</span>

<style>
  .art {
    position: relative;
    display: block;
    width: calc(var(--s) * 1.7 * var(--u));
    height: calc(var(--s) * var(--u));
    max-width: 100%;
  }
  .glow {
    position: absolute;
    left: 50%;
    top: 50%;
    width: calc(var(--s) * 2 * var(--u));
    height: calc(var(--s) * 1.5 * var(--u));
    transform: translate(-50%, -46%);
    background: radial-gradient(closest-side, var(--own), transparent);
    opacity: 0.3;
  }
  .m,
  .l,
  .r,
  img {
    position: absolute;
    left: 50%;
    top: 50%;
    transform: translate(-50%, -50%);
    transition: transform var(--dur) var(--ease);
  }
  .l {
    transform: translate(-128%, -30%) rotate(-7deg);
  }
  .r {
    transform: translate(28%, -30%) rotate(7deg);
  }
  .card {
    position: absolute;
    left: 50%;
    top: 50%;
    width: calc(var(--s) * 0.52 * var(--u));
    height: calc(var(--s) * 0.76 * var(--u));
    display: grid;
    place-items: center;
    border-radius: calc(var(--s) * 0.05 * var(--u));
    background: linear-gradient(160deg, #1d2740, #0c111d);
    box-shadow:
      inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--accent-rgb), 0.5),
      calc(-3 * var(--u)) 0 calc(14 * var(--u)) rgba(0, 0, 0, 0.5);
    color: var(--accent);
    transform: translate(calc(-50% + var(--k) * 58%), calc(-50% + var(--k) * var(--k) * 5%)) rotate(calc(var(--k) * 9deg));
    transition: transform var(--dur) var(--ease);
  }
  img {
    height: 100%;
    max-width: 100%;
    object-fit: contain;
  }
  :global(button:hover) > .art .card {
    transform: translate(calc(-50% + var(--k) * 70%), calc(-50% + var(--k) * var(--k) * 6%)) rotate(calc(var(--k) * 12deg));
  }
  :global(button:hover) > .art .l {
    transform: translate(-142%, -34%) rotate(-10deg);
  }
  :global(button:hover) > .art .r {
    transform: translate(42%, -34%) rotate(10deg);
  }
</style>
