<script module>
  const PATHS = {
    x: "M6 6l12 12M18 6 6 18",
    lock: "M6.500 11h11v8.500h-11zM9 11V8a3 3 0 0 1 6 0v3",
    clock: "M20 12a8 8 0 1 1-16 0 8 8 0 0 1 16 0zM12 7.500V12l3 2",
    pin: "M12 20.500c4-4.500 6.300-7.700 6.300-11a6.300 6.300 0 0 0-12.600 0c0 3.300 2.300 6.500 6.300 11zM12 12a2.400 2.400 0 1 0 0-4.800 2.400 2.400 0 0 0 0 4.800z",
  };
</script>

<script>
  let { name, size = 18 } = $props();
</script>

<svg style="width:calc({size} * var(--u));height:calc({size} * var(--u))" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  <path d={PATHS[name]} />
</svg>

<style>
  svg {
    display: block;
    flex-shrink: 0;
  }
</style>
