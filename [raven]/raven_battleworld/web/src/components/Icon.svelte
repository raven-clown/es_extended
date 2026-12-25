<script module>
  const PATHS = {
    swords: "M4 3l12 13M20 3L8 16M3 14l7 7M21 14l-7 7M4 21l2.500-3M20 21l-2.500-3",
    x: "M6 6l12 12M18 6L6 18",
    plus: "M12 5v14M5 12h14",
    minus: "M5 12h14",
    back: "M15 5l-7 7 7 7",
    more: "M6 9.500l6 6 6-6",
    copy: "M9 9h10v11H9zM15 9V4H5v11h4",
    check: "M5 12.500l4.500 4.500L19 7.500",
    search: "M10.500 4a6.500 6.500 0 1 1 0 13 6.500 6.500 0 0 1 0-13zM15.500 15.500L20 20",
    lock: "M6 11h12v9H6zM8.500 11V8a3.500 3.500 0 0 1 7 0v3",
    out: "M13 4.500a8 8 0 1 0 0 15M10 12h11M17 8l4 4-4 4",
    down: "M7 7l10 10M17 7L7 17",
    trash: "M5 7h14M10 7V4.500h4V7M7 7l1 13h8l1-13",
  };
</script>

<script>
  let { name, size = 18, width = 1.9 } = $props();
</script>

<svg viewBox="0 0 24 24" style="--s:{size}" fill="none" stroke="currentColor" stroke-width={width} stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d={PATHS[name]} /></svg>

<style>
  svg {
    display: block;
    flex: none;
    width: calc(var(--s) * var(--u));
    height: calc(var(--s) * var(--u));
  }
</style>
