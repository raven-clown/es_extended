<script>
  import Heart from "./Heart.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { clock, distance, fill, num, parts } from "../lib/format.js";
  import { short } from "../lib/labels.js";
  import { along, big, side } from "../lib/view.js";
  import { dissolve } from "../lib/motion.js";

  let { view, gone, config, near, line, hidden } = $props();

  const L = $derived(config.locale);
  const time = $derived(big(view, gone));
  const right = $derived(side(view, near, line));
  const title = $derived(
    right.name ? fill(L.coming, { name: short(right.name, 16) }) : { near: L.nearest_medic, place: L.line_place, again: L.medic_gone }[right.kind] ?? L.on_duty,
  );
  const said = $derived({ again: L.looking_again, coming: L.far_away }[right.kind]);
  const written = $derived(right.kind === "near" ? distance(right.value, L) : parts(L.people, num(right.value)));
  const unit = $derived(`${right.kind === "near" && right.value >= 1000 ? "far" : right.kind}${right.name ?? ""}`);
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
          <small>{title}</small>
          {#if said}<b class="name">{said}</b>
          {:else}<span class="num"><i>{written[0]}</i><SubtleNumber value={right.value} format={() => written[1]} /><i>{written[2]}</i></span>{/if}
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
    max-width: calc(270 * var(--u));
  }

  .end > div {
    grid-area: 1 / 1;
    min-width: 0;
  }

  .num i {
    font-size: calc(18 * var(--u));
  }
</style>
