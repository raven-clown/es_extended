<script>
  import Cards from "./Cards.svelte";
  import Heart from "./Heart.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { clock, distance } from "../lib/format.js";
  import { along, big, side } from "../lib/view.js";
  import { dissolve } from "../lib/motion.js";

  let { view, gone, config, near, hold, list } = $props();

  const L = $derived(config.locale);
  const time = $derived(big(view, gone));
  const text = $derived(side(view, near, L));
  const far = $derived(near === false ? null : distance(near, L));
  const unit = $derived(far && near >= 1000 ? 2 : 1);
</script>

<div class="shade"></div>

<section class="left">
  <span class="label">{time.down ? L.until_up : L.waiting}</span>
  <b class="big"><SubtleNumber value={time.seconds} format={clock} even /></b>
</section>

<section class="right">
  {#if far}
    <div class="part" in:dissolve={{ delay: 120 }} out:dissolve={{ duration: 120 }}>
      <span class="label">{L.nearest_medic}</span>
      <b class="big">{#if far[0].trim()}<em>{far[0]}</em>{/if}{#key unit}<SubtleNumber value={near} format={() => far[1]} />{/key}<em>{far[2]}</em></b>
    </div>
  {:else}
    {#key text}
      <div class="part" in:dissolve={{ delay: 120 }} out:dissolve={{ duration: 120 }}>
        <b class="note">{text}</b>
      </div>
    {/key}
  {/if}
</section>

<Heart at={near === false ? null : along(near, config.line)} />
<Cards {list} keys={view.keys} {hold} columns={4} />

<style>
  .shade {
    position: absolute;
    inset: 0;
    background: radial-gradient(75% 85% at 50% 38%, transparent 40%, rgba(4, 6, 11, 0.82)),
      linear-gradient(0deg, #04070c 6%, rgba(4, 7, 12, 0.88) 34%, transparent 62%);
  }

  section {
    position: absolute;
    bottom: calc(332 * var(--u));
  }

  .left {
    left: var(--edge);
  }

  .right {
    right: var(--edge);
    width: 46%;
    height: calc(200 * var(--u));
    text-align: right;
  }

  .part {
    position: absolute;
    right: 0;
    bottom: 0;
    max-width: 100%;
  }

  .label {
    display: block;
    font-size: calc(21 * var(--u));
    line-height: 1.6;
    color: var(--text-2);
  }

  .big {
    --subtle-distance: 0.04em;
    --subtle-dur: 250ms;
    display: block;
    font: 600 calc(168 * var(--u)) / 0.95 var(--font-head);
    white-space: pre;
  }

  em {
    font-style: normal;
    font-size: calc(60 * var(--u));
  }

  .note {
    display: block;
    padding-bottom: calc(20 * var(--u));
    font: 600 calc(38 * var(--u)) / 1.4 var(--font-head);
  }
</style>
