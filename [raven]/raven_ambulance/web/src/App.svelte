<script>
  import { onMount } from "svelte";
  import Buttons from "./components/Buttons.svelte";
  import Line from "./components/Line.svelte";
  import Ring from "./components/Ring.svelte";
  import Battle from "./components/Battle.svelte";
  import Duty from "./components/Duty.svelte";
  import Window from "./components/window/Window.svelte";
  import { desk, take as board } from "./lib/desk.svelte.js";
  import { buttons } from "./lib/view.js";
  import { dissolve, rise } from "./lib/motion.js";
  import { fetchNui, inGame, onNuiMessage } from "./lib/nui.js";

  const LOOKS = { line: Line, ring: Ring, battle: Battle };
  // How wide the panel is, and with more buttons than it was made for
  const WIDTH = { line: [720, 4, 900], ring: [640, 3, 860], battle: [720, 3, 900] };

  let config = $state.raw(null);
  let view = $state.raw(null);
  let near = $state(false);
  let team = $state.raw(null);
  let watched = $state(false);
  let hold = $state.raw({ key: null, ms: 0 });
  let hidden = $state(false);
  let line = $state.raw(null);
  let offer = $state.raw(null);
  let job = $state.raw(null);
  let queue = $state.raw(null);
  let far = $state(null);
  let paused = $state(false);
  // Built with the first opening and there from then on
  let built = $state(false);
  let at = 0;
  let gone = $state(0);

  const passed = () => (performance.now() - at) / 1000;

  function take({ action, view: next, value }) {
    if (action === "show") {
      if (!view) {
        near = false;
        line = null;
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
    else if (action === "line") line = value;
    else if (action === "board") {
      built ||= Boolean(value);
      board(value, config?.window);
    } else if (action === "offer") offer = value ? { ...value, at: performance.now() } : null;
    else if (action === "job") job = value ? { ...value, at: performance.now() } : null;
    else if (action === "queue") queue = value || null;
    else if (action === "cards") offer = job = queue = null;
    else if (action === "far") far = value === false ? null : value;
    else if (action === "cardsHidden") paused = value;
    else if (action === "team") team = value;
    else if (action === "watch") watched = value;
    else if (action === "hold") hold = value;
    else if (action === "hidden") hidden = value;
    else if (action === "moved" && view) view = { ...view, moveIn: value + passed() };
  }

  $effect(() => {
    if (!view || hidden) return undefined;
    gone = passed();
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

  const list = $derived(view && config ? buttons(view, gone, config, team) : []);
  const Look = $derived(view ? (LOOKS[view.style] ?? Line) : null);
  const width = $derived.by(() => {
    const [usual, many, wide] = WIDTH[view?.style] ?? WIDTH.line;
    return (view?.mode?.actions.length ?? 0) > many ? wide : usual;
  });
</script>

{#if config && view}
  <main class:hidden in:dissolve={{ duration: 400 }} out:dissolve={{ duration: 220 }}>
    {#key view.style}
      <div class="dock r-cap" style:--w={width} in:rise={{ delay: 60 }} out:dissolve={{ duration: 120 }}>
        <div class="pane">
          <Look {view} {gone} {config} {near} {line} {team} {watched} {hidden} />
          <Buttons {list} keys={view.keys} {hold} />
        </div>
      </div>
    {/key}
  </main>
{/if}

{#if config?.window}
  <Duty {config} {offer} {job} {queue} meters={far} shown={!paused && !desk.open && !view} />
  {#if built}<Window {config} />{/if}
{/if}

<style>
  main {
    position: absolute;
    inset: 0;
    background: radial-gradient(70% 75% at 50% 45%, transparent 35%, rgba(5, 7, 12, 0.72)), linear-gradient(0deg, rgba(5, 7, 12, 0.72), transparent 34%);
    transition: opacity 150ms var(--ease);
  }

  main.hidden {
    opacity: 0;
  }

  .dock {
    position: absolute;
    left: calc(50% - var(--w) / 2 * var(--u));
    bottom: calc(54 * var(--u));
    width: calc(var(--w) * var(--u));
    border-radius: calc(20 * var(--u));
    background: radial-gradient(calc(360 * var(--u)) calc(150 * var(--u)) at 6% 0, var(--wash), transparent 72%), radial-gradient(calc(360 * var(--u)) calc(150 * var(--u)) at 100% 100%, var(--wash), transparent 72%), rgba(8, 11, 18, 0.72);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), 0 0 0 calc(4 * var(--u)) var(--frame-ring);
  }

  .pane {
    border-radius: calc(20 * var(--u));
    overflow: hidden;
  }
</style>
