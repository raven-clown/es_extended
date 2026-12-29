<script>
  import { hhmm } from "../../lib/plans.js";
  import Badge from "../Badge.svelte";
  import Icon from "../Icon.svelte";
  import { ask, desk, leaveRoom } from "../../lib/desk.svelte.js";
  import { app } from "../../lib/store.svelte.js";
  import { fetchNui } from "../../lib/nui.js";
  import { pair } from "../../lib/shade.js";
  import { KIT, LOBBY } from "../../lib/rooms.js";
  import { more } from "../../lib/scroll.js";
  import { clock, fill, length } from "../../lib/text.js";

  let { room, L } = $props();

  let sure = $state(false);
  let reason = $state("");
  let copied = $state(false);
  const shades = $derived(pair(room.a.color, room.b.color, app.config.colors));
  const inside = $derived(desk.me.inside === room.code);
  const council = $derived(desk.council && Boolean(app.config.features.council));
  const crew = $derived(desk.crew[room.code]);
  const people = $derived([1, 2].map((side) => (crew?.people ?? []).filter((person) => person.side === side)));
  const lobby = $derived(room.state === LOBBY);
  // A match that runs is only cancelled with a reason
  const why = $derived(!lobby && Boolean(app.config.features.correct));
  const rest = $derived(Math.ceil(Math.max(0, room.till - desk.now) / 1000));
  // One column of tall rows, or more of them for big sides
  const many = $derived(room.size > 6);
  const rates = $derived(Boolean(app.config.features.rates));

  const status = $derived(!lobby ? (room.paused ? L.paused : L.running_now) : room.counting === 2 ? L.stopped : room.counting ? L.starts_in : room.planned ? fill(L.starts_plan, hhmm(room.planned)) : L.starts_or);
  const rules = $derived(
    [
      `${app.config.arenas[room.arena - 1]?.name}, ${fill(L.size_of, room.size, room.size)}`,
      fill(L.rounds_need, room.need),
      fill(L.rule_time, length(room.time, L)),
      room.field + room.base > 0 ? fill(L.rule_break, length(room.field, L), length(room.base, L)) : L.rule_no_break,
      room.weapons === KIT ? fill(L.rule_kit, app.config.kits[room.kit - 1]?.name ?? "") : room.weapons === 1 ? L.rule_melee : L.rule_all,
      room.story && fill(L.rule_story, room.story[0], room.story[1], room.story[2]),
      room.rank && fill(L.rule_rank, room.win),
    ].filter(Boolean),
  );

  function cancel() {
    if (why && !reason.trim()) return;
    if (why) fetchNui("fix", { code: room.code, kind: app.config.logs.cancel, reason: reason.trim() });
    else ask("cancel", room.code);
    sure = false;
    reason = "";
  }

  // The clipboard of the game only takes what was selected on the page
  function copy() {
    const area = document.createElement("textarea");
    area.value = room.code;
    document.body.append(area);
    area.select();
    document.execCommand("copy");
    area.remove();
    copied = true;
    setTimeout(() => (copied = false), 1500);
  }
</script>

