<script>
  import { flip } from "svelte/animate";
  import Badge from "../Badge.svelte";
  import Icon from "../Icon.svelte";
  import Segmented from "../Segmented.svelte";
  import Switch from "../Switch.svelte";
  import { ask, desk, join, look, to, toChallenge } from "../../lib/desk.svelte.js";
  import { app, setLook } from "../../lib/store.svelte.js";
  import { pair } from "../../lib/shade.js";
  import { hhmm } from "../../lib/plans.js";
  import { KIT, LOBBY, entry, heroOf, sorted, watchable } from "../../lib/rooms.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";
  import { clock, fill } from "../../lib/text.js";

  let { L, onside } = $props();

  let code = $state("");
  const rooms = $derived(Object.values(desk.rooms));
  const hero = $derived(heroOf(rooms, desk.me));
  const others = $derived(sorted(rooms.filter((room) => room !== hero)));
  // Challenges stand above the rooms
  const rows = $derived([...desk.duels.map((duel) => ({ key: `c${duel.id}`, duel })), ...others.map((room) => ({ key: room.code, room }))]);
  const weapons = (duel) => (duel.weapons === KIT ? (app.config.kits[duel.kit - 1]?.name ?? "") : duel.weapons === 2 ? L.weapons_all : L.weapons_melee);
  const hears = $derived(desk.council && Boolean(app.config.features.reports));
  const substitutes = $derived(Boolean(app.config.features.substitutes));
  const typed = $derived(code.toUpperCase().replace(/[^0-9A-Z]/g, ""));

  const arena = (room) => app.config.arenas[room.arena - 1]?.name ?? "";
  const wait = (room) => clock(Math.ceil(Math.max(0, room.till - desk.now) / 1000));
  const tones = (room) => pair(room.a.color, room.b.color, app.config.colors);

  function status(room) {
    if (room.state !== LOBBY) return room.paused ? L.paused : fill(L.fighting, room.scoreA, room.scoreB);
    if (room.counting === true) return `${L.starts_soon} ${wait(room)}`;
    return room.planned ? fill(L.starts_at, hhmm(room.planned)) : L.waiting;
  }

  // One press when nothing is left to choose
  function enter(room) {
    const { sides } = entry(room, desk.me, substitutes);
    if (sides.length === 0) return;
    if (sides.length === 1 && !room.password) join(room.code, sides[0]);
    else onside(room, sides);
  }

  function open(room) {
    look(room.code);
    desk.view = "lobby";
  }

  function byCode() {
    const room = desk.rooms[typed];
    if (typed.length < 5) return;
    if (room && room.code === desk.me.inside) open(room);
    else if (room && entry(room, desk.me, substitutes).sides.length > 0) enter(room);
    else join(typed);
  }
</script>

