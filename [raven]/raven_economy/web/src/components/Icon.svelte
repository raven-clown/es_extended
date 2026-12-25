<script>
  let { name, size = null } = $props();
</script>

<svg
  class="icon"
  style={size ? `width:calc(${size} * var(--u));height:calc(${size} * var(--u))` : ""}
  viewBox="0 0 24 24"
  fill="none"
  stroke="currentColor"
  stroke-width="1.8"
  stroke-linecap="round"
  stroke-linejoin="round"
  aria-hidden="true"
>
  {#if name === "grid"}
    <rect x="4" y="4" width="6.5" height="6.5" rx="1.6" /><rect x="13.5" y="4" width="6.5" height="6.5" rx="1.6" /><rect x="4" y="13.5" width="6.5" height="6.5" rx="1.6" /><rect x="13.5" y="13.5" width="6.5" height="6.5" rx="1.6" />
  {:else if name === "search"}
    <circle cx="11" cy="11" r="7" /><path d="m20 20-3.5-3.5" />
  {:else if name === "x"}
    <path d="M6 6l12 12M18 6 6 18" />
  {:else if name === "cash"}
    <rect x="2.5" y="6.5" width="19" height="11" rx="2" /><circle cx="12" cy="12" r="2.5" /><path d="M6 9.5v5M18 9.5v5" />
  {:else if name === "bank"}
    <path d="M3.5 9.5 12 4.5l8.5 5M5 10v7M9.5 10v7M14.5 10v7M19 10v7M3.5 19.5h17" />
  {:else if name === "dirty"}
    <rect x="2.5" y="6.5" width="19" height="11" rx="2" /><path d="M8 15c1.8-.9 2.4-3.6 4.6-4 1.5-.3 2.4.5 2.8 1.4" /><path d="M6.5 9.5h.01M17.5 14.5h.01" />
  {:else if name === "fish"}
    <path d="M3.5 12c2.4-3.8 6.2-5.7 10-5.2 2.9.4 5.2 2.5 6.3 5.2-1.1 2.7-3.4 4.8-6.3 5.2-3.8.5-7.6-1.4-10-5.2z" /><path d="M3.5 12 2 8.8M3.5 12 2 15.2" /><path d="M15.5 11h.01" />
  {:else if name === "cart"}
    <path d="M3.5 4.5h2l2.3 10.5h10.4l2-7.5H6.9" /><circle cx="9.5" cy="19" r="1.4" /><circle cx="16.8" cy="19" r="1.4" />
  {:else if name === "swap"}
    <path d="M4.5 8h13M14 4.5 17.5 8 14 11.5" /><path d="M19.5 16h-13M10 12.5 6.5 16l3.5 3.5" />
  {:else if name === "mission"}
    <rect x="5" y="4.5" width="14" height="16" rx="2" /><path d="M9 4.5V3.5h6v1" /><path d="m9 12 2 2 4-4M9 17h6" />
  {:else if name === "ticket"}
    <path d="M4 7h16v3.2a1.8 1.8 0 0 0 0 3.6V17H4v-3.2a1.8 1.8 0 0 0 0-3.6zM14.5 7.5v1.6M14.5 11.2v1.6M14.5 14.9v1.6" />
  {:else if name === "tag"}
    <path d="M3.5 12.3V4h8.3l8.7 8.7-8.3 8.3z" /><path d="M8 8.5h.01" />
  {:else if name === "sell"}
    <path d="M12 3.5v11M7.5 10 12 14.5l4.5-4.5" /><path d="M4.5 15.5v3A1.5 1.5 0 0 0 6 20h12a1.5 1.5 0 0 0 1.5-1.5v-3" />
  {:else if name === "arrow"}
    <path d="M5 12h14M13.5 6.5 19 12l-5.5 5.5" />
  {:else if name === "check"}
    <path d="m5 12.5 4.5 4.5L19 7.5" />
  {:else if name === "lock"}
    <rect x="5" y="10.5" width="14" height="10" rx="2" /><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5" />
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
  {:else if name === "chev-down"}
    <path d="m6 9 6 6 6-6" />
  {:else if name === "plus"}
    <path d="M12 5v14M5 12h14" />
  {:else if name === "minus"}
    <path d="M5 12h14" />
  {:else if name === "info"}
    <circle cx="12" cy="12" r="8.5" /><path d="M12 11v5M12 8h.01" />
  {:else}
    <path d="m12 3 8.5 4.5v9L12 21l-8.5-4.5v-9z" /><path d="m3.5 7.5 8.5 4.5 8.5-4.5M12 12v9" />
  {/if}
</svg>

<style>
  .icon {
    display: block;
    flex-shrink: 0;
    width: 1em;
    height: 1em;
  }
</style>
