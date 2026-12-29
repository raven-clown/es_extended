<script>
  import { untrack } from "svelte";
  import Dialog from "./Dialog.svelte";
  import History from "./History.svelte";
  import Members from "./Members.svelte";
  import Overview from "./Overview.svelte";
  import Pay from "./Pay.svelte";
  import Segmented from "./Segmented.svelte";
  import Sign from "./Sign.svelte";
  import { close, read, tabs, win } from "../lib/agency.svelte.js";
  import { painted } from "../lib/motion.js";

  let { config } = $props();

  const PAGES = { overview: Overview, members: Members, pay: Pay, history: History };
  const L = $derived(config.locale);
  const known = $derived(tabs(config));
  // Built when they are looked at the first time, and there from then on
  let seen = $state({});
  // The page in front. A new one is drawn before it comes in, otherwise it has nothing to come in from
  let front = $state("");
  // What has to be confirmed, see Dialog.svelte
  let sure = $state.raw(null);

  const place = (name) => Object.keys(PAGES).indexOf(name);

  $effect(() => {
    const tab = win.tab;
    if (!win.open || !tab) return undefined;
    if (untrack(() => seen[tab])) {
      front = tab;
      return undefined;
    }
    seen[tab] = true;
    return painted(() => (front = tab));
  });

  $effect(() => {
    if (!win.open || (sure?.kind === "kick" && !read.board.rows.has(sure.row.n))) sure = null;
  });

  const key = (e) => e.key === "Escape" && close();
</script>

<svelte:window onkeydown={key} />

<div class="stage" class:draw={win.open && !front} class:open={win.open && front} inert={!win.open}>
  <i class="r-shards"></i>
  <div class="frame r-win r-lit">
    <main>
      <header>
        <span class="r-disc"><Sign name="people" size={21} /></span>
        <h1>{read.board.setup?.label ?? ""}</h1>
        <Segmented items={known.map((name) => ({ name, label: L[`tab_${name}`] }))} value={win.tab} onchange={(name) => (win.tab = name)} />
        <span class="grow"></span>
        <button type="button" class="r-pill close" onclick={close} aria-label={L.close}><b>ESC</b><Sign name="x" size={16} /></button>
      </header>
      <div class="pages">
        {#each Object.entries(PAGES) as [name, Page] (name)}
          {#if seen[name]}
            <div class="page" class:left={place(name) < place(front)} class:right={place(name) > place(front)} class:draw={win.tab === name && front !== name} class:on={front === name} inert={front !== name}>
              <Page {config} shown={win.open && win.tab === name} onsure={(value) => (sure = value)} />
            </div>
          {/if}
        {/each}
      </div>
      <Dialog {config} {sure} onclose={() => (sure = null)} />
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
    transform: scale(0.96);
    transition: transform 150ms var(--ease);
  }
  .open .frame {
    transform: scale(1);
    transition-duration: 250ms;
  }
  main {
    position: relative;
    height: 100%;
    display: flex;
    flex-direction: column;
    overflow: hidden;
    border-radius: calc(15 * var(--u));
  }
  header {
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(18 * var(--u));
    height: calc(66 * var(--u));
    padding: calc(4 * var(--u)) calc(20 * var(--u)) 0 calc(24 * var(--u));
  }
  h1 {
    min-width: 0;
    margin: 0 calc(6 * var(--u)) 0 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(20 * var(--u)) / 1.6 var(--font-head);
    text-shadow: 0 0 calc(12 * var(--u)) rgba(255, 255, 255, 0.35);
  }
  .close {
    flex: none;
    height: calc(38 * var(--u));
    padding: 0 calc(13 * var(--u)) 0 calc(6 * var(--u));
  }
  .close b {
    padding: calc(2 * var(--u)) calc(10 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.1);
    font: 600 calc(13 * var(--u)) / 1.5 var(--font-head);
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
    inset: calc(14 * var(--u)) calc(20 * var(--u)) calc(20 * var(--u));
    opacity: 0;
    visibility: hidden;
    transition: opacity 150ms var(--ease), transform 250ms var(--ease), visibility 0s 150ms;
  }
  .page.left {
    transform: translateX(calc(-14 * var(--u)));
  }
  .page.right {
    transform: translateX(calc(14 * var(--u)));
  }
  .page.on {
    opacity: 1;
    visibility: visible;
    transition: opacity 250ms var(--ease), transform 250ms var(--ease);
  }
</style>
