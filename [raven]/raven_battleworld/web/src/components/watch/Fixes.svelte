<script>
  import Icon from "../Icon.svelte";
  import Stepper from "../window/Stepper.svelte";
  import Switch from "../Switch.svelte";
  import { app } from "../../lib/store.svelte.js";
  import { ask } from "../../lib/desk.svelte.js";
  import { PHASE } from "../../lib/match.js";
  import { fetchNui } from "../../lib/nui.js";
  import { NO_LIMIT, locks, turn } from "../../lib/rooms.js";
  import { more } from "../../lib/scroll.js";
  import { fill } from "../../lib/text.js";

  // What can be put right. The big ones open a page in the same place and ask why
  let { match, person, L } = $props();

  const step = $derived(app.config.correct.step);
  const most = $derived(app.config.correct.most);
  let page = $state("");
  // Kept while its page fades
  let last = $state("");
  let seconds = $state(0);
  let score = $state([0, 0]);
  let reason = $state("");
  let place = $state(0);
  let limits = $state([]);

  const TITLE = $derived({ time: L.fix_time, score: L.fix_score, swap: L.fix_swap, replay: L.fix_replay, limits: L.fix_limits, cancel: L.cancel_match });
  const who = $derived(match.people[place]);
  const asks = $derived(["score", "swap", "replay", "cancel"].includes(last));
  const rows = $derived(locks(app.config.weapons, match.weapons));
  const ready = $derived(page === "time" ? seconds !== 0 : page === "limits" || Boolean(reason.trim()));
  const signed = (value) => `${value < 0 ? "-" : "+"}${Math.floor(Math.abs(value) / 60)}:${String(Math.abs(value) % 60).padStart(2, "0")}`;

  const send = (kind, value, why, about = person?.place) => fetchNui("fix", { code: match.code, kind: app.config.logs[kind], place: about, value, reason: why });

  function open(name) {
    seconds = step;
    score = [match.a, match.b];
    limits = [...match.limits];
    reason = "";
    place = person?.place ?? 0;
    last = name;
    page = name;
  }

  function apply() {
    if (!ready) return;
    const why = reason.trim();
    if (page === "time") send("time", seconds);
    else if (page === "score") send("score", score.join(":"), why);
    else if (page === "swap") send("remove", undefined, why, place);
    else if (page === "limits") send("limits", $state.snapshot(limits));
    else send(page, undefined, why);
    page = "";
  }

  function key(event) {
    if (event.key === "Enter") apply();
    if (event.key === "Escape") page = "";
  }
</script>

<svelte:window onkeydown={(event) => event.key === "Escape" && (page = "")} />

