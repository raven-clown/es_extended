<script>
  let { name, size = 16, stroke = 1.8 } = $props();
</script>

<svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width={stroke} stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  {#if name === "x"}
    <path d="M6 6l12 12M18 6 6 18" />
  {:else if name === "search"}
    <circle cx="11" cy="11" r="7" /><path d="m20 20-3.5-3.5" />
  {:else if name === "cash"}
    <rect x="2.5" y="6" width="19" height="12" rx="2" /><circle cx="12" cy="12" r="2.6" /><path d="M6 9.5v5M18 9.5v5" />
  {:else if name === "bank"}
    <path d="M3 9.5 12 4l9 5.5M4.5 10v7.5M9 10v7.5M15 10v7.5M19.5 10v7.5M3 20h18" />
  {:else if name === "dirty"}
    <rect x="2.5" y="6" width="19" height="12" rx="2" /><path d="M8 15.5c2-1 2.5-4 5-4.5 1.6-.3 2.6.6 3 1.5" /><circle cx="7.5" cy="9.5" r=".6" /><circle cx="16.5" cy="15" r=".6" />
  {:else if name === "box"}
    <path d="m12 3 8 4.5v9L12 21l-8-4.5v-9z" /><path d="m4 7.5 8 4.5 8-4.5M12 12v9" />
  {:else if name === "fish"}
    <path d="M3 12c2.5-4 6.5-6 10.5-5.5 3 .4 5.4 2.6 6.5 5.5-1.1 2.9-3.5 5.1-6.5 5.5C9.5 18 5.5 16 3 12z" /><path d="M3 12 1.5 8.5M3 12l-1.5 3.5" /><circle cx="15.5" cy="11" r=".8" />
  {:else if name === "cart"}
    <path d="M3 4h2.2l2.3 11h11l2-8H7" /><circle cx="9.5" cy="19" r="1.4" /><circle cx="17" cy="19" r="1.4" />
  {:else if name === "swap"}
    <path d="M4 8h13.5M14 4.5 17.5 8 14 11.5" /><path d="M20 16H6.5M10 12.5 6.5 16l3.5 3.5" />
  {:else if name === "mission"}
    <rect x="5" y="4" width="14" height="17" rx="2" /><path d="M9 4V3h6v1" /><path d="m9 12 2 2 4-4M9 17h6" />
  {:else if name === "grid"}
    <rect x="4" y="4" width="6.5" height="6.5" rx="1.5" /><rect x="13.5" y="4" width="6.5" height="6.5" rx="1.5" /><rect x="4" y="13.5" width="6.5" height="6.5" rx="1.5" /><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1.5" />
  {:else if name === "tag"}
    <path d="M3.5 12.5V4h8.5l8.5 8.5-8.5 8.5z" /><circle cx="8" cy="8.5" r="1.3" />
  {:else if name === "arrow"}
    <path d="M5 12h14M13.5 6.5 19 12l-5.5 5.5" />
  {:else if name === "down"}
    <path d="M12 5v14M6.5 13.5 12 19l5.5-5.5" />
  {:else if name === "check"}
    <path d="m5 12.5 4.5 4.5L19 7.5" />
  {:else if name === "lock"}
    <rect x="5" y="10.5" width="14" height="10" rx="2" /><path d="M8.5 10.5V7.5a3.5 3.5 0 0 1 7 0v3" />
  {:else if name === "clock"}
    <circle cx="12" cy="12" r="8.5" /><path d="M12 7.5V12l3 2" />
  {:else if name === "stack"}
    <path d="m12 3.5 8.5 4.5-8.5 4.5L3.5 8z" /><path d="m3.5 12 8.5 4.5 8.5-4.5M3.5 16l8.5 4.5 8.5-4.5" />
  {:else if name === "user"}
    <circle cx="12" cy="8" r="4" /><path d="M4.5 21c.8-4.2 3.7-6.5 7.5-6.5s6.7 2.3 7.5 6.5" />
  {:else if name === "pin"}
    <path d="M12 21s6.5-6 6.5-11a6.5 6.5 0 0 0-13 0c0 5 6.5 11 6.5 11z" /><circle cx="12" cy="10" r="2.3" />
  {:else if name === "map"}
    <path d="m3.5 6.5 5.5-2 6 2 5.5-2v13l-5.5 2-6-2-5.5 2z" /><path d="M9 4.5v13M15 6.5v13" />
  {:else if name === "chev"}
    <path d="m6 9 6 6 6-6" />
  {:else if name === "plus"}
    <path d="M12 5v14M5 12h14" />
  {:else if name === "minus"}
    <path d="M5 12h14" />
  {:else if name === "spark"}
    <path d="M12 3.5 13.8 10l6.7 2-6.7 2L12 20.5 10.2 14l-6.7-2 6.7-2z" />
  {:else}
    <circle cx="12" cy="12" r="8" />
  {/if}
</svg>
