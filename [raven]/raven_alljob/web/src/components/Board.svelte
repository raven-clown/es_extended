<script>
  import Icon from "./Icon.svelte";
  import JobCard from "./JobCard.svelte";
  import JobDetail from "./JobDetail.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { app } from "../lib/state.svelte.js";
  import { shuffle, tileIn, tileOut, fadeBlur, tabsPill, remember, cssMs } from "../lib/motion.js";

  let { open = false, data = null, onclose, onwaypoint } = $props();
  let t = $derived(app.t);

  const tabs = [
    { name: "all", icon: "grid" },
    { name: "open", icon: "check" },
    { name: "locked", icon: "lock" },
  ];
  let tab = $state(0);
  let selected = $state(null);
  let closing = $state(false);
  let resetting = $state(false);
  let timer = 0;
  let was = false;

  $effect(() => {
    if (open) {
      clearTimeout(timer);
      closing = false;
      if (!was && !data) {
        resetting = true;
        requestAnimationFrame(() => (resetting = false));
      }
    } else if (was) {
      closing = true;
      clearTimeout(timer);
      timer = setTimeout(() => {
        closing = false;
        tab = 0;
      }, cssMs("--modal-close-dur", 150));
    }
    was = open;
  });

  const inTab = (j, i) => (i === 0 ? true : i === 1 ? !j.locked : j.locked);
  let jobs = $derived(data?.jobs || []);
  let shown = $derived(jobs.filter((j) => inTab(j, tab)));
  let picked = $derived(jobs.find((j) => j.id === selected) || shown[0] || jobs[0]);
  let openCount = $derived(jobs.filter((j) => !j.locked).length);

  $effect(() => {
    if (data && (!selected || !jobs.some((j) => j.id === selected))) {
      selected = data.current && jobs.some((j) => j.id === data.current) ? data.current : jobs.find((j) => !j.locked)?.id || jobs[0]?.id;
    }
  });

  let uses = $state({ vip: true, locks: true, levels: true, trunk: true });
  $effect.pre(() => {
    if (!data) return;
    const next = { vip: data.usesVip !== false, locks: data.usesLocks !== false, levels: data.levels !== false, trunk: data.trunkOn !== false };
    uses = next;
    if (!next.locks) tab = 0;
  });

  let grid = $state(null);
  let detailScroll = $state(null);

  $effect.pre(() => {
    shown.length;
    for (const j of shown) j.id;
    remember(grid);
  });

  $effect(() => {
    picked?.id;
    if (detailScroll) detailScroll.scrollTop = 0;
  });

  function pickTab(i) {
    tab = i;
    const list = jobs.filter((j) => inTab(j, i));
    if (list.length && !list.some((j) => j.id === selected)) selected = list[0].id;
  }
</script>

