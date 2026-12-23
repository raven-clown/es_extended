<script>
  import { onMount, untrack } from "svelte";
  import Cap from "./Cap.svelte";
  import Icon from "./Icon.svelte";
  import { STAGES, SIDE } from "./stages/index.js";
  import { nameOf } from "../lib/keys.js";
  import { colorOf } from "../lib/look.js";
  import { createMatch } from "../lib/match.js";

  let { note, setup, closed, onsound, onover, ongone } = $props();

  const LEAVE_MS = 160;
  // A mistake costs nothing or only time in these
  const NO_LIVES = ["twobuttons", "align", "route"];

  let open = $state(false);
  let leaving = $state(false);
  let badIcon = $state(false);

  const match = untrack(() => createMatch(note, performance.now(), { sound: onsound, over: finish }));
  let view = $state.raw(match.view());

  const texts = $derived(setup.texts);
  const over = $derived(view.phase === "over");
  const won = $derived(view.reason === "won");
  const color = $derived(over ? `var(${won ? "--ok" : "--red"})` : colorOf(note.color));
  const Stage = $derived(STAGES[note.game]);
  const icon = $derived(over ? (won ? "check" : "close") : note.icon);
  const title = $derived(over ? (won ? (view.perfect === note.rounds ? texts.perfect : texts.won) : view.reason === "time" ? texts.time : texts.lost) : note.label);
  const lives = $derived(NO_LIVES.includes(note.game) ? 0 : note.misses + 1);

  let timer = 0;
  function leave() {
    if (leaving) return;
    leaving = true;
    clearTimeout(timer);
    setTimeout(ongone, LEAVE_MS);
  }
  function finish(end) {
    onover(end);
    timer = setTimeout(leave, Math.max(0, Number(setup.resultTime) || 0));
  }

  // Taken away from outside, or another game came
  $effect(() => {
    if (closed) leave();
  });

  const show = () => (view = match.view());

  function down(event) {
    if (over || closed) return;
    event.preventDefault();
    const key = nameOf(event.code);
    if (!key || event.repeat) return;
    if (key === setup.cancelKey && note.cancel) match.cancel();
    else match.press(key);
    show();
  }
  function up(event) {
    const key = nameOf(event.code);
    if (key) match.release(key);
  }
  function click(what) {
    match.click(what);
    show();
  }

  onMount(() => {
    let frame = requestAnimationFrame(function first() {
      frame = requestAnimationFrame(() => {
        open = true;
        loop(performance.now());
      });
    });
    function loop(now) {
      match.tick(now);
      show();
      if (view.phase !== "over" && !leaving) frame = requestAnimationFrame(loop);
    }
    return () => cancelAnimationFrame(frame);
  });
</script>

<svelte:window onkeydown={down} onkeyup={up} onblur={() => view.held.forEach((key) => match.release(key))} />

<section
  class="card t-modal {view.mark}"
  data-game={note.game}
  class:side={SIDE.includes(note.game)}
  class:is-open={open && !leaving}
  class:is-closing={leaving}
  class:over
  class:mouse={note.mouse}
  style="--kind:{color}"
>
  <header>
    <div class="tile">
      {#if icon?.includes("/") && !badIcon}
        <img src={icon} alt="" onerror={() => (badIcon = true)} />
      {:else}
        <Icon name={icon} />
      {/if}
    </div>
    <div class="words">
      {#if title}<div class="title">{title}</div>{/if}
      {#if note.hint}<div class="hint">{note.hint}</div>{/if}
    </div>
  </header>

  <div class="stage"><Stage {view} {note} {texts} {click} /></div>

  <footer>
    {#if note.rounds > 1}
      <div class="pips">
        {#each { length: note.rounds } as _, i (i)}<i class:on={i < view.round}></i>{/each}
      </div>
    {/if}
    {#if lives > 8}
      <div class="lives few"><i></i>{Math.max(0, lives - view.misses)}</div>
    {:else if lives}
      <div class="lives">
        {#each { length: lives } as _, i (i)}<i class:gone={i >= lives - view.misses}></i>{/each}
      </div>
    {/if}
    {#if note.cancel}<div class="give"><Cap key={setup.cancelKey} small />{texts.cancel}</div>{/if}
  </footer>

  {#if note.time > 0}
    <div class="time" class:still={over}><div style="animation-duration:{note.time}ms;animation-delay:{note.delay}ms"></div></div>
  {/if}
</section>
