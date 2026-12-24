<script>
  import Text from "./Text.svelte";
  import { firstWord } from "../lib/letters.js";
  import { parse } from "../lib/text.js";

  // Large text with a colour that runs through it. Without fill it is the first word, and the colour leaves it with the time.
  // With fill it comes into the whole text. A text with colours of its own keeps them
  let { text, length = 0, run = 0, fill = false, state = "" } = $props();

  const parts = $derived(parse(text));
  const own = $derived(parts.some((part) => part.color));
  const split = $derived(!fill && !own && parts[0] ? firstWord(parts[0].text) : ["", ""]);
</script>

{#snippet rest()}{split[1]}{#each parts.slice(1) as part}<span class:bold={part.bold}>{part.text}</span>{/each}{/snippet}

{#if fill}
  <span class="word {state}"><Text {text} /><span class="ink in" aria-hidden="true" style="animation-duration:{length}ms"><Text {text} /></span></span>
{:else if split[0]}
  {#key run}<span class="word"
      >{split[0]}<span class="ink" class:out={length} aria-hidden="true" style={length ? `animation-duration:${length}ms` : ""}>{split[0]}</span></span
    >{/key}{@render rest()}
{:else}
  <Text {text} />
{/if}
