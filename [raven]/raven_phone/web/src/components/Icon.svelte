<script>
  import { PATHS } from "../lib/paths.js";
  let { name = null, path = null, size = 24, width = 1.8, solid = false } = $props();
</script>

<svg width={size} height={size} viewBox="0 0 24 24" fill={solid ? "currentColor" : "none"} stroke="currentColor" stroke-width={width} stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
  <path d={path || PATHS[name]} />
</svg>
