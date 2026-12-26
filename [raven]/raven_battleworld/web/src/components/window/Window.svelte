<script>
  import { untrack } from "svelte";
  import Create from "./Create.svelte";
  import History from "./History.svelte";
  import Icon from "../Icon.svelte";
  import Limits from "./Limits.svelte";
  import Lobby from "./Lobby.svelte";
  import Person from "./Person.svelte";
  import Ranking from "./Ranking.svelte";
  import Rooms from "./Rooms.svelte";
  import Schedule from "./Schedule.svelte";
  import Segmented from "../Segmented.svelte";
  import Side from "./Side.svelte";
  import { book } from "../../lib/books.svelte.js";
  import { close, desk, join, to, toMatch, toPerson } from "../../lib/desk.svelte.js";
  import { app } from "../../lib/store.svelte.js";
  import { painted } from "../../lib/motion.js";

  const L = $derived(app.config.locale);
  // Built when they are looked at the first time, and there from then on
  let seen = $state({});
  // The page in front. A new one is drawn before it comes in, otherwise it has nothing to come in from
  let front = $state("");
  let choice = $state(null);
  // Kept while its page fades, a room can be gone at once
  let last = $state.raw(null);

  const room = $derived(desk.rooms[desk.seen] ?? null);
  const HEAD = $derived({ create: desk.challenge ? { back: "rooms", title: "challenge" } : desk.later ? { back: "schedule", title: "add_plan" } : { back: "rooms", title: "create" }, limits: { back: "create", title: "lock_title", hint: "lock_hint" } });
  const head = $derived(HEAD[desk.view]);
  const { ranking, history, stats, schedule } = app.config.features;
  // Without a ranking the own page has nothing it could be opened from
  const tabs = $derived([{ name: "rooms", label: L.tab_rooms }, ...(schedule ? [{ name: "schedule", label: L.tab_schedule }] : []), ...(ranking ? [{ name: "ranking", label: L.tab_ranking }] : []), ...(history ? [{ name: "history", label: L.tab_history }] : []), ...(stats && !ranking ? [{ name: "person", label: L.my_page }] : [])]);
  const own = $derived(!ranking && (book.who.number || book.me) === book.me);
  const tab = $derived(desk.view === "person" && !own ? desk.from : desk.view);

  function pick(name) {
    if (name === "person") toPerson({ number: 0 });
    else to(name);
  }

  $effect(() => {
    if (room) last = room;
  });

  $effect(() => {
    const view = desk.view === "lobby" && !untrack(() => room ?? last) ? "rooms" : desk.view;
    if (!desk.open) return undefined;
    if (untrack(() => seen[view])) {
      front = view;
      return undefined;
    }
    seen[view] = true;
    return painted(() => (front = view));
  });

  $effect(() => {
    if (desk.open) return undefined;
    choice = null;
    // Nothing is in front once it is gone, so the next opening does not start with the page of the last one
    const gone = setTimeout(() => (front = ""), 160);
    return () => clearTimeout(gone);
  });

  function key(e) {
    if (e.key !== "Escape" || !desk.open) return;
    if (choice) choice = null;
    else if (head) to(head.back);
    else if (desk.view === "person" && !own) to(desk.from);
    else close();
  }
</script>

<svelte:window onkeydown={key} />

