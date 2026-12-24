<script>
  // A line with a dark edge, for lines that lie on the picture of the game
  let { d, w = 2.6, kind = "l", dash = null } = $props();
</script>

<path class="edge" {d} style:stroke-width={w + 4} stroke-dasharray={dash} />
<path class={kind} {d} style:stroke-width={w} stroke-dasharray={dash} />
