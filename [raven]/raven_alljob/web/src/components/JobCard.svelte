<script>
  import Icon from "./Icon.svelte";
  import Bar from "./Bar.svelte";
  import { app } from "../lib/state.svelte.js";
  import { tpl, needText } from "../lib/format.js";

  let { job, selected = false, current = false, onselect } = $props();
  let t = $derived(app.t);
</script>

<button class="card" class:selected class:locked={job.locked} onclick={() => onselect?.(job.id)}>
  <div class="top">
    <div class="tile">
      <Icon name={job.icon} />
      {#if job.locked}
        <span class="lockmark"><Icon name="lock" /></span>
      {/if}
    </div>
    <div class="names">
      <div class="label">{job.label}</div>
      <div class="sub">
        {job.shared ? `${job.trackLabel} · ${job.itemLabel}` : job.itemLabel}
      </div>
    </div>
    <div class="lv" class:max={job.max}>
      {job.max ? t.max : tpl(t.level, job.level)}
    </div>
  </div>

  {#if job.locked}
    <div class="needs">
      {#each job.reasons as r}
        <span class="need"><Icon name={r.kind === "vip" ? "card" : "lock"} size="1em" />{needText(t, r)}</span>
      {/each}
    </div>
  {:else}
    <Bar value={job.max ? 1 : job.into} max={job.max ? 1 : job.need} thin tone={job.max ? "ok" : "accent"} />
  {/if}

  {#if current}
    <span class="here">{t.working}</span>
  {/if}
</button>

<style>
  .card {
    position: relative;
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
    width: 100%;
    padding: calc(14 * var(--u));
    text-align: left;
    border-radius: var(--r-card);
    background: linear-gradient(180deg, var(--surface-2), var(--surface-1));
    box-shadow: var(--shadow-card);
    transition: box-shadow var(--dur) var(--ease), transform var(--dur-fast) var(--ease), background var(--dur) var(--ease);
  }
  .card:hover {
    background: linear-gradient(180deg, var(--surface-3), var(--surface-2));
  }
  .card:active {
    transform: scale(0.985);
  }
  .card.selected {
    box-shadow: 0 0 0 calc(1 * var(--u)) var(--accent-line), 0 calc(10 * var(--u)) calc(24 * var(--u)) calc(-14 * var(--u)) rgba(var(--accent-rgb), 0.55), var(--highlight);
  }
  .top {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .tile {
    position: relative;
    display: grid;
    place-items: center;
    width: calc(40 * var(--u));
    height: calc(40 * var(--u));
    flex: none;
    border-radius: calc(10 * var(--u));
    font-size: calc(20 * var(--u));
    color: var(--accent);
    background: radial-gradient(circle at 30% 25%, rgba(var(--accent-rgb), 0.22), rgba(var(--accent-rgb), 0.06) 70%);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.22);
    transition: color var(--dur) var(--ease), background var(--dur) var(--ease);
  }
  .locked .tile {
    color: var(--muted);
    background: var(--well);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .lockmark {
    position: absolute;
    right: calc(-5 * var(--u));
    bottom: calc(-5 * var(--u));
    display: grid;
    place-items: center;
    width: calc(18 * var(--u));
    height: calc(18 * var(--u));
    border-radius: 50%;
    font-size: calc(10 * var(--u));
    color: var(--text-2);
    background: var(--surface-3);
    box-shadow: 0 0 0 calc(2 * var(--u)) var(--surface-1);
  }
  .names {
    flex: 1;
    min-width: 0;
  }
  .label {
    font-family: var(--head);
    font-weight: 700;
    font-size: calc(15 * var(--u));
    letter-spacing: calc(0.3 * var(--u));
    color: var(--text);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .locked .label {
    color: var(--text-2);
  }
  .sub {
    margin-top: calc(2 * var(--u));
    font-size: calc(11.5 * var(--u));
    color: var(--muted);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .lv {
    flex: none;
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
  .locked .lv {
    color: var(--muted);
    background: var(--well);
  }
  .needs {
    display: flex;
    flex-wrap: wrap;
    gap: calc(6 * var(--u));
    min-height: calc(4 * var(--u));
  }
  .need {
    display: inline-flex;
    align-items: center;
    gap: calc(5 * var(--u));
    padding: calc(3 * var(--u)) calc(8 * var(--u));
    border-radius: var(--r-pill);
    font-size: calc(11 * var(--u));
    color: var(--warn);
    background: var(--warn-soft);
  }
  .here {
    position: absolute;
    top: calc(-8 * var(--u));
    right: calc(12 * var(--u));
    padding: calc(2 * var(--u)) calc(8 * var(--u));
    border-radius: var(--r-pill);
    font-family: var(--head);
    font-size: calc(9.5 * var(--u));
    font-weight: 700;
    letter-spacing: calc(0.8 * var(--u));
    color: #fff;
    background: var(--accent);
    box-shadow: 0 0 calc(12 * var(--u)) rgba(var(--accent-rgb), 0.5);
  }
</style>
