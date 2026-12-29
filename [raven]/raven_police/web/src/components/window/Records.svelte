<script>
  import { untrack } from "svelte";
  import { flip } from "svelte/animate";
  import Person from "./Person.svelte";
  import Search from "./Search.svelte";
  import Segmented from "./Segmented.svelte";
  import { listOf, remains } from "../../lib/charge.js";
  import { desk, page } from "../../lib/desk.svelte.js";
  import { fill, letters } from "../../lib/format.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";

  let { shown, config, me } = $props();

  const L = $derived(config.locale);
  const glide = { duration: () => (reduced() ? 0 : 250), easing: glideOut };
  // ms after the last letter until the server is asked
  const TYPING = 280;

  let rows = $state.raw([]);
  let state = $state("new");
  let counts = $state.raw([]);
  // The server found more than it sends
  let rest = $state(false);
  let kind = $state(0);
  let text = $state("");
  let who = $state(null);
  // What is on the right. It stays until the next one is there
  let person = $state.raw(null);
  let lost = $state(false);
  let turn = 0;
  let asked = 0;
  let before = "";

  async function load() {
    const mark = (turn += 1);
    const answer = await page("people", { text: text.trim() || undefined, kind: kind || undefined });
    if (mark !== turn) return;
    if (answer) {
      rows = answer.rows;
      counts = listOf(answer.counts);
      rest = answer.more === true;
    }
    state = answer ? "here" : rows.length ? state : "failed";
    if (who === null && rows.length) pick(rows[0].who);
  }

  async function pick(number) {
    who = number;
    const mark = (asked += 1);
    const answer = await page("person", { who: number });
    if (mark !== asked) return;
    lost = !answer;
    if (answer) person = { ...answer, who: number, key: mark };
  }

  function changed() {
    load();
    pick(who);
  }

  $effect(() => {
    void kind;
    const typed = text !== before;
    before = text;
    if (!shown) return;
    const timer = setTimeout(load, typed ? TYPING : 0);
    return () => clearTimeout(timer);
  });

  $effect(() => {
    if (shown) untrack(() => who !== null && pick(who));
  });

  const tabs = $derived([
    { name: 0, label: L.all_people },
    ...(config.wanted ? [{ name: 1, label: fill(L.warrants, { n: counts[0] ?? "" }).trim() }] : []),
    ...(config.wanted?.watch ? [{ name: 2, label: fill(L.watches, { n: counts[1] ?? "" }).trim() }] : []),
  ]);
</script>

<div class="records">
  <section>
    <Search bind:value={text} hint={L.search_people} />
    {#if tabs.length > 1}<div class="kinds"><Segmented items={tabs} value={kind} onchange={(name) => (kind = name)} /></div>{:else}<div class="gap"></div>{/if}
    <div class="list" use:more>
      {#if state === "new"}
        {#if shown}<div class="ghosts">{#each { length: 7 } as _, i (i)}<i></i>{/each}</div>{/if}
      {:else}
        {#each rows as row (row.who)}
          <div class="tile" class:chosen={who === row.who} animate:flip={glide} in:dissolve>
            <button type="button" aria-pressed={who === row.who} onclick={() => who !== row.who && pick(row.who)}>
              <span class="face">{letters(row.name)}</span>
              <span class="name"><b class="cut">{row.name}</b>{#if row.reason || row.id}<small class="cut">{row.reason ?? fill(L.here, { n: row.id })}</small>{/if}</span>
              {#if row.kind}<span class="end"><em class="chip" class:bad={row.kind === 1}>{row.kind === 1 ? L.warrant : L.watch}</em><small>{remains(row.till, desk.now, L)}</small></span>{/if}
            </button>
          </div>
        {:else}
          <div class="none all" in:dissolve>
            {#if state === "failed"}<b>{L.failed}</b><button type="button" class="act" onclick={load}>{L.again}</button>{:else}<b>{L.no_people}</b>{/if}
          </div>
        {/each}
        {#if rest && rows.length}<p class="rest" in:dissolve>{L.more_people}</p>{/if}
      {/if}
    </div>
  </section>
  <div class="stack">
    {#key person?.who}
      <div class="page" in:dissolve={{ duration: 220 }} out:dissolve={{ duration: 150 }}>
        {#if person}
          <Person {person} {config} {me} onchange={changed} />
        {:else if shown && !lost && (state === "new" || who !== null)}
          <div class="ghosts big"><i></i><i></i><i></i></div>
        {:else if rows.length}
          <div class="none all" in:dissolve><b>{lost ? L.failed : L.no_person}</b></div>
        {/if}
      </div>
    {/key}
  </div>
</div>

<style>
  .records {
    display: grid;
    grid-template-columns: calc(430 * var(--u)) minmax(0, 1fr);
    gap: calc(24 * var(--u));
    height: 100%;
    padding: calc(20 * var(--u)) calc(22 * var(--u)) 0;
  }
  section {
    display: flex;
    flex-direction: column;
    min-width: 0;
    min-height: 0;
  }
  .kinds,
  .gap {
    flex: none;
    margin: calc(12 * var(--u)) 0;
  }
  .gap {
    height: 0;
    margin: calc(6 * var(--u)) 0;
  }
  .list {
    position: relative;
    flex: 1;
    min-height: 0;
    padding-bottom: calc(18 * var(--u));
    overflow-y: auto;
  }
  .tile {
    margin-bottom: calc(6 * var(--u));
  }
  .tile > button {
    height: calc(74 * var(--u));
  }
  .rest {
    margin: calc(12 * var(--u)) 0 0;
    text-align: center;
    font-size: calc(14 * var(--u));
    color: var(--muted);
  }
  .face {
    flex: none;
    display: grid;
    place-items: center;
    width: calc(44 * var(--u));
    height: calc(44 * var(--u));
    border-radius: 50%;
    background: radial-gradient(circle at 50% 0, #1b202c, #05070c 75%);
    font: 600 calc(16 * var(--u)) / 1 var(--font-head);
    color: var(--text);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--accent-rgb), 0.75), 0 0 calc(12 * var(--u)) rgba(var(--accent-rgb), 0.22);
  }
  .name {
    flex: 1;
    min-width: 0;
  }
  b {
    display: block;
    font: 600 calc(16.5 * var(--u)) / 1.4 var(--font-head);
  }
  small {
    display: block;
    font-size: calc(14 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  .end {
    flex: none;
    display: grid;
    justify-items: end;
    gap: calc(3 * var(--u));
  }
  em {
    font-style: normal;
  }
  .stack {
    display: grid;
    min-height: 0;
  }
  .page {
    grid-area: 1 / 1;
    position: relative;
    min-width: 0;
    min-height: 0;
  }
  .all {
    position: absolute;
    inset: 0;
    gap: calc(14 * var(--u));
  }
  .ghosts i {
    height: calc(74 * var(--u));
    margin-bottom: calc(6 * var(--u));
  }
  .big i {
    height: calc(88 * var(--u));
    margin-bottom: calc(12 * var(--u));
  }
  .big i:first-child {
    height: calc(146 * var(--u));
  }
  .big i:last-child {
    height: calc(440 * var(--u));
  }
</style>
