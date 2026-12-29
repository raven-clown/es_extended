<script>
  import { untrack } from "svelte";
  import Arm from "../Arm.svelte";
  import Badge from "../Badge.svelte";
  import Empty from "./Empty.svelte";
  import Stepper from "./Stepper.svelte";
  import { amend, arenaOf, book, nameOf, show } from "../../lib/books.svelte.js";
  import { app } from "../../lib/store.svelte.js";
  import { dissolve } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";
  import { pair } from "../../lib/shade.js";
  import { possible, shownOf, when, wonBy } from "../../lib/stats.js";
  import { clock, fill } from "../../lib/text.js";

  let { L, onperson } = $props();

  const data = $derived(shownOf(book.match, book.code, book.failed.match));
  const match = $derived(data?.match);
  const tones = $derived(match ? pair(match.a.color, match.b.color, app.config.colors) : []);
  const total = $derived((data?.rounds ?? []).reduce((all, round) => all + round[2], 0));
  const best = $derived(data?.people.find((row) => row.mvp)?.name);
  const opens = (row) => app.config.features.stats && (book.others || row.number === book.me);
  const plus = (n) => (n > 0 ? `+${n}` : String(n));
  const facts = $derived(
    match && [
      when(match.ended, L), arenaOf(match.arena), fill(L.size_of, match.size, match.size),
      ...(data.story ? [fill(L.result_story, plus(match.winner === 2 ? data.storyB : data.storyA))] : []), ...(data.ranked ? [fill(L.result_rank, plus(match.winner === 2 ? data.pointsB : data.pointsA))] : []), fill(L.result_code, match.code),
    ].join(", "),
  );

  let fixing = $state(false);
  let closing = $state(false);
  let a = $state(0);
  let b = $state(0);
  let reason = $state("");
  let box = $state();

  function open(on) {
    if (on) [a, b, reason] = [match.scoreA, match.scoreB, ""];
    closing = fixing && !on;
    fixing = on;
  }

  const code = $derived(match?.code);
  $effect(() => {
    void code;
    untrack(() => open(false));
  });

  const can = $derived(match && reason.trim() !== "" && possible(a, b, data.need) && (a !== match.scoreA || b !== match.scoreB));

  function send() {
    if (!can) return;
    amend(match.code, a, b, reason.trim());
    open(false);
  }

  function key(e) {
    if (e.key !== "Escape" || !fixing) return;
    e.stopPropagation();
    open(false);
  }
</script>

<svelte:window onpointerdown={(e) => fixing && !box?.contains(e.target) && open(false)} />

