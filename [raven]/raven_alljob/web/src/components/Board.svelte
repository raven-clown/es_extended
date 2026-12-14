<script>
  import { flip } from "svelte/animate";
  import Icon from "./Icon.svelte";
  import JobCard from "./JobCard.svelte";
  import JobDetail from "./JobDetail.svelte";
  import { app } from "../lib/state.svelte.js";
  import { modal, page, fade, flipMotion, tabsPill } from "../lib/motion.js";

  let { open = false, data = null, onclose, onwaypoint } = $props();
  let t = $derived(app.t);

  const tabs = ["all", "open", "locked"];
  let tab = $state(0);
  let selected = $state(null);

  let jobs = $derived(data?.jobs || []);
  let shown = $derived(
    jobs.filter((j) => (tab === 0 ? true : tab === 1 ? !j.locked : j.locked)),
  );
  let picked = $derived(jobs.find((j) => j.id === selected) || shown[0] || jobs[0]);

  $effect(() => {
    if (data && (!selected || !jobs.some((j) => j.id === selected))) {
      selected = data.current && jobs.some((j) => j.id === data.current) ? data.current : jobs.find((j) => !j.locked)?.id || jobs[0]?.id;
    }
  });

  $effect(() => {
    if (!open) tab = 0;
  });

  function pickTab(i) {
    tab = i;
    const list = jobs.filter((j) => (i === 0 ? true : i === 1 ? !j.locked : j.locked));
    if (list.length && !list.some((j) => j.id === selected)) selected = list[0].id;
  }
</script>

