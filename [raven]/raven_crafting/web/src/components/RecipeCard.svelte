<script>
  import Icon from "./Icon.svelte";
  import Thing from "./Thing.svelte";
  import TextSwap from "./TextSwap.svelte";
  import { ui, t, wordsFor } from "../lib/state.svelte.js";
  import { faceOf, haveOf, recipePictures, titleOf, vaultsOf } from "../lib/rules.js";
  import { fill, short } from "../lib/format.js";

  let { recipe, status, selected = false, onpick } = $props();

  const ICONS = { locked: "lock", off: "lock", gone: "lock", limited: "clock", closed: "clock", over: "check", carried: "bag" };

  const method = $derived(recipe.methods[status.method - 1]);
  const gives = $derived(faceOf(recipe));
  const vault = $derived(vaultsOf(ui.state, method).find((v) => v.place === ui.vault) ?? null);
  const running = $derived(ui.run && !ui.run.waiting && ui.run.recipe === recipe.index);
  const text = $derived.by(() => {
    if (running) return ui.run.count > 1 ? fill(t("round"), ui.run.round, ui.run.count) : t("working");
    return wordsFor(status);
  });
  const title = $derived(titleOf(recipe, ui.names));
</script>

<button type="button" class="card r-card {status.kind}" class:on={selected} class:running onclick={() => onpick(recipe.index)} title={title}>
  {#if gives.count > 1}<span class="count">x{short(gives.count)}</span>{/if}
  {#if ICONS[status.kind]}<span class="corner"><Icon name={ICONS[status.kind]} size={11} /></span>{/if}
  <i class="ground r-floor"></i>
  <span class="art"><Thing thing={gives} srcs={recipePictures(recipe, ui.images)} /></span>
  <span class="label">{title}</span>
  <span class="parts">
    {#each method.uses.slice(0, 5) as use (use.id)}
      <span class="part" class:short={haveOf(use, ui.held, vault) < use.count}><Thing thing={use} /></span>
    {/each}
    {#if method.uses.length > 5}<span class="rest">+{method.uses.length - 5}</span>{/if}
  </span>
  <span class="state"><TextSwap value={text}>{#snippet children(v)}{v}{/snippet}</TextSwap></span>
</button>

<style>
  .card {
    position: relative;
    width: var(--card-w);
    height: var(--card-h);
    display: flex;
    flex-direction: column;
    align-items: center;
    border: 0;
    padding: calc(13 * var(--u)) calc(8 * var(--u)) calc(9 * var(--u));
    color: var(--text);
    cursor: pointer;
  }
  .card:hover:not(.on)::before {
    opacity: 0.4;
  }
  .ground {
    top: calc(4 * var(--u) + var(--art, 60 * var(--u)));
    width: 66%;
    height: calc(15 * var(--u));
    opacity: 0.5;
    transition: opacity var(--dur) var(--ease);
  }
  .ready .ground,
  .on .ground {
    opacity: 1;
  }
  .art {
    width: var(--art, calc(60 * var(--u)));
    height: var(--art, calc(60 * var(--u)));
    transition:
      opacity var(--dur-fast) var(--ease),
      filter var(--dur-fast) var(--ease);
  }
  .gone .art,
  .over .art,
  .closed .art,
  .locked .art,
  .off .art,
  .limited .art,
  .carried .art {
    opacity: 0.45;
    filter: grayscale(1);
  }
  .count,
  .corner {
    position: absolute;
    top: calc(7 * var(--u));
    height: calc(17 * var(--u));
    display: grid;
    place-items: center;
    padding: 0 calc(5 * var(--u));
    border-radius: 999px;
    background: rgba(5, 7, 12, 0.7);
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  .count {
    right: calc(7 * var(--u));
  }
  .corner {
    left: calc(7 * var(--u));
    padding: 0 calc(3 * var(--u));
    color: var(--muted);
  }
  .label {
    width: 100%;
    margin-top: calc(8 * var(--u));
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
    font-weight: 500;
    line-height: 1.3;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
    color: var(--text-2);
    transition: color var(--dur-fast) var(--ease);
  }
  .card:hover .label,
  .on .label {
    color: var(--text);
  }
  .parts {
    height: calc(18 * var(--u));
    margin-top: calc(5 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(2 * var(--u));
  }
  .part {
    width: calc(17 * var(--u));
    height: calc(17 * var(--u));
    transition: opacity var(--dur-fast) var(--ease);
  }
  .part.short {
    opacity: 0.35;
  }
  .part :global(.ph) {
    width: 100%;
    height: 100%;
    border-radius: calc(4 * var(--u));
  }
  .part :global(.ph span) {
    font-size: calc(9 * var(--u));
  }
  .rest {
    font-family: var(--font-head);
    font-size: calc(10 * var(--u));
    font-weight: 600;
    color: var(--muted);
  }
  .state {
    height: calc(16 * var(--u));
    margin-top: auto;
    max-width: 100%;
    line-height: calc(16 * var(--u));
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
    color: var(--muted);
  }
  .state :global(.t-text-swap) {
    display: inline-block;
  }
  .ready .state {
    color: var(--ok);
  }
  .running .state {
    color: var(--accent);
  }
  @media (prefers-reduced-motion: reduce) {
    .ground,
    .art,
    .label,
    .part {
      transition: none;
    }
  }
</style>
