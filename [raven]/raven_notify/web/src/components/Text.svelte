<script>
  import { parse } from "../lib/text.js";

  let { text, keys = false } = $props();

  const parts = $derived(parse(text, keys));
</script>

{#each parts as part}{#if part.key}<span class="cap">{part.key}</span>{:else}<span class={part.color ? `c-${part.color}` : ""} class:bold={part.bold}>{part.text}</span>{/if}{/each}
