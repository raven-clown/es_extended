<script>
  import { app } from "../lib/store.svelte.js";
  import { fill } from "../lib/logic.js";

  // End a story now or cancel it
  let { dialog } = $props();

  const t = $derived(app.t);
  const { what, story } = dialog;
  const line = $derived(app.stories?.get(story.id) || story);

  async function run() {
    if ((await app.act("s_move", story.id, what)) && app.dialog === dialog) app.dialog = null;
  }
</script>

<h2>{t[`${what}_title`]}</h2>
<p class="text">{fill(t[`${what}_text`], { a: line.a.name, b: line.b.name, score: `${line.sa} : ${line.sb}` })}</p>
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.back}</button>
  <button type="button" class="btn" class:bad={what === "cancel"} class:main-one={what === "finish"} disabled={app.busy} onclick={run}>{t[`story_${what}`]}</button>
</div>
