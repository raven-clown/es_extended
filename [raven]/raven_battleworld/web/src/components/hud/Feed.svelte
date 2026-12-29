<script>
  import { flip } from "svelte/animate";
  import Arm from "../Arm.svelte";
  import Icon from "../Icon.svelte";
  import { app, here } from "../../lib/store.svelte.js";
  import { glideOut, reduced } from "../../lib/motion.js";

  let { shades, own } = $props();

  const feed = $derived(app.config.feed);
  const left = $derived(feed.side === "left");
  // In council mode both sides stand below it
  const rows = $derived(here.watch ? here.feed.slice(-2) : here.feed);

  function come(node, { x }) {
    return { duration: reduced() ? 0 : 250, easing: glideOut, css: (t, u) => `opacity:${t};transform:translateX(calc(${u * x} * var(--u)))` };
  }
  const go = () => ({ duration: reduced() ? 0 : 200, css: (t) => `opacity:${t}` });
</script>

<div class="feed" class:left class:slant={app.look === "slant"} class:away={here.table} style="--top:{feed.top};--edge:{feed.edge};--k:{feed.scale};--own:{shades[own].text};--other:{shades[3 - own].text};--me:{shades[own].main}">
  {#each rows as row (row.id)}
    <div class="row" class:me={row.me} animate:flip={{ duration: reduced() ? 0 : 250, easing: glideOut }} in:come={{ x: left ? -24 : 24 }} out:go>
      {#if row.killer}<span class:own={row.killer.own}>{row.killer.name}</span>{/if}
      {#if row.ring}<b><Icon name="out" size={18} width={2.2} /></b>{:else if row.killer}<Arm code={row.weapon} width={46} height={22} />{:else}<b><Icon name="down" size={16} width={2.4} /></b>{/if}
      <span class:own={row.victim.own}>{row.victim.name}</span>
    </div>
  {/each}
</div>

<style>
  .feed {
    --u: calc(1vh / 10.8 * var(--ui-scale) * var(--k));
    position: absolute;
    top: calc(var(--top) * 1vh / 10.8);
    right: calc(var(--edge) * 1vh / 10.8);
    display: grid;
    justify-items: end;
    gap: calc(4 * var(--u));
    font: 600 calc(14.5 * var(--u)) / 1 var(--font-head);
    transition: opacity 150ms var(--ease);
  }
  .left {
    right: auto;
    left: calc(var(--edge) * 1vh / 10.8);
    justify-items: start;
  }
  .away {
    opacity: 0;
  }
  .row {
    display: flex;
    align-items: center;
    gap: calc(11 * var(--u));
    height: calc(28 * var(--u));
    padding: 0 calc(13 * var(--u));
    border-radius: 999px;
    background: rgba(8, 11, 18, 0.72);
    white-space: nowrap;
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.1);
  }
  .row span {
    max-width: calc(210 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    line-height: 1.5;
    color: var(--other);
  }
  .row .own {
    color: var(--own);
  }
  .row b {
    color: #ff8b8b;
  }
  .me {
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.34), rgba(var(--accent-rgb), 0.18)), rgba(8, 11, 18, 0.72);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--accent-rgb), 0.85);
  }
  .me .own {
    color: #fff;
  }
  .slant .row {
    padding: 0 calc(21 * var(--u));
    border-radius: 0;
    background: linear-gradient(180deg, rgba(33, 41, 58, 0.94), rgba(15, 20, 31, 0.94));
    clip-path: polygon(calc(10.4 * var(--u)) 0, 100% 0, calc(100% - 10.4 * var(--u)) 100%, 0 100%);
    box-shadow: none;
  }
  .slant .me {
    background: linear-gradient(180deg, #1d79b3, #143c59);
  }
</style>
