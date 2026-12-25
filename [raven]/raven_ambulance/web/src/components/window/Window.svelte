<script>
  import { untrack } from "svelte";
  import Blacklist from "./Blacklist.svelte";
  import Cases from "./Cases.svelte";
  import Crew from "./Crew.svelte";
  import History from "./History.svelte";
  import Map from "./Map.svelte";
  import Segmented from "./Segmented.svelte";
  import Sign from "./Sign.svelte";
  import Stats from "./Stats.svelte";
  import { cases } from "../../lib/desk.js";
  import { close, desk, read, tabs } from "../../lib/desk.svelte.js";
  import { painted } from "../../lib/motion.js";

  let { config } = $props();

  const setup = $derived(config.window);
  const L = $derived(config.locale);
  const board = $derived(read.board);
  const list = $derived(setup.dispatch ? cases(board, desk.sort, desk.now) : []);
  let map = $state();
  // Built when they are looked at the first time, and there from then on
  let seen = $state({});
  // The page in front. A new one is drawn before it comes in, otherwise it has nothing to come in from
  let front = $state("");

  $effect(() => {
    const tab = desk.tab;
    if (!desk.open || !tab) return undefined;
    if (untrack(() => seen[tab])) {
      front = tab;
      return undefined;
    }
    seen[tab] = true;
    return painted(() => (front = tab));
  });

  $effect(() => {
    if (desk.selected === null || !list.some((entry) => entry.n === desk.selected)) desk.selected = list[0]?.n ?? null;
  });

  function pick(entry) {
    desk.selected = entry.n;
    map?.show(entry);
  }

  function mark(target) {
    desk.target = target;
    desk.tab = "blacklist";
  }

  const key = (e) => e.key === "Escape" && close();
</script>

<svelte:window onkeydown={key} />

<div class="stage" class:draw={desk.open && !front} class:open={desk.open && front} inert={!desk.open}>
  <div class="frame">
    <main>
      <header>
        <span class="mark"><Sign name="cross" size={22} /></span>
        <h1>{L.title}</h1>
        <Segmented items={tabs(setup).map((name) => ({ name, label: L[`tab_${name}`] }))} value={desk.tab} onchange={(name) => (desk.tab = name)} />
        <span class="grow"></span>
        <button type="button" class="act square" onclick={close} aria-label={L.close}><Sign name="x" size={20} /></button>
      </header>
      <div class="pages">
        {#if seen.dispatch}
          <div class="page" class:draw={desk.tab === "dispatch" && front !== "dispatch"} class:on={front === "dispatch"} inert={front !== "dispatch"}>
            <Map bind:this={map} {list} {board} {setup} {config} chosen={desk.selected} onpick={pick} />
            <Cases {list} {board} {setup} {L} onpick={pick} onmark={mark} />
            <Crew {board} {setup} {L} />
          </div>
        {/if}
        {#if seen.history}
          <div class="page" class:draw={desk.tab === "history" && front !== "history"} class:on={front === "history"} inert={front !== "history"}><History shown={desk.open && desk.tab === "history"} {setup} {config} onmark={mark} /></div>
        {/if}
        {#if seen.stats}
          <div class="page" class:draw={desk.tab === "stats" && front !== "stats"} class:on={front === "stats"} inert={front !== "stats"}><Stats shown={desk.open && desk.tab === "stats"} {config} /></div>
        {/if}
        {#if seen.blacklist}
          <div class="page" class:draw={desk.tab === "blacklist" && front !== "blacklist"} class:on={front === "blacklist"} inert={front !== "blacklist"}><Blacklist shown={desk.open && desk.tab === "blacklist"} {L} /></div>
        {/if}
      </div>
    </main>
  </div>
</div>

<style>
  .stage {
    /* Fits on screens that are not wide as well */
    --u: calc(min(1vh / 10.8, 1vw / 15.2) * min(var(--ui-scale), 1.2));
    position: absolute;
    inset: 0;
    display: grid;
    place-items: center;
    background: var(--scrim);
    opacity: 0;
    visibility: hidden;
    transition: opacity 150ms var(--ease), visibility 0s 150ms;
  }
  /* Painted already, but not to be seen */
  .stage.draw,
  .page.draw {
    opacity: 0.004;
    visibility: visible;
    transition: none;
  }
  .stage.open {
    opacity: 1;
    visibility: visible;
    transition: opacity 250ms var(--ease);
  }
  .frame {
    width: calc(1460 * var(--u));
    height: calc(862 * var(--u));
    padding: calc(6 * var(--u));
    border-radius: calc(16 * var(--u));
    background: var(--frame);
    box-shadow: inset 0 0 0 1px var(--frame-ring), 0 calc(24 * var(--u)) calc(60 * var(--u)) calc(-20 * var(--u)) rgba(0, 0, 0, 0.7);
    transform: scale(0.96);
    transition: transform 150ms var(--ease);
  }
  .open .frame {
    transform: scale(1);
    transition-duration: 250ms;
  }
  main {
    height: 100%;
    display: flex;
    flex-direction: column;
    overflow: hidden;
    border-radius: calc(11 * var(--u));
    background: rgba(12, 15, 23, 0.9);
  }
  header {
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(14 * var(--u));
    height: calc(66 * var(--u));
    padding: 0 calc(14 * var(--u)) 0 calc(18 * var(--u));
    box-shadow: inset 0 -1px 0 var(--line-strong);
  }
  .mark {
    display: grid;
    place-items: center;
    width: calc(38 * var(--u));
    height: calc(38 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--accent-soft);
    color: var(--accent);
  }
  h1 {
    margin: 0 calc(14 * var(--u)) 0 0;
    font: 600 calc(20 * var(--u)) / 1.5 var(--font-head);
  }
  .grow {
    flex: 1;
  }
  .pages {
    position: relative;
    flex: 1;
    min-height: 0;
  }
  .page {
    position: absolute;
    inset: 0;
    opacity: 0;
    visibility: hidden;
    transition: opacity 150ms var(--ease), visibility 0s 150ms;
  }
  .page.on {
    opacity: 1;
    visibility: visible;
    transition: opacity 250ms var(--ease);
  }
</style>
