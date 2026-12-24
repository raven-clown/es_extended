<script>
  import Cap from "./Cap.svelte";
  import Icon from "./Icon.svelte";
  import { SCENES, spotsOf } from "./scenes/index.js";

  // The look "scene": the thing itself on the picture of the game, the words beside it
  let { note, setup, view, state: at, title, left, click, aim } = $props();

  const Drawing = $derived(SCENES[note.game]);
  const spots = $derived(spotsOf(note.game));
  const place = ([x, y, , w]) => `left:calc(${x} * var(--u));top:calc(${y} * var(--u));${w ? `width:calc(${w} * var(--u))` : ""}`;
  const parts = $derived(note.parts);
  // A step and the gap behind it are as wide as one and a quarter
  const step = $derived(Math.min(20, (spots.state ? 187 : Math.min(187, spots.words[3])) / note.rounds / 1.25));
</script>

{#snippet about(where, style)}
  <div class="about {where}" {style}>
    {#if parts.rounds && note.rounds > 1}
      <div class="steps" style="--step:{step}">{#each { length: note.rounds } as _, i (i)}<i class:on={i < view.round}></i>{/each}</div>
    {/if}
    {#if parts.misses && left !== null}
      <div class="chip" class:last={left <= 0}><i></i>{note.left || (setup.texts.left ?? "Mistakes left")} {Math.max(0, left)}</div>
    {/if}
    {#if parts.time && note.time > 0}
      <div class="clock" class:still={at.over}><i style="animation-duration:{note.time}ms;animation-delay:{note.delay}ms"></i></div>
    {/if}
    {#if parts.cancel && note.cancel}<div class="give"><Cap key={setup.cancelKey} small />{setup.texts.cancel}</div>{/if}
  </div>
{/snippet}

<section
  class="scene t-modal {view.mark}"
  data-game={note.game}
  class:is-open={at.open && !at.leaving}
  class:is-closing={at.leaving}
  class:over={at.over}
  style="--kind:{at.color}"
>
  <Drawing {view} {note} texts={setup.texts} {click} {aim} />

  <div class="say {spots.words[2]}" style={place(spots.words)}>
    {#if parts.title && title}
      <div class="title">{#if at.over}<Icon name={at.won ? "check" : "close"} />{/if}{title}</div>
    {/if}
    {#if parts.hint && note.hint}<div class="hint">{note.hint}</div>{/if}
    {#if !spots.state}{@render about("below")}{/if}
  </div>
  {#if spots.state}{@render about(spots.state[2], place(spots.state))}{/if}
</section>
