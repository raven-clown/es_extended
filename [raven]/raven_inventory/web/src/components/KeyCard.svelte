<script>
  import { ui } from "../lib/state.svelte.js";
  import { carImages, keyClock, timeLeft, formatDate, stateLabel, keyItem } from "../lib/keys.js";
  import { sc } from "../lib/items.js";
  import Icon from "./Icon.svelte";
  import Picture from "./Picture.svelte";

  let { k, onmenu, onpick } = $props();

  const t = $derived(ui.config.locale);
  const list = $derived(carImages(ui.keys?.images, k));
  const now = $derived(ui.now + (ui.keys?.offset || 0));
  const clock = $derived(keyClock(k, now, ui.expiry.warn || 86400));
  const dragging = $derived(!!ui.drag && ui.drag.from === "key" && ui.drag.item?.name === k.plate);
  const title = $derived(
    [k.label || k.display || k.plate, k.plate, stateLabel(k, t), clock ? formatDate(clock.at) : ""].filter(Boolean).join(" · "),
  );

  function menu(e) {
    e.preventDefault();
    if (ui.drag) return;
    onmenu(e, k);
  }
</script>

<div
  class="key-card"
  class:renter={k.role === "renter"}
  class:expired={k.state === "expired"}
  class:dragging
  data-plate={k.plate}
  role="button"
  tabindex="-1"
  {title}
  onpointerdown={(e) => onpick(e, { item: keyItem(k), from: "key" })}
  oncontextmenu={menu}
  onclick={menu}
>
  <div class="top">
    <span class="chip role">
      <Icon name={k.role === "renter" ? "keychain" : "key"} size={11} />
      {sc(k.role === "renter" ? t.key_renter : t.key_owner)}
    </span>
    {#if clock}
      <span class="chip time" class:soon={clock.soon}>{timeLeft(clock.left, t)}</span>
    {:else if k.state === "expired"}
      <span class="chip time soon">{t.key_state_expired}</span>
    {/if}
  </div>
  <div class="art"><Picture srcs={list} label={k.label || k.plate} glyph="car" /></div>
  <div class="foot">
    <div class="names">
      <span class="label">{k.label || k.display || k.plate}</span>
      <span class="state"><span class="dot {k.state}" class:rented={k.rentUntil && k.role === "owner"}></span>{stateLabel(k, t)}</span>
    </div>
    <span class="plate">{k.plate}</span>
  </div>
</div>

<style>
  .key-card {
    position: relative;
    height: calc(124 * var(--u));
    display: flex;
    flex-direction: column;
    padding: calc(8 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--glass-card);
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line),
      0 calc(6 * var(--u)) calc(14 * var(--u)) calc(-10 * var(--u)) rgba(0, 0, 0, 0.55);
    cursor: grab;
    transition:
      box-shadow var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .key-card:hover {
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line-strong),
      0 calc(12 * var(--u)) calc(24 * var(--u)) calc(-12 * var(--u)) rgba(0, 0, 0, 0.75);
  }
  .key-card.dragging {
    opacity: 0.32;
  }
  .expired .art {
    filter: saturate(0.3);
    opacity: 0.7;
  }
  .top {
    display: flex;
    justify-content: space-between;
    gap: calc(4 * var(--u));
    pointer-events: none;
  }
  .chip {
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
    height: calc(17 * var(--u));
    padding: 0 calc(6 * var(--u));
    border-radius: calc(5 * var(--u));
    font-family: var(--font-head);
    font-size: calc(10 * var(--u));
    font-weight: 600;
    white-space: nowrap;
  }
  .chip.role {
    background: var(--accent-soft);
    color: var(--accent);
  }
  .renter .chip.role {
    background: rgba(255, 255, 255, 0.07);
    color: var(--text-2);
  }
  .chip.time {
    background: rgba(255, 255, 255, 0.07);
    color: var(--text-2);
    font-variant-numeric: tabular-nums;
  }
  .chip.time.soon {
    background: rgba(var(--red-rgb), 0.14);
    color: var(--red);
  }
  .art {
    flex: 1;
    min-height: 0;
    padding: calc(2 * var(--u)) calc(18 * var(--u));
    pointer-events: none;
  }
  .foot {
    display: flex;
    align-items: flex-end;
    justify-content: space-between;
    gap: calc(6 * var(--u));
  }
  .names {
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(1 * var(--u));
  }
  .label {
    font-family: var(--font-body);
    font-size: calc(11.5 * var(--u));
    font-weight: 600;
    color: var(--text);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .state {
    display: flex;
    align-items: center;
    gap: calc(5 * var(--u));
    font-family: var(--font-body);
    font-size: calc(10 * var(--u));
    color: var(--muted);
    white-space: nowrap;
  }
  .dot {
    width: calc(6 * var(--u));
    height: calc(6 * var(--u));
    border-radius: 50%;
    background: var(--faint);
  }
  .dot.garage {
    background: var(--accent);
  }
  .dot.out {
    background: var(--ok);
  }
  .dot.pound,
  .dot.expired {
    background: var(--red);
  }
  .dot.rented {
    background: var(--warn);
  }
  .plate {
    flex-shrink: 0;
    padding: calc(2 * var(--u)) calc(6 * var(--u));
    border-radius: calc(5 * var(--u));
    background: #e9ecf2;
    color: #11141c;
    font-family: var(--font-head);
    font-size: calc(10 * var(--u));
    font-weight: 700;
    letter-spacing: 0.06em;
    white-space: nowrap;
  }
</style>
