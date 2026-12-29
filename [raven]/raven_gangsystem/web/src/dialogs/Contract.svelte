<script>
  import { onMount } from "svelte";
  import Badge from "../components/Badge.svelte";
  import Icon from "../components/Icon.svelte";
  import When from "../components/When.svelte";
  import { app } from "../lib/store.svelte.js";
  import { WAITING, contractOf, fill, matches, toneOf } from "../lib/logic.js";

  // Draw up a contract, or change one that is not over
  let { dialog } = $props();

  const SHOW = 3;
  const t = $derived(app.t);
  const { config } = app;
  const { story = null } = dialog;
  const rules = config.story;
  const hour = Math.ceil(app.now / 3600) * 3600;

  let sides = $state.raw(story ? [story.a, story.b] : [null, null]);
  let queries = $state(["", ""]);
  let form = $state({
    name: story?.name || "",
    fights: String(story?.fights ?? rules.fights),
    need: String(story ? story.need || 0 : rules.need),
    count: story?.count || "",
    place: story?.place || "",
    stake: String(story?.stake || 0),
    from: story?.from || hour,
    till: story?.till || hour + rules.days * 86400,
  });
  let now = $state(!story);

  onMount(() => {
    if (!story) app.readBoard();
  });

  const gangs = $derived(app.board ? [...app.board.rows.values()].filter((g) => app.on("story", g) && !g.protect).sort((a, b) => a.name.localeCompare(b.name)) : []);
  const found = (side) => gangs.filter((g) => g.id !== sides[1 - side]?.id && matches(queries[side], g.name, g.tag)).slice(0, SHOW);
  const starts = $derived(!story || story.state === WAITING);
  const fields = $derived(contractOf(config, { ...form, now: starts && now }, story));
  const ready = $derived(fields && sides[0] && sides[1] && (!story || Object.keys(fields).length > 0));

  function choose(side, gang) {
    app.sound();
    const next = [...sides];
    next[side] = gang;
    sides = next;
  }

  async function save() {
    const done = story ? await app.act("s_edit", story.id, fields) : await app.act("s_new", sides[0].id, sides[1].id, fields);
    if (!done || app.dialog !== dialog) return;
    if (!story) app.story = done;
    app.dialog = null;
  }

  const digits = (key, most) => (e) => (form[key] = e.currentTarget.value = e.currentTarget.value.replace(/\D/g, "").slice(0, most));
</script>

<div class="scroll">
  <h2>{story ? t.story_edit : t.story_new}</h2>
  <div class="fields">
    <div class="two">
      {#each [0, 1] as side (side)}
        <div>
          <div class="label">{side ? t.story_second : t.story_first}</div>
          {#if sides[side]}
            <div class="chosen-one" style="--tone:{toneOf(sides[side].color)}">
              <Badge gang={sides[side]} size={64} />
              <strong class="cut">{sides[side].name}</strong>
              {#if !story}<button type="button" class="btn square" aria-label={t.change} onclick={() => choose(side, null)}><Icon name="x" /></button>{/if}
            </div>
          {:else}
            <label class="field search wide"><Icon name="find" /><input type="text" maxlength="40" spellcheck="false" placeholder={t.search_board} bind:value={queries[side]} /></label>
            {#each found(side) as g (g.id)}
              <button type="button" class="gang" onclick={() => choose(side, g)}><Badge gang={g} size={40} /><span class="cut">{g.name}</span><span class="muted">{g.tag}</span></button>
            {:else}
              <p class="muted none">{app.board ? t.board_empty : t.loading}</p>
            {/each}
          {/if}
        </div>
      {/each}
    </div>
    <div>
      <div class="label">{t.story_field_name}</div>
      <label class="field"><input type="text" maxlength="40" spellcheck="false" bind:value={form.name} /></label>
    </div>
    <div class="three">
      <div>
        <div class="label">{t.story_field_fights}</div>
        <label class="field"><input type="text" inputmode="numeric" value={form.fights} oninput={digits("fights", 2)} /></label>
      </div>
      <div>
        <div class="label">{t.story_field_need}</div>
        <label class="field" title={t.story_field_need_hint}><input type="text" inputmode="numeric" value={form.need} oninput={digits("need", 3)} /></label>
      </div>
      {#if app.on("stake")}
        <div>
          <div class="label">{t.story_field_stake}</div>
          <label class="field"><input type="text" inputmode="numeric" value={form.stake} oninput={digits("stake", 13)} /></label>
        </div>
      {/if}
    </div>
    <p class="muted hint">{Number(form.need) > 0 ? fill(t.story_need, { need: Number(form.need) }) : t.story_need_none}<span>{t.story_field_need_hint}</span></p>
    <div class="two">
      <div>
        <div class="label">{t.story_field_count}</div>
        <label class="field"><input type="text" maxlength={rules.text} spellcheck="false" bind:value={form.count} /></label>
      </div>
      <div>
        <div class="label">{t.story_field_place}</div>
        <label class="field"><input type="text" maxlength={rules.text} spellcheck="false" bind:value={form.place} /></label>
      </div>
    </div>
    <div class="two">
      {#if starts}
        <div>
          <div class="label">{t.story_field_from}</div>
          {#if now}
            <div class="picks"><button type="button" class="pick chosen">{t.story_field_now}</button><button type="button" class="pick" onclick={() => (app.sound(), (now = false))}>{t.story_field_later}</button></div>
          {:else}
            <When value={form.from} onchange={(at) => (form.from = at)} />
            {#if !story}<button type="button" class="link" onclick={() => (app.sound(), (now = true))}>{t.story_start}</button>{/if}
          {/if}
        </div>
      {/if}
      <div>
        <div class="label">{t.story_field_till}</div>
        <When value={form.till} onchange={(at) => (form.till = at)} />
      </div>
    </div>
  </div>
</div>
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
  <button type="button" class="btn main-one" disabled={!ready || app.busy} onclick={save}>{story ? t.save : t.story_new}</button>
</div>

<style>
  .scroll {
    padding: 0.2rem;
  }

  .three {
    display: grid;
    grid-auto-flow: column;
    grid-auto-columns: minmax(0, 1fr);
    gap: 1.4rem;
  }

  .hint {
    display: flex;
    gap: 1.6rem;
    margin-top: -0.8rem;
    font-size: 1.45rem;
  }

  .wide {
    width: 100%;
    margin-bottom: 0.6rem;
  }

  .none {
    padding: 1rem;
  }

  .chosen-one {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) auto;
    align-items: center;
    gap: 1.2rem;
    height: 9rem;
    padding: 0 1.2rem;
    border-radius: 1.6rem;
    background: linear-gradient(100deg, rgba(var(--tone), 0.5), rgba(var(--tone), 0.1));
    font: 600 1.7rem var(--font-ui);
    box-shadow: inset 0 0 0 0.1rem rgba(var(--tone), 0.5);
  }

  .link {
    margin-top: 0.8rem;
    color: var(--muted);
    font-size: 1.45rem;
  }

  .link:hover {
    color: var(--text);
  }

  .gang {
    grid-template-columns: 4rem minmax(0, 1fr) auto;
    padding: 0.5rem 0.8rem;
  }
</style>
