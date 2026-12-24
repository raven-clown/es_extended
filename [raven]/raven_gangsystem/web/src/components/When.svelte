<script>
  import { app } from "../lib/store.svelte.js";
  import Icon from "./Icon.svelte";
  import { atTime, clockOf, moveDay } from "../lib/logic.js";

  // A day and a time. The browser of the game has no calendar
  let { value, onchange } = $props();

  let text = $state(clockOf(value));

  $effect(() => {
    text = clockOf(value);
  });

  function typed() {
    const next = atTime(value, text);
    if (next === null || next === value) text = clockOf(value);
    else onchange(next);
  }
</script>

<div class="when">
  <div class="field">
    <button type="button" class="turn back" aria-label={app.t.day_before} onclick={() => onchange(moveDay(value, -1))}><Icon name="next" /></button>
    <span>{app.dates.week(value)}</span>
    <button type="button" class="turn" aria-label={app.t.day_after} onclick={() => onchange(moveDay(value, 1))}><Icon name="next" /></button>
  </div>
  <label class="field"><input type="text" maxlength="5" inputmode="numeric" spellcheck="false" aria-label={app.t.time} bind:value={text} onchange={typed} /></label>
</div>

<style>
  .when {
    display: grid;
    grid-template-columns: minmax(0, 1fr) 9rem;
    gap: 0.8rem;
  }

  .when .field:first-child {
    justify-content: space-between;
    padding: 0 0.6rem;
    white-space: nowrap;
  }

  .when input {
    text-align: center;
  }

  .turn {
    display: grid;
    place-items: center;
    width: 3.6rem;
    height: 3.8rem;
    border-radius: 0.5rem;
    color: var(--text-2);
  }

  .turn:hover {
    background: rgba(255, 255, 255, 0.08);
  }

  .turn.back {
    transform: scaleX(-1);
  }
</style>
