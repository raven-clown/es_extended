<script>
  import { untrack } from "svelte";
  import { flip } from "svelte/animate";
  import SubtleNumber from "../SubtleNumber.svelte";
  import Pick from "./Pick.svelte";
  import Search from "./Search.svelte";
  import Segmented from "./Segmented.svelte";
  import Sign from "./Sign.svelte";
  import { choices, clamp, money, places, sentence, term } from "../../lib/charge.js";
  import { kind } from "../../lib/desk.js";
  import { desk, page, star, watch } from "../../lib/desk.svelte.js";
  import { fill } from "../../lib/format.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";

  // mine is the own case, the charge can close it
  let { shown, config, me, mine } = $props();

  const L = $derived(config.locale);
  const glide = { duration: () => (reduced() ? 0 : 250), easing: glideOut };

  let rows = $state.raw([]);
  // Whether the server answered once since the page was opened
  let known = $state(false);
  let turn = 0;
  let picked = $state.raw([]);
  let crimes = $state.raw([]);
  let group = $state(0);
  let text = $state("");
  let closes = $state(true);
  // { fine, minutes } while the numbers are changed
  let own = $state(null);
  let where = $state(0);
  let busy = $state(false);

  $effect(() => {
    if (!shown) return;
    watch(true);
    return () => watch(false);
  });

  $effect(() => {
    if (!shown) known = false;
    else if (desk.near) {
      const { ids } = desk.near;
      untrack(() => look(ids));
    }
  });

  async function look(ids) {
    const mark = (turn += 1);
    const answer = ids ? await page("suspects", { near: ids }) : { rows: [] };
    if (mark !== turn) return;
    if (answer) {
      rows = [...answer.rows].sort((a, b) => a.name.localeCompare(b.name));
      picked = picked.filter((id) => rows.some((row) => row.id === id));
    }
    known = true;
  }

  const chosen = $derived(rows.filter((row) => picked.includes(row.id)));
  const sum = $derived(sentence(config, crimes));
  const fine = $derived(own ? clamp(own.fine, sum.fines) : sum.fine);
  const minutes = $derived(own ? clamp(own.minutes, sum.times) : sum.minutes);
  const time = $derived(me.jail ? term(minutes, config.jail) : 0);
  const rooms = $derived(places(config.prisons, time));
  const room = $derived(rooms.find((place) => place.index === where && place.fits) ?? rooms.find((place) => place.fits));
  const key = $derived(text.trim() ? "text" : group);
  const tabs = $derived([{ name: 0, label: L.starred }, ...config.groups.map((label, i) => ({ name: i + 1, label }))]);

  const listed = (at) => choices(config.charges, { group: at === "text" ? 0 : at, text: at === "text" ? text : "", stars: desk.stars });

  function choose(id) {
    if (picked.includes(id)) picked = picked.filter((other) => other !== id);
    else if (config.charge.most === 1) picked = [id];
    else if (picked.length < config.charge.most) picked = [...picked, id];
  }

  function add(index) {
    crimes = crimes.includes(index) ? crimes.filter((other) => other !== index) : [...crimes, index];
    own = null;
  }

  const change = () => (own = own ? null : { fine: sum.fine, minutes: sum.minutes });

  const about = (row) => `${!row.times ? L.before_none : row.times === 1 ? L.before_one : fill(L.before, { n: row.times })}, ${row.owed ? fill(L.owes, { n: money(row.owed, L) }) : L.owes_none}`;

  async function send(jail) {
    if (busy) return;
    busy = true;
    const answer = await page("charge", {
      targets: picked.join(","),
      charges: crimes.join(","),
      fine: own ? fine : undefined,
      minutes: own && jail ? minutes : undefined,
      jail: jail || undefined,
      place: jail ? room?.index : undefined,
      case: me.case && mine && closes ? mine.id : undefined,
    });
    busy = false;
    if (!answer?.done) return;
    picked = [];
    crimes = [];
    own = null;
    if (shown && desk.near) look(desk.near.ids);
  }

  const ready = $derived(!busy && chosen.length > 0 && crimes.length > 0);
</script>

