<script>
  import Switch from "../components/Switch.svelte";
  import { app } from "../lib/store.svelte.js";
  import { carName, carOthers, fill, rankLabel, standing, typeOf } from "../lib/logic.js";
  import { fade, shuffle } from "../lib/motion.js";

  // Who may take one vehicle: everybody with the right, or from a rank up and some members beside them
  let { dialog } = $props();

  const t = $derived(app.t);
  const { gang, car, members } = dialog;
  let least = $state(car.least || 0);
  let people = $state(car.people || []);

  // The last rank up is everybody but the reserves, so it stays in the list
  const steps = [{ id: 0, label: t.car_who_all }, ...typeOf(app.config, gang.type).ranks.map((_, i) => ({ id: i + 1, label: i ? fill(t.car_who_rank, { rank: rankLabel(app.config, gang, i + 1) }) : t.car_who_leader }))];
  const others = $derived(carOthers(members, least));

  function turn(n, on) {
    app.sound();
    people = on ? [...people, n] : people.filter((one) => one !== n);
  }

  async function save() {
    const chosen = people.filter((n) => others.some((m) => m.n === n));
    if ((await app.act("car_rules", gang.id, car.plate, { least: least || false, people: chosen })) && app.dialog === dialog) app.dialog = null;
  }
</script>

<h2>{fill(t.car_who_title, { name: carName(car) })}</h2>
<div class="fields">
  <div class="picks">
    {#each steps as step (step.id)}
      <button type="button" class="pick" class:chosen={step.id === least} onclick={() => (least = step.id)}>{step.label}</button>
    {/each}
  </div>
  <div>
    <div class="label">{t.car_who_people}</div>
    <div class="scroll others">
      {#each others as m (m.n)}
        <div class="person" animate:shuffle in:fade>
          <span class="cut">{m.name} <span class="muted">{standing(app.config, gang, m, t)}</span></span>
          <i></i>
          <Switch on={people.includes(m.n)} label={m.name} onchange={(on) => turn(m.n, on)} />
        </div>
      {:else}
        <p class="muted" in:fade>{t.car_who_none}</p>
      {/each}
    </div>
  </div>
</div>
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
  <button type="button" class="btn main-one" disabled={app.busy} onclick={save}>{t.save}</button>
</div>

<style>
  .others {
    height: 32rem;
  }

  .person {
    padding-right: 0.4rem;
  }
</style>
