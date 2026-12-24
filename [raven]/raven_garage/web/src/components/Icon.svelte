<script>
  let { name, size = "1em" } = $props();
</script>

<svg
  class="icon-svg"
  width={size}
  height={size}
  viewBox="0 0 24 24"
  fill="none"
  stroke="currentColor"
  stroke-width="1.8"
  stroke-linecap="round"
  stroke-linejoin="round"
  aria-hidden="true"
>
  {#if name === "garage"}
    <path d="M3.5 20V9L12 4l8.5 5v11" /><path d="M7 20v-7h10v7M7 16h10" />
  {:else if name === "tow"}
    <path d="M3 17V9h7v8M10 12h4.5l3 3H21v2" /><path d="M10 6 3.5 9" /><circle cx="6.5" cy="17.5" r="1.8" /><circle cx="17" cy="17.5" r="1.8" />
  {:else if name === "star"}
    <path d="m12 3.8 2.5 5.1 5.6.8-4 3.9.9 5.6-5-2.6-5 2.6.9-5.6-4-3.9 5.6-.8z" />
  {:else if name === "star-fill"}
    <path fill="currentColor" d="m12 3.8 2.5 5.1 5.6.8-4 3.9.9 5.6-5-2.6-5 2.6.9-5.6-4-3.9 5.6-.8z" />
  {:else if name === "key"}
    <circle cx="8" cy="15" r="4" /><path d="m11 12 9-9M17 6l2.5 2.5M14.5 8.5 17 11" />
  {:else if name === "group"}
    <circle cx="9" cy="8.5" r="3.2" /><path d="M3 19c.4-3.4 2.8-5.4 6-5.4s5.6 2 6 5.4M15.5 5.6a3.1 3.1 0 0 1 0 5.8M17.6 14.2c2 .8 3.2 2.5 3.4 4.8" />
  {:else if name === "lock"}
    <rect x="5" y="10.5" width="14" height="9.5" rx="2" /><path d="M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5" />
  {:else if name === "timer"}
    <circle cx="12" cy="13.5" r="7" /><path d="M12 10v3.5l2.2 1.5M10 3h4M12 3v3.5" />
  {:else if name === "timer-off"}
    <circle cx="12" cy="13.5" r="7" /><path d="M10 3h4M12 3v3.5M8 9.5l8 8" />
  {:else if name === "fuel"}
    <path d="M5 20.5V5a1.5 1.5 0 0 1 1.5-1.5h6A1.5 1.5 0 0 1 14 5v15.5M3.5 20.5h12M5 10h9" /><path d="M14 8h1.5a1.5 1.5 0 0 1 1.5 1.5V16a1.5 1.5 0 0 0 3 0V8.5L17.5 6" />
  {:else if name === "engine"}
    <path d="M4 10v6M4 13h2.5M6.5 9h2V7h6v2h2.5l2 2.5H21v5h-2l-2 2.5H8.5l-2-2.5z" />
  {:else if name === "body"}
    <path d="M4 16.5V12l2-5h12l2 5v4.5M3 12h18M4 16.5h16" /><circle cx="7.5" cy="16.5" r="1.8" /><circle cx="16.5" cy="16.5" r="1.8" />
  {:else if name === "tire"}
    <circle cx="12" cy="12" r="8.5" /><circle cx="12" cy="12" r="3.5" /><path d="M12 3.5v5M12 15.5v5M3.5 12h5M15.5 12h5" />
  {:else if name === "trunk"}
    <rect x="3.5" y="8" width="17" height="11.5" rx="2" /><path d="M8 8V5.5A1.5 1.5 0 0 1 9.5 4h5A1.5 1.5 0 0 1 16 5.5V8M3.5 13h17M11 13v2h2v-2" />
  {:else if name === "car"}
    <path d="M4 16.5V12l2-5h12l2 5v4.5M3 12h18M4 16.5h16" /><circle cx="7.5" cy="16.5" r="1.8" /><circle cx="16.5" cy="16.5" r="1.8" />
  {:else if name === "dots"}
    <circle cx="6" cy="12" r="1.2" fill="currentColor" /><circle cx="12" cy="12" r="1.2" fill="currentColor" /><circle cx="18" cy="12" r="1.2" fill="currentColor" />
  {:else if name === "search"}
    <circle cx="11" cy="11" r="7" /><path d="m20 20-3.5-3.5" />
  {:else if name === "x"}
    <path d="M6 6l12 12M18 6 6 18" />
  {:else if name === "minus"}
    <path d="M5 12h14" />
  {:else if name === "plus"}
    <path d="M12 5v14M5 12h14" />
  {:else if name === "pin"}
    <path d="M12 21s6.5-6 6.5-11a6.5 6.5 0 0 0-13 0c0 5 6.5 11 6.5 11z" /><circle cx="12" cy="10" r="2.3" />
  {:else if name === "pencil"}
    <path d="M4 20h4L19 9a2.8 2.8 0 0 0-4-4L4 16z" /><path d="m13.5 6.5 4 4" />
  {:else if name === "wrench"}
    <path d="M14.5 6.5a4 4 0 0 0-5.3 5L3.5 17.2a1.8 1.8 0 0 0 2.5 2.5l5.8-5.7a4 4 0 0 0 5-5.3l-2.4 2.4-2.2-.5-.5-2.2z" />
  {:else if name === "arrow"}
    <path d="M5 12h14M13 6l6 6-6 6" />
  {:else if name === "play"}
    <path d="M7.5 5v14l11-7z" />
  {/if}
</svg>
