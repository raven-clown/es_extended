<script>
  import Icon from "./Icon.svelte";
  import { sideways } from "../lib/scroll.js";
  import { say, t } from "../lib/ui.svelte.js";

  // The colours of a piece. The line is always there, also with one colour, so nothing below it moves
  // With the whole piece locked the colours are only dim, the lock is on the piece
  let { value, max, onpick, lock, whole = false, hidden = null } = $props();

  let line = $state();
  const list = $derived(Array.from({ length: max + 1 }, (_, n) => n).filter((n) => !hidden?.(n)));

  $effect(() => {
    void max;
    const chip = line?.children[list.indexOf(value)];
    if (!chip) return;
    const left = chip.offsetLeft - line.offsetLeft;
    if (left < line.scrollLeft || left + chip.offsetWidth > line.scrollLeft + line.clientWidth) line.scrollTo({ left: left - line.clientWidth / 2, behavior: "smooth" });
  });
</script>

<section>
  <h4>{t("colour")}<span>{say("colour_count", max + 1)}</span></h4>
  <div class="line" bind:this={line} use:sideways>
    {#each list as n (n)}
      {@const shut = lock(n)}
      <button type="button" class:on={n === value} class:shut aria-label="{t('colour')} {n}" onclick={() => onpick(n)}>{n}{#if shut && !whole}<i><Icon name="lock" size={11} /></i>{/if}</button>
    {/each}
  </div>
</section>

<style>
  section {
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    gap: calc(8 * var(--u));
  }
  h4 {
    display: flex;
    justify-content: space-between;
    margin: 0;
    font-size: calc(14 * var(--u));
    font-weight: 500;
    color: var(--text-2);
  }
  h4 span {
    color: var(--muted);
  }
  .line {
    display: flex;
    gap: calc(6 * var(--u));
    overflow-x: auto;
  }
  button {
    position: relative;
    flex: 0 0 calc(44 * var(--u));
    height: calc(38 * var(--u));
    padding: 0;
    border: 0;
    border-radius: calc(12 * var(--u));
    background: var(--glass-card);
    color: var(--text-2);
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease), box-shadow var(--dur-fast) var(--ease);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  button:hover {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.26);
  }
  .on,
  .on:hover {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
    color: var(--text);
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.5), rgba(var(--accent-rgb), 0.2) 60%, rgba(5, 12, 20, 0.6));
  }
  .shut {
    color: var(--muted);
  }
  i {
    position: absolute;
    top: calc(3 * var(--u));
    right: calc(3 * var(--u));
    color: var(--warn);
  }
</style>