<div class="rooms">
  {#if hero}
    {@const shade = tones(hero)}
    {@const can = entry(hero, desk.me, substitutes)}
    <div class="hero" style="--a:{shade[0].raw.join(',')};--b:{shade[1].raw.join(',')}" in:dissolve={{ duration: 200 }}>
      {#each [hero.a, hero.b] as side, i (i)}
        <div class="team" class:right={i === 1}><Badge {side} size={118} tone={shade[i].main} /><div><b>{side.name}</b><span>{fill(L.joined_of, i ? hero.countB : hero.countA, hero.size)}</span></div></div>
        {#if i === 0}
          <div class="middle">
            <b>{hero.code === desk.me.inside ? L.your_room : L.your_match}</b>
            <span>{arena(hero)}, {fill(L.size_of, hero.size, hero.size)}, {fill(L.first_to, hero.need)}</span>
            <small>{hero.state !== LOBBY ? L.running_now : hero.counting === 2 ? L.stopped : hero.counting ? L.starts_in : hero.planned ? fill(L.starts_plan, hhmm(hero.planned)) : L.starts_or}</small>
            <strong>{hero.state === LOBBY ? wait(hero) : `${hero.scoreA} : ${hero.scoreB}`}</strong>
            {#if can.why === "your_room" || (can.sides.length === 0 && desk.council)}
              <button type="button" class="act big" onclick={() => open(hero)}>{can.why === "your_room" ? L.open_room : L.manage}</button>
            {:else}
              <button type="button" class="act go big" disabled={can.sides.length === 0 || desk.busy} onclick={() => enter(hero)}>{can.sides.length === 1 ? fill(L.join_as, (can.sides[0] === 1 ? hero.a : hero.b).name) : can.why ? L[can.why] : L.join_room}</button>
            {/if}
          </div>
        {/if}
      {/each}
    </div>
  {/if}

  <div class="bar">
    <h2>{hero ? L.other_rooms : L.all_rooms}</h2>
    <span class="grow"></span>
    {#if desk.me.leads.length > 0}<button type="button" class="act" onclick={toChallenge}><Icon name="swords" size={17} />{L.challenge}</button>{/if}
    <input class="field" bind:value={code} placeholder={L.code_field} maxlength="8" onkeydown={(e) => e.key === "Enter" && byCode()} />
    <button type="button" class="act" disabled={typed.length < 5 || desk.busy || Boolean(desk.me.inside)} onclick={byCode}>{L.join}</button>
  </div>

  <div class="list" use:more>
    {#each rows as { key, room, duel } (key)}
      {@const shade = tones(duel ?? room)}
      {@const can = room && entry(room, desk.me, substitutes)}
      {@const eyes = room && watchable(room, desk.me)}
      <div class="row" animate:flip={{ duration: reduced() ? 0 : 250, easing: glideOut }} in:dissolve={{ duration: 200 }} out:dissolve={{ duration: 150 }}>
        <div class="versus"><Badge side={(duel ?? room).a} size={48} tone={shade[0].main} /><b>{(duel ?? room).a.name}</b><small>{L.vs}</small><b class="other">{(duel ?? room).b.name}</b><Badge side={(duel ?? room).b} size={48} tone={shade[1].main} /></div>
        {#if duel}
        <span>{arena(duel)}, {fill(L.size_of, duel.size, duel.size)}<br />{weapons(duel)}</span>
        <span>{fill(L.first_to, duel.need)}{#if duel.own}<br />{L.challenge_own}{/if}</span>
        <span class="fight">{fill(duel.mine ? L.challenge_waits : L.challenge_left, wait(duel))}</span>
        <span class="end">
          {#if duel.mine}<button type="button" class="act" onclick={() => ask("withdraw", duel.id)}>{L.challenge_withdraw}</button>{:else}<button type="button" class="act" onclick={() => ask("decline", duel.id)}>{L.challenge_decline}</button><button type="button" class="act go" onclick={() => ask("accept", duel.id)}>{L.challenge_accept}</button>{/if}
        </span>
        {:else}
        <span>{arena(room)}, {fill(L.size_of, room.size, room.size)}</span>
        <span>{fill(L.count_of, room.countA + room.countB, room.size * 2)}</span>
        <span class:fight={room.state !== LOBBY}>{status(room)}</span>
        <span class="end">
          {#if room.password}<Icon name="lock" size={17} />{/if}
          {#if can.sides.length > 0}<button type="button" class="act" disabled={desk.busy} onclick={() => enter(room)}>{L.join_room}</button>{:else if can.why && !desk.council && !eyes}<em>{L[can.why]}</em>{/if}
          {#if eyes}<button type="button" class="act" onclick={() => ask("sit", room.code)}>{L.stands}</button>{/if}
          {#if desk.council}<button type="button" class="act" onclick={() => open(room)}>{L.manage}</button>{/if}
        </span>
        {/if}
      </div>
    {:else}
      <div class="none" in:dissolve={{ duration: 200 }}><span><b>{L.no_rooms}</b>{L.no_rooms_hint}</span>{#if desk.council}<button type="button" class="act" onclick={() => to("create", false)}>{L.create}</button>{/if}</div>
    {/each}
  </div>

  {#if app.config.choice || hears}
    <div class="look">
      {#if hears}<span>{L.reports_on}</span><Switch on={!desk.deaf} label={L.reports_on} onchange={(on) => ask("deaf", !on)} /><i></i>{/if}
      {#if app.config.choice}<span>{L.look}</span><Segmented items={[{ name: "theme", label: L.look_theme }, { name: "slant", label: L.look_slant }]} value={app.look} onchange={setLook} />{/if}
    </div>
  {/if}
</div>

<style>
  .rooms {
    position: absolute;
    inset: calc(22 * var(--u)) calc(24 * var(--u)) calc(18 * var(--u));
    display: flex;
    flex-direction: column;
  }
  .hero {
    flex: none;
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(360 * var(--u)) minmax(0, 1fr);
    align-items: center;
    height: calc(300 * var(--u));
    margin-bottom: calc(18 * var(--u));
    padding: 0 calc(50 * var(--u));
    border-radius: calc(20 * var(--u));
    background: radial-gradient(46% 120% at 0 40%, rgba(var(--a), 0.62), transparent), radial-gradient(46% 120% at 100% 40%, rgba(var(--b), 0.56), transparent), rgba(3, 5, 9, 0.5);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .team {
    display: flex;
    align-items: center;
    gap: calc(24 * var(--u));
    min-width: 0;
  }
  .team div {
    min-width: 0;
  }
  .right {
    flex-direction: row-reverse;
    text-align: right;
  }
  .team b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(34 * var(--u)) / 1.4 var(--font-head);
  }
  .team span,
  .middle span,
  .middle small {
    font: 400 calc(16.5 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .middle {
    display: grid;
    justify-items: center;
    text-align: center;
  }
  .middle b {
    font: 600 calc(21 * var(--u)) / 1.5 var(--font-head);
  }
  .middle small {
    margin-top: calc(12 * var(--u));
    font-size: calc(15 * var(--u));
  }
  .middle strong {
    font: 600 calc(44 * var(--u)) / 1.25 var(--font-head);
  }
  .big {
    width: calc(300 * var(--u));
    height: calc(54 * var(--u));
    margin-top: calc(10 * var(--u));
    font-size: calc(17.5 * var(--u));
  }
  .bar {
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    height: calc(42 * var(--u));
    margin-bottom: calc(12 * var(--u));
  }
  h2 {
    margin: 0;
    font: 600 calc(18 * var(--u)) / 1.5 var(--font-head);
  }
  .grow {
    flex: 1;
  }
  .bar .field {
    width: calc(210 * var(--u));
    text-transform: uppercase;
  }
  .bar .field::placeholder {
    text-transform: none;
  }
  .list {
    position: relative;
    flex: 1;
    min-height: 0;
    overflow-y: auto;
  }
  .row {
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(190 * var(--u)) calc(120 * var(--u)) calc(170 * var(--u)) calc(230 * var(--u));
    align-items: center;
    gap: calc(16 * var(--u));
    height: calc(78 * var(--u));
    margin-bottom: calc(8 * var(--u));
    padding: 0 calc(18 * var(--u));
    border-radius: calc(15 * var(--u));
    background: var(--glass-card);
    font: 400 calc(15.5 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .versus {
    display: grid;
    grid-template-columns: auto minmax(0, auto) auto minmax(0, auto) auto;
    justify-content: start;
    align-items: center;
    gap: calc(14 * var(--u));
  }
  .versus b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(18 * var(--u)) / 1.5 var(--font-head);
    color: var(--text);
  }
  .versus small {
    font-size: calc(14.5 * var(--u));
    color: var(--muted);
  }
  .fight {
    color: var(--text);
  }
  .row .end {
    display: flex;
    align-items: center;
    justify-content: flex-end;
    gap: calc(10 * var(--u));
  }
  em {
    font-style: normal;
    color: var(--muted);
  }
  .none span {
    display: grid;
    gap: calc(4 * var(--u));
  }
  .none b {
    font: 600 calc(18 * var(--u)) / 1.5 var(--font-head);
    color: var(--text-2);
  }
  .look {
    flex: none;
    display: flex;
    align-items: center;
    justify-content: flex-end;
    gap: calc(14 * var(--u));
    height: calc(42 * var(--u));
    margin-top: calc(12 * var(--u));
    font-size: calc(15 * var(--u));
    color: var(--muted);
  }
</style>
