<script>
  import { ui } from "../lib/state.svelte.js";
  import { carImages, nextImage, keyClock, timeLeft, formatDate, stateLabel } from "../lib/keys.js";

  let { k, onmenu } = $props();

  const t = $derived(ui.config.locale);
  const list = $derived(carImages(ui.keys?.images, k));
  const now = $derived(ui.now + (ui.keys?.offset || 0));
  const clock = $derived(keyClock(k, now, ui.expiry.warn || 86400));
  const title = $derived(
    [k.label || k.display || k.plate, k.plate, stateLabel(k, t), clock ? formatDate(clock.at) : ""].filter(Boolean).join(" · "),
  );
</script>

<div
  class="key-card"
  class:renter={k.role === "renter"}
  class:expired={k.state === "expired"}
  role="button"
  tabindex="-1"
  {title}
  oncontextmenu={(e) => {
    e.preventDefault();
    onmenu(e, k);
  }}
  onclick={(e) => onmenu(e, k)}
>
  <div class="box">
    <div class="chip role">
      <iconify-icon icon={k.role === "renter" ? "mdi:key-chain-variant" : "mdi:car-key"}></iconify-icon>
      {k.role === "renter" ? t.key_renter : t.key_owner}
    </div>
    {#if clock}
      <div class="chip time" class:soon={clock.soon}>{timeLeft(clock.left, t)}</div>
    {:else if k.state === "expired"}
      <div class="chip time soon">{t.key_state_expired}</div>
    {/if}
    <img src={list[0]} alt="" data-i="0" onerror={(e) => nextImage(e, list)} />
    <div class="state"><span class="dot {k.state}" class:rented={k.rentUntil && k.role === "owner"}></span>{stateLabel(k, t)}</div>
    <div class="name">
      <span class="label">{k.label || k.display || k.plate}</span>
      <span class="plate">{k.plate}</span>
    </div>
  </div>
</div>

<style>
  .key-card {
    display: flex;
    padding: calc(5 * var(--px-to-vh));
    border-radius: calc(12 * var(--px-to-vh));
    border: calc(1 * var(--px-to-vh)) solid rgba(255, 255, 255, 0.07);
    background: rgba(11, 12, 26, 0.25);
    cursor: pointer;
    transition: border-color 260ms cubic-bezier(0.22, 0.61, 0.36, 1);
  }
  .key-card:hover {
    border-color: rgba(10, 175, 251, 0.45);
  }
  .box {
    position: relative;
    width: calc(210 * var(--px-to-vh));
    height: calc(106 * var(--px-to-vh));
    box-sizing: border-box;
    overflow: hidden;
    border-radius: calc(8 * var(--px-to-vh));
    background:
      linear-gradient(180deg, rgba(255, 255, 255, 0.06) 0%, rgba(255, 255, 255, 0.02) 100%),
      rgba(18, 20, 43, 0.92);
    box-shadow:
      inset 0 calc(1 * var(--px-to-vh)) 0 rgba(255, 255, 255, 0.06),
      0 calc(4 * var(--px-to-vh)) calc(12 * var(--px-to-vh)) rgba(0, 0, 0, 0.45);
    transition: background 260ms cubic-bezier(0.22, 0.61, 0.36, 1);
  }
  .key-card:hover .box {
    background:
      radial-gradient(60% 60% at 50% 45%, rgba(10, 175, 251, 0.2) 0%, rgba(10, 175, 251, 0) 100%),
      linear-gradient(180deg, rgba(255, 255, 255, 0.07) 0%, rgba(255, 255, 255, 0.02) 100%),
      rgba(18, 20, 43, 0.92);
  }
  .expired .box {
    filter: saturate(0.4);
  }
  img {
    position: absolute;
    left: 50%;
    top: calc(44 * var(--px-to-vh));
    transform: translate(-50%, -50%);
    width: calc(120 * var(--px-to-vh));
    height: calc(62 * var(--px-to-vh));
    object-fit: contain;
    filter: drop-shadow(0 calc(4 * var(--px-to-vh)) calc(6 * var(--px-to-vh)) rgba(0, 0, 0, 0.55));
  }
  .chip {
    position: absolute;
    top: calc(6 * var(--px-to-vh));
    display: flex;
    align-items: center;
    gap: calc(3 * var(--px-to-vh));
    padding: calc(2 * var(--px-to-vh)) calc(5 * var(--px-to-vh));
    border-radius: calc(4 * var(--px-to-vh));
    font-family: Bai Jamjuree;
    font-size: calc(8 * var(--px-to-vh));
    font-weight: 700;
    line-height: 1;
    letter-spacing: 0.04em;
    z-index: 1;
  }
  .chip.role {
    left: calc(6 * var(--px-to-vh));
    background: rgba(10, 175, 251, 0.14);
    color: #0aaffb;
  }
  .renter .chip.role {
    background: rgba(255, 255, 255, 0.1);
    color: rgba(255, 255, 255, 0.85);
  }
  .chip.role iconify-icon {
    font-size: calc(10 * var(--px-to-vh));
  }
  .chip.time {
    right: calc(6 * var(--px-to-vh));
    background: rgba(255, 255, 255, 0.1);
    color: rgba(255, 255, 255, 0.8);
  }
  .chip.time.soon {
    background: rgba(251, 10, 10, 0.22);
    color: #ff5a5a;
  }
  .state {
    position: absolute;
    left: calc(8 * var(--px-to-vh));
    bottom: calc(24 * var(--px-to-vh));
    display: flex;
    align-items: center;
    gap: calc(4 * var(--px-to-vh));
    color: rgba(255, 255, 255, 0.6);
    font-family: "Noto Sans Thai";
    font-size: calc(8 * var(--px-to-vh));
  }
  .dot {
    width: calc(5 * var(--px-to-vh));
    height: calc(5 * var(--px-to-vh));
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.4);
  }
  .dot.garage {
    background: #0aaffb;
  }
  .dot.out {
    background: #7be38a;
  }
  .dot.pound,
  .dot.expired {
    background: #ff5a5a;
  }
  .dot.rented {
    background: #f5c451;
  }
  .name {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    height: calc(20 * var(--px-to-vh));
    box-sizing: border-box;
    padding: 0 calc(8 * var(--px-to-vh));
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(6 * var(--px-to-vh));
    background: rgba(255, 255, 255, 0.07);
    border-top: calc(1 * var(--px-to-vh)) solid rgba(255, 255, 255, 0.05);
  }
  .label {
    color: #fff;
    font-family: "Noto Sans Thai";
    font-size: calc(10 * var(--px-to-vh));
    font-weight: 500;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .plate {
    flex-shrink: 0;
    padding: calc(1 * var(--px-to-vh)) calc(4 * var(--px-to-vh));
    border-radius: calc(3 * var(--px-to-vh));
    background: rgba(255, 255, 255, 0.9);
    color: #12142b;
    font-family: Bai Jamjuree;
    font-size: calc(8 * var(--px-to-vh));
    font-weight: 700;
    letter-spacing: 0.06em;
  }
</style>
