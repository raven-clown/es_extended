<script>
  import Badge from "../Badge.svelte";
  import { app, time } from "../../lib/store.svelte.js";
  import { pair } from "../../lib/shade.js";
  import { glideOut, reduced } from "../../lib/motion.js";
  import { fill } from "../../lib/text.js";

  // Their side is called to a room, or somebody needs the council. One key is enough
  let { ask, L } = $props();

  const arena = $derived(app.config.arenas[ask.arena - 1]);
  const shades = $derived(ask.report ? null : pair(ask.a.color, ask.b.color, app.config.colors));
  const rest = $derived(Math.max(0, Math.ceil((ask.till - time.now) / 1000)));

  function come() {
    return { duration: reduced() ? 0 : 250, easing: glideOut, css: (t, u) => `opacity:${t};transform:translateX(calc(${u * 24} * var(--u)))` };
  }
  const go = () => ({ duration: reduced() ? 0 : 150, css: (t) => `opacity:${t}` });
</script>

<div class="call" in:come out:go>
  <header><b>{ask.report ? L.report_title : L.ask_title}</b><span>{fill(L.seconds, rest)}</span></header>
  {#if ask.report}
  <div class="report"><b>{ask.name}</b><span>{ask.text}</span></div>
  <footer><span>{ask.code}, {fill(L.round, ask.round)}</span><span class="join"><kbd>{ask.key}</kbd>{L.report_go}</span></footer>
  {:else}
  <div class="versus">
    <Badge side={ask.a} size={44} tone={shades[0].main} />
    <p><b>{ask.a.name}</b><small>{L.vs}</small><b>{ask.b.name}</b></p>
    <Badge side={ask.b} size={44} tone={shades[1].main} />
  </div>
  <footer><span>{arena?.name}, {fill(L.size_of, ask.size, ask.size)}</span><span class="join"><kbd>{ask.key}</kbd>{L.ask_join}</span></footer>
  {/if}
  <u><s class="clock" style="animation-duration:{ask.seconds}s"></s></u>
</div>

<style>
  .call {
    position: absolute;
    right: calc(30 * 1vh / 10.8);
    top: calc(290 * 1vh / 10.8);
    width: calc(380 * var(--u));
    padding: calc(15 * var(--u)) calc(18 * var(--u)) calc(16 * var(--u));
    border-radius: calc(20 * var(--u));
    background: var(--hud);
    box-shadow: var(--hud-rim);
  }
  header,
  footer {
    display: flex;
    align-items: center;
    justify-content: space-between;
    font: 400 calc(14.5 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  header b {
    font: 600 calc(16.5 * var(--u)) / 1.5 var(--font-head);
    color: var(--text);
  }
  .report {
    margin: calc(10 * var(--u)) 0 calc(12 * var(--u));
    font: 400 calc(15.5 * var(--u)) / 1.5 var(--font-body);
    overflow-wrap: anywhere;
  }
  .report b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(17 * var(--u)) / 1.5 var(--font-head);
  }
  .report span {
    display: -webkit-box;
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 3;
    overflow: hidden;
  }
  .versus {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    margin: calc(12 * var(--u)) 0;
  }
  p {
    flex: 1;
    min-width: 0;
    display: grid;
    grid-template-columns: 1fr auto 1fr;
    align-items: center;
    gap: calc(10 * var(--u));
    margin: 0;
    font: 600 calc(17 * var(--u)) / 1.5 var(--font-head);
  }
  p b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  p b:last-child {
    text-align: right;
  }
  small {
    font: 400 calc(14 * var(--u)) / 1.5 var(--font-body);
    color: var(--muted);
  }
  .join {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
    color: var(--text);
  }
  kbd {
    min-width: calc(28 * var(--u));
    height: calc(28 * var(--u));
    font-size: calc(15 * var(--u));
  }
  u {
    position: relative;
    height: calc(6 * var(--u));
    background: rgba(255, 255, 255, 0.14);
    display: block;
    margin-top: calc(14 * var(--u));
    border-radius: 999px;
    overflow: hidden;
  }
  s {
    position: absolute;
    inset: 0;
    background: var(--accent);
    animation: shrink linear both;
    border-radius: inherit;
  }
  @keyframes shrink {
    to {
      transform: translateX(-100%);
    }
  }
</style>
