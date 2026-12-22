<script>
  import { parse } from "../lib/text.js";

  let { text } = $props();

  const parts = $derived(parse(text));
</script>

{#each parts as part}<span class={part.color ? `c-${part.color}` : ""} class:bold={part.bold}>{part.text}</span>{/each}
