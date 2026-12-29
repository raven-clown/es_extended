<script>
  import Icon from "./Icon.svelte";
  import Bar from "./Bar.svelte";
  import { app } from "../lib/state.svelte.js";
  import { tpl, seconds, needText, needIcon } from "../lib/format.js";

  let { job, selected = false, current = false, levels = true, onselect } = $props();
  let t = $derived(app.t);
  let pct = $derived(job.max ? 100 : job.need > 0 ? Math.min(100, Math.floor((job.into / job.need) * 100)) : 0);
</script>

<button type="button" class="card r-card" class:on={selected} class:locked={job.locked} onclick={() => onselect?.(job.id)}>
  <div class="top">
    <span class="r-disc" class:off={job.locked} style="--size:34">
      <Icon name={job.icon} size={18} />
      {#if job.locked}<span class="lockmark"><Icon name="lock" size={10} /></span>{/if}
    </span>
    <div class="names">
      <span class="label">{job.label}</span>
      <span class="sub">{job.shared ? `${job.trackLabel} · ${job.itemLabel}` : job.itemLabel}</span>
    </div>
    {#if levels}<span class="lv" class:max={job.max}>{job.max ? t.max : tpl(t.level, job.level)}</span>{/if}
  </div>

  <div class="foot">
    {#if job.locked}
      {#each job.reasons as r}
        <span class="need"><Icon name={needIcon(r)} size={11} /><span class="nt">{needText(t, r)}</span></span>
      {/each}
    {:else if !levels}
      <span class="gathered">{tpl(t.seconds, seconds(job.duration))} {t.per_gather}</span>
    {:else}
      <div class="track"><Bar value={job.max ? 1 : job.into} max={job.max ? 1 : job.need} tone={job.max ? "ok" : "accent"} /></div>
      <span class="pct">{pct}%</span>
    {/if}
  </div>

  {#if current}<span class="here">{t.working}</span>{/if}
</button>

<style>
  .card {
    width: 100%;
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
    padding: calc(12 * var(--u));
    text-align: left;
  }
  .card.on:hover::before {
    opacity: 1;
  }
  .card:hover:not(.on)::before {
    opacity: 0.4;
  }
  .top {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    min-width: 0;
  }
  .lockmark {
    position: absolute;
    right: calc(-4 * var(--u));
    bottom: calc(-4 * var(--u));
    width: calc(16 * var(--u));
    height: calc(16 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: 50%;
    background: var(--surface-3);
    box-shadow: 0 0 0 calc(2 * var(--u)) var(--surface-1);
    color: var(--text-2);
  }
  .names {
    flex: 1;
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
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
  .locked .label {
    color: var(--text-2);
  }
  .sub {
    font-size: calc(11 * var(--u));
    color: var(--muted);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .lv {
    flex-shrink: 0;
    height: calc(20 * var(--u));
    display: inline-flex;
    align-items: center;
    padding: 0 calc(7 * var(--u));
    border-radius: 999px;
    background: var(--accent-soft);
    color: var(--accent);
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
  }
  .on .lv {
    background: rgba(5, 7, 12, 0.6);
    color: var(--lit);
  }
  .on .sub,
  .on .pct,
  .on .gathered {
    color: var(--text);
  }
  .on .need {
    background: rgba(5, 7, 12, 0.6);
  }
  .lv.max,
  .on .lv.max {
    background: rgba(var(--ok-rgb), 0.16);
    color: var(--ok);
  }
  .locked .lv {
    background: rgba(255, 255, 255, 0.07);
    color: var(--muted);
  }
  .foot {
    height: calc(20 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    min-width: 0;
    overflow: hidden;
  }
  .track {
    flex: 1;
    min-width: 0;
  }
  .pct {
    flex: none;
    min-width: calc(30 * var(--u));
    text-align: right;
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-weight: 600;
    color: var(--muted);
    font-variant-numeric: tabular-nums;
  }
  .gathered {
    font-size: calc(10.5 * var(--u));
    color: var(--muted);
    font-variant-numeric: tabular-nums;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .need {
    flex: 0 1 auto;
    min-width: 0;
    height: calc(20 * var(--u));
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
    padding: 0 calc(7 * var(--u));
    border-radius: 999px;
    background: rgba(var(--warn-rgb), 0.12);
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
  .lv {
    white-space: nowrap;
  }
  .here {
    position: absolute;
    top: calc(-7 * var(--u));
    right: calc(10 * var(--u));
    height: calc(16 * var(--u));
    display: inline-flex;
    align-items: center;
    padding: 0 calc(6 * var(--u));
    border-radius: 999px;
    background: var(--surface-1);
    box-shadow: 0 0 0 calc(1.5 * var(--u)) var(--accent);
    color: var(--lit);
    font-family: var(--font-head);
    font-size: calc(10 * var(--u));
    font-weight: 600;
  }
</style>
