<script>
  import Versus from "./Versus.svelte";
  import { app } from "../lib/store.svelte.js";
  import { bannerText } from "../lib/logic.js";
  import { fade, rise } from "../lib/motion.js";
</script>

{#if app.banner}
  <div class="banner" role="status" in:rise={{ y: -14 }} out:fade>
    <div><Versus story={app.banner.story} size={62} above={app.banner.story.name} below={bannerText(app.banner, app.t)} /></div>
  </div>
{/if}
