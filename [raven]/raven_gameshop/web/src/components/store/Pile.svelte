<script>
  let { level = 1, size = 150, color = null } = $props();

  const PILES = [
    [[100, 1]],
    [[78, 2], [126, 1]],
    [[58, 3], [104, 5], [146, 2]],
    [[40, 4], [82, 7], [124, 5], [164, 2]],
    [[24, 4], [62, 8], [102, 10], [142, 7], [178, 3]],
  ];
  const BOXES = ["55 78 90 72", "36 56 130 104", "22 36 160 128", "8 14 188 150", "0 0 200 160"];
  const stacks = $derived(PILES[Math.min(PILES.length, Math.max(1, level)) - 1].map(([x, count], i) => ({ x, count, y: 128 + (i % 2) * 12 })).sort((a, b) => a.y - b.y));
</script>

<svg viewBox={BOXES[Math.min(5, Math.max(1, level)) - 1]} style="width:calc({size} * var(--u));height:calc({size * 0.8} * var(--u));{color ? `--coin:${color}` : ''}" aria-hidden="true">
  {#each stacks as pile, i (i)}
    {#each { length: pile.count } as _, k (k)}
      {@const y = pile.y - k * 10}
      <g>
        <path class="side" d="M{pile.x - 25} {y}v8a25 9.5 0 0 0 50 0v-8z" />
        <path class="rim" d="M{pile.x - 25} {y + 1.5}a25 9.5 0 0 0 50 0" />
        <ellipse class="top" cx={pile.x} cy={y} rx="25" ry="9.5" />
        {#if k === pile.count - 1}
          <ellipse class="ring" cx={pile.x} cy={y} rx="19" ry="7" />
          <path class="star" transform="translate({pile.x} {y}) scale(1 .38)" d="M0-11 3-3.6 11-3.4 4.8 1.6 6.8 9.2 0 4.8-6.8 9.2-4.8 1.6-11-3.4-3-3.6z" />
        {/if}
      </g>
    {/each}
  {/each}
</svg>

<style>
  svg {
    --coin: var(--accent);
    display: block;
    overflow: visible;
  }
  .side {
    fill: var(--coin);
    filter: brightness(0.42) saturate(1.1);
  }
  .rim {
    fill: none;
    stroke: rgba(255, 255, 255, 0.35);
    stroke-width: 0.8;
  }
  .top {
    fill: var(--coin);
  }
  .ring {
    fill: rgba(0, 0, 0, 0.2);
    stroke: rgba(255, 255, 255, 0.45);
    stroke-width: 1;
  }
  .star {
    fill: rgba(255, 255, 255, 0.92);
  }
</style>