<div class="charge">
  <section class="who">
    <h2>{L.suspects}<small>{fill(L.within, { n: config.charge.distance })}</small></h2>
    <div class="people" use:more>
      {#each rows as row (row.id)}
        <div class="tile person" class:chosen={picked.includes(row.id)} animate:flip={glide} in:dissolve out:dissolve={{ duration: 120 }}>
          <button type="button" role="checkbox" aria-checked={picked.includes(row.id)} onclick={() => choose(row.id)}>
            <i class="check" class:on={picked.includes(row.id)}><Sign name="check" size={18} /></i>
            <span class="name"><b class="cut">{row.name}</b><small>{row.cuffed ? L.cuffed : L.uncuffed}</small></span>
            {#if row.wanted}<em class="chip" class:bad={row.wanted === 1}>{row.wanted === 1 ? L.warrant : L.watch}</em>{/if}
          </button>
        </div>
      {:else}
        {#if known}<div class="none few" in:dissolve>{L.nobody_near}</div>{:else if shown}<div class="ghosts wait"><i></i><i></i></div>{/if}
      {/each}
    </div>
    {#if me.case}
      <h2>{L.their_case}</h2>
      {#if mine}
        <div class="tile person" class:chosen={closes} in:dissolve>
          <button type="button" role="checkbox" aria-checked={closes} onclick={() => (closes = !closes)}>
            <i class="check" class:on={closes}><Sign name="check" size={18} /></i>
            <span class="name"><b class="cut">{mine.n} {kind(mine, config.kinds)}</b><small class="cut">{mine.street}</small></span>
          </button>
        </div>
      {:else}
        <div class="tile person empty" in:dissolve><b>{L.no_case}</b><small>{L.no_case_text}</small></div>
      {/if}
    {/if}
  </section>

  <section class="what">
    <Search bind:value={text} hint={L.search_charges} />
    <div class="groups"><Segmented items={tabs} value={key === "text" ? "" : group} onchange={(name) => ((group = name), (text = ""))} /></div>
    <div class="stack">
      {#key key}
        <div class="list" in:dissolve out:dissolve={{ duration: 120 }} use:more>
          {#each listed(key) as entry (entry.index)}
            {@const on = crimes.includes(entry.index)}
            <div class="tile crime" class:chosen={on} animate:flip={glide}>
              <button type="button" role="checkbox" aria-checked={on} onclick={() => add(entry.index)}>
                <i class="check" class:on><Sign name="check" size={18} /></i>
                <b class="cut">{entry.label}</b>
                <span class="cost">{entry.fine ? money(entry.fine, L) : ""}</span>
                <span class="time">{entry.minutes ? fill(L.minutes, { n: entry.minutes }) : ""}</span>
              </button>
              <button type="button" class="star" class:on={desk.stars[entry.index]} aria-pressed={desk.stars[entry.index] === true} aria-label={L.star} onclick={() => star(entry.index, !desk.stars[entry.index])}><Sign name="star" size={21} /></button>
            </div>
          {:else}
            <div class="none all">{#if key === 0}<b>{L.no_stars}</b>{L.no_stars_text}{:else}<b>{L.empty}</b>{/if}</div>
          {/each}
        </div>
      {/key}
    </div>
  </section>

  <aside>
    <div class="stack head">
      {#key chosen.length === 1 ? chosen[0].id : chosen.length}
        <div in:dissolve out:dissolve={{ duration: 120 }}>
          <h1 class="cut">{chosen.length === 1 ? chosen[0].name : chosen.length ? fill(L.people, { n: chosen.length }) : L.nothing_chosen}</h1>
          <p class="cut">{chosen.length === 1 ? about(chosen[0]) : chosen.map((row) => row.name).join(", ")}</p>
        </div>
      {/key}
    </div>
    <div class="lines" use:more>
      {#each crimes as index (index)}
        <div class="line" animate:flip={glide} in:dissolve><span class="cut">{config.charges[index - 1].label}</span><b>{config.charges[index - 1].fine ? money(config.charges[index - 1].fine, L) : fill(L.minutes, { n: config.charges[index - 1].minutes })}</b></div>
      {:else}
        <div class="none all" in:dissolve><b>{L.chosen_none}</b>{L.chosen_none_text}</div>
      {/each}
    </div>
    <div class="edit">
      {#if me.change}<button type="button" class="act" disabled={!crimes.length} onclick={change}>{own ? L.edit_done : L.edit}</button>{/if}
      {#if chosen.length > 1}<span in:dissolve>{L.each}</span>{/if}
    </div>
    <div class="sums">
      <div class="sum">
        <small>{L.total_fine}</small>
        <div class="stack">
          <strong class:gone={own}><SubtleNumber value={fine} format={(n) => money(n, L)} /></strong>
          <label class="field" class:gone={!own}><input inputmode="numeric" maxlength="10" disabled={!own || !sum.fine} value={own?.fine ?? ""} aria-label={L.total_fine} onchange={(e) => ((own = { ...own, fine: clamp(e.currentTarget.value.replace(/\D/g, ""), sum.fines) }), (e.currentTarget.value = own.fine))} /></label>
        </div>
        <small class="range" class:gone={!own}>{fill(L.range, { least: money(sum.fines.least, L), most: money(sum.fines.most, L) })}</small>
      </div>
      {#if me.jail}
        <div class="sum">
          <small>{L.total_time}</small>
          <div class="stack">
            <strong class:gone={own}><SubtleNumber value={time} format={(n) => fill(L.minutes, { n })} /></strong>
            <label class="field" class:gone={!own}><input inputmode="numeric" maxlength="6" disabled={!own || !sum.minutes} value={own?.minutes ?? ""} aria-label={L.total_time} onchange={(e) => ((own = { ...own, minutes: clamp(e.currentTarget.value.replace(/\D/g, ""), sum.times) }), (e.currentTarget.value = own.minutes))} /></label>
          </div>
          <small class="range" class:gone={!own}>{fill(L.range, { least: sum.times.least, most: fill(L.minutes, { n: sum.times.most }) })}</small>
        </div>
      {/if}
    </div>
    {#if me.jail}
      {#if rooms.length > 1}
        <small class="to">{L.send_to}</small>
        {#if rooms.length > 2}
          <Pick up value={room?.index} items={rooms.filter((place) => place.fits).map((place) => ({ value: place.index, label: place.label }))} onpick={(value) => (where = value)} />
        {:else}
          <div class="rooms"><Segmented items={rooms.map((place) => ({ name: place.index, label: place.label, off: !place.fits }))} value={room?.index} onchange={(name) => (where = name)} /></div>
        {/if}
      {/if}
      <button type="button" class="act go wide" disabled={!ready || !time || !room} onclick={() => send(true)}>{fine || !crimes.length ? L.do_jail : L.do_only_jail}</button>
      <button type="button" class="act wide" disabled={!ready || !fine} onclick={() => send(false)}>{L.do_fine}</button>
    {:else}
      <button type="button" class="act go wide" disabled={!ready} onclick={() => send(false)}>{L.do_fine}</button>
    {/if}
  </aside>
</div>

<style>
  .charge {
    display: grid;
    grid-template-columns: calc(300 * var(--u)) minmax(0, 1fr) calc(370 * var(--u));
    gap: calc(20 * var(--u));
    height: 100%;
    padding: calc(20 * var(--u)) calc(22 * var(--u)) 0;
  }
  section,
  aside {
    display: flex;
    flex-direction: column;
    min-width: 0;
    min-height: 0;
  }
  h2 {
    flex: none;
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    margin: 0 0 calc(12 * var(--u));
    font: 600 calc(17 * var(--u)) / calc(24 * var(--u)) var(--font-head);
  }
  h2 small {
    font: 400 calc(14.5 * var(--u)) / 1.5 var(--font-body);
    color: var(--muted);
  }
  .people {
    position: relative;
    min-height: calc(138 * var(--u));
    max-height: calc(430 * var(--u));
    margin-bottom: calc(18 * var(--u));
    overflow-y: auto;
  }
  .person {
    margin-bottom: calc(6 * var(--u));
  }
  .person > button {
    height: calc(66 * var(--u));
  }
  .name {
    flex: 1;
    min-width: 0;
  }
  .name b {
    display: block;
    font: 600 calc(16 * var(--u)) / 1.4 var(--font-head);
  }
  small {
    display: block;
    font-size: calc(14 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  .empty {
    padding: calc(11 * var(--u)) calc(16 * var(--u));
  }
  .empty b {
    display: block;
    font: 600 calc(15.5 * var(--u)) / 1.45 var(--font-head);
    color: var(--text-2);
  }
  .few {
    height: calc(132 * var(--u));
    border-radius: calc(16 * var(--u));
    background: rgba(255, 255, 255, 0.025);
  }
  .wait i {
    height: calc(66 * var(--u));
    margin-bottom: calc(6 * var(--u));
  }
  .groups {
    flex: none;
    margin: calc(10 * var(--u)) 0 calc(12 * var(--u));
  }
  .stack {
    display: grid;
    min-height: 0;
  }
  .stack > * {
    grid-area: 1 / 1;
    min-width: 0;
    min-height: 0;
  }
  .what .stack {
    flex: 1;
  }
  .list {
    position: relative;
    height: 100%;
    padding-bottom: calc(18 * var(--u));
    overflow-y: auto;
  }
  .crime {
    margin-bottom: calc(6 * var(--u));
  }
  .crime > button:first-child {
    height: calc(54 * var(--u));
    padding-right: calc(52 * var(--u));
  }
  .crime b {
    flex: 1;
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
  }
  .cost,
  .time {
    flex: none;
    text-align: right;
    font-size: calc(15.5 * var(--u));
  }
  .time {
    width: calc(76 * var(--u));
    color: var(--text-2);
  }
  .crime > .star {
    position: absolute;
    right: calc(6 * var(--u));
    top: calc(8 * var(--u));
    display: grid;
    place-items: center;
    width: calc(38 * var(--u));
    height: calc(38 * var(--u));
    padding: 0;
    border-radius: 50%;
    color: rgba(255, 255, 255, 0.22);
    transition: color var(--dur) var(--ease);
  }
  .star:hover {
    color: rgba(255, 255, 255, 0.5);
  }
  .star.on {
    color: var(--warn);
  }
  .star :global(svg path) {
    fill: currentColor;
    fill-opacity: 0;
    transition: fill-opacity var(--dur) var(--ease);
  }
  .star.on :global(svg path) {
    fill-opacity: 1;
  }
  .all {
    height: 100%;
  }
  aside {
    margin-bottom: calc(20 * var(--u));
    padding: calc(22 * var(--u));
    border-radius: calc(18 * var(--u));
    background: var(--glass-panel);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), inset 0 calc(14 * var(--u)) calc(28 * var(--u)) calc(-18 * var(--u)) rgba(0, 0, 0, 0.9);
  }
  .head {
    flex: none;
    height: calc(56 * var(--u));
  }
  h1 {
    margin: 0;
    font: 600 calc(21 * var(--u)) / 1.45 var(--font-head);
  }
  p {
    margin: 0;
    font-size: calc(15 * var(--u));
    line-height: 1.55;
    color: var(--text-2);
  }
  .lines {
    position: relative;
    flex: 1;
    min-height: 0;
    margin-top: calc(12 * var(--u));
    overflow-y: auto;
  }
  .line {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(16 * var(--u));
    height: calc(46 * var(--u));
    box-shadow: inset 0 1px 0 var(--line-strong);
    font-size: calc(15.5 * var(--u));
    line-height: 1.5;
  }
  .line b {
    flex: none;
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
  }
  .edit {
    flex: none;
    display: flex;
    align-items: center;
    justify-content: space-between;
    min-height: calc(38 * var(--u));
    margin: calc(10 * var(--u)) 0 calc(12 * var(--u));
    font-size: calc(14.5 * var(--u));
    color: var(--muted);
  }
  .edit .act {
    height: calc(38 * var(--u));
    padding: 0 calc(14 * var(--u));
  }
  .sums {
    flex: none;
    display: grid;
    grid-template-columns: 1.2fr 1fr;
    gap: calc(16 * var(--u));
  }
  .sum > small,
  .to {
    font-size: calc(15 * var(--u));
    color: var(--text-2);
  }
  .sum .stack {
    align-items: center;
    height: calc(48 * var(--u));
  }
  strong {
    font: 600 calc(31 * var(--u)) / 1.4 var(--font-head);
    white-space: nowrap;
  }
  .sum strong,
  .sum label,
  .range {
    transition: opacity var(--dur) var(--ease);
  }
  .gone {
    opacity: 0;
    pointer-events: none;
  }
  .sum input {
    width: 100%;
    height: calc(44 * var(--u));
    padding: 0 calc(12 * var(--u));
    border: 0;
    outline: none;
    background: none;
    color: var(--text);
    font: 600 calc(21 * var(--u)) / 1.4 var(--font-head);
  }
  .sum .range {
    font-size: calc(13.5 * var(--u));
    white-space: nowrap;
    color: var(--muted);
  }
  .to {
    margin: calc(4 * var(--u)) 0 calc(6 * var(--u));
  }
  .rooms {
    flex: none;
  }
  .wide {
    flex: none;
    height: calc(46 * var(--u));
    margin-top: calc(8 * var(--u));
  }
  .rooms + .wide,
  .sums + .wide {
    margin-top: calc(18 * var(--u));
  }
</style>
