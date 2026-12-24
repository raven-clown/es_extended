<script>
  import { onDestroy } from "svelte";
  import { app } from "../lib/store.svelte.js";
  import { carName, fill } from "../lib/logic.js";
  import { fade, shuffle } from "../lib/motion.js";

  // Locked vehicles of a gang that is gone. Only admins get here
  let { dialog } = $props();

  const t = $derived(app.t);
  const { gang } = dialog;
  let rows = $state.raw(dialog.cars);

  // The server tells about the vehicles of one gang only, the last one asked for
  onDestroy(() => app.carTurn++);

  async function unlock(car) {
    if (!(await app.act("car_unlock", gang.id, car.plate))) return;
    app.turn++;
    rows = rows.filter((c) => c !== car);
    if (!rows.length && app.dialog === dialog) app.dialog = null;
  }
</script>

<h2>{fill(t.car_unlock_title, { gang: gang.name })}</h2>
<p class="text">{t.car_unlock_text}</p>
<div class="scroll list" style="height:{Math.min(6, dialog.cars.length) * 5.5}rem">
  {#each rows as car (car.plate)}
    <div class="person" animate:shuffle out:fade>
      <span class="cut">{carName(car)} <span class="muted">{car.plate}</span></span>
      <i></i>
      <button type="button" class="btn slim" disabled={app.busy} onclick={() => unlock(car)}>{t.car_unlock}</button>
    </div>
  {/each}
</div>
<div class="ends"><button type="button" class="btn" onclick={() => app.back()}>{t.close}</button></div>

<style>
  .list {
    flex: none;
    margin-top: 2rem;
  }
</style>
