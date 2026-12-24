<script>
  import Letters from "./Letters.svelte";
  import Mark from "./Mark.svelte";
  import Text from "./Text.svelte";
  import { sizeOf } from "../lib/letters.js";

  let { note, design, run = 0, timeLine = true } = $props();

  const time = $derived(timeLine && note.duration ? note.duration : 0);
  // A line on both sides of the sender instead of a stop on the line
  const wings = $derived(design.track && note.style !== "line");
</script>

{#snippet wing(side)}
  <span class="wing {side}">{#key run}<span class="line" class:still={!time} style={time ? `animation-duration:${time}ms` : ""}></span>{/key}</span>
{/snippet}

{#snippet content()}
  <div class="from">
    {#if wings}{@render wing("left")}{/if}<span>{note.title}</span>{#if note.by}<span class="by">{note.by}</span>{/if}{#if wings}{@render wing("right")}{/if}
  </div>
  <div class="text letters-{sizeOf(note.text, 32, 90)}">
    {#if design.letters}<Letters text={note.text} length={time} {run} />{:else}<Text text={note.text} />{/if}
  </div>
{/snippet}

{#if !wings}<Mark icon={note.icon} how={design.mark} length={time} {run} />{/if}
{#if note.style === "line"}
  {@render content()}
{:else}
  <div class="body">{@render content()}</div>
{/if}
{#if time && design.line && !wings}
  {#key run}<div class="time"><div class="line" style="animation-duration:{time}ms"></div></div>{/key}
{/if}
