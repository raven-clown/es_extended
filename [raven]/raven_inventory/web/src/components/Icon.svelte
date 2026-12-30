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
  {:else if name === "pistol"}
    <path d="M3.5 7.5h16l1 3h-8.3l-.9 2.4a2 2 0 0 1-1.9 1.3H8.3L7.2 18.5H4l1.4-6L3.5 10.3z" /><path d="M10.2 10.5v1.6" />
  {:else if name === "briefcase"}
    <rect x="3.5" y="7" width="17" height="12.5" rx="2" /><path d="M9 7V4.5h6V7M3.5 12.5h17" />
  {:else if name === "skull"}
    <path d="M12 3a7.5 7.5 0 0 0-4.5 13.5V20h9v-3.5A7.5 7.5 0 0 0 12 3z" /><circle cx="9.2" cy="11.5" r="1.4" /><circle cx="14.8" cy="11.5" r="1.4" /><path d="M10.5 20v-2M13.5 20v-2" />
  {:else if name === "shirt"}
    <path d="M8.5 4 4 6.5 5.5 11l2-1v10h9V10l2 1L20 6.5 15.5 4a3.5 3.5 0 0 1-7 0z" />
  {:else if name === "key"}
    <circle cx="8" cy="15" r="4" /><path d="m11 12 9-9M17 6l2.5 2.5M14.5 8.5 17 11" />
  {:else if name === "keychain"}
    <circle cx="8" cy="16" r="3.5" /><path d="m10.5 13.5 7-7M15 9l2 2M17 7l1.6 1.6" /><circle cx="19" cy="5" r="1.6" />
  {:else if name === "bag"}
    <path d="M5 8.5h14l-1 11.5H6z" /><path d="M9 8.5V7a3 3 0 0 1 6 0v1.5" />
  {:else if name === "user-search"}
    <circle cx="10" cy="8" r="3.5" /><path d="M3.5 20c.6-3.8 3.2-6 6.5-6 1 0 1.9.2 2.7.5" /><circle cx="17" cy="16.5" r="2.5" /><path d="m19 18.5 2 2" />
  {:else if name === "vault"}
    <rect x="3.5" y="4" width="17" height="15" rx="2" /><circle cx="12" cy="11.5" r="3.5" /><path d="M12 8v1.2M12 13.8V15M8.5 11.5h1.2M14.3 11.5h1.2M6 19v1.5M18 19v1.5" />
  {:else if name === "badge"}
    <path d="M12 3 4.5 6v6c0 4.5 3.2 7.8 7.5 9 4.3-1.2 7.5-4.5 7.5-9V6z" /><path d="m9 12 2 2 4-4" />
  {:else if name === "medical"}
    <rect x="3.5" y="6.5" width="17" height="13" rx="2" /><path d="M9 6.5v-2h6v2M12 10v6M9 13h6" />
  {:else if name === "car"}
    <path d="M5.5 16.5h-1a1 1 0 0 1-1-1v-3.2l1.8-4.6a2 2 0 0 1 1.9-1.2h9.6a2 2 0 0 1 1.9 1.2l1.8 4.6v3.2a1 1 0 0 1-1 1h-1M9.8 16.5h4.4M4 12h16" /><circle cx="8" cy="16.5" r="1.8" /><circle cx="16" cy="16.5" r="1.8" />
  {:else if name === "search"}
    <circle cx="11" cy="11" r="7" /><path d="m20 20-3.5-3.5" />
  {:else if name === "hammer"}
    <path d="M13.5 9.5 5 18a1.8 1.8 0 0 0 2.5 2.5L16 12" /><path d="M9.5 5.5c2.5-2 6-2 8.5.5l2.5 2.5-4 4-2.5-2.5-1.5.2-1.3-1.3.2-1.4z" />
  {:else if name === "x"}
    <path d="M6 6l12 12M18 6 6 18" />
  {:else if name === "star"}
    <path d="m12 3.8 2.5 5.1 5.6.8-4 3.9.9 5.6L12 16.6l-5 2.6.9-5.6-4-3.9 5.6-.8z" />
  {:else if name === "star-fill"}
    <path fill="currentColor" d="m12 3.8 2.5 5.1 5.6.8-4 3.9.9 5.6L12 16.6l-5 2.6.9-5.6-4-3.9 5.6-.8z" />
  {:else if name === "lock"}
    <rect x="5" y="10.5" width="14" height="10" rx="2" /><path d="M8 10.5V8a4 4 0 0 1 8 0v2.5" />
  {:else if name === "clock"}
    <circle cx="12" cy="12" r="8.5" /><path d="M12 7.5V12l3 2" />
  {:else if name === "trash"}
    <path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13" />
  {:else if name === "chev-left"}
    <path d="m15 6-6 6 6 6" />
  {:else if name === "chev-right"}
    <path d="m9 6 6 6-6 6" />
  {:else if name === "chev-up"}
    <path d="m6 15 6-6 6 6" />
  {:else if name === "chev-down"}
    <path d="m6 9 6 6 6-6" />
  {:else if name === "plus"}
    <path d="M12 5v14M5 12h14" />
  {:else if name === "minus"}
    <path d="M5 12h14" />
  {:else if name === "user"}
    <circle cx="12" cy="8" r="4" /><path d="M4.5 21c.8-4.2 3.7-6.5 7.5-6.5s6.7 2.3 7.5 6.5" />
  {:else if name === "send"}
    <path d="M20.5 3.5 3.5 10.5l7 3 3 7z" /><path d="m20.5 3.5-10 10" />
  {:else if name === "drop"}
    <path d="M12 4v10M7.5 9.5 12 14l4.5-4.5" /><path d="M4.5 15.5v3A1.5 1.5 0 0 0 6 20h12a1.5 1.5 0 0 0 1.5-1.5v-3" />
  {:else if name === "use"}
    <path d="M13 3 5.5 13.5H12L11 21l7.5-10.5H12z" />
  {:else if name === "cash"}
    <rect x="2.5" y="6.5" width="19" height="11" rx="2" /><circle cx="12" cy="12" r="2.5" /><path d="M6 9.5v5M18 9.5v5" />
  {:else if name === "tray"}
    <path d="M3.5 13.5h4.5l1.5 2.5h5l1.5-2.5h4.5" /><path d="M8 6.5H6.3a1 1 0 0 0-.9.6L3.5 13.5v5A1.5 1.5 0 0 0 5 20h14a1.5 1.5 0 0 0 1.5-1.5v-5l-1.9-6.4a1 1 0 0 0-.9-.6H16" /><path d="M12 3.5v7M9.5 8l2.5 2.5L14.5 8" />
  {:else if name === "info"}
    <circle cx="12" cy="12" r="8.5" /><path d="M12 11v5M12 8h.01" />
  {:else if name === "users"}
    <circle cx="9" cy="8.5" r="3.5" /><path d="M2.8 19.5c.6-3.6 3-5.5 6.2-5.5s5.6 1.9 6.2 5.5" /><path d="M15.5 5.3a3.4 3.4 0 0 1 0 6.4M17.6 14.3c2 .7 3.2 2.4 3.6 5.2" />
  {:else if name === "chart"}
    <path d="M4 20h4v-5H4zM10 20h4v-9h-4zM16 20h4V7h-4z" /><path d="m4.5 9 4.5-4.5M9 8V4.5H5.5" />
  {:else if name === "gear"}
    <circle cx="12" cy="12" r="3" /><path d="M12 3.5v2.3M12 18.2v2.3M3.5 12h2.3M18.2 12h2.3M6 6l1.6 1.6M16.4 16.4 18 18M18 6l-1.6 1.6M7.6 16.4 6 18" />
  {:else if name === "lift"}
    <path d="M12 14V4M7.5 8.5 12 4l4.5 4.5" /><path d="M4.5 15.5v3A1.5 1.5 0 0 0 6 20h12a1.5 1.5 0 0 0 1.5-1.5v-3" />
  {:else if name === "list"}
    <path d="M8.5 6.5h11M8.5 12h11M8.5 17.5h11M4.5 6.5h.01M4.5 12h.01M4.5 17.5h.01" />
  {:else if name === "columns"}
    <rect x="3.5" y="4.5" width="7" height="15" rx="1.8" /><path d="M13.5 6.3c0-1 .8-1.8 1.8-1.8h3.4c1 0 1.8.8 1.8 1.8v11.4c0 1-.8 1.8-1.8 1.8h-3.4c-1 0-1.8-.8-1.8-1.8zM17 9.7v4.6M14.8 12h4.4" />
  {:else if name === "check"}
    <path d="m5 12.5 4.5 4.5L19 7" />
  {:else if name === "arrow-right"}
    <path d="M5 12h14M13 6l6 6-6 6" />
  {:else if name === "refill"}
    <path d="M12 3.5c3.6 4 5.8 7 5.8 10.2a5.8 5.8 0 0 1-11.6 0c0-3.2 2.2-6.2 5.8-10.2z" /><path d="M12 16.8a3.1 3.1 0 0 0 3-3.1" />
  {:else if name === "repair"}
    <path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.1-3.1a5.6 5.6 0 0 1-7.4 7.4l-6.2 6.2a2 2 0 0 1-3-3l6.2-6.2a5.6 5.6 0 0 1 7.4-7.4z" />
  {:else if name === "upgrade"}
    <path d="m6 11.500 6-6 6 6M6 18l6-6 6 6" />
  {:else if name === "ammo"}
    <path d="M9.5 11.5c0-3.4 1-6 2.5-8 1.5 2 2.5 4.6 2.5 8" /><path d="M9 11.5h6v9H9z" /><path d="M9 17.5h6" />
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
