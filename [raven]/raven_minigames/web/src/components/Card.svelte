<script>
  import Cap from "./Cap.svelte";
  import Icon from "./Icon.svelte";
  import { SCENES } from "./scenes/index.js";
  import { STAGES, SIDE } from "./stages/index.js";

  // The look "card": everything on a card with a header
  let { note, setup, view, state: at, title, left, click, aim } = $props();

  let badIcon = $state(false);
  const Stage = $derived(STAGES[note.game]);
  const Drawing = $derived(SCENES[note.game]);
  const icon = $derived(at.over ? (at.won ? "check" : "close") : note.icon);
  const words = $derived({ title: note.parts.title && title, hint: note.parts.hint && note.hint });
</script>

<section
  class="card r-cap t-modal {view.mark}"
  data-game={note.game}
  class:side={SIDE.includes(note.game)}
  class:drawn={!Stage}
  class:is-open={at.open && !at.leaving}
  class:is-closing={at.leaving}
  class:over={at.over}
  class:mouse={note.mouse}
  style="--kind:{at.color}"
>
  {#if note.parts.title || note.parts.hint}
    <header>
      <div class="tile">
        {#if icon?.includes("/") && !badIcon}
          <img src={icon} alt="" onerror={() => (badIcon = true)} />
        {:else}
          <Icon name={icon} />
        {/if}
      </div>
      <div class="words">
        {#if words.title}<div class="title">{words.title}</div>{/if}
        {#if words.hint}<div class="hint">{words.hint}</div>{/if}
      </div>
    </header>
  {/if}

  <div class="stage">
    {#if Stage}<Stage {view} {note} texts={setup.texts} {click} />
    {:else}<div class="inset"><div class="scene {view.mark}" class:over={at.over} data-game={note.game}><Drawing {view} {note} texts={setup.texts} {click} {aim} /></div></div>{/if}
  </div>

  <footer>
    {#if note.parts.rounds && note.rounds > 1}
      <div class="pips">
        {#each { length: note.rounds } as _, i (i)}<i class:on={i < view.round}></i>{/each}
      </div>
    {/if}
    {#if left !== null && note.parts.misses}
      {#if note.misses > 7}
        <div class="lives few"><i></i>{Math.max(0, left + 1)}</div>
      {:else}
        <div class="lives">
          {#each { length: note.misses + 1 } as _, i (i)}<i class:gone={i > left}></i>{/each}
        </div>
      {/if}
    {/if}
    {#if note.cancel && note.parts.cancel}<div class="give"><Cap key={setup.cancelKey} small />{setup.texts.cancel}</div>{/if}
  </footer>

  {#if note.parts.time && note.time > 0}
    <div class="time" class:still={at.over}><div style="animation-duration:{note.time}ms;animation-delay:{note.delay}ms"></div></div>
  {/if}
</section>
