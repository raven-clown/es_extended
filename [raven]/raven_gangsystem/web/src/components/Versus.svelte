<script>
  import Badge from "./Badge.svelte";
  import { app } from "../lib/store.svelte.js";
  import { WAITING, resultOf, toneOf } from "../lib/logic.js";

  // Both gangs of a story with the points between them. below goes under the points
  let { story, size = 60, above = "", below = "" } = $props();

  const lost = (gang) => resultOf(story, gang.id) === "lost";
</script>

<div class="versus" style="--a:{toneOf(story.a.color)};--b:{toneOf(story.b.color)}">
  <Badge gang={story.a} {size} />
  <strong class="cut" class:lost={lost(story.a)}>{story.a.name}</strong>
  <div class="between">
    {#if above}<small class="cut">{above}</small>{/if}
    {#if story.state === WAITING}
      <span class="points vs">{app.t.story_vs}</span>
    {:else}
      <span class="points"><b class:lost={lost(story.a)}>{story.sa}</b><i></i><b class:lost={lost(story.b)}>{story.sb}</b></span>
    {/if}
    {#if below}<small class="cut">{below}</small>{/if}
  </div>
  <strong class="cut end" class:lost={lost(story.b)}>{story.b.name}</strong>
  <Badge gang={story.b} {size} />
</div>
