<script>
  import { tick } from "svelte";
  import Cases from "./Cases.svelte";
  import Charge from "./Charge.svelte";
  import History from "./History.svelte";
  import Map from "./Map.svelte";
  import Pick from "./Pick.svelte";
  import Prisoners from "./Prisoners.svelte";
  import Quiet from "./Quiet.svelte";
  import Records from "./Records.svelte";
  import Segmented from "./Segmented.svelte";
  import Sign from "./Sign.svelte";
  import { VIEWS, cases } from "../../lib/desk.js";
  import { close, desk, read } from "../../lib/desk.svelte.js";
  import { painted } from "../../lib/motion.js";

  let { config } = $props();

  const L = $derived(config.locale);
  const board = $derived(read.board);
  const list = $derived(cases(board, desk.now, L));
  let map = $state();
  // The first opening is drawn before it comes in, otherwise it has nothing to come in from
  let front = $state(false);
  let filter = $state({ kind: 0, span: 0, who: "all" });
  // The officer whose name was pressed, stays in the list to choose from
  let person = $state(null);

  $effect(() => {
    if (!desk.open) return;
    if (front) return;
    return painted(() => (front = true));
  });

  $effect(() => {
    if (desk.open) tick().then(() => map?.fit());
  });

  $effect(() => {
    if (desk.selected === null || !list.some((entry) => entry.id === desk.selected)) desk.selected = list[0]?.id ?? null;
  });

  function pick(entry) {
    desk.selected = entry.id;
    desk.tab = "now";
    map?.show(entry);
  }

  function only(who, name) {
    person = { value: who, label: name };
    filter.who = who;
  }

  const tabs = $derived([{ name: "now", label: list.length ? `${L.now} ${list.length}` : L.now }, ...(config.history && board.me.history ? [{ name: "history", label: L.history }] : [])]);
  const NAMES = $derived({ board: L.tab_cases, charge: L.tab_charge, prisoners: L.tab_prisoners, records: L.tab_records });
  const views = $derived(VIEWS.filter((name) => board.me[name]));
  // Pages before the open one wait on the left, the others on the right
  const side = (name) => Math.sign(VIEWS.indexOf(name) - VIEWS.indexOf(desk.view));
  const key = (e) => e.key === "Escape" && close();
</script>

<svelte:window onkeydown={key} />