<div class="lobby" style="--a:{shades[0].raw.join(',')};--b:{shades[1].raw.join(',')}">
  <div class="top">
    {#each [room.a, room.b] as side, i (i)}
      <div class="team" class:right={i === 1}><Badge {side} size={104} tone={shades[i].main} /><div><b>{side.name}</b><span>{fill(L.count_of, i ? room.countB : room.countA, room.size)}</span></div></div>
      {#if i === 0}<div class="middle"><span>{status}</span><strong>{lobby ? (room.counting && rest < 60 ? rest : clock(rest)) : `${room.scoreA} : ${room.scoreB}`}</strong></div>{/if}
    {/each}
  </div>

  <div class="main">
    {#each people as list, i (i)}
      <div class="people" class:right={i === 1} class:many use:more style="--column:{i === 0 ? 1 : 3}">
        {#each list as person (person.place)}
          <div class="person"><b>{person.name}</b>{#if rates}<span>{person.rate === null || person.rate === undefined || person.rate < 0 ? L.new_here : fill(L.wins, person.rate)}</span>{/if}</div>
        {/each}
        {#if !many}{#each Array.from({ length: Math.max(0, room.size - list.length) }) as _, n (n)}<div class="person empty">{L.free_place}</div>{/each}{/if}
      </div>
    {/each}
    <div class="about">
      {#each rules as rule (rule)}<span>{rule}</span>{/each}
      {#if (crew?.meetings ?? []).length > 0}
        <small>{L.last_met}</small>
        <div class="met">{#each crew.meetings as [a, b, winner], i (i)}<i style="--tone:{winner === 1 ? 'var(--a)' : winner === 2 ? 'var(--b)' : '130,140,160'}">{a} : {b}</i>{/each}</div>
      {/if}
    </div>
  </div>

  <footer>
    {#if inside}<button type="button" class="act" onclick={leaveRoom}>{L.leave_room}</button>{/if}
    <button type="button" class="act" onclick={copy}>{copied ? L.copied : L.copy_code} <b>{room.code}</b><Icon name={copied ? "check" : "copy"} size={16} /></button>
    {#if inside && lobby}<span>{L.may_close}</span>{/if}
    <i class="grow"></i>
    {#if council && sure}
      {#if why}<input class="field" bind:value={reason} maxlength="80" placeholder={L.reason} onkeydown={(e) => e.key === "Enter" && cancel()} />{:else}<span>{L.cancel_sure}</span>{/if}
      <button type="button" class="act" onclick={() => (sure = false)}>{L.cancel_no}</button>
      <button type="button" class="act bad" disabled={why && !reason.trim()} onclick={cancel}>{lobby ? L.cancel_yes : L.cancel_match}</button>
    {:else if council}
      {#if lobby}
        {#if room.counting === true}<button type="button" class="act" onclick={() => ask("stop", room.code)}>{L.stop_count}</button>{:else}<button type="button" class="act" disabled={room.countA === 0 || room.countB === 0} onclick={() => ask("go", room.code)}>{L.start_now}</button>{/if}
      {:else}
        {#if app.config.features.watch && !inside}<button type="button" class="act" onclick={() => ask("watch", room.code)}>{L.watch}</button>{/if}
        <button type="button" class="act" onclick={() => ask(room.paused ? "resume" : "pause", room.code)}>{room.paused ? L.resume_match : L.pause_match}</button>
      {/if}
      <button type="button" class="act" onclick={() => (sure = true)}>{lobby ? L.cancel_room : L.cancel_match}</button>
    {/if}
  </footer>
</div>

<style>
  .lobby {
    position: absolute;
    inset: calc(20 * var(--u)) calc(22 * var(--u)) calc(20 * var(--u));
    display: flex;
    flex-direction: column;
    padding: calc(30 * var(--u)) calc(44 * var(--u)) calc(24 * var(--u));
    border-radius: calc(20 * var(--u));
    background: radial-gradient(46% 100% at 0 20%, rgba(var(--a), 0.62), transparent), radial-gradient(46% 100% at 100% 20%, rgba(var(--b), 0.56), transparent), rgba(3, 5, 9, 0.5);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), inset 0 calc(14 * var(--u)) calc(28 * var(--u)) calc(-18 * var(--u)) rgba(0, 0, 0, 0.9);
  }
  .top,
  .main {
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(330 * var(--u)) minmax(0, 1fr);
  }
  .top {
    flex: none;
    align-items: center;
  }
  .team {
    display: flex;
    align-items: center;
    gap: calc(22 * var(--u));
    min-width: 0;
  }
  .team div {
    min-width: 0;
  }
  .team b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(33 * var(--u)) / 1.4 var(--font-head);
  }
  .team span,
  .middle span {
    font: 400 calc(16.5 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .right {
    flex-direction: row-reverse;
    text-align: right;
  }
  .middle {
    display: grid;
    justify-items: center;
    text-align: center;
  }
  .middle strong {
    font: 600 calc(64 * var(--u)) / 1.1 var(--font-head);
  }
  .main {
    flex: 1;
    min-height: 0;
    margin: calc(20 * var(--u)) 0 calc(18 * var(--u));
  }
  .people {
    grid-column: var(--column);
    grid-row: 1;
    min-height: 0;
    overflow-y: auto;
  }
  .many {
    display: grid;
    grid-template-columns: 1fr 1fr;
    column-gap: calc(26 * var(--u));
    align-content: start;
  }
  .person {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(14 * var(--u));
    height: calc(54 * var(--u));
    padding: 0 calc(4 * var(--u));
    border-top: 1px solid rgba(255, 255, 255, 0.07);
    font: 400 calc(15 * var(--u)) / 1.5 var(--font-body);
    color: var(--muted);
  }
  .many .person {
    height: calc(31 * var(--u));
    font-size: calc(14 * var(--u));
  }
  .right .person {
    flex-direction: row-reverse;
  }
  .right.many {
    direction: rtl;
  }
  .right.many .person {
    direction: ltr;
  }
  .person b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(17 * var(--u)) / 1.5 var(--font-head);
    color: var(--text);
  }
  .many .person b {
    font-size: calc(14.5 * var(--u));
  }
  .person span {
    flex: none;
  }
  .empty {
    color: #697085;
  }
  .about {
    grid-column: 2;
    grid-row: 1;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(7 * var(--u));
    padding: calc(12 * var(--u)) calc(8 * var(--u)) 0;
    text-align: center;
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .about small {
    margin-top: auto;
    font: 600 calc(15 * var(--u)) / 1.5 var(--font-head);
  }
  .met {
    display: flex;
    gap: calc(8 * var(--u));
  }
  .met i {
    padding: calc(5 * var(--u)) calc(12 * var(--u));
    white-space: nowrap;
    border-radius: 999px;
    background: rgba(var(--tone), 0.42);
    font: 600 calc(17 * var(--u)) / 1.4 var(--font-head);
    color: var(--text);
  }
  footer {
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    height: calc(42 * var(--u));
    font: 400 calc(15 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  footer span {
    margin: 0 calc(8 * var(--u));
  }
  footer .act b {
    letter-spacing: 0.06em;
  }
  footer .field {
    width: calc(360 * var(--u));
  }
  .grow {
    flex: 1;
  }
</style>
