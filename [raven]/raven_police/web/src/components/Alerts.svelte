<script>
  import { flip } from "svelte/animate";
  import { kind } from "../lib/desk.js";
  import { distance, fill } from "../lib/format.js";
  import { dissolve, glideOut, reduced, rise } from "../lib/motion.js";

  // The cards for new cases, the newest on top
  let { config, list, holding, shown } = $props();

  const L = $derived(config.locale);
  const glide = { duration: () => (reduced() ? 0 : 250), easing: glideOut };
</script>

<aside class:off={!shown} style="{config.side}:calc(28 * var(--u));top:{config.top}%">
  {#each list as entry (entry.id)}
    <div class="hud card" animate:flip={glide} in:rise={{ far: -12 }} out:dissolve={{ duration: 150 }}>
      <div class="text">
        <b>{kind(entry, config.kinds)}</b>
        <div class="under" class:has={entry.name}>
          <p>{[entry.street, distance(entry.meters, L)].filter(Boolean).join(", ")}</p>
          <p class="goes">{entry.name ? fill(L.on_way, { name: entry.name }) : ""}</p>
        </div>
      </div>
      {#if entry.n <= 9}
        <div class="keys" class:gone={entry.name} class:holding><kbd>{config.hold}</kbd><kbd>{entry.n}</kbd></div>
      {/if}
      <span class="r-bar line" class:gone={entry.name}><i style="animation-duration:{entry.ms}ms"></i></span>
    </div>
  {/each}
</aside>

<style>
  aside {
    position: absolute;
    width: calc(400 * var(--u));
    transition: opacity 150ms var(--ease);
  }
  aside.off {
    opacity: 0;
  }
  .card {
    position: relative;
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
    height: calc(86 * var(--u));
    margin-bottom: calc(10 * var(--u));
    padding: 0 calc(18 * var(--u)) calc(8 * var(--u));
    overflow: hidden;
  }
  .text {
    flex: 1;
    min-width: 0;
  }
  b,
  p {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  b {
    font: 600 calc(17.5 * var(--u)) / 1.45 var(--font-head);
  }
  .under {
    display: grid;
  }
  p {
    grid-area: 1 / 1;
    margin: 0;
    font-size: calc(15 * var(--u));
    line-height: 1.55;
    color: var(--text-2);
    transition: opacity var(--dur) var(--ease);
  }
  .goes {
    color: var(--ok);
    opacity: 0;
  }
  .has p {
    opacity: 0;
  }
  .has .goes {
    opacity: 1;
  }
  .keys {
    display: flex;
    gap: calc(6 * var(--u));
    transition: opacity var(--dur) var(--ease);
  }
  .holding kbd {
    background: var(--accent);
    color: #061420;
  }
  .gone {
    opacity: 0;
  }
  .line {
    position: absolute;
    left: calc(18 * var(--u));
    right: calc(18 * var(--u));
    bottom: calc(8 * var(--u));
    height: calc(5 * var(--u));
    background: rgba(255, 255, 255, 0.14);
    transition: opacity var(--dur) var(--ease);
  }
  .line i {
    animation: drain linear both;
  }
  @keyframes drain {
    to {
      transform: translateX(-100%);
    }
  }
</style>
