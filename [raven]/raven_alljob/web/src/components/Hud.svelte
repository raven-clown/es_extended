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
  let tone = $derived(trunk.full ? "warn" : ratio >= 0.85 ? "warn" : "accent");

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
    <div class="levelup" in:rise={{ y: -10, duration: 300 }} out:fade={{ duration: 200 }}>
      <span class="lu-icon"><Icon name="up" /></span>
      <div>
        <div class="lu-title">{t.level_up}</div>
        <div class="lu-sub">{tpl(t.level_up_sub, levelUp.label, levelUp.level)}</div>
      </div>
    </div>
  {/key}
{/if}

{#if hint}
  <div class="hint" in:rise={{ y: 8 }} out:fade={{ duration: 150 }}>
    <span class="key">{app.key}</span>
    <span>{t.hint}</span>
    {#if hint.rich}<span class="rich"><Icon name="star" />{t.hint_rich}</span>{/if}
  </div>
{/if}

<div class="dock">
  <div class="gains">
    {#each gains as g (g.id)}
      <div class="gain" in:slide={{ x: 16 }} out:fade={{ duration: 200 }}>
        {#each g.items as it}
          <div class="gline">
            <ItemImg item={it.item} size={28} />
            <span class="gcount">+{it.trunk + it.player}</span>
            <span class="glabel">{it.label}</span>
            {#if it.trunk > 0}<span class="chip trunk"><Icon name="truck" />{t.to_trunk}</span>{/if}
            {#if it.player > 0}<span class="chip"><Icon name="bag" />{t.to_bag}</span>{/if}
            {#if it.lost > 0}<span class="chip lost">{tpl(t.lost, it.lost)}</span>{/if}
          </div>
        {/each}
        {#if g.xp > 0}<div class="gxp">+{g.xp} XP</div>{/if}
      </div>
    {/each}
  </div>

  {#if locked}
    <div class="card lockcard" in:rise out:fade={{ duration: 150 }}>
      <div class="row">
        <span class="tile dim"><Icon name="lock" /></span>
        <div class="names">
          <div class="eyebrow">{t.locked_here}</div>
          <div class="label">{locked.label}</div>
        </div>
      </div>
      <div class="needs">
        {#each locked.reasons as r}
          <span class="need"><Icon name={r.kind === "vip" ? "card" : "lock"} />{needText(t, r)}</span>
        {/each}
      </div>
    </div>
  {/if}

  {#if hud?.show}
    <div class="card" in:rise out:fade={{ duration: 150 }}>
      <div class="row">
        <span class="tile"><Icon name={hud.job.icon || "pick"} /></span>
        <div class="names">
          <div class="label">{hud.job.label}</div>
          <div class="sub">{hud.job.itemLabel}</div>
        </div>
        <span class="lv" class:max={hud.progress.max}>
          {#if hud.progress.max}{t.max}{:else}LV <Num value={hud.progress.level} />{/if}
        </span>
      </div>

      <div class="xp">
        <Bar value={hud.progress.max ? 1 : hud.progress.into} max={hud.progress.max ? 1 : hud.progress.need} thin tone={hud.progress.max ? "ok" : "accent"} />
        <div class="xprow">
          {#if hud.progress.max}
            <span>{t.xp_max}</span>
          {:else}
            <span><Num value={hud.progress.into} format={num} /> / {num(hud.progress.need)} XP</span>
          {/if}
          <span class="muted">{t.session} <b><Num value={hud.count} format={num} /></b></span>
        </div>
      </div>

      <div class="work" class:open={!!work}>
        <div class="inner">
          <div class="wbar"><div class="wfill" style:transform={`scaleX(${elapsed})`}></div></div>
          <div class="whint">{t.cancel}</div>
        </div>
      </div>

      <div class="trunk" data-state={trunk.state} class:full={trunk.full}>
        <div class="thead">
          <span class="ticon"><Icon name="truck" /></span>
          <span class="tname">{t.trunk}</span>
          {#if trunk.state === "linked"}
            <span class="plate">{trunk.plate}</span>
            <span class="tval">
              {#if trunk.full}
                <span class="fulltag">{t.trunk_full}</span>
              {:else}
                <Num value={trunk.used} format={amount} /> / {amount(trunk.capacity)}
              {/if}
            </span>
          {/if}
        </div>
        {#if trunk.state === "linked"}
          <Bar value={trunk.used} max={trunk.capacity} {tone} />
        {:else}
          <div class="tnote">{trunk.state === "none" ? t.trunk_none : t.trunk_off}</div>
        {/if}
      </div>
    </div>
  {/if}
</div>

<style>
  .dock {
    position: fixed;
    right: calc(28 * var(--u));
    bottom: calc(220 * var(--u));
    width: calc(320 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: stretch;
    gap: calc(10 * var(--u));
    pointer-events: none;
  }
  .card {
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
    padding: calc(14 * var(--u));
    border-radius: var(--r-panel);
    background: linear-gradient(180deg, rgba(23, 27, 38, 0.97), rgba(13, 15, 22, 0.97));
    box-shadow: var(--shadow-panel);
  }
  .row {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
  }
  .tile {
    display: grid;
    place-items: center;
    width: calc(34 * var(--u));
    height: calc(34 * var(--u));
    flex: none;
    border-radius: calc(9 * var(--u));
    font-size: calc(17 * var(--u));
    color: var(--accent);
    background: radial-gradient(circle at 30% 25%, rgba(var(--accent-rgb), 0.24), rgba(var(--accent-rgb), 0.06) 70%);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.22);
  }
  .tile.dim {
    color: var(--warn);
    background: var(--warn-soft);
    box-shadow: none;
  }
  .names {
    flex: 1;
    min-width: 0;
  }
  .eyebrow {
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(9.5 * var(--u));
    letter-spacing: calc(1.2 * var(--u));
    color: var(--warn);
  }
  .label {
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(15 * var(--u));
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .sub {
    font-size: calc(11 * var(--u));
    color: var(--muted);
  }
  .lv {
    padding: calc(4 * var(--u)) calc(9 * var(--u));
    border-radius: var(--r-pill);
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(11 * var(--u));
    letter-spacing: calc(0.6 * var(--u));
    color: var(--accent);
    background: var(--accent-soft);
  }
  .lv.max {
    color: var(--ok);
    background: var(--ok-soft);
  }
  .xp {
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
  }
  .xprow {
    display: flex;
    justify-content: space-between;
    font-size: calc(11 * var(--u));
    color: var(--text-2);
  }
  .muted {
    color: var(--muted);
  }
  .muted b {
    color: var(--text);
    font-weight: 600;
  }
  .work {
    display: grid;
    grid-template-rows: 0fr;
    opacity: 0;
    margin-top: calc(-12 * var(--u));
    transition: grid-template-rows var(--dur) var(--ease), opacity var(--dur) var(--ease), margin var(--dur) var(--ease);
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
    gap: calc(6 * var(--u));
  }
  .wbar {
    height: calc(8 * var(--u));
    border-radius: var(--r-pill);
    background: var(--well);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    overflow: hidden;
  }
  .wfill {
    height: 100%;
    transform-origin: left center;
    border-radius: inherit;
    background: linear-gradient(90deg, rgba(var(--accent-rgb), 0.55), #6fd3ff);
    box-shadow: 0 0 calc(12 * var(--u)) rgba(var(--accent-rgb), 0.55);
  }
  .whint {
    font-size: calc(10.5 * var(--u));
    color: var(--muted);
    text-align: right;
  }
  .trunk {
    display: flex;
    flex-direction: column;
    gap: calc(7 * var(--u));
    padding: calc(10 * var(--u)) calc(11 * var(--u));
    border-radius: var(--r-control);
    background: var(--well);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    transition: box-shadow var(--dur) var(--ease), background var(--dur) var(--ease);
  }
  .trunk.full {
    background: var(--warn-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(245, 181, 69, 0.3);
  }
  .thead {
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    font-size: calc(11 * var(--u));
  }
  .ticon {
    font-size: calc(14 * var(--u));
    color: var(--accent);
  }
  [data-state="off"] .ticon,
  [data-state="none"] .ticon {
    color: var(--muted);
  }
  .full .ticon {
    color: var(--warn);
  }
  .tname {
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(10 * var(--u));
    letter-spacing: calc(1.2 * var(--u));
    color: var(--muted);
  }
  .plate {
    padding: calc(1 * var(--u)) calc(6 * var(--u));
    border-radius: calc(4 * var(--u));
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(10 * var(--u));
    letter-spacing: calc(0.8 * var(--u));
    color: var(--text-2);
    background: var(--surface-2);
  }
  .tval {
    margin-left: auto;
    color: var(--text);
    font-weight: 600;
  }
  .fulltag {
    font-family: var(--head);
    font-weight: 700;
    letter-spacing: calc(1 * var(--u));
    color: var(--warn);
  }
  .tnote {
    font-size: calc(11 * var(--u));
    color: var(--muted);
  }
  .gains {
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
    align-items: flex-end;
  }
  .gain {
    display: flex;
    flex-direction: column;
    gap: calc(4 * var(--u));
    padding: calc(8 * var(--u)) calc(12 * var(--u));
    border-radius: var(--r-control);
    background: linear-gradient(180deg, rgba(23, 27, 38, 0.97), rgba(13, 15, 22, 0.97));
    box-shadow: var(--shadow-panel);
  }
  .gline {
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    font-size: calc(12 * var(--u));
    white-space: nowrap;
  }
  .gcount {
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(14 * var(--u));
    color: var(--text);
  }
  .glabel {
    color: var(--text-2);
  }
  .chip {
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
    padding: calc(2 * var(--u)) calc(7 * var(--u));
    border-radius: var(--r-pill);
    font-size: calc(10 * var(--u));
    color: var(--text-2);
    background: var(--surface-2);
  }
  .chip :global(.icon) {
    font-size: calc(11 * var(--u));
  }
  .chip.trunk {
    color: var(--accent);
    background: var(--accent-soft);
  }
  .chip.lost {
    color: var(--dead);
    background: var(--dead-soft);
  }
  .gxp {
    align-self: flex-end;
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(11 * var(--u));
    letter-spacing: calc(0.6 * var(--u));
    color: var(--accent);
  }
  .needs {
    display: flex;
    flex-wrap: wrap;
    gap: calc(6 * var(--u));
  }
  .need {
    display: inline-flex;
    align-items: center;
    gap: calc(5 * var(--u));
    padding: calc(4 * var(--u)) calc(9 * var(--u));
    border-radius: var(--r-pill);
    font-size: calc(11 * var(--u));
    color: var(--warn);
    background: var(--warn-soft);
  }
  .need :global(.icon) {
    font-size: calc(12 * var(--u));
  }
  .hint {
    position: fixed;
    left: 50%;
    bottom: calc(150 * var(--u));
    transform: translateX(-50%);
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    padding: calc(7 * var(--u)) calc(14 * var(--u)) calc(7 * var(--u)) calc(7 * var(--u));
    border-radius: var(--r-pill);
    font-family: var(--head);
    font-weight: 600;
    font-size: calc(13 * var(--u));
    background: linear-gradient(180deg, rgba(23, 27, 38, 0.97), rgba(13, 15, 22, 0.97));
    box-shadow: var(--shadow-panel);
    pointer-events: none;
  }
  .key {
    display: grid;
    place-items: center;
    min-width: calc(28 * var(--u));
    height: calc(28 * var(--u));
    padding: 0 calc(6 * var(--u));
    border-radius: calc(8 * var(--u));
    font-weight: 700;
    color: #fff;
    background: linear-gradient(180deg, #2bbcff, var(--accent));
    box-shadow: 0 calc(4 * var(--u)) calc(10 * var(--u)) calc(-4 * var(--u)) rgba(var(--accent-rgb), 0.8), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.3);
  }
  .rich {
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
    font-size: calc(11 * var(--u));
    color: var(--accent);
  }
  .rich :global(.icon) {
    font-size: calc(12 * var(--u));
  }
  .levelup {
    position: fixed;
    left: 50%;
    top: calc(90 * var(--u));
    transform: translateX(-50%);
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    padding: calc(12 * var(--u)) calc(22 * var(--u)) calc(12 * var(--u)) calc(12 * var(--u));
    border-radius: var(--r-panel);
    background: linear-gradient(180deg, rgba(23, 27, 38, 0.98), rgba(13, 15, 22, 0.98));
    box-shadow: var(--shadow-panel), 0 0 calc(30 * var(--u)) rgba(var(--accent-rgb), 0.25);
    pointer-events: none;
  }
  .lu-icon {
    display: grid;
    place-items: center;
    width: calc(40 * var(--u));
    height: calc(40 * var(--u));
    border-radius: calc(11 * var(--u));
    font-size: calc(20 * var(--u));
    color: #fff;
    background: linear-gradient(160deg, #3cc3ff, var(--accent) 55%, #0688c9);
  }
  .lu-title {
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(16 * var(--u));
    letter-spacing: calc(2 * var(--u));
    color: var(--accent);
  }
  .lu-sub {
    font-size: calc(12 * var(--u));
    color: var(--text-2);
  }
</style>
