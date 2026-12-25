<script>
  let { name, size = 18 } = $props();
</script>

<svg style="width:calc({size} * var(--u));height:calc({size} * var(--u))" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  {#if name === "x"}
    <path d="M6 6l12 12M18 6 6 18" />
  {:else if name === "people"}
    <circle cx="9.500" cy="8.300" r="3.700" /><path d="M2.700 19.500c.7-3.800 3.400-5.300 6.800-5.300s6.100 1.500 6.800 5.300M15.700 4.900a3.700 3.700 0 0 1 0 6.700M18.300 14.700c1.900.8 2.900 2.500 3.200 4.800" />
  {:else if name === "find"}
    <circle cx="10.500" cy="10.500" r="6" /><path d="m15 15 5 5" />
  {:else if name === "down"}
    <path d="m6.500 9.500 5.500 5.500 5.500-5.500" />
  {/if}
</svg>

<style>
  svg {
    display: block;
    flex-shrink: 0;
  }
</style>
