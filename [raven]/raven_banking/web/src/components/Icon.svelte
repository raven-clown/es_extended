<script>
  let { name, size = 16 } = $props();
</script>

<svg style="width:calc({size} * var(--u));height:calc({size} * var(--u))" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  {#if name === "x"}
    <path d="M6 6l12 12M18 6 6 18" />
  {:else if name === "plus" || name === "open"}
    <path d="M12 5v14M5 12h14" />
  {:else if name === "deposit"}
    <path d="M12 4v10.500M7 10l5 5 5-5M4.500 19.500h15" />
  {:else if name === "withdraw"}
    <path d="M12 15V4.500M7 9l5-5 5 5M4.500 19.500h15" />
  {:else if name === "transfer"}
    <path d="M4 8.500h15M15 4.500l4 4-4 4M20 15.500H5M9 11.500l-4 4 4 4" />
  {:else if name === "settings"}
    <path d="M4.500 19.500h4L19 9a2.100 2.100 0 0 0 0-3l-1-1a2.100 2.100 0 0 0-3 0L4.500 15.500zM13.500 6.500l4 4" />
  {:else if name === "bank"}
    <path d="M3.500 9.500 12 4.500l8.500 5zM6 12.500v5M10 12.500v5M14 12.500v5M18 12.500v5M3.500 20h17" />
  {:else if name === "atm"}
    <path d="M4 5h16a1 1 0 0 1 1 1v6a1 1 0 0 1-1 1h-2M6 13H4a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1M6 9h12" /><rect x="7.500" y="9" width="9" height="11" rx="1" /><circle cx="12" cy="14.500" r="1.800" />
  {:else if name === "history"}
    <path d="M4 12a8 8 0 1 0 2.500-5.800L4 8.500M4 4.500v4h4M12 8v4.500l3 1.800" />
  {:else if name === "fee"}
    <path d="M7 3.500h10a1 1 0 0 1 1 1V20l-3-1.800L12 20l-3-1.800L6 20V4.500a1 1 0 0 1 1-1zM9.500 8.500h5M9.500 12.500h5" />
  {:else if name === "bill"}
    <path d="M7.500 3.500H14l4.500 4.500v11a1.500 1.500 0 0 1-1.500 1.500H7.500A1.500 1.500 0 0 1 6 19V5a1.500 1.500 0 0 1 1.500-1.500zM14 3.500V8h4.500M9.500 14.500l2 2 3.500-4" />
  {:else if name === "close"}
    <rect x="5.500" y="10.500" width="13" height="9.500" rx="1.500" /><path d="M8.500 10.500V8a3.500 3.500 0 0 1 7 0v2.500M12 14v2.500" />
  {:else if name === "script"}
    <rect x="6.500" y="6.500" width="11" height="11" rx="2" /><path d="M10 3.500v3M14 3.500v3M10 17.500v3M14 17.500v3M3.500 10h3M3.500 14h3M17.500 10h3M17.500 14h3" />
  {:else if name === "people" || name === "wage"}
    <circle cx="9" cy="8.500" r="3.500" /><path d="M3 19.500c0-3.300 2.700-5.500 6-5.500s6 2.200 6 5.500M15.500 5.300a3.500 3.500 0 0 1 0 6.400M17.500 14.600c2.100.7 3.500 2.500 3.500 4.900" />
  {:else if name === "badge"}
    <path d="M12 3.500 19 6v5.500c0 4.300-2.900 7.400-7 9-4.100-1.600-7-4.700-7-9V6zM9 11.800l2.200 2.200 4-4.200" />
  {:else if name === "left"}
    <path d="m14.500 6-6 6 6 6" />
  {:else if name === "down"}
    <path d="M12 5v13M6.500 12.500 12 18l5.500-5.500" />
  {:else if name === "qr"}
    <rect x="4" y="4" width="6" height="6" rx="1" /><rect x="14" y="4" width="6" height="6" rx="1" /><rect x="4" y="14" width="6" height="6" rx="1" /><path d="M14 14h2.500v2.500M20 14v.01M14 20v-.01M17 20h3v-3" />
  {:else if name === "envelope"}
    <rect x="6" y="3.500" width="12" height="17" rx="1.500" /><path d="M6 8.500c3.500 2.600 8.500 2.600 12 0" /><circle cx="12" cy="11" r="1.700" />
  {:else if name === "refund"}
    <path d="M9 13.500 4.500 9 9 4.500M4.500 9H15a4.800 4.800 0 0 1 0 9.500H9" />
  {:else if name === "right"}
    <path d="m9.500 6 6 6-6 6" />
  {:else if name === "check"}
    <path d="m5 12.500 4.500 4.500L19 7.500" />
  {:else if name === "alert"}
    <path d="M12 4 3 19.500h18zM12 10v4.500M12 17h.01" />
  {:else if name === "repeat"}
    <path d="M4.500 11V9.500a3 3 0 0 1 3-3h11M15.500 3.500l3 3-3 3M19.500 13v1.500a3 3 0 0 1-3 3h-11M8.500 20.500l-3-3 3-3" />
  {:else if name === "search"}
    <circle cx="10.500" cy="10.500" r="6" /><path d="m15 15 5 5" />
  {:else if name === "pin" || name === "pinned"}
    <path fill={name === "pinned" ? "currentColor" : "none"} d="M9 4h6l-.700 5.800 3.200 3.200v1.500h-11V13l3.200-3.200z" /><path d="M12 14.500V20" />
  {:else if name === "print"}
    <path d="M7.500 9V4h9v5M7.500 17H5.500a1.500 1.500 0 0 1-1.500-1.500v-5A1.500 1.500 0 0 1 5.500 9h13a1.500 1.500 0 0 1 1.500 1.500v5a1.500 1.500 0 0 1-1.500 1.500h-2" /><path d="M7.500 14h9v6h-9z" />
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
