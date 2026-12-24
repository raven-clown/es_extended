<script>
  import Text from "./Text.svelte";
  import { firstPart } from "../lib/letters.js";
  import { parse } from "../lib/text.js";

  // Large text with a colour that runs through it. Without fill it is the first word, and the colour leaves it with the time.
  // With fill it comes into the whole text. A text with colours of its own keeps them
  let { text, length = 0, run = 0, fill = false, state = "" } = $props();

  const split = $derived(firstPart(parse(text)));
</script>

{#if fill}
  <span class="word {state}"><Text {text} /><span class="ink in" aria-hidden="true" style="animation-duration:{length}ms"><Text {text} /></span></span>
{:else if split[0]}
  {#key run}<span class="word"
      >{split[0]}<span class="ink" class:out={length} aria-hidden="true" style={length ? `animation-duration:${length}ms` : ""}>{split[0]}</span></span
    >{/key}<Text read={split[1]} />
{:else}
  <Text {text} />
{/if}
