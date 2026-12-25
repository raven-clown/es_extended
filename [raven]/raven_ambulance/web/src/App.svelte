<script>
  import { onMount } from "svelte";
  import Line from "./components/Line.svelte";
  import Ring from "./components/Ring.svelte";
  import Battle from "./components/Battle.svelte";
  import { cards } from "./lib/view.js";
  import { dissolve } from "./lib/motion.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

  const LOOKS = { line: Line, ring: Ring, battle: Battle };

  let config = $state.raw(null);
  let view = $state.raw(null);
  let near = $state(false);
  let team = $state.raw(null);
  let watched = $state(false);
  let hold = $state.raw({ key: null, ms: 0 });
  let hidden = $state(false);
  let at = 0;
  let gone = $state(0);

  const passed = () => (performance.now() - at) / 1000;

  function take({ action, view: next, value }) {
    if (action === "show") {
      if (!view) {
        near = false;
        team = null;
        watched = false;
        hidden = false;
        hold = { key: null, ms: 0 };
      }
      at = performance.now();
      gone = 0;
      view = next;
    } else if (action === "hide") view = null;
    else if (action === "near") near = value;
    else if (action === "team") team = value;
    else if (action === "watch") watched = value;
    else if (action === "hold") hold = value;
    else if (action === "hidden") hidden = value;
    else if (action === "moved" && view) view = { ...view, moveIn: value + passed() };
  }

  $effect(() => {
    if (!view) return undefined;
    const timer = setInterval(() => (gone = passed()), 200);
    return () => clearInterval(timer);
  });

  onMount(() => {
    const stop = onNuiMessage(take);
    (async () => {
      if (inGame) config = await fetchNui("ready");
      else {
        const mock = await import("./lib/mock.js");
        config = mock.config;
        mock.play(take);
      }
      document.documentElement.style.setProperty("--ui-scale", String(Math.max(0.8, Math.min(1.3, Number(config?.scale) || 1))));
    })();
    return stop;
  });

  const list = $derived(view && config ? cards(view, gone, config, team) : []);
  const Look = $derived(view ? (LOOKS[view.style] ?? Line) : null);
</script>

{#if config && view}
  <main class:hidden in:dissolve={{ duration: 400 }} out:dissolve={{ duration: 220 }}>
    {#key view.style}
      <div class="look" in:dissolve={{ duration: 250 }} out:dissolve={{ duration: 180 }}>
        <Look {view} {gone} {config} {near} {team} {watched} {hold} {list} />
      </div>
    {/key}
  </main>
{/if}

<style>
  main,
  .look {
    position: absolute;
    inset: 0;
    overflow: hidden;
  }

  main {
    transition: opacity 150ms var(--ease);
  }

  main.hidden {
    opacity: 0;
  }
</style>
