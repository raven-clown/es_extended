<script>
  import Icon from "./Icon.svelte";
  import Bar from "./Bar.svelte";
  import Num from "./Num.svelte";
  import ItemImg from "./ItemImg.svelte";
  import { app } from "../lib/state.svelte.js";
  import { tpl, num, needText } from "../lib/format.js";
  import { rise, fade, slide } from "../lib/motion.js";

  let { hud = null, hint = null, work = null, gains = [], levelUp = null, locked = null } = $props();
  let t = $derived(app.t);

  let trunk = $derived(hud?.trunk || { state: "off" });
  let ratio = $derived(trunk.state === "linked" && trunk.capacity > 0 ? trunk.used / trunk.capacity : 0);
  let tone = $derived(trunk.full || ratio >= 0.85 ? "warn" : "accent");

  let elapsed = $state(0);
  $effect(() => {
    if (!work) {
      elapsed = 0;
      return;
    }
    const start = performance.now();
    let frame;
    const tick = (now) => {
      elapsed = Math.min(1, (now - start) / work.duration);
      if (elapsed < 1) frame = requestAnimationFrame(tick);
    };
    frame = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(frame);
  });

  const amount = (v) => (Number.isInteger(v) ? num(v) : Number(v).toFixed(1));
</script>

{#if levelUp}
  {#key levelUp.at}
    <div class="glass levelup" in:rise={{ y: -8, duration: 250 }} out:fade={{ duration: 150, blur: 2 }}>
      <span class="head-icon"><Icon name="up" size={20} /></span>
      <div class="lu-txt">
        <span class="lu-title">{t.level_up}</span>
        <span class="lu-sub">{tpl(t.level_up_sub, levelUp.label, levelUp.level)}</span>
      </div>
    </div>
  {/key}
{/if}

{#if hint}
  <div class="glass hint" in:rise={{ y: 8, blur: 2 }} out:fade={{ duration: 150, blur: 2 }}>
    <kbd class="key">{app.key}</kbd>
    <span>{t.hint}</span>
    {#if hint.rich}<span class="rich"><Icon name="star" size={12} />{t.hint_rich}</span>{/if}
  </div>
{/if}

<div class="dock">
  <div class="gains">
    {#each gains as g (g.id)}
      <div class="glass gain" in:slide={{ x: 12 }} out:fade={{ duration: 150, blur: 2 }}>
        {#each g.items as it}
          <div class="gline">
            <ItemImg item={it.item} size={26} />
            <span class="gcount">+{it.trunk + it.player}</span>
            <span class="glabel">{it.label}</span>
            {#if it.trunk > 0}<span class="chip to"><Icon name="truck" size={11} />{t.to_trunk}</span>{/if}
            {#if it.player > 0}<span class="chip"><Icon name="bag" size={11} />{t.to_bag}</span>{/if}
            {#if it.lost > 0}<span class="chip lost">{tpl(t.lost, it.lost)}</span>{/if}
          </div>
        {/each}
        {#if g.xp > 0}<span class="gxp">+{g.xp} XP</span>{/if}
      </div>
    {/each}
  </div>

  {#if locked}
    <div class="glass card" in:rise={{ blur: 2 }} out:fade={{ duration: 150, blur: 2 }}>
      <div class="pane">
      <div class="row">
        <span class="tile dim"><Icon name="lock" size={16} /></span>
        <div class="names">
          <span class="small">{t.locked_here}</span>
          <span class="label">{locked.label}</span>
        </div>
      </div>
      <div class="needs">
        {#each locked.reasons as r}
          <span class="need"><Icon name={r.kind === "vip" ? "card" : "lock"} size={11} /><span class="nt">{needText(t, r)}</span></span>
        {/each}
      </div>
      </div>
    </div>
  {/if}

  {#if hud?.show}
    <div class="glass card" in:rise={{ blur: 2 }} out:fade={{ duration: 150, blur: 2 }}>
      <div class="pane">
      <div class="row">
        <span class="tile"><Icon name={hud.job.icon || "pick"} size={16} /></span>
        <div class="names">
          <span class="label">{hud.job.label}</span>
          <span class="small">{hud.job.itemLabel}</span>
        </div>
        <span class="lv" class:max={hud.progress.max}>
          {#if hud.progress.max}{t.max}{:else}<Num value={hud.progress.level} format={(n) => tpl(t.level, n)} />{/if}
        </span>
      </div>

      <div class="xp">
        <div class="xprow">
          {#if hud.progress.max}
            <span class="xpv">{t.xp_max}</span>
          {:else}
            <span class="xpv"><Num value={hud.progress.into} format={num} /><span class="of">/ {num(hud.progress.need)} XP</span></span>
          {/if}
          <span class="small">{t.session} <b><Num value={hud.count} format={num} /></b></span>
        </div>
        <Bar value={hud.progress.max ? 1 : hud.progress.into} max={hud.progress.max ? 1 : hud.progress.need} tone={hud.progress.max ? "ok" : "accent"} />
      </div>

      <div class="work" class:open={!!work}>
        <div class="inner">
          <div class="wbar"><span class="wfill" style:transform={`scaleX(${elapsed})`}></span></div>
          <span class="small whint">{t.cancel}</span>
        </div>
      </div>

      <div class="trunk" data-state={trunk.state} class:full={trunk.full}>
        <div class="thead">
          <span class="ticon"><Icon name="truck" size={14} /></span>
          <span class="tname">{t.trunk}</span>
          {#if trunk.state === "linked"}
            <span class="plate">{trunk.plate}</span>
            <span class="tval">
              {#if trunk.full}
                <span class="fulltag">{t.trunk_full}</span>
              {:else}
                <Num value={trunk.used} format={amount} /><span class="of">/ {amount(trunk.capacity)}</span>
              {/if}
            </span>
          {/if}
        </div>
        {#if trunk.state === "linked"}
          <Bar value={trunk.used} max={trunk.capacity} {tone} />
        {:else}
          <span class="small">{trunk.state === "none" ? t.trunk_none : t.trunk_off}</span>
        {/if}
      </div>
      </div>
    </div>
  {/if}
</div>

<style>
  .glass {
    background: var(--frame);
    box-shadow:
      inset 0 1px 0 rgba(255, 255, 255, 0.08),
      0 0 0 calc(1 * var(--u)) var(--frame-ring),
      var(--shadow-panel);
    backdrop-filter: blur(14px) saturate(1.15);
  }
  .dock {
    position: fixed;
    right: calc(28 * var(--u));
    bottom: calc(220 * var(--u));
    width: calc(300 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: stretch;
    gap: calc(10 * var(--u));
    pointer-events: none;
  }
  .card {
    padding: calc(6 * var(--u));
    border-radius: calc(14 * var(--u));
  }
  .pane {
    display: flex;
    flex-direction: column;
    gap: calc(10 * var(--u));
    padding: calc(10 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--glass-panel);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .hint,
  .gain,
  .levelup {
    background: var(--glass-panel);
  }
  .row {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
  }
  .tile {
    flex: none;
    width: calc(32 * var(--u));
    height: calc(32 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: calc(9 * var(--u));
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(10, 175, 251, 0.2);
    color: var(--accent);
  }
  .tile.dim {
    background: rgba(245, 181, 69, 0.12);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(245, 181, 69, 0.24);
    color: var(--warn);
  }
  .names {
    flex: 1;
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(1 * var(--u));
  }
  .label {
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    color: var(--text);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .small {
    font-size: calc(10.5 * var(--u));
    color: var(--muted);
  }
  .small b {
    font-family: var(--font-head);
    font-weight: 600;
    color: var(--text);
  }
  .lv {
    flex: none;
    height: calc(20 * var(--u));
    display: inline-flex;
    align-items: center;
    padding: 0 calc(7 * var(--u));
    border-radius: calc(5 * var(--u));
    background: var(--accent-soft);
    color: var(--accent);
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
  }
  .lv.max {
    background: rgba(62, 207, 142, 0.14);
    color: var(--ok);
  }
  .xp {
    display: flex;
    flex-direction: column;
    gap: calc(5 * var(--u));
  }
  .xprow {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    gap: calc(8 * var(--u));
  }
  .xpv {
    display: inline-flex;
    align-items: baseline;
    gap: calc(4 * var(--u));
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    color: var(--text);
    font-variant-numeric: tabular-nums;
  }
  .of {
    margin-left: calc(3 * var(--u));
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-weight: 500;
    color: var(--muted);
  }
  .work {
    display: grid;
    grid-template-rows: 0fr;
    opacity: 0;
    margin-top: calc(-10 * var(--u));
    transition:
      grid-template-rows var(--dur) var(--ease),
      opacity var(--dur) var(--ease),
      margin var(--dur) var(--ease);
  }
  .work.open {
    grid-template-rows: 1fr;
    opacity: 1;
    margin-top: 0;
  }
  .work .inner {
    overflow: hidden;
    display: flex;
    flex-direction: column;
    gap: calc(5 * var(--u));
  }
  .wbar {
    height: calc(4 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.06);
    overflow: hidden;
  }
  .wfill {
    display: block;
    width: 100%;
    height: 100%;
    border-radius: inherit;
    background: var(--accent);
    transform-origin: left center;
  }
  .whint {
    text-align: right;
  }
  .trunk {
    display: flex;
    flex-direction: column;
    gap: calc(7 * var(--u));
    padding: calc(9 * var(--u)) calc(10 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--glass-card);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
    transition: box-shadow var(--dur) var(--ease);
  }
  .trunk.full {
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) rgba(245, 181, 69, 0.3);
  }
  .thead {
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    min-height: calc(18 * var(--u));
  }
  .ticon {
    display: flex;
    color: var(--accent);
    transition: color var(--dur) var(--ease);
  }
  [data-state="off"] .ticon,
  [data-state="none"] .ticon {
    color: var(--muted);
  }
  .full .ticon {
    color: var(--warn);
  }
  .tname {
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  .plate {
    height: calc(16 * var(--u));
    display: inline-flex;
    align-items: center;
    padding: 0 calc(5 * var(--u));
    border-radius: calc(4 * var(--u));
    background: #e9ecf2;
    color: #11141c;
    font-family: var(--font-head);
    font-size: calc(10 * var(--u));
    font-weight: 700;
  }
  .tval {
    margin-left: auto;
    display: inline-flex;
    align-items: baseline;
    font-family: var(--font-head);
    font-size: calc(11.5 * var(--u));
    font-weight: 600;
    color: var(--text);
    font-variant-numeric: tabular-nums;
  }
  .fulltag {
    color: var(--warn);
  }
  .gains {
    display: flex;
    flex-direction: column;
    align-items: flex-end;
    gap: calc(6 * var(--u));
  }
  .gain {
    display: flex;
    flex-direction: column;
    gap: calc(4 * var(--u));
    padding: calc(7 * var(--u)) calc(10 * var(--u));
    border-radius: calc(12 * var(--u));
  }
  .gline {
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    white-space: nowrap;
  }
  .gcount {
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text);
    font-variant-numeric: tabular-nums;
  }
  .glabel {
    font-size: calc(11.5 * var(--u));
    color: var(--text-2);
  }
  .chip {
    height: calc(18 * var(--u));
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
    padding: 0 calc(6 * var(--u));
    border-radius: calc(5 * var(--u));
    background: rgba(255, 255, 255, 0.07);
    color: var(--text-2);
    font-size: calc(10.5 * var(--u));
  }
  .chip.to {
    background: var(--accent-soft);
    color: var(--accent);
  }
  .chip.lost {
    background: rgba(255, 93, 93, 0.14);
    color: var(--red);
  }
  .gxp {
    align-self: flex-end;
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    color: var(--accent);
    font-variant-numeric: tabular-nums;
  }
  .needs {
    display: flex;
    flex-wrap: wrap;
    gap: calc(5 * var(--u));
  }
  .need {
    height: calc(20 * var(--u));
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
    padding: 0 calc(7 * var(--u));
    border-radius: calc(5 * var(--u));
    background: rgba(245, 181, 69, 0.12);
    color: var(--warn);
    font-size: calc(10.5 * var(--u));
    font-weight: 500;
    max-width: 100%;
    white-space: nowrap;
  }
  .nt {
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .lv,
  .tname,
  .tval {
    white-space: nowrap;
  }
  .hint {
    position: fixed;
    left: 50%;
    bottom: calc(150 * var(--u));
    translate: -50% 0;
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
    height: calc(40 * var(--u));
    padding: 0 calc(14 * var(--u)) 0 calc(6 * var(--u));
    border-radius: 999px;
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text);
    pointer-events: none;
  }
  .key {
    min-width: calc(28 * var(--u));
    height: calc(28 * var(--u));
    display: inline-flex;
    align-items: center;
    justify-content: center;
    padding: 0 calc(6 * var(--u));
    border-radius: 999px;
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 1px var(--accent-line);
    color: var(--accent);
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 700;
  }
  .rich {
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
    font-size: calc(11 * var(--u));
    font-weight: 500;
    color: var(--accent);
  }
  .levelup {
    position: fixed;
    left: 50%;
    top: calc(90 * var(--u));
    translate: -50% 0;
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    padding: calc(10 * var(--u)) calc(20 * var(--u)) calc(10 * var(--u)) calc(10 * var(--u));
    border-radius: calc(14 * var(--u));
    pointer-events: none;
  }
  .head-icon {
    flex: none;
    width: calc(40 * var(--u));
    height: calc(40 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: calc(10 * var(--u));
    background: linear-gradient(180deg, #1b2233, #141926);
    box-shadow:
      0 0 0 1px var(--accent-line),
      inset 0 1px 0 rgba(255, 255, 255, 0.06);
    color: var(--accent);
  }
  .lu-txt {
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
  }
  .lu-title {
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .lu-sub {
    font-size: calc(11.5 * var(--u));
    color: var(--text-2);
  }
</style>