{#if open}
  <div class="scrim" transition:fade={{ duration: 250, blur: 0 }}></div>
  <section class="board" in:modal out:modal={{ out: true }}>
    <header>
      <div class="brand">
        <div class="mark"><Icon name="pick" /></div>
        <div>
          <div class="title">{t.title}</div>
          <div class="subtitle">{t.subtitle}</div>
        </div>
      </div>

      <div class="tabs" use:tabsPill={tab}>
        <span class="pill"></span>
        {#each tabs as name, i}
          <button class="tab" class:active={tab === i} onclick={() => pickTab(i)}>
            {t[name]}
            <span class="count">{jobs.filter((j) => (i === 0 ? true : i === 1 ? !j.locked : j.locked)).length}</span>
          </button>
        {/each}
      </div>

      <div class="right">
        {#if data}
          <span class="vip" class:on={data.vip} in:fade>
            <Icon name="card" />{data.vip ? t.vip_on : t.vip_off}
          </span>
        {/if}
        <button class="close" onclick={() => onclose?.()}>
          <span class="esc">{t.close}</span><Icon name="close" />
        </button>
      </div>
    </header>

    <div class="body">
      <div class="list">
        {#if data}
          <div class="grid" in:fade={{ duration: 300, blur: 6 }}>
            {#each shown as job (job.id)}
              <div class="cell" animate:flip={flipMotion} in:fade={{ duration: 250 }}>
                <JobCard {job} selected={picked?.id === job.id} current={data.current === job.id} onselect={(id) => (selected = id)} />
              </div>
            {/each}
          </div>
          {#if shown.length === 0}
            <div class="empty" in:fade>{t.empty}</div>
          {/if}
        {:else}
          <div class="grid skeleton" out:fade={{ duration: 200, blur: 0 }}>
            {#each Array(9) as _}
              <div class="sk-card">
                <div class="sk-row"><span class="sk sk-tile"></span><span class="sk sk-line"></span></div>
                <span class="sk sk-bar"></span>
              </div>
            {/each}
          </div>
        {/if}
      </div>

      <aside class="side">
        {#if data && picked}
          {#key picked.id}
            <div class="page" in:page>
              <JobDetail job={picked} current={data.current === picked.id} {onwaypoint} />
            </div>
          {/key}
        {:else}
          <div class="sk-side">
            <div class="sk-row"><span class="sk sk-pic"></span><span class="sk sk-line wide"></span></div>
            <span class="sk sk-bar"></span>
            <span class="sk sk-block"></span>
            <span class="sk sk-block tall"></span>
          </div>
        {/if}
      </aside>
    </div>
  </section>
{/if}

<style>
  .scrim {
    position: fixed;
    inset: 0;
    background: radial-gradient(ellipse at center, rgba(5, 7, 12, 0.35), var(--scrim));
  }
  .board {
    position: fixed;
    left: 50%;
    top: 50%;
    transform: translate(-50%, -50%);
    width: calc(1180 * var(--u));
    height: calc(760 * var(--u));
    display: flex;
    flex-direction: column;
    border-radius: var(--r-frame);
    background: linear-gradient(180deg, rgba(20, 23, 32, 0.98), var(--frame));
    box-shadow: var(--shadow-frame);
    overflow: hidden;
  }
  header {
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(20 * var(--u));
    height: calc(76 * var(--u));
    padding: 0 calc(20 * var(--u)) 0 calc(22 * var(--u));
    border-bottom: calc(1 * var(--u)) solid var(--line);
  }
  .brand {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    min-width: calc(300 * var(--u));
  }
  .mark {
    display: grid;
    place-items: center;
    width: calc(40 * var(--u));
    height: calc(40 * var(--u));
    border-radius: calc(11 * var(--u));
    font-size: calc(20 * var(--u));
    color: #fff;
    background: linear-gradient(160deg, #3cc3ff, var(--accent) 55%, #0688c9);
    box-shadow: 0 calc(8 * var(--u)) calc(18 * var(--u)) calc(-8 * var(--u)) rgba(var(--accent-rgb), 0.8), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.3);
  }
  .title {
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(18 * var(--u));
    letter-spacing: calc(2 * var(--u));
  }
  .subtitle {
    font-size: calc(11.5 * var(--u));
    color: var(--muted);
  }
  .tabs {
    position: relative;
    display: flex;
    padding: calc(4 * var(--u));
    border-radius: var(--r-pill);
    background: var(--well);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .pill {
    position: absolute;
    top: calc(4 * var(--u));
    bottom: calc(4 * var(--u));
    left: 0;
    border-radius: var(--r-pill);
    background: linear-gradient(180deg, var(--surface-3), var(--surface-2));
    box-shadow: 0 calc(4 * var(--u)) calc(10 * var(--u)) calc(-4 * var(--u)) rgba(0, 0, 0, 0.6), inset 0 0 0 calc(1 * var(--u)) var(--line-strong), 0 0 calc(14 * var(--u)) rgba(var(--accent-rgb), 0.12);
    transition: transform var(--dur) var(--ease), width var(--dur) var(--ease);
  }
  .tab {
    position: relative;
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    height: calc(32 * var(--u));
    padding: 0 calc(16 * var(--u));
    border-radius: var(--r-pill);
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(11.5 * var(--u));
    letter-spacing: calc(1 * var(--u));
    color: var(--muted);
    transition: color var(--dur) var(--ease);
  }
  .tab.active {
    color: var(--text);
  }
  .count {
    min-width: calc(18 * var(--u));
    padding: calc(1 * var(--u)) calc(5 * var(--u));
    border-radius: var(--r-pill);
    font-size: calc(10 * var(--u));
    letter-spacing: 0;
    text-align: center;
    color: var(--muted);
    background: rgba(255, 255, 255, 0.05);
    transition: color var(--dur) var(--ease), background var(--dur) var(--ease);
  }
  .tab.active .count {
    color: var(--accent);
    background: var(--accent-soft);
  }
  .right {
    margin-left: auto;
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
  }
  .vip {
    display: inline-flex;
    align-items: center;
    gap: calc(7 * var(--u));
    height: calc(30 * var(--u));
    padding: 0 calc(12 * var(--u));
    border-radius: var(--r-pill);
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(10.5 * var(--u));
    letter-spacing: calc(1 * var(--u));
    color: var(--warn);
    background: var(--warn-soft);
  }
  .vip :global(.icon),
  .close :global(.icon) {
    font-size: calc(15 * var(--u));
  }
  .vip.on {
    color: var(--accent);
    background: var(--accent-soft);
  }
  .close {
    display: inline-flex;
    align-items: center;
    gap: calc(8 * var(--u));
    height: calc(30 * var(--u));
    padding: 0 calc(8 * var(--u)) 0 calc(12 * var(--u));
    border-radius: var(--r-pill);
    color: var(--text-2);
    background: var(--surface-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    transition: background var(--dur) var(--ease), color var(--dur) var(--ease), transform var(--dur-fast) var(--ease);
  }
  .close:hover {
    color: var(--text);
    background: var(--surface-3);
  }
  .close:active {
    transform: scale(0.96);
  }
  .esc {
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(10 * var(--u));
    letter-spacing: calc(1 * var(--u));
    color: var(--muted);
  }
  .body {
    flex: 1;
    min-height: 0;
    display: grid;
    grid-template-columns: 1fr calc(400 * var(--u));
  }
  .list {
    position: relative;
    display: grid;
    min-height: 0;
    overflow-y: auto;
    padding: calc(22 * var(--u));
  }
  .grid {
    grid-area: 1 / 1;
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    align-content: start;
    gap: calc(14 * var(--u));
  }
  .empty {
    grid-area: 1 / 1;
    align-self: center;
    justify-self: center;
    font-size: calc(13 * var(--u));
    color: var(--muted);
  }
  .side {
    min-height: 0;
    overflow-y: auto;
    padding: calc(22 * var(--u));
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.025), transparent 40%), var(--surface-1);
    box-shadow: inset calc(1 * var(--u)) 0 0 var(--line);
    display: grid;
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
  .sk-card {
    display: flex;
    flex-direction: column;
    gap: calc(16 * var(--u));
    padding: calc(14 * var(--u));
    border-radius: var(--r-card);
    background: var(--surface-1);
    box-shadow: var(--shadow-card);
  }
  .sk-row {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .sk {
    display: block;
    border-radius: calc(8 * var(--u));
    background: linear-gradient(90deg, var(--surface-2) 0%, var(--surface-3) 50%, var(--surface-2) 100%);
    background-size: 200% 100%;
    animation: shimmer 1.4s var(--ease) infinite;
  }
  .sk-tile {
    width: calc(40 * var(--u));
    height: calc(40 * var(--u));
    border-radius: calc(10 * var(--u));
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
    border-radius: var(--r-pill);
  }
  .sk-side {
    display: flex;
    flex-direction: column;
    gap: calc(18 * var(--u));
  }
  .sk-pic {
    width: calc(84 * var(--u));
    height: calc(84 * var(--u));
    border-radius: calc(16 * var(--u));
  }
  .sk-block {
    height: calc(60 * var(--u));
  }
  .sk-block.tall {
    height: calc(260 * var(--u));
  }
  @keyframes shimmer {
    from {
      background-position: 100% 0;
    }
    to {
      background-position: -100% 0;
    }
  }
</style>
