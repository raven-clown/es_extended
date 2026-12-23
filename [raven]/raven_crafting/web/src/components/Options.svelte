<script>
  import Icon from "./Icon.svelte";
  import Part from "./Part.svelte";
  import Small from "./Small.svelte";
  import { t, ui } from "../lib/state.svelte.js";
  import { labelOf } from "../lib/rules.js";
  import { fadeBlur } from "../lib/motion.js";

  let { v, single = false } = $props();
</script>

{#if v.boosts.length + v.protects.length > 0}
  <section transition:fadeBlur>
    <h3>{t("options")}</h3>
    <div class="two" class:single>
      {#each v.boosts as boost, i (boost.id)}
        <Part thing={boost} note={v.boostNote(boost)}>
          {#snippet end()}
            <Small value={v.boosted(i)} max={v.room(i)} onchange={(n) => v.boost(i, n)} label={labelOf(boost, ui.names)} />
          {/snippet}
        </Part>
      {/each}
      {#each v.protects as protect, i (protect.id)}
        <button type="button" class="choice" class:on={v.isProtected(i)} disabled={!v.canProtect(i)} aria-pressed={v.isProtected(i)} onclick={() => v.protect(i)}>
          <Part thing={protect} note={v.protectNote(protect)}>
            {#snippet end()}<span class="tick"><Icon name="check" size={12} /></span>{/snippet}
          </Part>
        </button>
      {/each}
    </div>
  </section>
{/if}

<style>
  section {
    flex-shrink: 0;
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(7 * var(--u));
  }
  h3 {
    flex-shrink: 0;
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .two {
    display: grid;
    grid-template-columns: minmax(0, 1fr) minmax(0, 1fr);
    gap: calc(8 * var(--u));
  }
  .two > :global(:last-child:nth-child(odd)) {
    grid-column: 1 / -1;
  }
  .single {
    grid-template-columns: minmax(0, 1fr);
    gap: calc(6 * var(--u));
  }
  .choice {
    display: block;
    min-width: 0;
    padding: 0;
    border: 0;
    border-radius: calc(9 * var(--u));
    background: none;
    color: inherit;
    text-align: left;
    cursor: pointer;
    transition:
      opacity var(--dur-fast) var(--ease),
      background-color var(--dur-fast) var(--ease),
      box-shadow var(--dur-fast) var(--ease);
  }
  .choice:disabled {
    opacity: 0.5;
    cursor: default;
  }
  .choice.on {
    background: var(--accent-soft);
    box-shadow: 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .tick {
    width: calc(20 * var(--u));
    height: calc(20 * var(--u));
    flex-shrink: 0;
    display: grid;
    place-items: center;
    border-radius: calc(6 * var(--u));
    background: var(--surface-1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
    color: transparent;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .on .tick {
    background: var(--accent);
    color: #061420;
  }
  @media (prefers-reduced-motion: reduce) {
    .choice,
    .tick {
      transition: none;
    }
  }
</style>
