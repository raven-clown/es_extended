<script>
  import Pick from "./Pick.svelte";
  import Segmented from "./Segmented.svelte";
  import Sign from "./Sign.svelte";
  import { ending, time, when } from "../../lib/desk.js";
  import { desk, page, read } from "../../lib/desk.svelte.js";
  import { num } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";

  let { shown, setup, config, onmark } = $props();

  const L = $derived(config.locale);
  let who = $state("all");
  let zone = $state(0);
  let span = $state(0);
  let rows = $state.raw([]);
  let further = $state(false);
  let state = $state("new");
  let list;
  let turn = 0;
  let loading = false;

  const may = $derived(setup.blacklist && read.board.me.may);
  const ask = () => ({ mine: who === "mine", failed: who === "failed", zone: zone || undefined, span: span || undefined });

  async function load() {
    const mine = (turn += 1);
    loading = false;
    const answer = await page("history", ask());
    if (mine !== turn) return;
    rows = answer?.rows ?? [];
    further = answer?.more === true;
    state = answer ? "here" : "failed";
    list?.scrollTo(0, 0);
  }

  async function older() {
    const last = rows.at(-1);
    if (!further || loading || !last || list.scrollHeight - list.clientHeight - list.scrollTop > 400) return;
    const mine = turn;
    loading = true;
    const answer = await page("history", { ...ask(), ended: last.at, id: last.id });
    if (mine !== turn) return;
    loading = false;
    if (!answer) return;
    rows = [...rows, ...answer.rows];
    further = answer.more === true;
  }

  $effect(() => {
    void [who, zone, span];
    if (shown) load();
  });

  const where = (row) => (typeof row.zone === "number" ? setup.zones?.[row.zone - 1]?.label : row.zone) ?? "";
</script>

<div class="table" style="--cols:{(setup.zones?.length ? '1.05fr 1.5fr 1.5fr 1.15fr' : '1.05fr 1.7fr 1.7fr') + ' .6fr .6fr .8fr 1.4fr calc(34 * var(--u))'}">
  <div class="filters">
    <Segmented items={[{ name: "all", label: L.show_all }, { name: "mine", label: L.show_mine }, { name: "failed", label: L.show_failed }]} value={who} onchange={(name) => (who = name)} />
    <span class="grow"></span>
    {#if setup.zones?.length}
      <div class="wide"><Pick end value={zone} items={[{ value: 0, label: L.every_zone }, ...setup.zones.map((entry, i) => ({ value: i + 1, label: entry.label }))]} onpick={(value) => (zone = value)} /></div>
    {/if}
    <div class="wide"><Pick end value={span} items={[{ value: 0, label: L.any_time }, { value: 1, label: L.today }, { value: 2, label: L.this_week }, { value: 3, label: L.this_month }]} onpick={(value) => (span = value)} /></div>
  </div>
  <div class="names">
    <span>{L.col_time}</span><span>{L.col_patient}</span><span>{L.col_medic}</span>{#if setup.zones?.length}<span>{L.col_zone}</span>{/if}<span class="end">{L.col_arrive}</span><span class="end">{L.col_finish}</span><span class="end">{L.col_fee}</span><span class="state">{L.col_state}</span><span></span>
  </div>
  <div class="lines" bind:this={list} onscroll={older} use:more>
    {#if state === "new"}
      {#if shown}<div class="ghosts">{#each { length: 9 } as _, i (i)}<i></i>{/each}</div>{/if}
    {:else}
      {#each rows as row (row.id)}
        {@const end = ending(row, L)}
        <div class="line" in:dissolve>
          <span class="dim">{when(row.at, desk.now, L)}</span>
          <b>{row.name}</b>
          <span>{row.medic ?? ""}{#if row.helpers}<small>{row.helpers.join(", ")}</small>{/if}</span>
          {#if setup.zones?.length}<span class="dim">{where(row)}</span>{/if}
          <span class="end">{time(row.arrive)}</span><span class="end">{time(row.finish)}</span>
          <span class="end">{row.fee > 0 ? config.currency + num(row.fee) : ""}</span>
          <span class="state {end.look}">{end.text}</span>
          {#if may && row.who}<button type="button" onclick={() => onmark({ who: row.who, name: row.name })} aria-label={L.mark} title={L.mark}><Sign name="flag" size={16} /></button>{/if}
        </div>
      {:else}
        <div class="none" in:dissolve><Sign name={state === "failed" ? "x" : "check"} size={30} />{state === "failed" ? L.failed : L.no_history}</div>
      {/each}
    {/if}
  </div>
</div>

<style>
  .wide {
    width: calc(190 * var(--u));
  }
  .state {
    padding-left: calc(22 * var(--u));
    color: var(--muted);
  }
  .names .state {
    color: inherit;
  }
  .good {
    color: var(--ok);
  }
  .open {
    color: var(--warn);
  }
  .line button {
    display: grid;
    place-items: center;
    height: calc(34 * var(--u));
    padding: 0;
    border: 0;
    border-radius: calc(7 * var(--u));
    background: none;
    color: var(--text-2);
    opacity: 0;
    cursor: pointer;
    transition: opacity var(--dur-fast) var(--ease), background-color var(--dur-fast) var(--ease);
  }
  .line:hover button,
  .line button:focus-visible {
    opacity: 1;
  }
  .line button:hover {
    background: rgba(255, 255, 255, 0.1);
  }
</style>
