<script>
  import { app } from "../lib/store.svelte.js";
  import { carName, fill } from "../lib/logic.js";

  // Out of the gang, or locked to it
  let { dialog } = $props();

  const t = $derived(app.t);
  const { kind, gang, car } = dialog;
  const lock = kind === "car_lock";
  const text = $derived(lock ? t.car_locked_text : car.mine ? t.car_back_mine_text : fill(car.given ? t.car_back_given_text : t.car_back_lent_text, { name: car.by || "" }));

  async function run() {
    if ((await app.act(kind, gang.id, car.plate)) && app.dialog === dialog) app.dialog = null;
  }
</script>

<h2>{fill(t[`${kind}_title`], { name: carName(car) })}</h2>
<p class="text">{text}</p>
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
  <button type="button" class="btn" class:bad={lock} class:main-one={!lock} disabled={app.busy} onclick={run}>{lock ? t.car_lock : car.mine ? t.car_back_mine : t.car_back}</button>
</div>
