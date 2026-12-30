<script>
  import Part from "./Part.svelte";
  import { t } from "../lib/state.svelte.js";
  import { amount, percent } from "../lib/format.js";

  let { v } = $props();
</script>

{#snippet rows(title, things)}
  {#if things.length > 0}
    <section>
      <h3>{title}</h3>
      {#each things as thing (thing.id)}
        <Part {thing} price={false}>
          {#snippet end()}
            <b>{thing.kind === "account" ? "" : "x"}{amount(thing, thing.count)}{#if thing.chance != null}<i>{percent(thing.chance)}%</i>{/if}</b>
          {/snippet}
        </Part>
      {/each}
    </section>
  {/if}
{/snippet}

{@render rows(t("gets"), v.gives)}
{@render rows(t("on_fail"), v.back)}

<style>
  section {
    flex-shrink: 0;
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
  }
  h3 {
    flex-shrink: 0;
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  h3 {
    height: calc(24 * var(--u));
    display: flex;
    align-items: center;
  }
  b {
    flex-shrink: 0;
    display: flex;
    align-items: baseline;
    gap: calc(8 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
  }
  i {
    font-style: normal;
    font-size: calc(11 * var(--u));
    font-weight: 500;
    color: var(--muted);
  }
</style>
