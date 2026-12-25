<script>
  import Heart from "./Heart.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { clock, distance, num, parts } from "../lib/format.js";
  import { along, big, side } from "../lib/view.js";
  import { dissolve } from "../lib/motion.js";

  let { view, gone, config, near, hidden } = $props();

  const L = $derived(config.locale);
  const time = $derived(big(view, gone));
  const right = $derived(side(view, near));
  const written = $derived(right.kind === "near" ? distance(right.value, L) : parts(L.people, num(right.value)));
  const unit = $derived(right.kind === "near" && right.value >= 1000 ? "far" : right.kind);
</script>

<div class="row live">
  <div class="side">
    <small>{time.down ? L.until_up : L.waiting}</small>
    <span class="num"><SubtleNumber value={time.seconds} format={clock} even /></span>
  </div>
  <div class="grow"><Heart at={right.kind === "near" ? along(right.value, config.line) : null} still={hidden} /></div>
  <div class="side end">
    {#if right.kind}
      {#key unit}
        <div in:dissolve={{ delay: 120 }} out:dissolve={{ duration: 120 }}>
          <small>{right.kind === "near" ? L.nearest_medic : L.on_duty}</small>
          <span class="num"><i>{written[0]}</i><SubtleNumber value={right.value} format={() => written[1]} /><i>{written[2]}</i></span>
        </div>
      {/key}
    {/if}
  </div>
</div>

<style>
  .live {
    background: radial-gradient(34% 130% at 38% 50%, rgba(var(--accent-rgb), 0.16), transparent);
  }

  .side {
    flex: none;
    display: grid;
    min-width: calc(124 * var(--u));
  }

  .end > div {
    grid-area: 1 / 1;
  }

  .num i {
    font-size: calc(18 * var(--u));
  }
</style>
