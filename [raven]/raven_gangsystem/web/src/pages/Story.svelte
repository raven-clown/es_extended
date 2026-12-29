<script>
  import { onDestroy } from "svelte";
  import Badge from "../components/Badge.svelte";
  import Icon from "../components/Icon.svelte";
  import { app } from "../lib/store.svelte.js";
  import { WAITING, byText, fill, money, office, storyActions, storyEnd, toneOf } from "../lib/logic.js";
  import { rise } from "../lib/motion.js";

  // The contract with its points, and what the council does with it
  let { id, shown = true } = $props();

  const t = $derived(app.t);
  let whole = $state.raw(null);
  let draft = $state.raw(null);
  let turn = 0;

  const line = $derived(app.stories?.get(id));
  const story = $derived(whole && line ? { ...whole, ...line } : whole);
  const may = (right) => !app.viewOnly && office(app.config, app.council, right);
  const actions = $derived(story && may("story") ? storyActions(story, app.now) : []);
  const scores = $derived(story && may("score") && story.state !== WAITING && story.state < 5);
  const points = $derived(draft || (story ? [story.sa, story.sb] : [0, 0]));
  const changed = $derived(draft && (draft[0] !== story.sa || draft[1] !== story.sb));
  const ICONS = { start: "play", pause: "pause", finish: "flag" };

  // Again after every change, the list of points is only in the whole one
  $effect(() => {
    line;
    app.storyTurn;
    if (!shown) return;
    const mine = ++turn;
    app.look("story", id).then((answer) => {
      if (mine !== turn) return;
      if (answer) whole = answer;
      else app.story = null;
    });
  });

  onDestroy(() => turn++);

  // Points of somebody else count, not the ones on the way
  let seen = "";
  $effect(() => {
    const now = story ? `${story.sa}:${story.sb}` : "";
    if (now !== seen) draft = null;
    seen = now;
  });

  const most = $derived(story?.need || 999);

  function step(side, by) {
    app.sound();
    const next = [...points];
    next[side] = Math.min(most, Math.max(0, next[side] + by));
    draft = next;
  }

  const save = () => app.act("s_score", id, [...points], [story.sa, story.sb]);

  function run(action) {
    if (action.id === "finish" || action.id === "cancel") app.ask({ kind: "story", what: action.id, story });
    else if (action.id === "edit") app.ask({ kind: "contract", story });
    else app.act("s_move", id, action.id);
  }
</script>

{#snippet gang(face, side)}
  <div>
    <Badge gang={face} size={104} lift />
    <strong>{face.name}</strong>
    {#if scores}
      <div class="steps">
        <button type="button" class="r-knob" aria-label={fill(t.points_less, { gang: face.name })} disabled={points[side] <= 0} onclick={() => step(side, -1)}><Icon name="minus" /></button>
        <button type="button" class="r-knob" aria-label={fill(t.points_more, { gang: face.name })} disabled={points[side] >= most} onclick={() => step(side, 1)}><Icon name="plus" /></button>
      </div>
    {/if}
  </div>
{/snippet}

{#if story}
  <aside class="side right contract" style="--a:{toneOf(story.a.color)};--b:{toneOf(story.b.color)}" in:rise={{ y: 0 }}>
    <div class="scroll">
      <div class="pair">
        {@render gang(story.a, 0)}
        <div class="score">
          {#if story.state === WAITING}<span class="vs">{t.story_vs}</span>{:else}<b class:new={points[0] !== story.sa}>{points[0]}</b><i></i><b class:new={points[1] !== story.sb}>{points[1]}</b>{/if}
        </div>
        {@render gang(story.b, 1)}
      </div>
      {#if changed}
        <div class="two">
          <button type="button" class="btn slim main-one" disabled={app.busy} onclick={save}>{t.story_score_set}</button>
          <button type="button" class="btn slim" onclick={() => (draft = null)}>{t.cancel}</button>
        </div>
      {/if}
      <h2>{story.name}</h2>
      <div class="soft">{storyEnd(story, t)}</div>
      <div class="box facts">
        <div><span>{t.story_field_fights}</span><span>{story.fights}</span></div>
        <div><span>{t.story_field_need}</span><span>{story.need || t.story_need_none}</span></div>
        {#if story.count}<div><span>{t.story_field_count}</span><span>{story.count}</span></div>{/if}
        {#if story.place}<div><span>{t.story_field_place}</span><span>{story.place}</span></div>{/if}
        {#if story.stake}<div><span>{t.story_field_stake}</span><span>{money(story.stake, t.date_locale)}</span></div>{/if}
        <div><span>{t.story_field_from}</span><span>{app.dates.stamp(story.from)}</span></div>
        <div><span>{t.story_field_till}</span><span>{app.dates.stamp(story.at || story.till)}</span></div>
        {#if story.by}<div class="signed"><span>{t.story_by}</span><span>{story.by}</span></div>{/if}
      </div>
      {#if story.state !== WAITING}
        <div class="group-name">{t.story_score}</div>
        {#each story.points || [] as row, i (story.points.length - i)}
          <div class="point"><b>{row.a} : {row.b}</b><span class="cut">{byText(row, t)}</span><span>{app.dates.stamp(row.at)}</span></div>
        {:else}
          <p class="point">{t.story_score_none}</p>
        {/each}
      {/if}
    </div>
    {#if actions.length > 0}
      <div class="acts">
        {#each actions as action (action.id)}
          <button type="button" class="btn slim" class:bad={action.id === "cancel"} disabled={app.busy} onclick={() => run(action)}>{#if ICONS[action.id]}<Icon name={ICONS[action.id]} />{/if}{t[action.text]}</button>
        {/each}
      </div>
    {/if}
  </aside>
{/if}
