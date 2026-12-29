<script>
  import { untrack } from "svelte";
  import { flip } from "svelte/animate";
  import SubtleNumber from "../SubtleNumber.svelte";
  import Pick from "./Pick.svelte";
  import Search from "./Search.svelte";
  import Segmented from "./Segmented.svelte";
  import { brief, left, placed } from "../../lib/charge.js";
  import { desk, page } from "../../lib/desk.svelte.js";
  import { fill, when } from "../../lib/format.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";

  let { shown, config, me } = $props();

  const L = $derived(config.locale);
  const glide = { duration: () => (reduced() ? 0 : 250), easing: glideOut };

  let rows = $state.raw([]);
  let state = $state("new");
  let got = $state(0);
  let place = $state("all");
  let text = $state("");
  // { who, free, minutes, reason } the one whose time is changed
  let form = $state(null);
  let busy = $state(false);
  let turn = 0;

  async function load() {
    const mark = (turn += 1);
    const answer = await page("prisoners");
    if (mark !== turn) return;
    if (answer) {
      rows = answer.rows;
      got = desk.now;
    }
    state = answer ? "here" : rows.length ? state : "failed";
    if (form && !rows.some((row) => row.who === form.who)) form = null;
  }

  $effect(() => {
    void desk.jail;
    if (shown) untrack(load);
  });

  const seconds = (row) => left(row, Math.max(0, desk.now - got), config.jail.run);
  const alive = $derived(rows.filter((row) => seconds(row) > 0));
  const rooms = $derived([...new Set(alive.map((row) => row.place))].sort((a, b) => String(a).localeCompare(String(b), "en", { numeric: true })));
  const filters = $derived([{ name: "all", label: state === "here" ? fill(L.everybody_in, { n: alive.length }) : L.all_people }, ...rooms.map((name) => ({ name, label: `${placed(name, config.prisons)} ${alive.filter((row) => row.place === name).length}` }))]);
  const list = $derived(alive.filter((row) => (place === "all" || row.place === place) && row.name.toLowerCase().includes(text.trim().toLowerCase())).sort((a, b) => b.since - a.since || a.who - b.who));

  $effect(() => {
    if (place !== "all" && !rooms.includes(place)) place = "all";
  });

  const away = (row) => (config.jail.run ? L.away_runs : L.away);
  const open = (row, free) => (form = form?.who === row.who && form.free === free ? null : { who: row.who, free, minutes: "", reason: "" });
  const good = $derived(form && !busy && [...form.reason.trim()].length >= config.jail.reason && (form.free || Number(form.minutes) >= 1));

  async function send() {
    if (!good) return;
    busy = true;
    const { who, free, minutes, reason } = form;
    const answer = await page(free ? "free" : "shorten", { who, reason, minutes: free ? undefined : Number(minutes) });
    busy = false;
    if (!answer) return;
    form = null;
    load();
  }

  function key(e) {
    if (e.key === "Enter") send();
    if (e.key !== "Escape") return;
    e.stopPropagation();
    form = null;
  }

  const focus = (node) => node.focus({ preventScroll: true });
</script>

