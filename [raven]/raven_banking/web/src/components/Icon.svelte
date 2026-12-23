<script>
  let { name, size = 16 } = $props();
</script>

<svg style="width:calc({size} * var(--u));height:calc({size} * var(--u))" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  {#if name === "x"}
    <path d="M6 6l12 12M18 6 6 18" />
  {:else if name === "plus" || name === "create"}
    <path d="M12 5v14M5 12h14" />
  {:else if name === "deposit"}
    <path d="M12 4v10.500M7 10l5 5 5-5M4.500 19.500h15" />
  {:else if name === "withdraw"}
    <path d="M12 15V4.500M7 9l5-5 5 5M4.500 19.500h15" />
  {:else if name === "transfer"}
    <path d="M4 8.500h15M15 4.500l4 4-4 4M20 15.500H5M9 11.500l-4 4 4 4" />
  {:else if name === "settings"}
    <path d="M4.500 19.500h4L19 9a2.100 2.100 0 0 0 0-3l-1-1a2.100 2.100 0 0 0-3 0L4.500 15.500zM13.500 6.500l4 4" />
  {:else if name === "check"}
    <path d="m5 12.500 4.500 4.500L19 7.500" />
  {:else if name === "alert"}
    <path d="M12 4 3 19.500h18zM12 10v4.500M12 17h.01" />
  {:else if name === "copy"}
    <rect x="8.500" y="8.500" width="11" height="11" rx="2" /><path d="M15.500 5.500a1 1 0 0 0-1-1h-9a1 1 0 0 0-1 1v9a1 1 0 0 0 1 1" />
  {/if}
</svg>

<style>
  svg {
    display: block;
    flex-shrink: 0;
  }
</style>
