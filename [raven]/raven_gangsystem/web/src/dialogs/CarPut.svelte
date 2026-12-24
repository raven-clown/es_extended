<script>
  import { onMount } from "svelte";
  import CarArt from "../components/CarArt.svelte";
  import { app } from "../lib/store.svelte.js";
  import { carName, fill } from "../lib/logic.js";

  // An own vehicle into the gang, lent or given. Giving asks once more
  let { dialog } = $props();

  const t = $derived(app.t);
  const { gang } = dialog;
  const ways = ["lend", "give"].filter((way) => app.on(way === "lend" ? "carLend" : "carGive", gang));

  let cars = $state.raw(null);
  let plate = $state(null);
  let way = $state(ways[0]);
  let sure = $state(false);

  onMount(async () => (cars = (await app.look("choices", gang.id))?.rows || []));

  const car = $derived(cars?.find((c) => c.plate === plate));
  const ready = $derived(car && car[way] === true);
  const why = (name) => (car && typeof car[name] === "string" ? car[name] : "");

  function pick(c) {
    app.sound();
    plate = c.plate;
    if (c[way] !== true) way = ways.find((name) => c[name] === true) || way;
  }

  async function run() {
    if (way === "give" && !sure) {
      app.sound();
      sure = true;
      return;
    }
    if ((await app.act("car_put", gang.id, plate, way === "give")) && app.dialog === dialog) app.dialog = null;
  }
</script>

{#if sure}
  <h2>{t.car_give_title}</h2>
  <p class="text">{fill(t.car_give_sure, { name: carName(car) })}</p>
  <div class="ends">
    <button type="button" class="btn" onclick={() => (sure = false)}>{t.back}</button>
    <button type="button" class="btn bad" disabled={app.busy} onclick={run}>{t.car_give}</button>
  </div>
{:else}
  <h2>{t.car_put_title}</h2>
  <div class="scroll list">
    {#each cars || [] as c (c.plate)}
      <button type="button" class="mine" class:chosen={c.plate === plate} onclick={() => pick(c)}>
        <span class="art"><CarArt car={c} /></span>
        <span class="cut"><strong class="cut">{carName(c)}</strong><small class="cut">{c.plate}{c.place ? `, ${c.place}` : ""}</small></span>
      </button>
    {:else}
      <p class="muted">{cars ? t.car_put_none : t.loading}</p>
    {/each}
  </div>
  {#if cars?.length}
    <div class="ways">
      {#each ways as name (name)}
        <button type="button" class="way" class:chosen={name === way} disabled={!!why(name)} onclick={() => (way = name)}>
          <strong>{t[`car_${name}`]}</strong>
          <span>{why(name) || t[`car_${name}_text`]}</span>
        </button>
      {/each}
    </div>
    <p class="hint">{t.car_put_hint}</p>
  {/if}
  <div class="ends">
    <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
    <button type="button" class="btn main-one" disabled={!ready || app.busy} onclick={run}>{t.car_put_go}</button>
  </div>
{/if}

<style>
  .list {
    max-height: 32rem;
    margin-top: 1.6rem;
  }

  .mine {
    display: grid;
    grid-template-columns: 8.4rem minmax(0, 1fr);
    align-items: center;
    gap: 1.4rem;
    width: 100%;
    height: 6.4rem;
    padding: 0 1.2rem;
    border-radius: 0.6rem;
    text-align: left;
  }

  .mine:hover {
    background: rgba(255, 255, 255, 0.04);
  }

  .mine.chosen,
  .way.chosen {
    background: rgba(255, 255, 255, 0.075);
    box-shadow: inset 0 0 0 1.5px var(--accent);
  }

  .art {
    height: 4.2rem;
  }

  strong {
    display: block;
    font-weight: 500;
  }

  small,
  .way span,
  .hint {
    display: block;
    color: var(--muted);
    font-size: 1.45rem;
    line-height: 1.5;
  }

  .ways {
    display: grid;
    grid-auto-columns: minmax(0, 1fr);
    grid-auto-flow: column;
    gap: 1rem;
    margin-top: 1.8rem;
  }

  .way {
    padding: 1.3rem 1.5rem;
    border-radius: 0.7rem;
    background: rgba(255, 255, 255, 0.045);
    text-align: left;
    vertical-align: top;
  }

  .way:disabled {
    opacity: 0.55;
  }

  .hint {
    margin-top: 1.4rem;
  }
</style>
