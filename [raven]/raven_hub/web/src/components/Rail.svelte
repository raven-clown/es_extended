<script>
  import Icon from "./Icon.svelte";
  import { pages, press, t, turn, ui } from "../lib/ui.svelte.js";

  const first = $derived(pages()[0]);
  const lit = $derived(ui.parts.rail.findIndex((entry) => entry.page && (entry.page === "home" ? ui.at === first : ui.at === entry.page)));
  let last = $state(0);

  $effect.pre(() => {
    if (lit >= 0) last = lit;
  });
</script>

{#if ui.parts.rail.length}
  <nav aria-label={t("title_accent")}>
    <i class="r-disc mark" class:gone={lit < 0} style="--at:{last}"></i>
    {#each ui.parts.rail as entry, i (entry.id)}
      <button type="button" class:on={i === lit} aria-current={i === lit ? "page" : undefined} aria-label={entry.label} onclick={() => (entry.page ? turn(entry.page) : press(entry.id))}>
        <Icon name={entry.icon} size={20} />
        <span>{entry.label}</span>
      </button>
    {/each}
  </nav>
{/if}

<style>
  nav {
    position: absolute;
    top: calc(4 * var(--u));
    right: calc(100% + 17 * var(--u));
    display: grid;
    gap: calc(12 * var(--u));
    padding: calc(11 * var(--u));
    border-radius: 999px;
    background: var(--frame);
    box-shadow:
      inset 0 0 0 calc(1 * var(--u)) var(--edge),
      0 0 0 calc(4 * var(--u)) var(--frame-ring);
  }
  .mark {
    position: absolute;
    top: calc(11 * var(--u));
    left: calc(11 * var(--u));
    transform: translateY(calc(var(--at) * 54 * var(--u)));
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur-fast) var(--ease);
    --size: 42;
  }
  .gone {
    opacity: 0;
  }
  button {
    position: relative;
    display: grid;
    place-items: center;
    width: calc(42 * var(--u));
    height: calc(42 * var(--u));
    padding: 0;
    border: 0;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.05);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.15);
    color: var(--text-2);
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  .on,
  button:hover {
    color: #ffffff;
  }
  span {
    position: absolute;
    top: 50%;
    right: calc(100% + 20 * var(--u));
    padding: calc(7 * var(--u)) calc(14 * var(--u));
    border-radius: 999px;
    background: #0a0d15;
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.16);
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
    line-height: 1.4;
    white-space: nowrap;
    color: var(--text);
    opacity: 0;
    transform: translate(calc(6 * var(--u)), -50%);
    pointer-events: none;
    transition:
      opacity var(--dur-fast) var(--ease),
      transform var(--dur-fast) var(--ease);
  }
  button:hover span,
  button:focus-visible span {
    opacity: 1;
    transform: translate(0, -50%);
  }
  :global(.stage[data-side="left"]) span {
    right: auto;
    left: calc(100% + 20 * var(--u));
    z-index: 3;
  }
</style>
