<script>
  import Icon from "./Icon.svelte";
  import Bar from "./Bar.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import ItemImg from "./ItemImg.svelte";
  import { app } from "../lib/state.svelte.js";
  import { tpl, num, needText, needIcon } from "../lib/format.js";
  import Stack from "./Stack.svelte";
  import { shuffle, tileIn, tileOut, toast, remember, cssMs } from "../lib/motion.js";

  let { hud = null, hint = null, work = null, gains = [], levelUp = null, locked = null } = $props();
  let t = $derived(app.t);

  let richOpen = $derived(!!hint?.rich);
  let levelUps = $derived(levelUp ? [{ id: levelUp.at, ...levelUp }] : []);

  let cards = $derived([...(locked ? [{ id: "locked", locked }] : []), ...(hud?.show ? [{ id: "hud", hud }] : [])]);
  let dock = $state(null);
  $effect.pre(() => {
    cards.length;
    remember(dock);
  });

  let levels = $derived(hud?.levels !== false);
  let trunkOn = $derived(hud?.trunkOn !== false);
  let trunk = $derived(hud?.trunk || { state: "off" });
  let ratio = $derived(trunk.state === "linked" && trunk.capacity > 0 ? trunk.used / trunk.capacity : 0);
  let tone = $derived(trunk.full || ratio >= 0.85 ? "warn" : "accent");

  let elapsed = $state(0);
  $effect(() => {
    if (!work) {
      const id = setTimeout(() => (elapsed = 0), cssMs("--acc-collapse", 250));
      return () => clearTimeout(id);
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

<div class="lu-dock">
  <Stack items={levelUps} max={2}>
    {#snippet banner(lu)}
      <div class="glass levelup">
        <span class="head-icon"><Icon name="up" size={20} /></span>
        <div class="lu-txt">
          <span class="lu-title">{t.level_up}</span>
          <span class="lu-sub">{tpl(t.level_up_sub, lu.label, lu.level)}</span>
        </div>
      </div>
    {/snippet}
  </Stack>
</div>

<div class="hint-dock">
  {#if hint}
    <div class="glass hint" in:toast out:toast={{ out: true }}>
      <kbd class="key">{app.key}</kbd>
      <span>{t.hint}</span>
      <span class="t-acc-x" data-open={richOpen}>
        <span class="t-acc-panel-inner"><span class="rich"><Icon name="star" size={12} />{t.hint_rich}</span></span>
      </span>
    </div>
  {/if}
</div>

<div class="dock" bind:this={dock}>
  <div class="gains">
    <Stack items={gains} max={3}>
      {#snippet banner(g)}
      <div class="glass gain">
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
        {#each g.broke || [] as b}
          <div class="gline"><span class="chip broke"><Icon name="close" size={11} />{tpl(t.broke, b.label)}</span></div>
        {/each}
        {#if g.xp > 0}<span class="gxp">+{g.xp} XP</span>{/if}
      </div>
      {/snippet}
    </Stack>
  </div>

  {#each cards as c (c.id)}
    <div class="slot" animate:shuffle out:tileOut>
      <div class="enter" in:tileIn>
        {#if c.locked}
          {@const lk = c.locked}
          <div class="glass card">
            <div class="pane">
              <div class="row">
                <span class="tile dim"><Icon name="lock" size={16} /></span>
                <div class="names">
                  <span class="small">{t.locked_here}</span>
                  <span class="label">{lk.label}</span>
                </div>
              </div>
              <div class="needs">
                {#each lk.reasons as r}
                  <span class="need"><Icon name={needIcon(r)} size={11} /><span class="nt">{needText(t, r)}</span></span>
                {/each}
              </div>
            </div>
          </div>
        {:else}
          {@const h = c.hud}
          {@const max = !!h.progress.max}
          <div class="glass card">
            <div class="pane">
              <div class="row">
                <span class="tile"><Icon name={h.job.icon || "pick"} size={16} /></span>
                <div class="names">
                  <span class="label">{h.job.label}</span>
                  <span class="small">{h.job.itemLabel}</span>
                </div>
                {#if levels}
                  <span class="lv xfade" class:max>
                    <span class:is-on={max}>{t.max}</span>
                    <span class:is-on={!max}><SubtleNumber value={h.progress.level} format={(n) => tpl(t.level, n)} /></span>
                  </span>
                {/if}
              </div>

              {#if levels}
                <div class="xp">
                  <div class="xprow">
                    <span class="xpv xfade">
                      <span class:is-on={max}>{t.xp_max}</span>
                      <span class:is-on={!max}><SubtleNumber value={h.progress.into || 0} format={num} /><span class="of">/ {num(h.progress.need || 0)} XP</span></span>
                    </span>
                    <span class="small">{t.session} <b><SubtleNumber value={h.count} format={num} /></b></span>
                  </div>
                  <Bar value={max ? 1 : h.progress.into} max={max ? 1 : h.progress.need} tone={max ? "ok" : "accent"} />
                </div>
              {:else}
                <div class="xprow">
                  <span class="small">{t.session} <b><SubtleNumber value={h.count} format={num} /></b></span>
                </div>
              {/if}

              <div class="work t-acc" data-open={!!work}>
                <div class="t-acc-panel">
                  <div class="t-acc-panel-inner">
                    <div class="wbody">
                      <div class="wbar"><span class="wfill" style:transform={`scaleX(${elapsed})`}></span></div>
                      <span class="small whint">{t.cancel}</span>
                    </div>
                  </div>
                </div>
              </div>

              {#if trunkOn}
                {@const tr = h.trunk || { state: "off" }}
                {@const on = tr.state === "linked"}
                <div class="trunk" data-state={tr.state} class:full={on && tr.full}>
                  <div class="thead">
                    <span class="ticon"><Icon name="truck" size={14} /></span>
                    <span class="tname">{t.trunk}</span>
                    <span class="tlink" class:is-on={on}>
                      <span class="plate">{tr.plate || ""}{#if tr.where === "garage"} · {t.trunk_in_garage}{/if}</span>
                      <span class="tval xfade">
                        <span class:is-on={tr.full}><span class="fulltag">{t.trunk_full}</span></span>
                        <span class:is-on={!tr.full}><SubtleNumber value={tr.used || 0} format={amount} /><span class="of">/ {amount(tr.capacity || 0)}</span></span>
                      </span>
                    </span>
                  </div>
                  <div class="tbody xfade">
                    <span class="tbar" class:is-on={on}><Bar value={tr.used || 0} max={tr.capacity || 1} {tone} /></span>
                    <span class="small" class:is-on={!on}>{tr.state === "wrong" ? t["trunk_" + tr.why] || t.trunk_wrong : tr.state === "none" ? t.trunk_none : t.trunk_off}</span>
                  </div>
                </div>
              {/if}
            </div>
          </div>
        {/if}
      </div>
    </div>
  {/each}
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
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.2);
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
    display: inline-grid;
    align-items: center;
    justify-items: end;
    padding: 0 calc(7 * var(--u));
    border-radius: calc(5 * var(--u));
    background: var(--accent-soft);
    color: var(--accent);
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
    transition:
      background-color var(--dur) var(--ease),
      color var(--dur) var(--ease);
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
  .xpv > span,
  .tval > span {
    display: inline-flex;
    align-items: baseline;
    gap: calc(4 * var(--u));
  }
  .tval > span {
    justify-self: end;
  }
  .xpv {
    align-items: baseline;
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
    margin-top: calc(-10 * var(--u));
  }
  .wbody {
    display: flex;
    flex-direction: column;
    gap: calc(5 * var(--u));
    padding-top: calc(10 * var(--u));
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
  [data-state="none"] .ticon,
  [data-state="wrong"] .ticon {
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
  .tlink {
    flex: 1;
    min-width: 0;
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    opacity: 0;
    filter: blur(2px);
    transition:
      opacity var(--toast-close) var(--acc-ease),
      filter var(--toast-close) var(--acc-ease);
  }
  .tlink.is-on {
    opacity: 1;
    filter: blur(0);
    transition:
      opacity var(--acc-expand) var(--acc-ease),
      filter var(--acc-expand) var(--acc-ease);
  }
  .tval {
    margin-left: auto;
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
  .tbody {
    display: grid;
    align-items: center;
    min-height: calc(14 * var(--u));
  }
  .tbar {
    display: block;
  }
  .slot,
  .enter {
    width: 100%;
  }
  .gains {
    width: 100%;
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
    background: rgba(var(--red-rgb), 0.14);
    color: var(--red);
  }
  .chip.broke {
    background: rgba(245, 181, 69, 0.12);
    color: var(--warn);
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
  .hint-dock {
    position: fixed;
    left: 0;
    right: 0;
    bottom: calc(150 * var(--u));
    display: flex;
    justify-content: center;
    pointer-events: none;
  }
  .hint {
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
  .hint .t-acc-x {
    margin-left: calc(-9 * var(--u));
  }
  .rich {
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
    padding-left: calc(9 * var(--u));
    font-size: calc(11 * var(--u));
    font-weight: 500;
    white-space: nowrap;
    color: var(--accent);
  }
  .lu-dock {
    position: fixed;
    left: calc(50% - 230 * var(--u));
    top: calc(90 * var(--u));
    width: calc(460 * var(--u));
    pointer-events: none;
  }
  .lu-dock :global(.t-stack .t-stack-banner) {
    top: 0;
    bottom: auto;
    left: 0;
    right: 0;
    width: fit-content;
    margin: 0 auto;
  }
  .gains :global(.t-stack .t-stack-banner) {
    max-width: 100%;
  }
  .levelup {
    white-space: nowrap;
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