<div class="detail" style={match ? `--a:${tones[0].raw.join(",")};--b:${tones[1].raw.join(",")}` : ""} class:bare={!match}>
  {#if match}
    {#key match.code}
      <div class="whole" in:dissolve={{ duration: 250 }} out:dissolve={{ duration: 150 }}>
        <header>
          {#each [match.a, match.b] as side, i (i)}
            {@const won = wonBy(match, i + 1)}
            <div class="team" class:right={i === 1}><Badge {side} size={84} tone={tones[i].main} /><div><b>{side.name}</b><span class:won={won === 1}>{[L.draw_word, L.won_word, L.lost_word][won]}</span></div></div>
            {#if i === 0}<strong>{match.scoreA} : {match.scoreB}</strong>{/if}
          {/each}
        </header>
        <p class="facts">{facts}</p>
        <div class="rounds">
          <h4>{data.walkover && data.rounds.length === 0 ? L.walkover : L.each_round}</h4>
          {#if data.rounds.length > 0}<div>{#each data.rounds as [winner, how, seconds], i (i)}<span style="flex:{Math.max(seconds, total * 0.07, 1)};--tone:{winner === 1 ? 'var(--a)' : winner === 2 ? 'var(--b)' : '120,130,150'}" title="{fill(L.round, i + 1)}, {L[`how_${how}`] ?? ''}">{clock(seconds)}</span>{/each}</div>{/if}
        </div>
        <div class="tables" use:more>
          {#each [1, 2] as side (side)}
            <div>
              <div class="line heads"><span class="left">{L.table_name}</span><span>{L.table_kills}</span><span>{L.table_deaths}</span><span>{L.table_revives}</span></div>
              {#each data.people.filter((row) => row.side === side) as row (row.number)}
                <button type="button" class="line" class:me={row.number === book.me} disabled={!opens(row)} onclick={() => onperson({ number: row.number, name: row.name, gang: side === 1 ? match.a : match.b })}>
                  <span class="left"><b>{row.name}</b><em>{#each row.arms ?? [] as [code, kills], i (i)}<span title={nameOf(code)}><Arm {code} width={46} height={18} />{kills}</span>{/each}</em></span><span>{row.kills}</span><span>{row.deaths}</span><span>{row.revives}</span>
                </button>
              {/each}
            </div>
          {/each}
        </div>
        <footer>
          <div>
            {#each data.fixes.slice(-1) as [name, why, beforeA, beforeB, nowA, nowB, at] (at)}<p title={when(at, L)}>{fill(L.corrected_by, name, beforeA, beforeB, nowA, nowB, why)}</p>{/each}
            <p>{[best && fill(L.best_player, best), total > 0 && fill(L.total_time, clock(total)), data.creator && fill(L.made_by, data.creator)].filter(Boolean).join(", ")}</p>
          </div>
          {#if data.may}
            <!-- svelte-ignore a11y_no_static_element_interactions -->
            <div class="fix" bind:this={box} onkeydown={key}>
              <button type="button" class="act" aria-expanded={fixing} onclick={() => open(!fixing)}>{L.correct_result}</button>
              <div class="panel t-dropdown" class:is-open={fixing} class:is-closing={closing && !fixing} data-origin="bottom-right" inert={!fixing}>
                <div class="scores"><span>{match.a.name}</span><Stepper text={String(a)} label={match.a.name} width={44} less={a > 0} more={a < data.need} onless={() => (a -= 1)} onmore={() => (a += 1)} /></div>
                <div class="scores"><span>{match.b.name}</span><Stepper text={String(b)} label={match.b.name} width={44} less={b > 0} more={b < data.need} onless={() => (b -= 1)} onmore={() => (b += 1)} /></div>
                <input class="field" bind:value={reason} placeholder={L.reason} maxlength="80" onkeydown={(e) => e.key === "Enter" && send()} />
                <p>{L.correct_hint}</p>
                <button type="button" class="act go" disabled={!can} onclick={send}>{L.fix_apply}</button>
              </div>
            </div>
          {/if}
        </footer>
      </div>
    {/key}
  {:else}
    <Empty waits={book.waits.match || book.waits.history} failed={book.failed.match} height={62} rows={9} text={L.pick_match} {L} onagain={() => show(book.code)} />
  {/if}
</div>

<style>
  .detail {
    position: relative;
    min-width: 0;
    border-radius: calc(18 * var(--u));
    background: radial-gradient(56% 62% at 0 0, rgba(var(--a), 0.42), transparent), radial-gradient(56% 62% at 100% 0, rgba(var(--b), 0.42), transparent), var(--glass-panel);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), inset 0 calc(14 * var(--u)) calc(28 * var(--u)) calc(-18 * var(--u)) rgba(0, 0, 0, 0.9);
  }
  .bare {
    background: var(--glass-panel);
  }
  .whole {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    padding: calc(24 * var(--u)) calc(30 * var(--u)) calc(22 * var(--u));
  }
  header {
    flex: none;
    display: grid;
    grid-template-columns: minmax(0, 1fr) auto minmax(0, 1fr);
    align-items: center;
    gap: calc(24 * var(--u));
    height: calc(88 * var(--u));
  }
  header strong {
    font: 600 calc(54 * var(--u)) / 1.2 var(--font-head);
  }
  .team {
    display: flex;
    align-items: center;
    gap: calc(20 * var(--u));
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
    font: 600 calc(26 * var(--u)) / 1.4 var(--font-head);
  }
  .team span {
    font: 400 calc(16 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .team .won {
    color: var(--ok);
  }
  p {
    margin: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 400 calc(16 * var(--u)) / 1.6 var(--font-body);
    color: var(--text-2);
  }
  .facts {
    flex: none;
    margin-top: calc(10 * var(--u));
    text-align: center;
  }
  h4 {
    margin: calc(12 * var(--u)) 0 calc(8 * var(--u));
    font: 600 calc(15.5 * var(--u)) / 1.5 var(--font-head);
    color: var(--text-2);
  }
  .rounds {
    flex: none;
  }
  .rounds div {
    display: flex;
    gap: calc(6 * var(--u));
    height: calc(54 * var(--u));
  }
  .rounds span {
    display: grid;
    place-items: center;
    min-width: calc(56 * var(--u));
    border-radius: 999px;
    background: rgba(var(--tone), 0.72);
    font: 600 calc(16.5 * var(--u)) / 1.5 var(--font-head);
    color: #fff;
  }
  .tables {
    flex: 1;
    min-height: 0;
    display: grid;
    grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
    align-content: start;
    gap: calc(34 * var(--u));
    margin-top: calc(18 * var(--u));
    overflow-y: auto;
  }
  .line {
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(54 * var(--u)) calc(54 * var(--u)) calc(62 * var(--u));
    align-items: center;
    width: 100%;
    height: calc(58 * var(--u));
    padding: 0 calc(14 * var(--u));
    border: 0;
    background: rgba(255, 255, 255, 0.03);
    color: var(--text);
    font: 400 calc(16.5 * var(--u)) / 1.5 var(--font-body);
    text-align: right;
    transition: background-color var(--dur-fast) var(--ease);
    border-radius: calc(12 * var(--u));
    margin-bottom: calc(4 * var(--u));
  }
  button.line:not(:disabled) {
    cursor: pointer;
  }
  button.line:hover:not(:disabled) {
    background-color: rgba(255, 255, 255, 0.07);
  }
  .line.me {
    background: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .heads {
    height: calc(36 * var(--u));
    border: 0;
    font-size: calc(14.5 * var(--u));
    color: var(--text-2);
    background: none;
  }
  .left {
    min-width: 0;
    text-align: left;
  }
  .left b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(16.5 * var(--u)) / 1.45 var(--font-head);
  }
  em {
    display: flex;
    gap: calc(14 * var(--u));
    height: calc(22 * var(--u));
    overflow: hidden;
    font: 400 calc(15 * var(--u)) / 1.45 var(--font-body);
    color: var(--text-2);
  }
  em span {
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
  }
  footer {
    flex: none;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(20 * var(--u));
    min-height: calc(46 * var(--u));
    margin-top: calc(12 * var(--u));
  }
  footer > div:first-child {
    min-width: 0;
  }
  .fix {
    position: relative;
    flex: none;
  }
  .panel {
    position: absolute;
    z-index: 4;
    right: 0;
    bottom: calc(100% + 10 * var(--u));
    display: grid;
    gap: calc(12 * var(--u));
    width: calc(390 * var(--u));
    padding: calc(18 * var(--u));
    border-radius: calc(18 * var(--u));
    background: radial-gradient(calc(220 * var(--u)) calc(140 * var(--u)) at 6% 0, var(--wash), transparent 72%), var(--surface-1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), 0 0 0 calc(3 * var(--u)) var(--frame-ring), 0 calc(16 * var(--u)) calc(40 * var(--u)) calc(-12 * var(--u)) rgba(0, 0, 0, 0.75);
  }
  .scores {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(14 * var(--u));
  }
  .scores span:first-child {
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
  }
  .panel p {
    white-space: normal;
    font-size: calc(14.5 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
</style>
