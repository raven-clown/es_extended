<script>
  let { name, size = 18 } = $props();
</script>

<svg style="width:calc({size} * var(--u));height:calc({size} * var(--u))" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  {#if name === "x"}
    <path d="M6 6l12 12M18 6 6 18" />
  {:else if name === "cross"}
    <path d="M9 4h6v5h5v6h-5v5H9v-5H4V9h5z" />
  {:else if name === "down"}
    <path d="m6.500 9.500 5.500 5.500 5.500-5.500" />
  {:else if name === "check"}
    <path d="m5 12.500 4.500 4.500L19 7.500" />
  {:else if name === "plus"}
    <path d="M12 5v14M5 12h14" />
  {:else if name === "minus"}
    <path d="M5 12h14" />
  {:else if name === "all"}
    <path d="M9 4.500H4.500V9M15 4.500h4.500V9M9 19.500H4.500V15M15 19.500h4.500V15" />
  {:else if name === "pin"}
    <path d="M12 20.500c4-4.200 6-7.400 6-10.300a6 6 0 0 0-12 0c0 2.900 2 6.100 6 10.300z" /><circle cx="12" cy="10.200" r="2.100" />
  {:else if name === "flag"}
    <path d="M6 20.500V4.500M6 5c4-2 7 2 12 0v8.500c-5 2-8-2-12 0" />
  {/if}
</svg>

<style>
  svg {
    display: block;
    flex-shrink: 0;
  }
</style>
