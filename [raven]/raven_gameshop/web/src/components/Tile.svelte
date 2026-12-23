<script>
  import Art from "./Art.svelte";
  import Lock from "./Lock.svelte";
  import { t, toneOf } from "../lib/state.svelte.js";

  let { prize, amount = "", corner = "", note = "", label = prize.label, size = 104, tall = 1, gone = false, hidden = false, lock = null, plain = false } = $props();

  const long = $derived(String(amount).length > 6);
  const below = $derived(note || (long ? corner : ""));
  const rare = $derived(!hidden && prize.kind !== "nothing" && (prize.rarity ?? 1) > 1);
</script>

<div class="tile" class:rare class:gone class:plain style="--t:{size};--k:{tall};--rarity:{toneOf(prize)}">
  <div class="top"><span>{hidden || long ? "" : corner}</span><b class:money={prize.kind === "account"}>{hidden ? "" : amount}</b></div>
  <div class="art"><Art {prize} {hidden} size={size * (tall > 1.1 ? 0.56 : below && !hidden ? 0.46 : 0.5)} /></div>
  <div class="label">{hidden ? t("unknown") : label}</div>
  {#if below && !hidden}<div class="note">{below}</div>{/if}
  {#if lock}<span class="lock"><Lock g={lock} size={Math.max(20, size * 0.19)} /></span>{/if}
</div>

<style>
  .tile {
    --e: calc(var(--t) * var(--u) / 104);
    position: relative;
    width: calc(var(--t) * var(--u));
    height: calc(var(--t) * var(--k) * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    padding: calc(7 * var(--e)) calc(8 * var(--e)) calc(9 * var(--e));
    border-radius: calc(10 * var(--e));
    background: var(--glass-card), rgba(12, 15, 23, 0.84);
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line-strong);
    text-align: center;
    text-shadow: none;
  }
  .plain {
    background: var(--glass-card);
    box-shadow:
      var(--hi),
      0 0 0 calc(1 * var(--u)) var(--line);
  }
  .rare::after {
    content: "";
    position: absolute;
    inset: auto calc(12 * var(--e)) 0;
    height: calc(2 * var(--e));
    border-radius: calc(2 * var(--e));
    background: var(--rarity);
    box-shadow: 0 0 calc(12 * var(--e)) var(--rarity);
  }
  .gone {
    opacity: 0.38;
  }
  .top {
    width: 100%;
    height: calc(15 * var(--e));
    display: flex;
    align-items: center;
    justify-content: space-between;
    font-family: var(--font-head);
    font-size: calc(11 * var(--e));
    font-weight: 500;
    line-height: 1;
    white-space: nowrap;
    color: var(--text-2);
  }
  .top b {
    font-size: calc(13 * var(--e));
    font-weight: 600;
    color: var(--text);
  }
  .top .money {
    color: #8fe6bb;
  }
  .art {
    flex: 1;
    min-height: 0;
    display: grid;
    place-items: center;
  }
  .label,
  .note {
    width: 100%;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(12 * var(--e));
    font-weight: 500;
    line-height: 1.35;
  }
  .note {
    font-size: calc(10.5 * var(--e));
    color: var(--text-2);
  }
  .rare .note {
    color: var(--rarity);
  }
  .lock {
    position: absolute;
    right: calc(7 * var(--e));
    top: calc(26 * var(--e));
  }
</style>
