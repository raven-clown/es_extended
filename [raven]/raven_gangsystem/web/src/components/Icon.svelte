<script>
  let { name } = $props();

  const PATHS = {
    x: "M6 6l12 12M18 6 6 18",
    plus: "M12 5v14M5 12h14",
    minus: "M5 12h14",
    next: "M9.5 6l6 6-6 6",
    play: "M8 5.5v13l10-6.5z",
    pause: "M8.5 6v12M15.5 6v12",
    flag: "M6 20V4.5h11.5l-2.5 4 2.5 4H6",
    up: "M12 19V5.5M6.5 11 12 5.5 17.5 11",
    down: "M12 5v13.5M6.5 13l5.5 5.5 5.5-5.5",
    crown: "M4 18.5h16M4.5 15 3.5 7l5 3.5L12 5l3.5 5.5 5-3.5-1 8z",
    find: "M17 11a6 6 0 1 1-12 0 6 6 0 0 1 12 0zM15.5 15.5 20 20",
    pen: "M4.5 19.5h4L19 9l-4-4L4.5 15.5zM13 7l4 4",
    clock: "M20 12a8 8 0 1 1-16 0 8 8 0 0 1 16 0zM12 7.5V12l3 2",
    guard: "M12 3.5 19 6v5.5c0 4.5-3 7.5-7 9-4-1.5-7-4.5-7-9V6z",
    door: "M10 4.5H5.5v15H10M10 12h9.5M16 8.5l3.5 3.5-3.5 3.5",
    swap: "M7 5.5v13M3.5 15 7 18.5 10.5 15M17 18.5v-13M13.5 9 17 5.5 20.5 9",
    car: "M4 16.5v-4l2-5.5h12l2 5.5v4zM4.5 12h15M6.5 16.5v2M17.5 16.5v2M7.5 14.2h.01M16.5 14.2h.01",
    lock: "M6.5 11h11v8.5h-11zM9 11V8a3 3 0 0 1 6 0v3",
    back: "M5 9h9.5a5 5 0 0 1 0 10H9M9 5 5 9l4 4",
    safe: "M4.5 5h15v13h-15zM7 18v2M17 18v2M15 11.5a3 3 0 1 1-6 0 3 3 0 0 1 6 0zM12 8.5v6M9 11.5h6",
    radio: "M7 9.5h10v11H7zM9.5 9.5V3.5M10 13h4M10 16.5h.01M14 16.5h.01",
    done: "M5 12.5l4.5 4.5L19 7.5",
    box: "M4.5 8 12 4l7.5 4v8L12 20l-7.5-4zM4.5 8l7.5 4 7.5-4M12 12v8",
    coins: "M15 8.5c0 1.7-2.5 3-5.5 3S4 10.2 4 8.5s2.5-3 5.5-3 5.5 1.3 5.5 3zM4 8.5v4c0 1.7 2.5 3 5.5 3M20 14.5c0 1.7-2.5 3-5.5 3S9 16.2 9 14.5s2.5-3 5.5-3 5.5 1.3 5.5 3zM9 14.5V17c0 1.7 2.5 3 5.5 3s5.5-1.3 5.5-3v-2.5",
    gun: "M3.5 7.5H20v4h-7.5l-1 2.5h-3L7 19H3.5L5 11.5l-1.5-1zM12 14v-2.5",
  };
</script>

<svg class="icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  <path d={PATHS[name]} />
</svg>
