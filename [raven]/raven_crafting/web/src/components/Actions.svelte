<script>
  import Icon from "./Icon.svelte";
  import Stepper from "./Stepper.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import TextSwap from "./TextSwap.svelte";
  import { ui, t, ctx, wordsFor } from "../lib/state.svelte.js";
  import { statusOf, titleOf } from "../lib/rules.js";
  import { fill, num } from "../lib/format.js";
  import { fadeBlur } from "../lib/motion.js";

  let { recipe, pick, oncraft, onstop } = $props();

  const method = $derived(recipe.methods[pick.method - 1] ?? recipe.methods[0]);
  const status = $derived(statusOf(recipe, method, ctx(), pick));
  const run = $derived(ui.run);
  const running = $derived(run ? ui.table.recipes[run.recipe - 1] : null);
  const face = $derived.by(() => {
    if (status.kind === "ready") return method.most > 1 ? "count" : "one";
    if (status.kind === "missing") return t("not_ready");
    return wordsFor(status);
  });

  $effect(() => {
    if (!run && pick.count > Math.max(1, status.times)) pick.count = Math.max(1, status.times);
  });
</script>

<footer>
  <div class="row">
    {#if run}
      <div class="bar" transition:fadeBlur>
        <div class="now">
          <span class="what">{titleOf(running, ui.names)}</span>
          {#if run.count > 1}<span class="of">{fill(t("round"), run.round, run.count)}</span>{/if}
          {#if run.waiting}<span class="of">{t("waiting")}</span>{/if}
          {#if run.count > 1 && run.count <= 20}
            <span class="dots">{#each Array(run.count) as _, i (i)}<i class={run.results[i] ?? (i === run.round - 1 ? "now" : "")}></i>{/each}</span>
          {/if}
        </div>
        <button type="button" class="stop" disabled={run.waiting} onclick={onstop}><Icon name="stop" size={15} />{t("stop")}</button>
      </div>
    {:else}
      <div class="bar" transition:fadeBlur>
        {#if recipe.methods.some((m) => m.most > 1)}
          <div class="step"><Stepper bind:value={pick.count} min={1} max={Math.max(1, Math.min(method.most, status.times))} disabled={status.times < 1 || method.most < 2} maxLabel={t("max")} /></div>
        {/if}
        <button type="button" class="craft" disabled={status.kind !== "ready"} onclick={oncraft}>
          <TextSwap value={face} still={`${pick.recipe}:${pick.method}`}>
            {#snippet children(k)}
              {#if k === "count"}{fill(t("times"), method.button, "").trimEnd()}<SubtleNumber value={pick.count} format={num} />{:else if k === "one"}{method.button}{:else}{k}{/if}
            {/snippet}
          </TextSwap>
        </button>
      </div>
    {/if}
  </div>
</footer>

<style>
  footer {
    flex-shrink: 0;
  }
  .row {
    display: grid;
    height: calc(44 * var(--u));
  }
  .bar {
    grid-area: 1 / 1;
    min-width: 0;
    display: flex;
    align-items: stretch;
    gap: calc(8 * var(--u));
  }
  .step {
    width: var(--step-w, calc(214 * var(--u)));
    flex-shrink: 0;
    display: grid;
  }
  .craft,
  .stop {
    border: 0;
    border-radius: calc(9 * var(--u));
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition:
      opacity var(--dur-fast) var(--ease),
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease),
      transform var(--dur-fast) var(--ease);
  }
  .craft {
    flex: 1;
    min-width: 0;
    background: var(--accent);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.2);
    color: #061420;
  }
  .craft :global(.t-text-swap) {
    display: inline-block;
  }
  .craft:active:not(:disabled),
  .stop:active:not(:disabled) {
    transform: scale(0.98);
  }
  .craft:disabled {
    background: var(--surface-2);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--muted);
    cursor: default;
  }
  .now {
    flex: 1;
    min-width: 0;
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    padding: 0 calc(14 * var(--u));
    border-radius: calc(9 * var(--u));
    background: var(--surface-2);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    white-space: nowrap;
  }
  .what {
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    font-weight: 600;
  }
  .of {
    color: var(--muted);
  }
  .dots {
    margin-left: auto;
    display: flex;
    gap: calc(4 * var(--u));
  }
  .dots i {
    width: calc(7 * var(--u));
    height: calc(7 * var(--u));
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.12);
    transition: background-color var(--dur) var(--ease);
  }
  .dots .now {
    flex: none;
    padding: 0;
    box-shadow: none;
    background: var(--accent);
  }
  .dots .success,
  .dots .guaranteed {
    background: var(--ok);
  }
  .dots .failed {
    background: var(--red);
  }
  .dots .protected {
    background: var(--warn);
  }
  .stop {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    padding: 0 calc(18 * var(--u));
    background: var(--surface-3);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line-strong);
    color: var(--text);
  }
  .stop:disabled {
    opacity: 0.45;
    cursor: default;
  }
  @media (prefers-reduced-motion: reduce) {
    .craft,
    .stop,
    .dots i {
      transition: none;
    }
  }
</style>
