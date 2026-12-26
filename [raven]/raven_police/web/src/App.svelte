<script>
  import { onMount } from "svelte";
  import Alerts from "./components/Alerts.svelte";
  import Card from "./components/Card.svelte";
  import Count from "./components/Count.svelte";
  import Jail from "./components/Jail.svelte";
  import Window from "./components/window/Window.svelte";
  import { listOf } from "./lib/charge.js";
  import { desk, take as board } from "./lib/desk.svelte.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

  let config = $state.raw(null);
  let alerts = $state.raw([]);
  let card = $state.raw(null);
  let holding = $state(false);
  let hidden = $state(false);
  // Built with the first opening and there from then on
  let built = $state(false);
  let jail = $state.raw(null);
  // { [what]: { what, ends, key } }
  let counts = $state.raw({});
  let paused = $state(false);
  let cards = 0;

  // What runs down stands in one column at the top, always in this order
  const tops = $derived([jail && { key: "jail", jail }, counts.curfew, counts.chase].filter((top) => top && !top.away));
  // Something else counts down at the same place, so the column begins below it
  // The ring of raven_notify with its two lines ends 175 below the edge
  const lower = $derived(Object.values(counts).some((count) => count?.away) ? 168 : 0);

  const change = (id, more) => (alerts = alerts.map((entry) => (entry.id === id ? { ...entry, ...more } : entry)));

  function take({ action, value }) {
    if (action === "board") {
      built ||= Boolean(value);
      board(value);
    } else if (action === "alert") alerts = [value, ...alerts.filter((entry) => entry.id !== value.id)].slice(0, config.most);
    else if (action === "alertFar") for (const [id, meters] of value) change(id, { meters });
    else if (action === "alertTaken") change(value.id, { name: value.name });
    else if (action === "alertOver") alerts = alerts.filter((entry) => entry.id !== value);
    else if (action === "holding") holding = value;
    else if (action === "hidden") hidden = value;
    else if (action === "near") desk.near = { ids: value };
    else if (action === "jail") jail = value ? { ...value, ends: performance.now() + value.left * 1000 } : null;
    else if (action === "count") counts = { ...counts, [value.what]: { what: value.what, key: value.what, away: value.away, ends: performance.now() + value.seconds * 1000 } };
    else if (action === "countOver") counts = { ...counts, [value]: undefined };
    else if (action === "behind") paused = value;
    else if (action === "card") card = value ? { ...value, groups: Array.isArray(value.groups) ? value.groups : [], key: (cards += 1) } : null;
  }

  onMount(() => {
    const stop = onNuiMessage(take);
    (async () => {
      if (inGame) config = await fetchNui("ready");
      else {
        const mock = await import("./lib/mock.js");
        config = mock.config;
        mock.play(take);
      }
      for (const kind of Array.isArray(config?.muted) ? config.muted : []) desk.muted[kind] = true;
      for (const charge of listOf(config?.stars)) desk.stars[charge] = true;
      document.documentElement.style.setProperty("--ui-scale", String(Math.max(0.7, Math.min(1.5, Number(config?.scale) || 1))));
    })();
    return stop;
  });
</script>

{#if config}
  <Alerts {config} list={alerts} {holding} shown={!hidden && !desk.open} />
  {#each tops as top, i (top.key)}
    <div class="top" style="transform:translateY(calc({i * 88 + lower} * var(--u)))">
      {#if top.key === "jail"}<Jail {config} jail={top.jail} shown={!paused} />{:else}<Count {config} count={top} shown={!paused} />{/if}
    </div>
  {/each}
  <div class="dock {config.card.place}" style="bottom:{config.card.bottom}%">
    {#key card?.key}{#if card}<Card {config} {card} />{/if}{/key}
  </div>
  {#if built}<Window {config} />{/if}
{/if}

<style>
  .top {
    position: absolute;
    left: 0;
    right: 0;
    top: calc(28 * var(--u));
    display: flex;
    justify-content: center;
    pointer-events: none;
    transition: transform var(--dur) var(--ease);
  }
  .dock {
    position: absolute;
    display: grid;
    align-items: end;
    pointer-events: none;
  }
  .dock > :global(*) {
    grid-area: 1 / 1;
  }
  .right {
    right: calc(28 * var(--u));
  }
  .left {
    left: calc(28 * var(--u));
  }
  .center {
    left: calc(50% - 280 * var(--u));
  }
</style>
