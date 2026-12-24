<script>
  import { onMount } from "svelte";
  import Icon from "../components/Icon.svelte";
  import Tabs from "../components/Tabs.svelte";
  import Versus from "../components/Versus.svelte";
  import Story from "./Story.svelte";
  import { app } from "../lib/store.svelte.js";
  import { office, storyWhen, storiesOf } from "../lib/logic.js";
  import { rise } from "../lib/motion.js";

  let { shown = true } = $props();

  const t = $derived(app.t);
  let tab = $state("running");
  let over = $state.raw([]);
  let more = $state.raw(false);
  let ready = $state(false);
  let turn = 0;

  const open = $derived(app.stories ? [...app.stories.values()] : []);
  const running = $derived(storiesOf(open, "running"));
  const waiting = $derived(storiesOf(open, "waiting"));
  const rows = $derived({ running, waiting, over }[tab]);
  const draws = $derived(!app.viewOnly && office(app.config, app.council, "story"));
  const count = (list) => (list.length > 0 ? ` (${list.length})` : "");

  onMount(() => app.readStories());

  async function read(last) {
    const mine = ++turn;
    const page = await app.look("stories", true, last);
    if (mine !== turn) return;
    ready = true;
    if (!page) return;
    over = last ? [...over, ...page.rows] : page.rows;
    more = page.more;
  }

  // Read again when one is over
  $effect(() => {
    app.storyTurn;
    if (shown && tab === "over") read(null);
  });

  function change(id) {
    app.sound();
    tab = id;
  }

  function pick(id) {
    app.sound();
    app.story = app.story === id ? null : id;
  }
</script>

<section class="main">
  <div class="bar">
    <Tabs items={[{ id: "running", label: t.story_running + count(running) }, { id: "waiting", label: t.story_waiting + count(waiting) }, { id: "over", label: t.story_over }]} value={tab} onchange={change} look="plain" />
    {#if draws}
      <div class="right"><button type="button" class="btn main-one" onclick={() => app.ask({ kind: "contract" })}><Icon name="plus" />{t.story_new}</button></div>
    {/if}
  </div>
  {#key tab}
    <div class="scroll lines stories" in:rise>
      {#each rows as story (story.id)}
        <button type="button" class="story" class:chosen={story.id === app.story} onclick={() => pick(story.id)}>
          <Versus {story} above={story.name} below={storyWhen(story, t, app.dates)} />
        </button>
      {:else}
        <p class="empty">{(tab === "over" ? ready : app.stories) ? t[`story_none_${tab}`] : t.loading}</p>
      {/each}
      {#if tab === "over" && more}
        <button type="button" class="btn slim" onclick={() => read(more)}>{t.more}</button>
      {/if}
    </div>
  {/key}
</section>
{#if app.story}
  {#key app.story}
    <Story id={app.story} {shown} />
  {/key}
{/if}
