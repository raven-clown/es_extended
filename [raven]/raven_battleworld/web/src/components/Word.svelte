<script module>
  let next = 0;
</script>

<script>
  // A giant slanted word over a dark one behind it. from and to are its gradient, back is the colour behind
  let { text, size = 250, y = 700, from = "#fff", middle = "#e8f2fb", to = "#8fb6d6", back = "#06090f" } = $props();

  const id = `word${(next += 1)}`;
  // Longer words get smaller and stay inside of the screen
  const fits = $derived(Math.min(size, (2680 / Math.max(1, [...text].length)) * 1.02));
  // A small one needs thinner edges, or its letters run into each other
  const k = $derived(Math.min(1, fits / 250));
</script>

<svg class="word" viewBox="0 0 1920 1080" preserveAspectRatio="xMidYMid meet" aria-hidden="true">
  <defs><linearGradient {id} x2="0" y2="1"><stop stop-color={from} /><stop offset=".55" stop-color={middle} /><stop offset="1" stop-color={to} /></linearGradient></defs>
  <g transform="translate(960 {y}) skewX(-10)" font-size={fits} text-anchor="middle" letter-spacing={-6 * k}>
    <text x={14 * k} y={16 * k} fill={back} stroke={back} stroke-width={26 * k} stroke-linejoin="round">{text}</text>
    <text fill="url(#{id})" stroke="url(#{id})" stroke-width={14 * k} stroke-linejoin="round">{text}</text>
  </g>
</svg>

<style>
  .word {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    overflow: visible;
    font-family: var(--font-head);
    font-weight: 600;
  }
</style>
