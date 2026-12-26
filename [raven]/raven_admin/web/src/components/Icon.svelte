<script>
  let { name, size = 16 } = $props();
</script>

<svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  {#if name === "search"}
    <circle cx="11" cy="11" r="7" /><path d="m20 20-3.5-3.5" />
  {:else if name === "x"}
    <path d="M6 6l12 12M18 6 6 18" />
  {:else if name === "copy"}
    <rect x="9" y="9" width="11" height="11" rx="2" /><path d="M5 15V5a2 2 0 0 1 2-2h8" />
  {:else if name === "check"}
    <path d="m5 12.5 4.5 4.5L19 7.5" />
  {:else if name === "camera"}
    <path d="M4 8h3l2-3h6l2 3h3v11H4z" /><circle cx="12" cy="13" r="3.5" />
  {:else if name === "refresh"}
    <path d="M20 11a8 8 0 1 0-2.3 5.7M20 4v7h-7" />
  {:else if name === "chev"}
    <path d="m6 9 6 6 6-6" />
  {:else if name === "plus"}
    <path d="M12 5v14M5 12h14" />
  {:else if name === "minus"}
    <path d="M5 12h14" />
  {:else if name === "trash"}
    <path d="M4 7h16M9 7V4h6v3M6 7l1 13h10l1-13" />
  {:else if name === "shield"}
    <path d="M12 3 4.5 6v6c0 4.5 3.2 7.8 7.5 9 4.3-1.2 7.5-4.5 7.5-9V6z" /><path d="m9 12 2 2 4-4" />
  {:else if name === "users"}
    <circle cx="9" cy="8" r="3.5" /><path d="M2.5 20c.6-3.6 3.2-5.5 6.5-5.5s5.9 1.9 6.5 5.5" /><path d="M16 4.6a3.5 3.5 0 0 1 0 6.8M18 14.8c2 .6 3.2 2.3 3.5 5.2" />
  {:else if name === "user"}
    <circle cx="12" cy="8" r="4" /><path d="M4.5 21c.8-4.2 3.7-6.5 7.5-6.5s6.7 2.3 7.5 6.5" />
  {:else if name === "gift"}
    <rect x="3.5" y="8" width="17" height="4" rx="1" /><path d="M5 12v8.5h14V12M12 8v12.5M12 8c-1.5-3.5-5.5-4-5.5-1.5S10 8 12 8zm0 0c1.5-3.5 5.5-4 5.5-1.5S14 8 12 8z" />
  {:else if name === "tools"}
    <path d="M14.5 6.5a4 4 0 0 0-5.3 5L3.5 17.2a1.8 1.8 0 0 0 2.5 2.5l5.8-5.7a4 4 0 0 0 5-5.3l-2.4 2.4-2.2-.5-.5-2.2z" />
  {:else if name === "globe"}
    <circle cx="12" cy="12" r="8.5" /><path d="M3.5 12h17M12 3.5c2.4 2.5 3.5 5.3 3.5 8.5s-1.1 6-3.5 8.5c-2.4-2.5-3.5-5.3-3.5-8.5s1.1-6 3.5-8.5z" />
  {:else if name === "crown"}
    <path d="M4 18h16M5 15 3.5 7l5 3.5L12 5l3.5 5.5 5-3.5L19 15z" />
  {:else if name === "pin"}
    <path d="M12 21s6.5-6 6.5-11a6.5 6.5 0 0 0-13 0c0 5 6.5 11 6.5 11z" /><circle cx="12" cy="10" r="2.3" />
  {:else if name === "bring"}
    <path d="M12 3v11M7.5 9.5 12 14l4.5-4.5M5 20h14" />
  {:else if name === "back"}
    <path d="M9 14 4 9l5-5" /><path d="M4 9h10.5a5.5 5.5 0 0 1 0 11H11" />
  {:else if name === "eye"}
    <path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z" /><circle cx="12" cy="12" r="3" />
  {:else if name === "snow"}
    <path d="M12 3v18M4.2 7.5l15.6 9M4.2 16.5l15.6-9M9.5 4.5 12 7l2.5-2.5M9.5 19.5 12 17l2.5 2.5" />
  {:else if name === "heart"}
    <path d="M12 20s-7.5-4.6-7.5-10A4.3 4.3 0 0 1 12 7.3 4.3 4.3 0 0 1 19.5 10c0 5.4-7.5 10-7.5 10z" />
  {:else if name === "pulse"}
    <path d="M3 12h4l2.5-5 4 10 2.5-5H21" />
  {:else if name === "skull"}
    <path d="M12 3a7.5 7.5 0 0 0-4.5 13.5V20h9v-3.5A7.5 7.5 0 0 0 12 3z" /><circle cx="9.3" cy="11" r="1.4" /><circle cx="14.7" cy="11" r="1.4" /><path d="M11 20v-2M13 20v-2" />
  {:else if name === "alert"}
    <path d="M12 4 2.8 19.5h18.4z" /><path d="M12 10v4M12 17h.01" />
  {:else if name === "note"}
    <path d="M5 4h10l4 4v12H5z" /><path d="M14.5 4v4.5H19M8.5 12.5h7M8.5 16h5" />
  {:else if name === "door"}
    <path d="M14 4h5v16h-5M10 16l4-4-4-4M14 12H4" />
  {:else if name === "ban"}
    <circle cx="12" cy="12" r="8.5" /><path d="m6 6 12 12" />
  {:else if name === "car"}
    <path d="M4 16.5V12l2-5h12l2 5v4.5M3 12h18M4 16.5h16" /><circle cx="7.5" cy="16.5" r="1.8" /><circle cx="16.5" cy="16.5" r="1.8" />
  {:else if name === "box"}
    <path d="m12 3 8 4.5v9L12 21l-8-4.5v-9z" /><path d="m4 7.5 8 4.5 8-4.5M12 12v9" />
  {:else if name === "gun"}
    <path d="M3 8h17v4h-6.5l-1 2.5h-3L9 17.5H5.5L7 12H3z" /><path d="M17 8V6" />
  {:else if name === "cash"}
    <rect x="2.5" y="6" width="19" height="12" rx="2" /><circle cx="12" cy="12" r="2.7" /><path d="M6 9.5v5M18 9.5v5" />
  {:else if name === "clock"}
    <circle cx="12" cy="12" r="8.5" /><path d="M12 7.5V12l3 2" />
  {:else if name === "bolt"}
    <path d="M13 3 5 13.5h6L10 21l8-10.5h-6z" />
  {:else if name === "megaphone"}
    <path d="M4 10v4h3l8 4.5v-13L7 10z" /><path d="M7 14l1.5 5.5h2.5L10 15M18.5 9.5a3.5 3.5 0 0 1 0 5" />
  {:else if name === "fly"}
    <path d="M12 21V11M12 11c-1-4.5-4.5-7-9-7 .5 4.5 3.5 7 9 7zm0 0c1-4.5 4.5-7 9-7-.5 4.5-3.5 7-9 7z" />
  {:else if name === "ghost"}
    <path d="M5 20.5V10a7 7 0 0 1 14 0v10.5l-2.3-1.8-2.4 1.8-2.3-1.8-2.3 1.8-2.4-1.8z" /><circle cx="9.5" cy="10.5" r="1" /><circle cx="14.5" cy="10.5" r="1" />
  {:else if name === "jump"}
    <path d="M12 3.5 7 9h3v6h4V9h3z" /><path d="M5 20.5h14" />
  {:else if name === "run"}
    <circle cx="15" cy="4.5" r="1.8" /><path d="M5 20l3.5-4.5 3 1.5 1.5-5.5 3 3h3M9.5 9.5l3.5-2 3 3" />
  {:else if name === "swim"}
    <path d="M2.5 18c1.6 0 1.6-1.2 3.2-1.2s1.6 1.2 3.2 1.2 1.6-1.2 3.2-1.2 1.6 1.2 3.2 1.2 1.6-1.2 3.1-1.2 1.6 1.2 3.1 1.2" /><path d="m7 14.5 4-4-2.5-2 4-2.5 3.5 4-3 2" /><circle cx="17.5" cy="6.5" r="1.8" />
  {:else if name === "lungs"}
    <path d="M12 4v7M12 11c-1 1-2 1.5-2 1.5M12 11c1 1 2 1.5 2 1.5" /><path d="M9 7.5C6 8 4 12 4 17c0 2 1.5 2.5 3 2s3-1.5 3-4V8.5c0-.6-.4-1.1-1-1zM15 7.5c3 .5 5 4.5 5 9.5 0 2-1.5 2.5-3 2s-3-1.5-3-4V8.5c0-.6.4-1.1 1-1z" />
  {:else if name === "tag"}
    <path d="M3.5 12V4.5H11l9.5 9.5-7.5 7.5z" /><circle cx="7.8" cy="8.8" r="1.4" />
  {:else if name === "marker"}
    <path d="M5 21V4M5 4h11l-2 3.5 2 3.5H5" />
  {:else if name === "target"}
    <circle cx="12" cy="12" r="7.5" /><path d="M12 2.5V6M12 18v3.5M2.5 12H6M18 12h3.5" /><circle cx="12" cy="12" r="1.5" />
  {:else if name === "wrench"}
    <path d="M14.5 6.5a4 4 0 0 0-5.3 5L3.5 17.2a1.8 1.8 0 0 0 2.5 2.5l5.8-5.7a4 4 0 0 0 5-5.3l-2.4 2.4-2.2-.5-.5-2.2z" />
  {:else if name === "spark"}
    <path d="M12 3v4M12 17v4M3 12h4M17 12h4M6 6l2.5 2.5M15.5 15.5 18 18M6 18l2.5-2.5M15.5 8.5 18 6" />
  {:else if name === "drop"}
    <path d="M12 3.5s6 6.5 6 11a6 6 0 0 1-12 0c0-4.5 6-11 6-11z" />
  {:else if name === "sun"}
    <circle cx="12" cy="12" r="4" /><path d="M12 2.5v2.2M12 19.3v2.2M2.5 12h2.2M19.3 12h2.2M5.3 5.3l1.6 1.6M17.1 17.1l1.6 1.6M5.3 18.7l1.6-1.6M17.1 6.9l1.6-1.6" />
  {:else if name === "moon"}
    <path d="M19.5 14.5A8 8 0 0 1 9.5 4.5a8 8 0 1 0 10 10z" />
  {:else if name === "cloud"}
    <path d="M7 18.5h10.5a4 4 0 0 0 .5-8 6 6 0 0 0-11.5 1.5A3.3 3.3 0 0 0 7 18.5z" />
  {:else if name === "cloudsun"}
    <path d="M8 6.5V4.5M3.5 11H5.5M4.8 7.8l1.4 1.4M11.2 7.8 12.6 6.4" /><path d="M5.6 12.5a3.5 3.5 0 0 1 6.3-2.3" /><path d="M9 19.5h9a3.5 3.5 0 0 0 .4-7 5 5 0 0 0-9.6 1.3A2.9 2.9 0 0 0 9 19.5z" />
  {:else if name === "rain"}
    <path d="M7 15h10.5a4 4 0 0 0 .5-8 6 6 0 0 0-11.5 1.5A3.3 3.3 0 0 0 7 15z" /><path d="M8.5 18 7.5 20.5M12.5 18l-1 2.5M16.5 18l-1 2.5" />
  {:else if name === "storm"}
    <path d="M7 15h10.5a4 4 0 0 0 .5-8 6 6 0 0 0-11.5 1.5A3.3 3.3 0 0 0 7 15z" /><path d="m12.5 14.5-2 3.5h3l-2 3.5" />
  {:else if name === "fog"}
    <path d="M4 9h16M3 13h18M5 17h14" />
  {:else if name === "snowcloud"}
    <path d="M7 14.5h10.5a4 4 0 0 0 .5-8 6 6 0 0 0-11.5 1.5A3.3 3.3 0 0 0 7 14.5z" /><path d="M8.5 18h.01M12 19.5h.01M15.5 18h.01M10 21h.01M14 21h.01" />
  {:else if name === "pumpkin"}
    <path d="M12 7c-5 0-8 3-8 6.5S7 20 12 20s8-3 8-6.5S17 7 12 7z" /><path d="M12 7c-2 2-2.5 9.5 0 13M12 7c2 2 2.5 9.5 0 13M12 7V4.5l2-1" />
  {:else if name === "tree"}
    <path d="M12 3 6.5 10h3L5.5 15.5h4.5L7 20h10l-3-4.5h4.5L14.5 10h3z" /><path d="M12 20v1.5" />
  {:else if name === "lightoff"}
    <path d="M9 18h6M10 21h4M8 14a6 6 0 1 1 8 0c-.8.8-1 1.7-1 2.5H9c0-.8-.2-1.7-1-2.5z" /><path d="m4 4 16 16" />
  {:else if name === "pause"}
    <path d="M9 5.5v13M15 5.5v13" />
  {:else if name === "play"}
    <path d="M7.5 5v14l11-7z" />
  {:else if name === "key"}
    <circle cx="8" cy="15" r="4" /><path d="m11 12 9-9M17 6l2.5 2.5M14.5 8.5 17 11" />
  {:else if name === "briefcase"}
    <rect x="3.5" y="7" width="17" height="12.5" rx="2" /><path d="M9 7V4.5h6V7M3.5 12.5h17" />
  {:else if name === "send"}
    <path d="M20.5 3.5 3.5 10.5l7 3 3 7z" /><path d="m20.5 3.5-10 10" />
  {:else if name === "arrow"}
    <path d="M5 12h14M13 6l6 6-6 6" />
  {:else if name === "pencil"}
    <path d="M4 20h4L19 9a2.8 2.8 0 0 0-4-4L4 16z" /><path d="m13.5 6.5 4 4" />
  {:else if name === "radar"}
    <circle cx="12" cy="12" r="8.5" /><circle cx="12" cy="12" r="4.5" /><path d="M12 12 18 6" /><circle cx="12" cy="12" r="1" />
  {:else if name === "vault"}
    <rect x="3.5" y="4" width="17" height="15" rx="2" /><circle cx="12" cy="11.5" r="3.5" /><path d="M12 8v1.2M12 13.8V15M8.5 11.5h1.2M14.3 11.5h1.2M6 19v1.5M18 19v1.5" />
  {:else if name === "layers"}
    <path d="m12 3.5 8.5 4.5-8.5 4.5L3.5 8z" /><path d="m3.5 12 8.5 4.5 8.5-4.5M3.5 16l8.5 4.5 8.5-4.5" />
  {:else if name === "garage"}
    <path d="M3.5 20V9L12 4l8.5 5v11" /><path d="M7 20v-7h10v7M7 16h10" />
  {:else if name === "shirt"}
    <path d="M8.5 4.5c.8 2 6.200 2 7 0L21 8l-2.200 4-2.300-1v8.500h-9V11l-2.300 1L3 8z" />
  {:else if name === "coords"}
    <circle cx="12" cy="12" r="3" /><path d="M12 2.5v4M12 17.5v4M2.5 12h4M17.5 12h4" />
  {/if}
</svg>
