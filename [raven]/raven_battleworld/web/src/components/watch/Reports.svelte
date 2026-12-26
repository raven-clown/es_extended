<script>
  import { flip } from "svelte/animate";
  import Icon from "../Icon.svelte";
  import { app, here, time } from "../../lib/store.svelte.js";
  import { ask } from "../../lib/desk.svelte.js";
  import { counts } from "../../lib/talk.js";
  import { fetchNui } from "../../lib/nui.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";
  import { clock, fill } from "../../lib/text.js";

  // Who needs the council. The one somebody took opens in the same place
  let { watch, tones, L } = $props();

  const all = $derived(counts(watch.reports));
  const talk = $derived(watch.talk);
  const report = $derived(talk && watch.reports.find((one) => one.id === talk.id));
  let last = $state.raw(null);
  let text = $state("");
  let lines = $state();

  $effect(() => {
    if (talk && report) last = { ...report, rows: talk.rows };
  });
  $effect(() => {
    void last;
    if (lines) lines.scrollTop = lines.scrollHeight;
  });

  const tone = (one) => tones[one.side]?.text;

  function send(event) {
    if (event.key === "Escape") event.currentTarget.blur();
    if (event.key !== "Enter" || !text.trim() || !report) return;
    fetchNui("say", { to: -report.id, text: text.trim() });
    text = "";
  }
</script>

<section>
  <div class="page" class:on={!report} inert={Boolean(report)}>
    <header><b>{L.reports}</b><span>{fill(L.reports_count, all[0], all[1])}</span></header>
    <div class="list" use:more>
      {#each watch.reports as one (one.id)}
        <div class="row" animate:flip={{ duration: reduced() ? 0 : 250, easing: glideOut }} in:dissolve={{ duration: 200 }}>
          <div><p><b style="color:{tone(one)}">{one.name}</b>{fill(L.report_ago, clock((time.now - one.since) / 1000))}{#if one.code !== here.match?.code}<em>{one.code}</em>{/if}</p><span>{one.text}</span></div>
          {#if one.by && !one.mine}<small>{one.by}<br />{L.report_has}</small>{:else}<button type="button" class="act" onclick={() => ask("claim", one.id)}>{one.mine ? L.report_open : L.report_go}</button>{/if}
        </div>
      {:else}<p class="empty">{L.reports_none}</p>{/each}
    </div>
  </div>

  <div class="page talk" class:on={report} inert={!report}>
    {#if last}
      <header>
        <button type="button" class="back" aria-label={L.back} onclick={() => (here.watch.talk = null)}><Icon name="back" size={17} /></button>
        <b style="color:{tone(last)}">{last.name}</b><i></i>
        <button type="button" class="act" onclick={() => ask("done", last.id)}>{L.report_done}</button>
      </header>
      <div class="lines" bind:this={lines}>{#each last.rows as line, i (i)}<p><b>{line.from === 0 ? last.name : line.name}</b>{line.text}</p>{/each}</div>
      <input class="field" bind:value={text} maxlength={app.config.reports.length} placeholder={L.report_write} onkeydown={send} />
    {/if}
  </div>
</section>

<style>
  section {
    position: absolute;
    left: calc(28 * 1vh / 10.8);
    bottom: calc(36 * 1vh / 10.8);
    width: calc(470 * var(--u));
    height: calc(214 * var(--u));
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
    padding: calc(12 * var(--u)) calc(18 * var(--u)) calc(14 * var(--u));
    opacity: 0;
    visibility: hidden;
    transform: translateX(calc(-16 * var(--u)));
    transition: opacity 150ms var(--ease), transform 150ms var(--ease), visibility 0s 150ms;
  }
  .talk {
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
    height: calc(36 * var(--u));
  }
  header b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(17 * var(--u)) / 1.5 var(--font-head);
  }
  header span {
    margin-left: auto;
    font-size: calc(15 * var(--u));
    color: var(--text-2);
  }
  header i {
    flex: 1;
  }
  header .act {
    height: calc(34 * var(--u));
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
  .list,
  .lines {
    flex: 1;
    min-height: 0;
    overflow-y: auto;
  }
  .row {
    display: flex;
    align-items: center;
    gap: calc(14 * var(--u));
    min-height: calc(72 * var(--u));
    border-top: 1px solid var(--line);
  }
  .row div {
    flex: 1;
    min-width: 0;
  }
  p {
    margin: 0;
    font: 400 calc(15.5 * var(--u)) / 1.5 var(--font-body);
    overflow-wrap: anywhere;
  }
  .row p {
    font-size: calc(15 * var(--u));
    color: var(--text-2);
  }
  p b {
    margin-right: calc(7 * var(--u));
    font: 600 calc(15.5 * var(--u)) / 1.5 var(--font-head);
  }
  em {
    margin-left: calc(8 * var(--u));
    font-style: normal;
  }
  .row span {
    display: -webkit-box;
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 2;
    overflow: hidden;
    font-size: calc(15.5 * var(--u));
    line-height: 1.45;
  }
  small {
    flex: none;
    max-width: calc(130 * var(--u));
    font-size: calc(14.5 * var(--u));
    line-height: 1.45;
    text-align: right;
    color: var(--text-2);
  }
  .empty {
    padding-top: calc(46 * var(--u));
    text-align: center;
    color: var(--muted);
  }
  .lines {
    margin: calc(6 * var(--u)) 0 calc(8 * var(--u));
  }
  .talk .field {
    flex: none;
    height: calc(40 * var(--u));
  }
</style>
