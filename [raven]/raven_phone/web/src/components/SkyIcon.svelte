<script>
  let { sky = "sun", night = false, size = 28 } = $props();
  const wet = $derived(sky === "rain" || sky === "storm" || sky === "snow");
</script>

<svg width={size} height={size} viewBox="0 0 32 32" aria-hidden="true">
  {#if sky === "sun" && !night}
    <circle cx="16" cy="16" r="6.4" fill="#ffd34f" />
    <path d="M16 3.5v3M16 25.5v3M3.5 16h3M25.5 16h3M7.2 7.2l2.1 2.1M22.7 22.7l2.1 2.1M7.2 24.8l2.1-2.1M22.7 9.3l2.1-2.1" stroke="#ffd34f" stroke-width="2.2" stroke-linecap="round" />
  {:else if sky === "sun"}
    <path d="M25.5 19.6A10.5 10.5 0 0 1 12.4 6.5a10.5 10.5 0 1 0 13.1 13.1z" fill="#d5dcf5" />
  {:else if sky === "fog"}
    <path d="M6 10.5h16M10 15.5h17M5 20.5h15M12 25h11" stroke="#d3dbe6" stroke-width="2.4" stroke-linecap="round" />
  {:else}
    {#if sky === "cloud"}<circle cx="21" cy="11.5" r="5.2" fill={night ? "#d5dcf5" : "#ffd34f"} />{/if}
    <path transform="translate(0 {wet ? -3 : 1})" d="M9.5 23.5a5.6 5.6 0 0 1-.6-11.1 7.4 7.4 0 0 1 14 1.7 4.8 4.8 0 0 1-.7 9.4z" fill="#f1f5fb" />
    {#if sky === "rain"}<path d="m11 23.5-1.6 4M16.5 23.5l-1.6 4M22 23.5l-1.6 4" stroke="#6cc6ff" stroke-width="2.3" stroke-linecap="round" />{/if}
    {#if sky === "storm"}<path d="m17.5 19-4.5 6h3.2l-1.4 5 5.2-6.8h-3.3z" fill="#ffd34f" />{/if}
    {#if sky === "snow"}<g fill="#dff0ff"><circle cx="10.5" cy="25" r="1.7" /><circle cx="16" cy="28" r="1.7" /><circle cx="21.5" cy="25" r="1.7" /></g>{/if}
  {/if}
</svg>

<style>
  svg {
    display: block;
    flex: none;
  }
</style>
