<script>
  import Digits from "../Digits.svelte";
  import { bank, t } from "../../lib/bank.svelte.js";
  import { has, setOf } from "../../lib/people.js";

  let { mask = $bindable(), once = $bindable(), day = $bindable(), can, bad = false } = $props();

  const sets = $derived(bank.rights.sets.filter((set) => (set.rights & ~can) === 0));
  const list = $derived(bank.rights.list.filter((right) => has(can, right.bit)));
  const chosen = $derived(setOf(mask, sets));
  const out = $derived(has(mask, bank.rights.out));
</script>

{#if sets.length > 1}
  <div class="sets">
    {#each sets as set (set.name)}
      <button type="button" class:on={chosen === set} onclick={() => (mask = set.rights)}>{set.label}</button>
    {/each}
  </div>
{/if}
<div class="rights">
  {#each list as right (right.name)}
    <button type="button" role="switch" aria-checked={has(mask, right.bit)} onclick={() => (mask ^= right.bit)}>
      <span>{right.label}</span><i></i>
    </button>
  {/each}
</div>
<div class="two">
  <Digits bind:value={once} label={t("once")} hint={t("no_limit")} money disabled={!out} {bad} />
  <Digits bind:value={day} label={t("a_day")} hint={t("no_limit")} money disabled={!out} {bad} />
</div>

<style>
  .sets {
    display: flex;
    flex-wrap: wrap;
    gap: calc(6 * var(--u));
  }
  .sets button {
    height: calc(30 * var(--u));
    padding: 0 calc(12 * var(--u));
    border: 0;
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.05);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    color: var(--text-2);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      box-shadow var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .sets button:hover {
    background-color: rgba(255, 255, 255, 0.09);
  }
  .sets button.on {
    background-color: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
    color: var(--text);
  }
  .rights {
    border-radius: calc(15 * var(--u));
    background: var(--glass-card);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
    padding: calc(4 * var(--u));
  }
  .rights button {
    width: 100%;
    height: calc(34 * var(--u));
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(10 * var(--u));
    padding: 0 calc(9 * var(--u));
    border: 0;
    border-radius: calc(11 * var(--u));
    background: transparent;
    font-size: calc(13 * var(--u));
    color: var(--muted);
    text-align: left;
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .rights button:hover {
    background-color: rgba(255, 255, 255, 0.05);
  }
  .rights button[aria-checked="true"] {
    color: var(--text);
  }
  .rights i {
    position: relative;
    flex-shrink: 0;
    width: calc(32 * var(--u));
    height: calc(18 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.12);
    transition: background-color var(--dur) var(--ease);
  }
  .rights i::after {
    content: "";
    position: absolute;
    left: calc(2 * var(--u));
    top: calc(2 * var(--u));
    width: calc(14 * var(--u));
    height: calc(14 * var(--u));
    border-radius: 50%;
    background: #fff;
    opacity: 0.7;
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur) var(--ease);
  }
  [aria-checked="true"] i {
    background: var(--accent);
  }
  [aria-checked="true"] i::after {
    transform: translateX(calc(14 * var(--u)));
    opacity: 1;
  }
  .two {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: calc(8 * var(--u));
  }
  @media (prefers-reduced-motion: reduce) {
    .rights i,
    .rights i::after {
      transition: none;
    }
  }
</style>
