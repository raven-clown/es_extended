<script>
  import BarSlant from "./BarSlant.svelte";
  import BarTheme from "./BarTheme.svelte";
  import Buffs from "./Buffs.svelte";
  import Feed from "./Feed.svelte";
  import Notice from "./Notice.svelte";
  import Prompts from "./Prompts.svelte";
  import Ring from "./Ring.svelte";
  import Table from "./Table.svelte";
  import { app, here, shades, time } from "../../lib/store.svelte.js";
  import { crew, facing, scoreOf } from "../../lib/match.js";
  import { middle } from "../../lib/clock.js";
  import { dissolve } from "../../lib/motion.js";

  let { match, covered = false } = $props();

  const L = $derived(app.config.locale);
  const features = $derived(app.config.features);
  const bar = $derived(app.config.bar);
  const tones = $derived(shades(match));
  const teams = $derived(facing(match).map((side) => ({ number: side, side: match.sides[side - 1], people: crew(match, side), score: scoreOf(match, side), shade: tones[side] })));
  const clock = $derived(middle(match, time.now, L, bar.hurry));
  const me = $derived(match.people[match.place]);
  const marked = $derived(here.watch ? here.watch.picked : here.stands ? here.stands.follow : match.place);
  const Bar = $derived(app.look === "slant" ? BarSlant : BarTheme);
</script>

<div class="hud" class:covered transition:dissolve={{ duration: 200 }}>
  {#if here.ring}<Ring ring={here.ring} person={me} {L} />{/if}
  {#if features.bar}
    <div class="top" style="--top:{bar.top};--k:{bar.scale * (app.look === 'slant' ? 0.84 : 0.78)}">
      {#key app.look}<div class="hold" in:dissolve={{ duration: 200 }}><Bar {teams} {clock} {match} {marked} {L} /></div>{/key}
    </div>
  {/if}
  {#if features.feed}<Feed shades={tones} own={match.side} />{/if}
  {#if features.buffs}<Buffs person={me} />{/if}
  {#if !here.watch && !here.stands}<Prompts {match} {L} />{/if}
  {#if !here.ring && !here.watch && !here.stands}<Notice {match} {L} />{/if}
  {#if here.table && features.table && !covered}<Table {teams} {match} {L} />{/if}
</div>

<style>
  .hud {
    position: absolute;
    inset: 0;
    transition: opacity 250ms var(--ease), visibility 0s;
  }
  .covered {
    opacity: 0;
    visibility: hidden;
    transition: opacity 150ms var(--ease), visibility 0s 150ms;
  }
  .top {
    --u: calc(1vh / 10.8 * var(--ui-scale) * var(--k));
    position: absolute;
    left: 0;
    right: 0;
    top: calc(var(--top) * 1vh / 10.8);
    display: flex;
    justify-content: center;
  }
  .hold {
    display: flex;
  }
</style>
