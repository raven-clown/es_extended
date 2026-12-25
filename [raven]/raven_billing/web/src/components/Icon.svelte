<script>
  let { name, size = 16 } = $props();
</script>

<svg style="width:calc({size} * var(--u));height:calc({size} * var(--u))" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  {#if name === "x"}
    <path d="M6 6l12 12M18 6 6 18" />
  {:else if name === "bill"}
    <path d="M7 3.500h10a1 1 0 0 1 1 1V20l-3-1.800L12 20l-3-1.800L6 20V4.500a1 1 0 0 1 1-1zM9.500 8.500h5M9.500 12.500h5" />
  {:else if name === "pad"}
    <path d="M6 5.500h12a1 1 0 0 1 1 1V20H5V6.500a1 1 0 0 1 1-1zM8.500 3.500v3.500M12 3.500v3.500M15.500 3.500v3.500M8.500 11.500h7M8.500 15.500h4" />
  {:else if name === "check"}
    <path d="m5 12.500 4.500 4.500L19 7.500" />
  {:else if name === "alert"}
    <path d="M12 4 3 19.500h18zM12 10v4.500M12 17h.01" />
  {:else if name === "time"}
    <circle cx="12" cy="12" r="8" /><path d="M12 7.500V12l3 2" />
  {:else if name === "down"}
    <path d="m6.500 9.500 5.500 5.500 5.500-5.500" />
  {:else if name === "left"}
    <path d="M14.500 6.500 9 12l5.500 5.500" />
  {:else if name === "right"}
    <path d="M9.500 6.500 15 12l-5.500 5.500" />
  {:else if name === "less"}
    <path d="M6 12h12" />
  {:else if name === "plus"}
    <path d="M6 12h12M12 6v12" />
  {:else if name === "scales"}
    <path d="M12 4.500v15M8 19.500h8M5 7.500h14M5 7.500l-2.500 6a2.700 2.700 0 0 0 5 0zM19 7.500l-2.500 6a2.700 2.700 0 0 0 5 0z" />
  {:else if name === "parts"}
    <path d="M4.500 6.500h15v13h-15zM4.500 10.500h15M8.500 4.500v3.500M15.500 4.500v3.500M8.500 14.500h2M13.500 14.500h2" />
  {:else if name === "search"}
    <circle cx="11" cy="11" r="6" /><path d="m19.500 19.500-4.200-4.200" />
  {:else if name === "person"}
    <circle cx="12" cy="8.500" r="3.500" /><path d="M5 19.500c0-3.300 3.100-5.500 7-5.500s7 2.200 7 5.500" />
  {/if}
</svg>

<style>
  svg {
    display: block;
    flex-shrink: 0;
  }
</style>
