<script>
  import { tick } from "svelte";
  import Icon from "./Icon.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { money, t } from "../lib/ui.svelte.js";

  let { slip, over } = $props();

  let open = $state(false);
  let node = $state();

  const sums = $derived(slip.sums);
  const total = $derived(sums.money + sums.bank + sums.other);
  const rows = $derived([["cash", sums.money], ["bank", sums.bank], ["slip_other", sums.other]].filter(([, amount]) => amount > 0));

  $effect(() => {
    void slip.at;
    let gone = 0;
    tick().then(() => {
      void node?.offsetWidth;
      open = true;
    });
    const stays = setTimeout(() => {
      open = false;
      gone = setTimeout(over, 260);
    }, Math.max(2, Number(slip.seconds) || 9) * 1000);
    return () => {
      clearTimeout(stays);
      clearTimeout(gone);
    };
  });
</script>

<aside bind:this={node} class:open data-side={slip.side} data-top={slip.top === true} role="status">
  <header>
    <span class="ic"><Icon name="bill" size={21} /></span>
    <div>
      <strong><SubtleNumber value={total} format={money} /></strong>
      <p>{t("slip")}</p>
    </div>
  </header>
  <dl>
    {#each rows as [key, amount] (key)}<div><dt>{t(key)}</dt><dd><SubtleNumber value={amount} format={money} /></dd></div>{/each}
  </dl>
  <hr />
  <dl>
    {#if sums.owed > 0}
      <div class="owed"><dt>{t("still_owed")}</dt><dd><SubtleNumber value={sums.owed} format={money} /></dd></div>
    {:else}
      <div class="paid"><dt><Icon name="check" size={15} />{t("all_paid")}</dt></div>
    {/if}
    <div><dt>{t("stays")}</dt><dd><SubtleNumber value={sums.left} format={money} /></dd></div>
  </dl>
</aside>

<style>
  aside {
    --from: calc(12 * var(--u));
    position: fixed;
    z-index: 8;
    right: calc(28 * var(--u));
    bottom: calc(150 * var(--u));
    width: calc(312 * var(--u));
    padding: calc(16 * var(--u)) calc(18 * var(--u));
    border-radius: calc(10 * var(--u));
    background: rgba(12, 15, 23, 0.86);
    box-shadow:
      inset 0 1px 0 rgba(255, 255, 255, 0.07),
      0 0 0 calc(1 * var(--u)) var(--frame-ring),
      0 calc(14 * var(--u)) calc(34 * var(--u)) calc(-16 * var(--u)) rgba(0, 0, 0, 0.7);
    opacity: 0;
    transform: translateX(var(--from));
    pointer-events: none;
    transition:
      opacity var(--dur) var(--ease),
      transform var(--dur) var(--ease);
    will-change: opacity, transform;
  }
  aside[data-side="left"] {
    --from: calc(-12 * var(--u));
    right: auto;
    left: calc(28 * var(--u));
    bottom: calc(270 * var(--u));
  }
  aside[data-top="true"] {
    top: calc(28 * var(--u));
    bottom: auto;
  }
  aside.open {
    opacity: 1;
    transform: translateX(0);
  }
  header {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .ic {
    width: calc(42 * var(--u));
    height: calc(42 * var(--u));
    display: grid;
    place-items: center;
    border-radius: calc(8 * var(--u));
    background: var(--accent);
    color: #061420;
  }
  strong {
    display: block;
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
    line-height: 1.3;
  }
  p {
    margin: 0;
    font-size: calc(12.5 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }
  dl {
    margin: calc(10 * var(--u)) 0 0;
    font-size: calc(13.5 * var(--u));
  }
  dl div {
    display: flex;
    justify-content: space-between;
    line-height: calc(26 * var(--u));
  }
  dt {
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    color: var(--text-2);
  }
  dd {
    margin: 0;
    font-family: var(--font-head);
    font-weight: 600;
  }
  hr {
    margin: calc(8 * var(--u)) 0 0;
    border: 0;
    border-top: calc(1 * var(--u)) dashed var(--line-strong);
  }
  hr + dl {
    margin-top: calc(6 * var(--u));
  }
  .paid dt {
    color: var(--money);
  }
  @media (prefers-reduced-motion: reduce) {
    aside {
      transition: none;
    }
  }
</style>
