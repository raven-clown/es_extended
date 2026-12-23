<script>
  import { MARK } from "../../lib/games/timing.js";
  import Cap from "../Cap.svelte";

  let { view, note } = $props();
</script>

<div class="line">
  <Cap key={note.keys[0]} down={view.held.length > 0} />
  <div class="field beats">
    <div class="target" style="left:{(MARK - view.half) * 100}%;width:{view.half * 200}%"></div>
    {#each view.beats as beat (beat.id)}
      {#if beat.at < 1.1}
        <div class="slide" style="transform:translateX({beat.at * 100}%)">
          <svg class="beat" class:good={beat.good} class:bad={beat.gone} viewBox="0 0 60 50" aria-hidden="true">
            <path d="M0 25h17l5-7 6 7 3-21 7 42 4-21h18" />
          </svg>
        </div>
      {/if}
    {/each}
  </div>
  <div class="count">{view.done}<small>/{view.length}</small></div>
</div>
