<script>
  let { kind, size = 24 } = $props();
</script>

<svg width={size} height={size} viewBox="0 0 24 24" aria-hidden="true">
  {#if kind === 1}
    <path d="M12 20.3C6.5 16.6 3 13.4 3 9.4A4.7 4.7 0 0 1 12 7.2a4.7 4.7 0 0 1 9 2.2c0 4-3.5 7.2-9 10.9z" fill="#ff5a76" /><path d="M6 9.3a2.2 2.2 0 0 1 2.2-2.2" fill="none" stroke="#ffc2cc" stroke-width="1.5" stroke-linecap="round" />
  {:else if kind === 2}
    <path d="M8.5 10.5 12 3.5c1.6 0 2.6 1.2 2.3 2.9L13.8 9h4.6c1.5 0 2.5 1.3 2.2 2.7l-1.2 6c-.2 1.2-1.2 2-2.4 2H8.5z" fill="#ffc64a" /><rect x="3.2" y="10" width="4" height="10" rx="1.4" fill="#2f8fe8" />
  {:else}
    <circle cx="12" cy="12" r="9.3" fill={kind === 6 ? "#ff7a5c" : "#ffcb52"} />
    {#if kind === 3}
      <path d="M6.5 10.3 9.3 9M17.5 10.3 14.7 9" stroke="#59330b" stroke-width="1.7" stroke-linecap="round" /><path d="M6.9 12.8h10.2a5.1 5.1 0 0 1-10.2 0z" fill="#59330b" /><path d="M9 16.7a4 4 0 0 1 6 0 5.1 5.1 0 0 1-6 0z" fill="#ff6d6d" />
    {:else if kind === 4}
      <circle cx="8.6" cy="9.6" r="1.5" fill="#59330b" /><circle cx="15.4" cy="9.6" r="1.5" fill="#59330b" /><ellipse cx="12" cy="15.7" rx="2.5" ry="3" fill="#59330b" /><path d="M6.8 6.3l2.2-.8M17.2 6.3 15 5.5" stroke="#59330b" stroke-width="1.3" stroke-linecap="round" />
    {:else if kind === 5}
      <circle cx="8.6" cy="10.4" r="1.5" fill="#59330b" /><circle cx="15.4" cy="10.4" r="1.5" fill="#59330b" /><path d="M8.3 17c1.9-2.4 5.5-2.4 7.4 0" fill="none" stroke="#59330b" stroke-width="1.7" stroke-linecap="round" /><path d="M17 12.7c1.2 1.7 1.8 2.7 1.8 3.6a1.8 1.8 0 0 1-3.6 0c0-.9.6-1.9 1.8-3.6z" fill="#4db4ff" />
    {:else}
      <path d="M6.3 8.2 10 10M17.7 8.2 14 10" stroke="#521408" stroke-width="1.7" stroke-linecap="round" /><circle cx="8.9" cy="11.5" r="1.3" fill="#521408" /><circle cx="15.1" cy="11.5" r="1.3" fill="#521408" /><path d="M8.3 17c1.9-1.9 5.5-1.9 7.4 0" fill="none" stroke="#521408" stroke-width="1.7" stroke-linecap="round" />
    {/if}
  {/if}
</svg>
