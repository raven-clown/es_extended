<script>
  import SubtleNumber from "./SubtleNumber.svelte";
  import { clock, num, parts } from "../lib/format.js";

  // Who is left of the team and when the event is over
  let { L, mode, gone, team } = $props();

  const people = $derived(parts(L.people, num(team?.alive ?? 0)));
  const ends = $derived(mode.ends === undefined ? null : Math.max(0, Math.ceil(mode.ends - gone)));
</script>

{#if mode.team}
  <div class="end">
    <small>{L.team}</small>
    <span class="num mid later" class:here={team}><i>{people[0]}</i><SubtleNumber value={team?.alive ?? 0} format={() => people[1]} /><i>{people[2]}</i></span>
  </div>
{/if}
{#if mode.team && ends !== null}<span class="cut"></span>{/if}
{#if ends !== null}
  <div class="end">
    <small>{L.ends}</small>
    <span class="num mid"><SubtleNumber value={ends} format={clock} even /></span>
  </div>
{/if}

<style>
  .end {
    flex: none;
  }

  .later {
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }

  .here {
    opacity: 1;
  }

  .num i {
    font-size: calc(18 * var(--u));
  }
</style>
