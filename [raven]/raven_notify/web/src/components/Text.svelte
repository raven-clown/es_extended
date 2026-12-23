<script>
  import Cap from "./Cap.svelte";
  import { parse } from "../lib/text.js";

  // ring goes to the first key of the text: { hold, fill, down }
  let { text, keys = false, ring = {} } = $props();

  const parts = $derived(parse(text, keys));
  const first = $derived(parts.find((part) => part.key));
</script>

{#each parts as part}{#if part.key}<Cap label={part.key} {...part === first ? ring : {}} />{:else}<span class={part.color ? `c-${part.color}` : ""} class:bold={part.bold}>{part.text}</span>{/if}{/each}
