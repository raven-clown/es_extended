<script>
  import { drag } from "../lib/drag.js";
  import { phone } from "../lib/phone.svelte.js";
  import Notice from "./Notice.svelte";
  let { notice } = $props();
  let up = $state(0);
</script>

<div style:transform="translateY({up}px)" use:drag={{ move: (by) => (up = Math.min(0, by.y)), end: (by, { moved }) => (moved && by.y < -18 ? (phone.banner = null) : (up = 0)) }}>
  <Notice {notice} glass="gd" secret={!phone.shown || phone.locked} />
</div>
