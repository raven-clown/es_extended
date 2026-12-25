<script>
  import Icon from "./Icon.svelte";
  import { app } from "../lib/store.svelte.js";
  import { ITEM, MONEY, VEHICLE, WEAPON, goodDraft } from "../lib/logic.js";

  // Things to win, a line for each: what it is, its name on this server, and how many
  let { rows = $bindable() } = $props();

  const KINDS = [[ITEM, "box"], [MONEY, "coins"], [WEAPON, "gun"], [VEHICLE, "car"]];
  const t = $derived(app.t);
</script>

<div class="goods">
  {#each rows as row, i (row)}
    <div class="good">
      <div class="kinds">
        {#each KINDS as [kind, icon] (kind)}
          <button type="button" class:chosen={row.kind === kind} aria-label={t[`rank_kind_${kind}`]} title={t[`rank_kind_${kind}`]} onclick={() => (app.sound(), (row.kind = kind))}><Icon name={icon} /></button>
        {/each}
      </div>
      <label class="field"><input type="text" maxlength="60" spellcheck="false" placeholder={t.rank_thing_name} bind:value={row.name} /></label>
      <div class="count">
        {#if row.kind < WEAPON}
          <label class="field"><input type="text" inputmode="numeric" maxlength="9" placeholder={t.rank_thing_count} bind:value={row.count} /></label>
        {:else if row.kind === WEAPON}
          <label class="field"><input type="text" inputmode="numeric" maxlength="4" placeholder={t.rank_thing_ammo} bind:value={row.ammo} /></label>
        {/if}
      </div>
      <button type="button" class="btn square" aria-label={t.rank_thing_remove} disabled={rows.length === 1} onclick={() => (app.sound(), rows.splice(i, 1))}><Icon name="x" /></button>
    </div>
  {/each}
  {#if rows.length < app.config.ranking.things}
    <button type="button" class="btn slim" onclick={() => (app.sound(), rows.push(goodDraft()))}><Icon name="plus" />{t.rank_thing_add}</button>
  {/if}
</div>

<style>
  .goods {
    display: grid;
    gap: 0.9rem;
    align-content: start;
    justify-items: start;
  }

  .good {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) 12rem auto;
    align-items: center;
    gap: 0.9rem;
    width: 100%;
  }

  .field {
    height: 4.4rem;
    padding: 0 1.3rem;
    font-size: 1.6rem;
  }

  .kinds {
    display: flex;
    padding: 0.3rem;
    border-radius: 0.6rem;
    background: rgba(0, 0, 0, 0.3);
  }

  .kinds button {
    display: grid;
    place-items: center;
    width: 3.8rem;
    height: 3.8rem;
    border-radius: 0.5rem;
    color: var(--muted);
    transition: color var(--fast) var(--ease), background-color var(--fast) var(--ease);
  }

  .kinds button:hover {
    color: var(--text);
  }

  .kinds .chosen {
    background: rgba(255, 255, 255, 0.12);
    color: var(--text);
  }
</style>
