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
  {:else if name === "dice"}
    <rect x="4" y="4" width="16" height="16" rx="3.5" /><path d="M8.6 8.6h.01M15.4 8.6h.01M12 12h.01M8.6 15.4h.01M15.4 15.4h.01" stroke-width="2.6" />
  {:else if name === "tag"}
    <path d="M12.6 3.8H20v7.4l-8.9 8.9a1.6 1.6 0 0 1-2.3 0l-5.1-5.1a1.6 1.6 0 0 1 0-2.3z" /><circle cx="16" cy="7.9" r="1.2" />
  {:else if name === "qr"}
    <rect x="4" y="4" width="6" height="6" rx="1.2" /><rect x="14" y="4" width="6" height="6" rx="1.2" /><rect x="4" y="14" width="6" height="6" rx="1.2" /><path d="M14 14h2.6v2.6M20 14v.01M14 20h2.6M20 17.4V20" />
  {:else if name === "wallet"}
    <path d="M18 8V6.4A1.9 1.9 0 0 0 15.6 4.6L5 7.2A2 2 0 0 0 3.5 9.1V17.5a2 2 0 0 0 2 2h13a2 2 0 0 0 2-2V10a2 2 0 0 0-2-2H5" /><path d="M16.4 13.8h.01" stroke-width="2.6" />
  {:else if name === "globe"}
    <circle cx="12" cy="12" r="8.5" /><path d="M3.5 12h17M12 3.5c2.4 2.4 3.6 5.2 3.6 8.5s-1.2 6.1-3.6 8.5c-2.4-2.4-3.6-5.2-3.6-8.5s1.2-6.1 3.6-8.5z" />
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
  {:else if name === "chev-down"}
    <path d="m6 9 6 6 6-6" />
  {:else if name === "plus"}
    <path d="M12 5v14M5 12h14" />
  {:else if name === "minus"}
    <path d="M5 12h14" />
  {:else if name === "info"}
    <circle cx="12" cy="12" r="8.5" /><path d="M12 11v5M12 8h.01" />
  {:else if name === "wrench"}
    <path d="M14.5 6.5a4 4 0 0 0-5.3 5L3.5 17.2a1.8 1.8 0 0 0 2.5 2.5l5.8-5.7a4 4 0 0 0 5-5.3l-2.4 2.4-2.2-.5-.5-2.2z" />
  {:else if name === "hammer"}
    <path d="M13.5 9.5 5 18a1.8 1.8 0 0 0 2.5 2.5L16 12" /><path d="M9.5 5.5c2.5-2 6-2 8.5.5l2.5 2.5-4 4-2.5-2.5-1.5.2-1.3-1.3.2-1.4z" />
  {:else if name === "heart"}
    <path d="M12 19.5S4 15 4 9.3A4.3 4.3 0 0 1 12 7a4.3 4.3 0 0 1 8 2.3c0 5.7-8 10.2-8 10.2z" />
  {:else if name === "medical"}
    <rect x="4" y="4" width="16" height="16" rx="3" /><path d="M12 8.5v7M8.5 12h7" />
  {:else if name === "pistol"}
    <path d="M3.5 7.5h16l1 3h-8.3l-.9 2.4a2 2 0 0 1-1.9 1.3H8.3L7.2 18.5H4l1.4-6L3.5 10.3z" /><path d="M10.2 10.5v1.6" />
  {:else if name === "food"}
    <path d="M7 3.5v6.5a2 2 0 0 0 4 0V3.5M9 12v8.5M9 3.5v5" /><path d="M16.5 20.5v-7M16.5 13.5c-1.5 0-2-1.8-2-4.5s.8-5.5 2-5.5 2 2.8 2 5.5-.5 4.5-2 4.5z" />
  {:else if name === "flask"}
    <path d="M9.5 3.5h5M10.5 3.5v6L5.2 18a1.7 1.7 0 0 0 1.5 2.5h10.6a1.7 1.7 0 0 0 1.5-2.5l-5.3-8.5v-6" /><path d="M7.8 14.5h8.4" />
  {:else if name === "shirt"}
    <path d="m8.5 4-5 3 2 4 2-1v10h9V10l2 1 2-4-5-3a3.5 3.5 0 0 1-7 0z" />
  {:else if name === "gem"}
    <path d="M7 4.5h10l3.5 5L12 20 3.5 9.5z" /><path d="M3.5 9.5h17M9.5 9.5 12 20l2.5-10.5-2-5" />
  {:else if name === "car"}
    <path d="M4 16.5v-4l2-5.5h12l2 5.5v4zM4 12.5h16" /><path d="M6 16.5v2M18 16.5v2M7.5 14.5h.01M16.5 14.5h.01" />
  {:else if name === "key"}
    <circle cx="8" cy="15" r="4" /><path d="m11 12 8.5-8.5M16 7l2.5 2.5" />
  {:else if name === "star"}
    <path d="m12 3.8 2.5 5.1 5.6.8-4 3.9.9 5.6-5-2.6-5 2.6.9-5.6-4-3.9 5.6-.8z" />
  {:else if name === "home"}
    <path d="M4 11 12 4.5 20 11M6 9.5V19h12V9.5" /><path d="M10 19v-5h4v5" />
  {:else if name === "users"}
    <circle cx="9" cy="8.5" r="3" /><path d="M3.5 19c.3-3.2 2.4-5 5.5-5s5.2 1.8 5.5 5" /><path d="M15.5 5.8a3 3 0 0 1 0 5.4M17 14.3c2 .6 3.2 2.200 3.500 4.700" />
  {:else if name === "box"}
    <path d="m12 3 8.5 4.5v9L12 21l-8.5-4.5v-9z" /><path d="m3.5 7.5 8.5 4.5 8.5-4.5M12 12v9" />
  {:else if name === "bag"}
    <path d="M5 8.5h14l1 11.5H4z" /><path d="M8.5 11V7a3.5 3.5 0 0 1 7 0v4" />
  {:else if name === "vault"}
    <rect x="3.5" y="4" width="17" height="15" rx="2" /><circle cx="12" cy="11.5" r="3.5" /><path d="M12 8v1.5M12 13.5V15M8.5 11.5H10M14 11.5h1.5M6.5 19v1.5M17.5 19v1.5" />
  {:else if name === "shield"}
    <path d="M12 3.5 5 6v5.5c0 4.5 3 7.5 7 9 4-1.5 7-4.5 7-9V6z" />
  {:else if name === "up"}
    <path d="M12 19V5.5M6.5 11 12 5.5l5.5 5.5" />
  {:else if name === "repeat"}
    <path d="M4.5 11V9.5a3 3 0 0 1 3-3h11M15.5 3.5l3 3-3 3M19.5 13v1.5a3 3 0 0 1-3 3h-11M8.5 20.5l-3-3 3-3" />
  {:else if name === "game"}
    <rect x="3" y="7" width="18" height="11" rx="4" /><path d="M8 10.5v4M6 12.5h4M15 11.5h.01M17.5 13.5h.01" />
  {:else if name === "stop"}
    <rect x="6.5" y="6.5" width="11" height="11" rx="2" />
  {:else if name === "gift"}
    <rect x="4" y="9" width="16" height="11" rx="1.6" /><path d="M3 9h18M12 9v11M12 9C9.5 9 7 8 7 5.9 7 4.7 7.9 4 9 4c1.800 0 3 2.400 3 5zM12 9c2.500 0 5-1 5-3.100C17 4.700 16.100 4 15 4c-1.800 0-3 2.400-3 5z" />
  {:else if name === "coin"}
    <circle cx="12" cy="12" r="8.5" /><circle cx="12" cy="12" r="5" /><path d="M12 10v4" />
  {:else if name === "ticket"}
    <path d="M3.5 7.5h17V11a1.500 1.500 0 0 0 0 3v3.500h-17V14a1.500 1.500 0 0 0 0-3z" /><path d="M14.500 7.500v10" stroke-dasharray="2 2" />
  {:else if name === "wheel"}
    <circle cx="12" cy="12" r="8.5" /><circle cx="12" cy="12" r="1.8" /><path d="M12 3.5v6.700M12 13.800v6.700M3.500 12h6.700M13.800 12h6.700M6 6l4.700 4.700M13.300 13.300 18 18M18 6l-4.700 4.700M10.700 13.300 6 18" />
  {:else if name === "cards"}
    <rect x="8" y="4" width="11" height="15" rx="1.8" /><path d="M5.500 7.500 5 18.500a1.800 1.800 0 0 0 1.700 2h8" />
  {:else if name === "question"}
    <path d="M8.500 9a3.500 3.500 0 1 1 5 3.200c-1 .5-1.500 1.200-1.500 2.300M12 18h.01" />
  {:else if name === "alert"}
    <path d="M12 4 3 19.5h18z" /><path d="M12 10v4.5M12 17h.01" />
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