<div class="stage" class:draw={desk.open && !front} class:open={desk.open && front} inert={!desk.open}>
  <div class="frame">
    <main>
      <header>
        <span class="mark"><Sign name="shield" size={23} /></span>
        <h1>{L.title}</h1>
        <nav>{#if views.length > 1}<Segmented plain items={views.map((name) => ({ name, label: NAMES[name] }))} value={desk.view} onchange={(name) => (desk.view = name)} />{/if}</nav>
        <span class="grow"></span>
        <button type="button" class="act square" onclick={close} aria-label={L.close}><Sign name="x" size={20} /></button>
      </header>
      <div class="body">
        {#if board.me.charge}<div class="view" class:on={desk.view === "charge"} class:before={side("charge") < 0} inert={desk.view !== "charge"}><Charge shown={desk.open && desk.view === "charge"} {config} me={board.me} mine={list.find((entry) => entry.state === "mine" && entry.crew[0] === board.me.id)} /></div>{/if}
        {#if board.me.prisoners}<div class="view" class:on={desk.view === "prisoners"} class:before={side("prisoners") < 0} inert={desk.view !== "prisoners"}><Prisoners shown={desk.open && desk.view === "prisoners"} {config} me={board.me} /></div>{/if}
        {#if board.me.records}<div class="view" class:on={desk.view === "records"} class:before={side("records") < 0} inert={desk.view !== "records"}><Records shown={desk.open && desk.view === "records"} {config} me={board.me} /></div>{/if}
        {#if board.me.board}<div class="view" class:on={desk.view === "board"} class:before={side("board") < 0} inert={desk.view !== "board"}>
        <Map bind:this={map} {list} {board} {config} chosen={desk.selected} onpick={pick} />
        <section>
          <div class="bar">
            <Segmented items={tabs} value={desk.tab} onchange={(name) => (desk.tab = name)} />
            <span class="grow"></span>
            <div class="tools">
              <div class="side" class:on={desk.tab === "now"} inert={desk.tab !== "now"}>{#if config.cards && board.me.take}<Quiet kinds={config.kinds} {L} />{/if}</div>
              {#if config.history}
                <div class="side" class:on={desk.tab === "history"} inert={desk.tab !== "history"}>
                  <div class="pick"><Pick end value={filter.who} items={[{ value: "all", label: L.everybody }, { value: "mine", label: L.mine }, ...(person ? [person] : [])]} onpick={(value) => (filter.who = value)} /></div>
                  <div class="pick"><Pick end value={filter.kind} items={[{ value: 0, label: L.all_kinds }, ...config.kinds.map((label, i) => ({ value: i + 1, label }))]} onpick={(value) => (filter.kind = value)} /></div>
                  <div class="pick"><Pick end value={filter.span} items={[{ value: 0, label: L.ever }, { value: 1, label: L.today }, { value: 2, label: L.week }, { value: 3, label: L.month }]} onpick={(value) => (filter.span = value)} /></div>
                </div>
              {/if}
            </div>
          </div>
          <div class="pages">
            <div class="page" class:on={desk.tab === "now"} inert={desk.tab !== "now"}><Cases {list} {board} {config} onpick={pick} /></div>
            {#if config.history}
              <div class="page late" class:on={desk.tab === "history"} inert={desk.tab !== "history"}><History shown={desk.open && desk.tab === "history"} {filter} {config} onwho={only} /></div>
            {/if}
          </div>
        </section>
        </div>{/if}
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
  .stage.draw {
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
    margin: 0;
    font: 600 calc(20 * var(--u)) / 1.5 var(--font-head);
  }
  .grow {
    flex: 1;
  }
  .body {
    position: relative;
    flex: 1;
    min-height: 0;
  }
  nav {
    margin-left: calc(12 * var(--u));
  }
  .view {
    position: absolute;
    inset: 0;
    opacity: 0;
    visibility: hidden;
    transform: translateX(calc(18 * var(--u)));
    transition: opacity 150ms var(--ease), transform 250ms var(--ease), visibility 0s 150ms;
  }
  .view.before {
    transform: translateX(calc(-18 * var(--u)));
  }
  .view.on {
    opacity: 1;
    visibility: visible;
    transform: none;
    transition: opacity 250ms var(--ease), transform 250ms var(--ease);
  }
  section {
    position: absolute;
    left: calc(20 * var(--u));
    top: calc(18 * var(--u));
    bottom: 0;
    width: calc(736 * var(--u));
    display: flex;
    flex-direction: column;
  }
  .bar {
    position: relative;
    z-index: 2;
    flex: none;
    display: flex;
    align-items: center;
    height: calc(42 * var(--u));
    margin-bottom: calc(14 * var(--u));
  }
  .tools {
    display: grid;
    justify-items: end;
  }
  .side {
    grid-area: 1 / 1;
    display: flex;
    gap: calc(8 * var(--u));
    min-height: calc(42 * var(--u));
    opacity: 0;
    visibility: hidden;
    transition: opacity 150ms var(--ease), visibility 0s 150ms;
  }
  .side.on {
    opacity: 1;
    visibility: visible;
    transition: opacity 250ms var(--ease);
  }
  .pick {
    width: calc(166 * var(--u));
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
    transform: translateX(calc(-14 * var(--u)));
    transition: opacity 150ms var(--ease), transform 250ms var(--ease), visibility 0s 150ms;
  }
  .page.late {
    transform: translateX(calc(14 * var(--u)));
  }
  .page.on {
    opacity: 1;
    visibility: visible;
    transform: none;
    transition: opacity 250ms var(--ease), transform 250ms var(--ease);
  }
</style>