<section>
  <div class="page" class:on={!page} inert={Boolean(page)}>
    <header><b>{L.fix_title}</b><span>{person ? person.name : L.fix_nobody}</span></header>
    <div class="grid">
      {#if person?.gone}<button type="button" class="act" onclick={() => send("bring")}>{L.fix_bring}</button>{:else}<button type="button" class="act" disabled={!person} onclick={() => send("raise")}>{L.fix_raise}</button>{/if}
      <button type="button" class="act" disabled={!person || person.gone || person.out} onclick={() => send("spawn")}>{L.fix_spawn}</button>
      <button type="button" class="act" disabled={!person || person.gone} onclick={() => send("arm")}>{L.fix_arm}</button>
      <button type="button" class="act" disabled={!person} onclick={() => (person.gone ? send("swap") : open("swap"))}>{L.fix_swap}</button>
      {#if app.config.features.council}<button type="button" class="act" onclick={() => ask(match.paused ? "resume" : "pause", match.code)}>{match.paused ? L.fix_resume : L.fix_pause}</button>{/if}
      <button type="button" class="act" onclick={() => open("time")}>{L.fix_time}</button>
      <button type="button" class="act" onclick={() => open("score")}>{L.fix_score}</button>
      <button type="button" class="act" disabled={match.phase === PHASE.base || match.phase === PHASE.final} onclick={() => open("replay")}>{L.fix_replay}</button>
      {#if app.config.features.lock}<button type="button" class="act both" onclick={() => open("limits")}>{L.fix_limits}</button>{/if}
    </div>
    <footer><span>{fill(L.fix_code, match.code)}</span>{#if app.config.features.council}<button type="button" onclick={() => open("cancel")}>{L.cancel_match}</button>{/if}</footer>
  </div>

  <div class="page more" class:on={page} inert={!page}>
    <header><button type="button" class="back" aria-label={L.back} onclick={() => (page = "")}><Icon name="back" size={17} /></button><b>{TITLE[last]}</b>{#if last === "swap" && who}<span>{who.name}</span>{:else if last === "limits"}<span>{L.limits_hint}</span>{/if}</header>
    {#if last === "limits"}
      <div class="limits" use:more>
        {#each rows as { weapon, code } (code)}
          {@const limit = limits[code - 1]}
          <div class="limit" class:off={limit === 0}>
            <b>{weapon.label}</b>
            {#if limit === 0}<em>{L.banned}</em>{:else}<Stepper width={64} text={limit === NO_LIMIT ? L.no_limit : String(limit)} label={weapon.label} less={limit !== 1} more={limit !== NO_LIMIT} onless={() => (limits[code - 1] = turn(limit, -1, 30))} onmore={() => (limits[code - 1] = turn(limit, 1, 30))} />{/if}
            <Switch on={limit !== 0} label={weapon.label} onchange={(on) => (limits[code - 1] = on ? match.limits[code - 1] || NO_LIMIT : 0)} />
          </div>
        {/each}
      </div>
    {:else}
    <div class="body">
      {#if last === "time"}
        <Stepper width={150} text={signed(seconds)} label={L.fix_time} less={seconds > -most} more={seconds < most} onless={() => (seconds = Math.max(-most, seconds - step))} onmore={() => (seconds = Math.min(most, seconds + step))} />
      {:else if last === "score"}
        {#each match.sides as side, i (i)}<div class="score"><span>{side.name}</span><Stepper width={54} text={String(score[i])} label={side.name} less={score[i] > 0} more={score[i] < match.need - 1} onless={() => (score[i] -= 1)} onmore={() => (score[i] += 1)} /></div>{/each}
      {:else if last === "swap"}
        <button type="button" class="act wide" disabled={!ready} onclick={() => (send("swap", undefined, reason.trim(), place), (page = ""))}>{L.swap_other}</button>
        <p>{L.swap_out}</p>
      {:else if last === "replay"}
        <p>{L.replay_hint}</p>
      {:else if last === "cancel"}
        <p>{L.cancel_hint}</p>
      {/if}
    </div>
    <input class="field" class:hide={!asks} bind:value={reason} maxlength="80" placeholder={L.reason} inert={!asks} onkeydown={key} />
    {/if}
    <button type="button" class="act wide" class:go={page !== "cancel" && page !== "swap"} class:bad={last === "cancel" || last === "swap"} disabled={!ready} onclick={apply}>{last === "cancel" ? L.cancel_match : last === "swap" ? L.swap_remove : L.fix_apply}</button>
  </div>
</section>

<style>
  section {
    position: absolute;
    right: calc(28 * 1vh / 10.8);
    bottom: calc(36 * 1vh / 10.8);
    width: calc(380 * var(--u));
    height: calc(356 * var(--u));
    border-radius: calc(8 * var(--u));
    background: rgba(17, 20, 28, 0.94);
    box-shadow: inset 0 0 0 1px var(--line-strong);
    overflow: hidden;
  }
  .page {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    padding: calc(10 * var(--u)) calc(16 * var(--u)) calc(12 * var(--u));
    opacity: 0;
    visibility: hidden;
    transform: translateX(calc(-16 * var(--u)));
    transition: opacity 150ms var(--ease), transform 150ms var(--ease), visibility 0s 150ms;
  }
  .more {
    padding-bottom: calc(16 * var(--u));
    transform: translateX(calc(16 * var(--u)));
  }
  .on {
    opacity: 1;
    visibility: visible;
    transform: none;
    transition: opacity 250ms var(--ease), transform 250ms var(--ease);
  }
  header {
    flex: none;
    display: flex;
    align-items: center;
    height: calc(38 * var(--u));
  }
  header b {
    flex: none;
    font: 600 calc(17 * var(--u)) / 1.5 var(--font-head);
  }
  header span {
    min-width: 0;
    margin-left: auto;
    padding-left: calc(14 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(15.5 * var(--u));
    color: var(--text-2);
  }
  .back {
    display: grid;
    place-items: center;
    width: calc(32 * var(--u));
    height: calc(32 * var(--u));
    margin: 0 calc(6 * var(--u)) 0 calc(-8 * var(--u));
    padding: 0;
    border: 0;
    border-radius: calc(7 * var(--u));
    background: transparent;
    color: var(--text-2);
    cursor: pointer;
  }
  .back:hover {
    background-color: rgba(255, 255, 255, 0.08);
  }
  .grid {
    flex: 1;
    display: grid;
    grid-template-columns: 1fr 1fr;
    grid-auto-rows: 1fr;
    gap: calc(8 * var(--u));
    margin-top: calc(6 * var(--u));
  }
  .grid .act {
    height: auto;
    min-width: 0;
    padding: 0 calc(8 * var(--u));
  }
  footer {
    flex: none;
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(32 * var(--u));
    margin-top: calc(8 * var(--u));
    font-size: calc(14.5 * var(--u));
    color: var(--text-2);
  }
  footer button {
    height: 100%;
    padding: 0 calc(8 * var(--u));
    margin-right: calc(-8 * var(--u));
    border: 0;
    border-radius: calc(6 * var(--u));
    background: none;
    color: #ff8f8f;
    font: 600 calc(15 * var(--u)) / 1.5 var(--font-head);
    cursor: pointer;
  }
  footer button:hover {
    background-color: rgba(var(--red-rgb), 0.14);
  }
  .body {
    flex: 1;
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    align-content: center;
    justify-items: center;
    gap: calc(12 * var(--u));
  }
  p {
    margin: 0;
    text-align: center;
    font: 400 calc(15.5 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .score {
    display: flex;
    align-items: center;
    justify-content: space-between;
    width: 100%;
    gap: calc(14 * var(--u));
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
  }
  .score span {
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .wide {
    flex: none;
    width: 100%;
  }
  .field {
    flex: none;
    margin-bottom: calc(10 * var(--u));
  }
  .hide {
    opacity: 0;
  }
  .both {
    grid-column: 1 / 3;
  }
  .limits {
    flex: 1;
    min-height: 0;
    margin: calc(6 * var(--u)) 0 calc(12 * var(--u));
    overflow-y: auto;
  }
  .limit {
    display: grid;
    grid-template-columns: minmax(0, 1fr) auto auto;
    align-items: center;
    gap: calc(12 * var(--u));
    height: calc(46 * var(--u));
    border-top: 1px solid var(--line);
  }
  .limit b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(15 * var(--u)) / 1.5 var(--font-head);
    transition: opacity 250ms var(--ease);
  }
  .off b {
    opacity: 0.45;
  }
  em {
    width: calc(124 * var(--u));
    text-align: center;
    font: 400 calc(14.5 * var(--u)) / 1.5 var(--font-body);
    color: var(--muted);
  }
</style>
