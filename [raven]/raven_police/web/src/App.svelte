<script>
  import { onMount } from "svelte";
  import Alerts from "./components/Alerts.svelte";
  import Card from "./components/Card.svelte";
  import Window from "./components/window/Window.svelte";
  import { desk, take as board } from "./lib/desk.svelte.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

  let config = $state.raw(null);
  let alerts = $state.raw([]);
  let card = $state.raw(null);
  let holding = $state(false);
  let hidden = $state(false);
  // Built with the first opening and there from then on
  let built = $state(false);
  let cards = 0;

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
      document.documentElement.style.setProperty("--ui-scale", String(Math.max(0.7, Math.min(1.5, Number(config?.scale) || 1))));
    })();
    return stop;
  });
</script>

{#if config}
  <Alerts {config} list={alerts} {holding} shown={!hidden && !desk.open} />
  <div class="dock {config.card.place}" style="bottom:{config.card.bottom}%">
    {#key card?.key}{#if card}<Card {config} {card} />{/if}{/key}
  </div>
  {#if built}<Window {config} />{/if}
{/if}

<style>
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
