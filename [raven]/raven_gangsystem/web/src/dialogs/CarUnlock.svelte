<script>
  import { onMount } from "svelte";
  import { app } from "../lib/store.svelte.js";
  import { carName, fill } from "../lib/logic.js";

  // Locked vehicles of a gang that is gone. Only admins get here
  let { dialog } = $props();

  const t = $derived(app.t);
  const { gang } = dialog;
  let rows = $state.raw(null);

  const read = async () => (rows = ((await app.look("cars", gang.id))?.rows || []).filter((c) => c.locked));
  onMount(read);

  async function unlock(car) {
    if (!(await app.act("car_unlock", gang.id, car.plate))) return;
    app.turn++;
    rows = rows.filter((c) => c !== car);
    if (!rows.length && app.dialog === dialog) app.dialog = null;
  }
</script>

<h2>{fill(t.car_unlock_title, { gang: gang.name })}</h2>
<p class="text">{t.car_unlock_text}</p>
<div class="fields">
  <div class="scroll">
    {#each rows || [] as car (car.plate)}
      <div class="person">
        <span class="cut">{carName(car)} <span class="muted">{car.plate}</span></span>
        <i></i>
        <button type="button" class="btn slim" disabled={app.busy} onclick={() => unlock(car)}>{t.car_unlock}</button>
      </div>
    {:else}
      <p class="muted">{rows ? t.cars_empty : t.loading}</p>
    {/each}
  </div>
</div>
<div class="ends"><button type="button" class="btn" onclick={() => app.back()}>{t.close}</button></div>