<div class="prisoners">
  <div class="bar">
    {#if filters.length > 5}
      <div class="many"><Pick value={place} items={filters.map(({ name, label }) => ({ value: name, label }))} onpick={(value) => (place = value)} /></div>
    {:else}
      <Segmented items={filters} value={place} onchange={(name) => (place = name)} />
    {/if}
    <div class="search"><Search bind:value={text} hint={L.search_name} /></div>
  </div>
  <div class="cells titles"><span>{L.col_name}</span><span>{L.col_charges}</span><span>{L.col_place}</span><span>{L.col_left}</span><span>{L.col_by}</span><span>{L.col_time}</span><span></span></div>
  <div class="list" use:more>
    {#if state === "new"}
      {#if shown}<div class="ghosts">{#each { length: 7 } as _, i (i)}<i></i>{/each}</div>{/if}
    {:else}
      {#each list as row (row.who)}
        {@const time = seconds(row)}
        {@const opened = form?.who === row.who}
        <article class="t-acc" data-open={opened} animate:flip={glide} in:dissolve out:dissolve={{ duration: 120 }}>
          <div class="cells">
            <span><b class="cut">{row.name}</b><small class="cut">{row.id ? fill(L.here, { n: row.id }) : away(row)}</small></span>
            <span class="cut">{brief(row.charges, config.charges, L) || L.no_charge}</span>
            <span class="cut">{placed(row.place, config.prisons)}</span>
            <span class="time" class:away={!row.id && !config.jail.run}>
              <span><b><SubtleNumber value={Math.ceil(time / 60)} format={(n) => fill(L.minutes, { n })} /></b><small>{fill(L.out_of, { n: Math.ceil(row.total / 60) })}</small></span>
              <i class="r-bar"><i style="transform:translateX({(Math.min(1, time / Math.max(1, row.total)) - 1) * 100}%)"></i></i>
            </span>
            <span class="cut">{row.by ?? ""}</span>
            <span class="cut">{when(row.since, desk.now, L)}</span>
            <span class="acts">
              {#if me.release}
                <button type="button" class="act" class:on={opened && !form.free} onclick={() => open(row, false)}>{L.shorten}</button>
                <button type="button" class="act" class:on={opened && form.free} onclick={() => open(row, true)}>{L.free}</button>
              {/if}
            </span>
          </div>
          <div class="t-acc-panel">
            <div class="t-acc-panel-inner" inert={!opened}>
              {#if opened}
                <!-- svelte-ignore a11y_no_static_element_interactions -->
                <div class="form" onkeydown={key} out:dissolve={{ duration: 150 }}>
                  {#key form.free}
                    {#if !form.free}<label class="field short"><input use:focus bind:value={() => form?.minutes ?? "", (value) => (form.minutes = value.replace(/\D/g, ""))} inputmode="numeric" maxlength="5" placeholder={L.how_many} aria-label={L.how_many} /></label>{/if}
                    {#if form.free}<label class="field"><input use:focus bind:value={() => form?.reason ?? "", (value) => (form.reason = value)} maxlength="100" placeholder={L.reason} aria-label={L.reason} /></label>{:else}<label class="field"><input bind:value={() => form?.reason ?? "", (value) => (form.reason = value)} maxlength="100" placeholder={L.reason} aria-label={L.reason} /></label>{/if}
                  {/key}
                  <button type="button" class="act go" disabled={!good} onclick={send}>{form.free ? L.free : L.shorten}</button>
                  <button type="button" class="act" onclick={() => (form = null)}>{L.cancel}</button>
                </div>
              {/if}
            </div>
          </div>
        </article>
      {:else}
        <div class="none all" in:dissolve>
          {#if state === "failed"}<b>{L.failed}</b><button type="button" class="act" onclick={load}>{L.again}</button>{:else}<b>{rows.length ? L.no_people : L.nobody_in}</b>{/if}
        </div>
      {/each}
    {/if}
  </div>
</div>

<style>
  .prisoners {
    display: flex;
    flex-direction: column;
    height: 100%;
    padding: calc(20 * var(--u)) calc(22 * var(--u)) 0;
  }
  .bar {
    position: relative;
    z-index: 2;
    flex: none;
    display: flex;
    align-items: center;
    justify-content: space-between;
  }
  .search {
    width: calc(320 * var(--u));
  }
  .many {
    width: calc(260 * var(--u));
  }
  .cells {
    display: grid;
    grid-template-columns: 1.35fr 1.5fr calc(152 * var(--u)) 1.4fr 1fr 0.9fr calc(206 * var(--u));
    align-items: center;
    column-gap: calc(24 * var(--u));
    height: calc(74 * var(--u));
    padding: 0 calc(18 * var(--u));
    font-size: calc(15.5 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }
  .cells > * {
    min-width: 0;
  }
  .titles {
    flex: none;
    height: calc(56 * var(--u));
    font-size: calc(14.5 * var(--u));
    color: var(--muted);
  }
  .list {
    position: relative;
    flex: 1;
    min-height: 0;
    padding-bottom: calc(18 * var(--u));
    overflow-y: auto;
  }
  article {
    background: rgba(255, 255, 255, 0.035);
    border-radius: calc(14 * var(--u));
    margin-bottom: calc(5 * var(--u));
  }
  article b {
    display: block;
    font: 600 calc(16 * var(--u)) / 1.45 var(--font-head);
    color: var(--text);
  }
  small {
    display: block;
    font-size: calc(14 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  .time > span {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    margin-bottom: calc(6 * var(--u));
  }
  .time > i {
    display: block;
    height: calc(6 * var(--u));
    background: rgba(255, 255, 255, 0.11);
  }
  .time i i {
    transition: transform 1s linear;
  }
  .away i i {
    --fill: #6d7390;
  }
  .acts {
    display: flex;
    justify-content: flex-end;
    gap: calc(6 * var(--u));
  }
  .acts .act {
    height: calc(38 * var(--u));
    padding: 0 calc(13 * var(--u));
  }
  .acts .on {
    background: rgba(var(--accent-rgb), 0.24);
    color: var(--text);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .t-acc-panel-inner {
    min-width: 0;
  }
  .form {
    display: flex;
    gap: calc(8 * var(--u));
    padding: 0 calc(18 * var(--u)) calc(18 * var(--u));
  }
  .form .act {
    height: calc(44 * var(--u));
  }
  .form label {
    flex: 1;
  }
  .form .short {
    flex: 0 0 calc(200 * var(--u));
  }
  .form input {
    width: 100%;
    height: calc(44 * var(--u));
    padding: 0 calc(14 * var(--u));
    border: 0;
    outline: none;
    background: none;
    color: var(--text);
    font: 500 calc(15.5 * var(--u)) / 1.5 var(--font-body);
  }
  .form input::placeholder {
    color: var(--muted);
  }
  .all {
    position: absolute;
    inset: 0;
    gap: calc(14 * var(--u));
  }
  .ghosts i {
    height: calc(58 * var(--u));
    margin: calc(10 * var(--u)) 0 calc(20 * var(--u));
  }
</style>
