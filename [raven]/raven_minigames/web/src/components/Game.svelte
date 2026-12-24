<script>
  import { onMount, untrack } from "svelte";
  import Card from "./Card.svelte";
  import Scene from "./Scene.svelte";
  import { nameOf } from "../lib/keys.js";
  import { colorOf } from "../lib/look.js";
  import { createMatch } from "../lib/match.js";

  let { note, setup, closed, onsound, onover, ongone } = $props();

  const LEAVE_MS = 160;
  // A mistake costs nothing or only time in these
  const NO_LIVES = ["twobuttons", "align", "route", "signal", "print"];

  let open = $state(false);
  let leaving = $state(false);

  const match = untrack(() => createMatch(note, performance.now(), { sound: onsound, over: finish }));
  let view = $state.raw(match.view());

  const texts = $derived(setup.texts);
  const over = $derived(view.phase === "over");
  const won = $derived(view.reason === "won");
  const color = $derived(over ? `var(${won ? "--ok" : "--red"})` : colorOf(note.color));
  const title = $derived(over ? (won ? (view.perfect === note.rounds ? texts.perfect : texts.won) : view.reason === "time" ? texts.time : texts.lost) : note.label);
  const left = $derived(NO_LIVES.includes(note.game) ? null : note.misses - view.misses);
  const Look = $derived(note.look === "card" ? Card : Scene);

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

<Look {note} {setup} {view} {title} {left} {click} aim={match.aim} state={{ open, leaving, over, won, color }} />
