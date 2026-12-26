<script>
  let { name, size = 18 } = $props();
</script>

<svg style="width:calc({size} * var(--u));height:calc({size} * var(--u))" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  {#if name === "x"}
    <path d="M6 6l12 12M18 6 6 18" />
  {:else if name === "shield"}
    <path d="M12 3.500c2.300 1.700 4.700 2.500 7.500 2.600v5.400c0 4.300-2.900 7.400-7.500 9-4.600-1.600-7.500-4.700-7.500-9V6.100C7.300 6 9.700 5.200 12 3.500z" /><path d="m9 11.900 2.200 2.200 3.900-4.100" />
  {:else if name === "down"}
    <path d="m6.500 9.500 5.500 5.500 5.500-5.500" />
  {:else if name === "plus"}
    <path d="M12 5v14M5 12h14" />
  {:else if name === "minus"}
    <path d="M5 12h14" />
  {:else if name === "search"}
    <circle cx="10.500" cy="10.500" r="5.800" /><path d="m15 15 5 5" />
  {:else if name === "check"}
    <path d="m6 12.500 4 4 8-9" />
  {:else if name === "star"}
    <path d="m12 3.900 2.500 5.100 5.600.8-4 4 .9 5.600-5-2.700-5 2.700.9-5.600-4-4 5.600-.8z" />
  {:else if name === "all"}
    <path d="M9 4.500H4.500V9M15 4.500h4.500V9M9 19.500H4.500V15M15 19.500h4.500V15" />
  {/if}
</svg>

<style>
  svg {
    display: block;
    flex-shrink: 0;
  }
</style>
