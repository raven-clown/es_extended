<script>
  import Icon from "./Icon.svelte";
  import Thing from "./Thing.svelte";
  import { app } from "../lib/store.svelte.js";
  import { MONEY, WEAPON, amountOf, digitsOf, goodKey, goodName } from "../lib/logic.js";
  import { fade } from "../lib/motion.js";

  // Things that were picked, with how many of each
  let { rows = $bindable() } = $props();

  const t = $derived(app.t);
  const melee = $derived(new Set((app.goods || []).filter((good) => good.melee).map(goodKey)));
  const shown = (text) => (text === "" ? "" : amountOf(text, t.date_locale));

  function typed(event, row, key, most) {
    row[key] = digitsOf(event.currentTarget.value, most);
    event.currentTarget.value = shown(row[key]);
  }
</script>

{#each rows as row, i (goodKey(row) + i)}
  <div class="good" in:fade>
    <Thing good={row} />
    <strong class="cut">{goodName(row)}</strong>
    {#if row.kind < WEAPON}
      <label class="field">{#if row.kind === MONEY}<span class="muted">$</span>{/if}<input type="text" inputmode="numeric" maxlength="13" aria-label={t.rank_thing_count} placeholder={t.rank_thing_count} value={shown(row.count)} oninput={(e) => typed(e, row, "count", 9)} /></label>
    {:else if row.kind === WEAPON && !melee.has(goodKey(row))}
      <label class="field"><input type="text" inputmode="numeric" maxlength="6" aria-label={t.rank_thing_ammo} placeholder={t.rank_thing_ammo} value={shown(row.ammo)} oninput={(e) => typed(e, row, "ammo", 4)} /></label>
    {:else}
      <span></span>
    {/if}
    <button type="button" class="btn square" aria-label={t.rank_thing_remove} onclick={() => (app.sound(), rows.splice(i, 1))}><Icon name="x" /></button>
  </div>
{/each}

<style>
  .good {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) 13rem auto;
    align-items: center;
    gap: 1.1rem;
  }

  .field {
    gap: 0.4rem;
    height: 4.2rem;
    padding: 0 1.2rem;
    font-size: 1.6rem;
  }

  input {
    text-align: right;
  }
</style>