<div class="stage" class:draw={desk.open && !front} class:open={desk.open && front} inert={!desk.open}>
  <div class="frame">
    <main>
      <header>
        <span class="mark"><Icon name="swords" size={23} /></span>
        <div class="heads">
          <div class="head" class:on={front && !head} inert={Boolean(head)}>
            <h1>{L.title}</h1>
            <Segmented items={tabs} value={tab} onchange={pick} />
          </div>
          {#each Object.entries(HEAD) as [view, { back, title, hint }] (view)}
            <div class="head" class:on={front && desk.view === view} inert={desk.view !== view}><button type="button" class="act" onclick={() => to(back)}><Icon name="back" size={16} />{L.back}</button><h1>{L[title]}</h1>{#if hint}<span>{L[hint]}</span>{/if}</div>
          {/each}
        </div>
        {#if desk.council}
          {@const room = desk.view === "rooms" && !desk.me.inside}
          {@const plan = desk.view === "schedule" && Boolean(desk.plans)}
          <div class="new">
            <button type="button" class="act" class:away={!room} inert={!room} onclick={() => to("create", false)}><Icon name="plus" size={16} width={2.4} />{L.create}</button>
            {#if schedule}<button type="button" class="act" class:away={!plan} inert={!plan} onclick={() => to("create", true)}>{L.add_plan}</button>{/if}
          </div>
        {/if}
        <button type="button" class="act square" onclick={close} aria-label={L.close}><Icon name="x" size={19} /></button>
      </header>
      <div class="pages">
        {#if seen.rooms}<div class="page" class:draw={desk.view === "rooms" && front !== "rooms"} class:on={front === "rooms"} inert={front !== "rooms"}><Rooms {L} onside={(of, sides) => (choice = { room: of, sides })} /></div>{/if}
        {#if seen.schedule}<div class="page" class:draw={desk.view === "schedule" && front !== "schedule"} class:on={front === "schedule"} inert={front !== "schedule"}><Schedule {L} /></div>{/if}
        {#if seen.ranking}<div class="page" class:draw={desk.view === "ranking" && front !== "ranking"} class:on={front === "ranking"} inert={front !== "ranking"}><Ranking {L} onperson={toPerson} /></div>{/if}
        {#if seen.history}<div class="page" class:draw={desk.view === "history" && front !== "history"} class:on={front === "history"} inert={front !== "history"}><History {L} onperson={toPerson} /></div>{/if}
        {#if seen.person}<div class="page" class:draw={desk.view === "person" && front !== "person"} class:on={front === "person"} inert={front !== "person"}><Person {L} back={!own} onback={() => to(desk.from)} onperson={toPerson} onmatch={history ? toMatch : undefined} /></div>{/if}
        {#if seen.create && desk.draft}<div class="page" class:draw={desk.view === "create" && front !== "create"} class:on={front === "create"} inert={front !== "create"}><Create {L} /></div>{/if}
        {#if seen.limits && desk.draft}<div class="page" class:draw={desk.view === "limits" && front !== "limits"} class:on={front === "limits"} inert={front !== "limits"}><Limits {L} /></div>{/if}
        {#if seen.lobby && (room ?? last)}<div class="page" class:draw={desk.view === "lobby" && front !== "lobby"} class:on={front === "lobby"} inert={front !== "lobby"}><Lobby room={room ?? last} {L} /></div>{/if}
        {#if choice}<Side room={desk.rooms[choice.room.code] ?? choice.room} sides={choice.sides} {L} busy={desk.busy} onclose={() => (choice = null)} onjoin={(side, password) => (join(choice.room.code, side, password), (choice = null))} />{/if}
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
    gap: calc(12 * var(--u));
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
  .heads {
    position: relative;
    flex: 1;
    height: 100%;
  }
  .head {
    position: absolute;
    inset: 0;
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
    font-size: calc(15.5 * var(--u));
    color: var(--text-2);
    opacity: 0;
    visibility: hidden;
    transition: opacity 150ms var(--ease), visibility 0s 150ms;
  }
  .head.on {
    opacity: 1;
    visibility: visible;
    transition: opacity 250ms var(--ease);
  }
  .head .act {
    height: calc(38 * var(--u));
    padding-left: calc(11 * var(--u));
  }
  h1 {
    margin: 0;
    font: 600 calc(20 * var(--u)) / 1.5 var(--font-head);
    color: var(--text);
  }
  .new {
    display: grid;
    justify-items: end;
  }
  .new button {
    grid-area: 1 / 1;
    transition: opacity 250ms var(--ease), visibility 0s, background-color var(--dur-fast) var(--ease);
  }
  .new .away {
    opacity: 0;
    visibility: hidden;
    transition: opacity 150ms var(--ease), visibility 0s 150ms;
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
