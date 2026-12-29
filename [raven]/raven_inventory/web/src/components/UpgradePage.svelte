<script>
  import { ui } from "../lib/state.svelte.js";
  import { formatCount } from "../lib/items.js";
  import { canPay, fill } from "../lib/vaults.js";
  import Icon from "./Icon.svelte";
  import PriceList from "./PriceList.svelte";

  let { box, onask } = $props();

  let list = $state();
  let sent = $state(false);

  const t = $derived(ui.config.locale);
  const info = $derived(box.info);
  const level = $derived(info.level || 0);
  const steps = $derived([{ ...info.start, price: [] }, ...info.levels]);
  const manages = $derived(!!info.rights?.manage);

  const room = (n) => (n ? formatCount(n) : t.no_limit);

  function upgrade() {
    if (sent) return;
    sent = true;
    setTimeout(() => (sent = false), 1500);
    onask("upgrade", { level });
  }

  $effect(() => {
    level;
    sent = false;
    list?.querySelector(".step.next, .step.now")?.scrollIntoView({ block: "nearest" });
  });
</script>

<div class="page" bind:this={list}>
  {#each steps as s, i (i)}
    {@const next = i === level + 1}
    <div class="step" class:done={i < level} class:now={i === level} class:next>
      <div class="line">
        <span class="dot">{#if i <= level}<Icon name="check" size={13} />{:else}{i}{/if}</span>
        <span class="name">{i === 0 ? t.up_start : fill(t.up_level, i)}</span>
        {#if i === level}<span class="tag">{t.up_now}</span>{/if}
        <span class="gives">
          <span><Icon name="box" size={12} />{room(s.capacity)}{s.capacity && box.unit ? ` ${box.unit}` : ""}</span>
          <span><Icon name="grid" size={12} />{room(s.slots)}</span>
        </span>
      </div>
      {#if next && manages}
        <div class="pay">
          <PriceList price={s.price} />
          <button type="button" class="act go" disabled={sent || !canPay(ui.items, s.price)} onclick={upgrade}><Icon name="chart" size={14} />{t.up_button}</button>
        </div>
      {/if}
    </div>
  {/each}
</div>

<style>
  .page {
    height: 100%;
    overflow-y: auto;
    display: flex;
    flex-direction: column;
    gap: calc(4 * var(--u));
  }
  .step {
    flex-shrink: 0;
    padding: calc(10 * var(--u)) calc(12 * var(--u));
    border-radius: calc(12 * var(--u));
    background: var(--row);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07);
    transition: background-color var(--dur) var(--ease);
  }
  .step.next {
    background: rgba(255, 255, 255, 0.06);
  }
  .line {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    min-height: calc(28 * var(--u));
    font-family: var(--font-head);
  }
  .dot {
    width: calc(26 * var(--u));
    height: calc(26 * var(--u));
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: 50%;
    background: var(--surface-3);
    color: var(--muted);
    font-size: calc(11.5 * var(--u));
    font-weight: 600;
  }
  .done .dot,
  .now .dot {
    background: var(--accent-soft);
    color: var(--accent);
  }
  .name {
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  .now .name,
  .next .name {
    color: var(--text);
  }
  .tag {
    padding: calc(1 * var(--u)) calc(7 * var(--u));
    border-radius: calc(5 * var(--u));
    background: var(--accent-soft);
    color: var(--accent);
    font-size: calc(10.5 * var(--u));
    font-weight: 600;
  }
  .gives {
    margin-left: auto;
    display: flex;
    gap: calc(12 * var(--u));
    font-size: calc(12 * var(--u));
    font-weight: 600;
    color: var(--text-2);
    white-space: nowrap;
  }
  .gives span {
    display: inline-flex;
    align-items: center;
    gap: calc(5 * var(--u));
  }
  .gives :global(.icon) {
    color: var(--muted);
  }
  .done .gives,
  .done .name {
    color: var(--muted);
  }
  .pay {
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
    padding: calc(12 * var(--u)) 0 calc(4 * var(--u)) calc(36 * var(--u));
  }
</style>
