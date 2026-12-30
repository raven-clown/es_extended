<script>
  import { LINES, SOLID } from "../lib/icons.js";

  let { name, size = 18, solid = false } = $props();
</script>

<svg class={solid ? "solid" : "icon"} viewBox="0 0 24 24" style="width:calc({size} * var(--u));height:calc({size} * var(--u))">
  <path d={(solid ? SOLID : LINES)[name]} />
</svg>