<div class="scrim t-scrim" class:is-open={open} class:is-closing={closing} class:gone={!open && !closing}></div>
<div class="stage" class:gone={!open && !closing}>
  <section class="frame t-modal" class:is-open={open} class:is-closing={closing}>
    <header class="head">
      <span class="head-icon"><Icon name="pick" size={22} /></span>
      <div class="head-titles">
        <span class="head-title">{t.title}</span>
        <span class="head-sub">{uses.levels ? t.subtitle : t.subtitle_plain}</span>
      </div>
      <div class="head-tools">
        {#if uses.locks}
        <div class="t-tabs seg" role="tablist" use:tabsPill={tab} transition:fadeBlur>
          <span class="t-tabs-pill"></span>
          {#each tabs as item, i}
            <button type="button" class="t-tab" role="tab" aria-selected={tab === i ? "true" : "false"} onclick={() => tab !== i && pickTab(i)}>
              <Icon name={item.icon} size={14} />
              <span>{t[item.name]}</span>
              <span class="tab-count t-skel" class:is-revealed={!!data} class:is-resetting={resetting}>
                <span class="t-skel-skeleton is-pulsing" aria-hidden="true"><i></i></span>
                <span class="t-skel-content"><SubtleNumber value={jobs.filter((j) => inTab(j, i)).length} /></span>
              </span>
            </button>
          {/each}
        </div>
        {/if}
        {#if uses.vip}
        <span class="vip t-skel" class:on={data?.vip} class:is-revealed={!!data} class:is-resetting={resetting} transition:fadeBlur>
          <span class="vip-size xfade" aria-hidden="true"><span>{t.vip_on}</span><span>{t.vip_off}</span></span>
          <span class="t-skel-skeleton is-pulsing" aria-hidden="true"><i></i></span>
          <span class="t-skel-content vip-in">
            <Icon name="card" size={14} />
            <span class="xfade"><span class:is-on={data?.vip}>{t.vip_on}</span><span class:is-on={!data?.vip}>{t.vip_off}</span></span>
          </span>
        </span>
        {/if}
        <button type="button" class="close-btn" onclick={() => onclose?.()}>
          <kbd>{t.close}</kbd><Icon name="close" size={16} />
        </button>
      </div>
    </header>

    <div class="body">
      <div class="pane list t-skel" class:is-revealed={!!data} class:is-resetting={resetting}>
        <div class="t-skel-skeleton is-pulsing" aria-hidden="true">
          {#each Array(9) as _}
            <div class="sk-card">
              <div class="sk-row"><span class="sk sk-tile"></span><span class="sk sk-line"></span></div>
              <span class="sk sk-bar"></span>
            </div>
          {/each}
        </div>
        <div class="t-skel-content scroller">
          {#if data}
            <div class="grid" bind:this={grid}>
              {#each shown as job (job.id)}
                <div class="cell" animate:shuffle out:tileOut>
                  <div class="enter" in:tileIn>
                    <JobCard {job} selected={picked?.id === job.id} current={data.current === job.id} levels={uses.levels} onselect={(id) => (selected = id)} />
                  </div>
                </div>
              {/each}
            </div>
            {#if shown.length === 0}
              <div class="empty" transition:fadeBlur>
                <span class="empty-ic"><Icon name="grid" size={20} /></span>
                <b>{t.empty}</b>
              </div>
            {/if}
          {/if}
        </div>
      </div>

      <aside class="pane side t-skel" class:is-revealed={!!(data && picked)} class:is-resetting={resetting}>
        <div class="t-skel-skeleton is-pulsing" aria-hidden="true">
          <div class="sk-row"><span class="sk sk-pic"></span><span class="sk sk-line wide"></span></div>
          <span class="sk sk-bar"></span>
          <span class="sk sk-block"></span>
          <span class="sk sk-block tall"></span>
        </div>
        <div class="t-skel-content scroller detail-scroll" bind:this={detailScroll}>
          {#if data && picked}
            <div class="page">
              <JobDetail job={picked} current={data.current === picked.id} levels={uses.levels} trunkOn={uses.trunk} {onwaypoint} />
            </div>
          {/if}
        </div>
      </aside>
    </div>
  </section>
</div>

<style>
  .scrim {
    position: fixed;
    inset: 0;
    z-index: 10;
    background: var(--scrim);
  }
  .stage {
    position: fixed;
    inset: 0;
    z-index: 11;
    display: flex;
    align-items: center;
    justify-content: center;
    pointer-events: none;
  }
  .gone {
    visibility: hidden;
  }
  .frame {
    flex-shrink: 0;
    width: calc(1120 * var(--u));
    height: calc(740 * var(--u));
    max-width: calc(100vw - 32px);
    max-height: calc(100vh - 32px);
    display: flex;
    flex-direction: column;
    gap: calc(14 * var(--u));
    padding: calc(16 * var(--u));
    border-radius: calc(16 * var(--u));
    background: var(--frame);
    box-shadow:
      inset 0 1px 0 rgba(255, 255, 255, 0.08),
      0 0 0 calc(1 * var(--u)) var(--frame-ring),
      var(--shadow-panel);
    backdrop-filter: blur(14px) saturate(1.15);
  }
  .head {
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    height: calc(48 * var(--u));
    padding: 0 calc(2 * var(--u));
  }
  .head-icon {
    flex: none;
    width: calc(44 * var(--u));
    height: calc(44 * var(--u));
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
  .head-titles {
    flex: 1;
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(3 * var(--u));
  }
  .head-title {
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
    line-height: 1.15;
    color: var(--text);
  }
  .head-sub {
    font-size: calc(12 * var(--u));
    font-weight: 500;
    color: var(--text-2);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .head-tools {
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
  }
  .seg {
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .seg .t-tab {
    display: inline-flex;
    align-items: center;
    gap: calc(6 * var(--u));
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    white-space: nowrap;
  }
  .seg .t-tab :global(.icon) {
    opacity: 0.75;
    transition:
      opacity var(--tabs-dur) var(--tabs-ease),
      color var(--tabs-dur) var(--tabs-ease);
  }
  .seg .t-tab[aria-selected="true"] :global(.icon) {
    opacity: 1;
    color: var(--accent);
  }
  .tab-count {
    width: calc(22 * var(--u));
    height: calc(16 * var(--u));
    border-radius: calc(5 * var(--u));
    background: rgba(255, 255, 255, 0.07);
    color: var(--muted);
    font-size: calc(10.5 * var(--u));
    font-variant-numeric: tabular-nums;
    transition:
      color var(--tabs-dur) var(--tabs-ease),
      background-color var(--tabs-dur) var(--tabs-ease);
  }
  .tab-count .t-skel-content,
  .tab-count .t-skel-skeleton {
    display: flex;
    align-items: center;
    justify-content: center;
  }
  .tab-count .t-skel-skeleton i,
  .vip .t-skel-skeleton i {
    display: block;
    width: 60%;
    height: calc(6 * var(--u));
    border-radius: 999px;
    background: var(--surface-3);
  }
  .seg .t-tab[aria-selected="true"] .tab-count {
    background: var(--accent-soft);
    color: var(--accent);
  }
  .seg :global(.t-tabs-pill) {
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line-strong),
      0 0 calc(14 * var(--u)) calc(-6 * var(--u)) rgba(var(--accent-rgb), 0.45);
  }
  .vip {
    height: calc(36 * var(--u));
    display: inline-flex;
    align-items: center;
    gap: calc(7 * var(--u));
    padding: 0 calc(12 * var(--u));
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--muted);
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    transition: color var(--dur) var(--ease);
  }
  .vip-size {
    visibility: hidden;
    padding-left: calc(21 * var(--u));
  }
  .vip-size > * {
    opacity: 1;
    filter: none;
  }
  .vip .t-skel-skeleton,
  .vip-in {
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    padding: 0 calc(12 * var(--u));
  }
  .vip .t-skel-skeleton i {
    width: 100%;
  }
  .vip.on {
    color: var(--text);
  }
  .vip.on :global(.icon) {
    color: var(--accent);
  }
  .close-btn {
    height: calc(36 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    padding: 0 calc(10 * var(--u)) 0 calc(8 * var(--u));
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: inset 0 0 0 1px var(--line-strong);
    color: var(--text-2);
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .close-btn:hover {
    background: var(--surface-3);
    color: var(--text);
  }
  kbd {
    height: calc(18 * var(--u));
    display: inline-flex;
    align-items: center;
    padding: 0 calc(5 * var(--u));
    border-radius: calc(4 * var(--u));
    background: var(--surface-1);
    box-shadow: 0 0 0 1px var(--line-strong);
    color: var(--muted);
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-weight: 600;
  }
  .body {
    flex: 1;
    min-height: 0;
    display: flex;
    gap: calc(12 * var(--u));
  }
  .pane {
    min-width: 0;
    border-radius: calc(12 * var(--u));
    background: var(--glass-panel);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
    overflow: hidden;
  }
  .list {
    flex: 1;
  }
  .side {
    flex: none;
    width: calc(380 * var(--u));
  }
  .scroller {
    overflow-x: hidden;
    overflow-y: auto;
  }
  .list .scroller {
    padding: calc(14 * var(--u));
  }
  .grid {
    position: relative;
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    align-content: start;
    gap: calc(10 * var(--u));
  }
  .cell {
    min-width: 0;
  }
  .empty {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(10 * var(--u));
    color: var(--muted);
    pointer-events: none;
  }
  .empty-ic {
    width: calc(46 * var(--u));
    height: calc(46 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: calc(12 * var(--u));
    background: var(--surface-2);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .empty b {
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  .detail-scroll {
    display: grid;
    padding: calc(16 * var(--u));
  }
  .page {
    grid-area: 1 / 1;
    min-height: 100%;
    display: flex;
    flex-direction: column;
  }
  .page > :global(.detail) {
    flex: 1;
  }
  .list .t-skel-skeleton {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    align-content: start;
    gap: calc(10 * var(--u));
    padding: calc(14 * var(--u));
  }
  .side .t-skel-skeleton {
    display: flex;
    flex-direction: column;
    gap: calc(16 * var(--u));
    padding: calc(16 * var(--u));
  }
  .sk-card {
    display: flex;
    flex-direction: column;
    gap: calc(16 * var(--u));
    padding: calc(12 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--glass-card);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .sk-row {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .sk {
    display: block;
    border-radius: calc(6 * var(--u));
    background: var(--surface-3);
  }
  .sk-tile {
    width: calc(34 * var(--u));
    height: calc(34 * var(--u));
    border-radius: calc(9 * var(--u));
  }
  .sk-line {
    flex: 1;
    height: calc(14 * var(--u));
  }
  .sk-line.wide {
    height: calc(22 * var(--u));
  }
  .sk-bar {
    height: calc(4 * var(--u));
    border-radius: 999px;
  }
  .sk-pic {
    width: calc(72 * var(--u));
    height: calc(72 * var(--u));
    border-radius: calc(12 * var(--u));
  }
  .sk-block {
    height: calc(56 * var(--u));
    border-radius: calc(10 * var(--u));
  }
  .sk-block.tall {
    height: calc(240 * var(--u));
  }
</style>
