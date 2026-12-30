<script module>
  const PATHS = {
    water: "M12 4s6 6.300 6 10.300a6 6 0 0 1-12 0C6 10.300 12 4 12 4z",
    flame: "M12 20.500a6.500 6.500 0 0 0 6.500-6.500c0-4-3-5.500-4-10-3 1.500-4.500 4-4.500 6.500-1-.5-1.700-1.500-2-2.500-1.500 1.500-2.500 3.500-2.500 6A6.500 6.500 0 0 0 12 20.500z",
    mould: "M3.500 9h17l-2 9h-13zM8 9l1-4h6l1 4",
    cut: "M7 9.500a2.500 2.500 0 1 0 0-5 2.500 2.500 0 0 0 0 5zM7 19.500a2.500 2.500 0 1 0 0-5 2.500 2.500 0 0 0 0 5zM9 8.500l11 8M9 15.500l11-8",
    press: "M5 4h14v5H5zM12 9v4M8 13h8M4.500 20h15M7 16.500h10",
    mix: "M4.500 11h15a7.500 7.500 0 0 1-15 0zM13 11l4.500-7M9 20h6",
    dry: "M12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM12 3v2M12 19v2M3 12h2M19 12h2M5.600 5.600l1.500 1.500M16.900 16.900l1.500 1.500M18.400 5.600l-1.500 1.500M7.100 16.900l-1.500 1.500",
    pack: "M4 8l8-4 8 4v8.500l-8 4-8-4zM4 8l8 4 8-4M12 12v8.500",
    done: "M5 12.500l4.500 4.500L19 7.500",
    before: "M14.500 6 8.500 12l6 6",
    after: "M9.500 6l6 6-6 6",
    up: "M6 14.500l6-6 6 6",
    down: "M6 9.500l6 6 6-6",
  };
</script>

<script>
  let { name, size = "56%" } = $props();
</script>

<svg viewBox="0 0 24 24" style="width:{size};height:{size}" aria-hidden="true"><path d={PATHS[name] ?? PATHS.press} /></svg>

<style>
  svg {
    display: block;
    fill: none;
    stroke: currentColor;
    stroke-width: 1.6;
    stroke-linecap: round;
    stroke-linejoin: round;
  }
</style>
