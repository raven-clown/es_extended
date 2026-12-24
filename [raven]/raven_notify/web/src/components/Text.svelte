<script>
  import Cap from "./Cap.svelte";
  import { parse } from "../lib/text.js";

  // read is a text that parse went over already. ring goes to the first key of the text: { hold, fill, down }
  let { text = "", keys = false, ring = {}, read = null } = $props();

  const parts = $derived(read || parse(text, keys));
  const first = $derived(parts.find((part) => part.key));
</script>

{#each parts as part}{#if part.key}<Cap label={part.key} {...part === first ? ring : {}} />{:else}<span class={part.color ? `c-${part.color}` : ""} class:bold={part.bold}>{part.text}</span>{/if}{/each}
