<script>
  import Badge from "./Badge.svelte";
  import FieldValue from "./FieldValue.svelte";
  import Icon from "./Icon.svelte";
  import { app } from "../lib/store.svelte.js";
  import { FIELDS, fill } from "../lib/logic.js";

  // What waits for the council, each beside what the gang has now. may(field) says who can answer
  let { gang, may } = $props();

  const t = $derived(app.t);
  const rows = $derived(FIELDS.filter((field) => gang.asks[field]).map((field) => ({ field, ...gang.asks[field] })));
  const answer = (row, yes) => app.act("o_answer", gang.id, row.field, yes, row.to);
</script>

<div class="asks">
  {#each rows as row (row.field)}
    <div class="ask">
      <div class="what">
        <div class="now">
          {#if row.field === "logo"}<Badge {gang} size={62} />{:else}<FieldValue {gang} field={row.field} value={gang[row.field]} />{/if}
        </div>
        <Icon name="next" />
        {#if row.field === "logo"}
          {#each [104, 62, 38] as size (size)}<Badge gang={{ ...gang, logo: row.to }} {size} />{/each}
        {:else}
          <FieldValue {gang} field={row.field} value={row.to} />
        {/if}
      </div>
      <div class="cut">
        <strong>{fill(t.ask_waits, { what: t[`field_${row.field}`] })}</strong>
        <div class="muted cut">{fill(t.ask_from, { name: row.by || "", date: app.dates.stamp(row.at) })}</div>
      </div>
      {#if may(row.field)}
        <div class="right">
          <button type="button" class="btn slim bad" disabled={app.busy} onclick={() => answer(row, false)}>{t.ask_refuse}</button>
          <button type="button" class="btn slim main-one" disabled={app.busy} onclick={() => answer(row, true)}>{t.ask_allow}</button>
        </div>
      {/if}
    </div>
  {/each}
</div>

<style>
  .asks {
    flex: none;
    max-height: 40rem;
    padding: 0.4rem 2.4rem;
    overflow-y: auto;
    scrollbar-width: none;
    background: var(--glass-panel);
    box-shadow: inset 0 0 0 0.1rem var(--edge);
    margin: 1.2rem 1.6rem 1.2rem 1.4rem;
    border-radius: 1.6rem;
  }

  .asks::-webkit-scrollbar {
    display: none;
  }

  .ask {
    display: grid;
    grid-template-columns: minmax(34rem, auto) minmax(0, 1fr) auto;
    align-items: center;
    gap: 2.4rem;
    padding: 0.9rem 0;
  }

  .ask + .ask {
    border-top: 1px solid var(--line);
  }

  .what {
    display: flex;
    align-items: center;
    gap: 1.4rem;
    min-width: 0;
  }

  .now {
    display: flex;
    min-width: 0;
    opacity: 0.7;
  }

  .ask strong {
    font: 600 1.6rem/1.4 var(--font-ui);
  }

  .right {
    display: flex;
    gap: 1rem;
  }
</style>
