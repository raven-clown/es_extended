<script>
  import { onMount } from "svelte";
  import Badge from "../components/Badge.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill, resultOf } from "../lib/logic.js";

  // Against whom, and how it ended
  let { dialog } = $props();

  const t = $derived(app.t);
  const { gang } = dialog;
  let rows = $state.raw(null);
  let more = $state.raw(false);
  let turn = 0;

  async function read(last) {
    const mine = ++turn;
    const page = await app.look("stories", true, last, gang.id);
    if (!page || mine !== turn) return;
    rows = last ? [...rows, ...page.rows] : page.rows;
    more = page.more;
  }

  onMount(() => read(null));

  const list = $derived((rows || []).map((story) => (story.a.id === gang.id ? { story, other: story.b, us: story.sa, them: story.sb } : { story, other: story.a, us: story.sb, them: story.sa })));

  function show(id) {
    app.dialog = null;
    app.story = id;
    app.go("story");
  }
</script>

<h2>{fill(t.results_title, { gang: gang.name })}</h2>
<div class="scroll list">
  {#each list as { story, other, us, them } (story.id)}
    {@const result = resultOf(story, gang.id)}
    <button type="button" class="gang" onclick={() => show(story.id)}>
      <Badge gang={other} size={46} />
      <span class="cut"><strong class="cut">{other.name}</strong><small class="cut">{story.name}, {app.dates.full(story.at)}</small></span>
      <span class="end"><strong>{result === "cancelled" ? "" : `${us} : ${them}`}</strong><small>{t[`result_${result}`]}</small></span>
    </button>
  {:else}
    <p class="empty">{rows ? t.rate_none : t.loading}</p>
  {/each}
  {#if more}<div class="lines"><button type="button" class="btn slim" onclick={() => read(more)}>{t.more}</button></div>{/if}
</div>
<div class="ends"><button type="button" class="btn" onclick={() => app.back()}>{t.close}</button></div>

<style>
  .list {
    margin-top: 1.4rem;
    max-height: 48rem;
  }
</style>
