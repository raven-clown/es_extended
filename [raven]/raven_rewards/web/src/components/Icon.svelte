<script module>
  const PATHS = {
    x: "M6 6l12 12M18 6 6 18",
    check: "M5 12.500l4.500 4.500L19 7.500",
    lock: "M6.500 11h11v8.500h-11zM9 11V8a3 3 0 0 1 6 0v3",
    clock: "M20 12a8 8 0 1 1-16 0 8 8 0 0 1 16 0zM12 7.500V12l3 2",
    me: "M12 11.500a3.500 3.500 0 1 0 0-7 3.500 3.500 0 0 0 0 7zM5.500 19.500c.4-3.700 3-5.500 6.500-5.500s6.100 1.800 6.500 5.500",
    gift: "M4.500 9h15v3.500h-15zM6 12.500h12v7H6zM12 9v10.500M12 9C9 9 7.500 7.500 8 6s3-1.500 4 3c1-4.500 3.500-4.500 4-3s-1 3-4 3z",
    crown: "M4.500 8l3.500 3.500L12 5.500l4 6L19.500 8 18 18H6z",
    flame: "M12 3.500c.5 3.500 5.500 5.500 5.500 10.500a5.500 5.500 0 0 1-11 0c0-2.500 1.500-4 2.500-5 .2 1.500.8 2.300 1.800 2.800C10.500 9 10.500 6 12 3.500z",
  };
</script>

<script>
  let { name, size = 18 } = $props();
</script>

<svg style="width:calc({size} * var(--u));height:calc({size} * var(--u))" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  <path d={PATHS[name] ?? PATHS.gift} />
</svg>

<style>
  svg {
    display: block;
    flex-shrink: 0;
  }
</style>
