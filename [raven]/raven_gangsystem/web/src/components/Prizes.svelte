<script>
  import Thing from "./Thing.svelte";
  import { app } from "../lib/store.svelte.js";
  import { placeText, thingText } from "../lib/logic.js";
  import { fade } from "../lib/motion.js";

  // What the places of a board win
  let { board, shown = true } = $props();

  const t = $derived(app.t);
  let data = $state.raw(null);
  let turn = 0;

  $effect(() => {
    app.rankTurn;
    const wanted = board;
    if (!shown) return;
    const mine = ++turn;
    app.look("prizes", wanted).then((answer) => {
      if (mine === turn && answer) data = answer;
    });
  });
</script>

<div class="stack">
  {#key data?.type}
    <div class="scroll" transition:fade>
      {#if data?.prizes.length}<p class="muted">{t.rank_prizes_text}</p>{/if}
      {#each data?.prizes || [] as entry (entry.from)}
        <div class="prize p{entry.from}">
          <h3>{placeText(entry, t)}</h3>
          {#each entry.goods as good, i (i)}
            <div class="good"><Thing {good} /><span class="cut">{thingText(good, t.date_locale)}</span></div>
          {/each}
        </div>
      {:else}
        <p class="empty">{data ? t.rank_prizes_empty : ""}</p>
      {/each}
    </div>
  {/key}
</div>

<style>
  .stack {
    display: grid;
    flex: 1;
    grid-template-rows: minmax(0, 1fr);
    min-height: 0;
  }

  .scroll {
    grid-area: 1 / 1;
    padding-bottom: 1.6rem;
  }

  .muted {
    padding-top: 0.6rem;
    font-size: 1.5rem;
  }

  .prize {
    margin-top: 1.2rem;
    padding: 1.3rem 1.5rem 1.5rem;
    border-radius: 1.5rem;
    background: linear-gradient(180deg, rgba(var(--metal, 120, 134, 160), 0.36), rgba(var(--metal, 120, 134, 160), 0.08) 70%);
    box-shadow: inset 0 0 0 0.1rem rgba(var(--metal, 255, 255, 255), 0.3), inset 0 0.1rem 0 rgba(255, 255, 255, 0.14);
  }

  .p1 {
    --metal: 217, 178, 84;
  }

  .p2 {
    --metal: 182, 191, 205;
  }

  .p3 {
    --metal: 189, 131, 88;
  }

  h3 {
    margin-bottom: 0.9rem;
    font-size: 1.65rem;
  }

  .good {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr);
    align-items: center;
    gap: 1.3rem;
  }

  .good + .good {
    margin-top: 0.8rem;
  }
</style>
