<script>
  import CarArt from "./CarArt.svelte";
  import Icon from "./Icon.svelte";
  import Switch from "./Switch.svelte";
  import { app } from "../lib/store.svelte.js";
  import { carActions, carName, carNow, carWho, fill, mayPut, rideText } from "../lib/logic.js";
  import { fade, rise } from "../lib/motion.js";

  // The vehicles of one gang and the chosen one next to them. office: seen by the council, which only looks
  let { view, office = false } = $props();

  const t = $derived(app.t);
  const gang = $derived(view.gang);
  const id = $derived(view.gang.id);
  const me = $derived(office || app.viewOnly ? null : view.me);

  let data = $state.raw(null);
  let ready = $state(false);
  let plate = $state(null);
  let rides = $state.raw(null);
  let more = $state(false);
  let turn = 0;
  let page = 0;

  const rows = $derived(data?.rows || []);
  const car = $derived(rows.find((c) => c.plate === plate) || rows[0]);
  const chosen = $derived(car?.plate);
  const out = $derived(rows.filter((c) => c.state === "out").length);
  const can = $derived(car && !app.viewOnly ? carActions(app.config, gang, me, car) : {});
  const lock = $derived(car?.given && app.on("carLock", gang) && (car.locked || can.lock));
  const unlock = $derived(app.admin && !app.viewOnly);
  const put = $derived(me && mayPut(app.config, gang, me));

  $effect(() => {
    app.carTurn;
    const mine = ++turn;
    app.look("cars", id).then((answer) => {
      if (mine !== turn) return;
      ready = true;
      data = answer;
    });
  });

  async function read(before) {
    const mine = ++page;
    const answer = await app.look("rides", id, chosen, before);
    if (mine !== page || !answer) return;
    rides = before ? [...rides, ...answer.rows] : answer.rows;
    more = answer.more;
  }

  $effect(() => {
    app.carTurn;
    if (chosen && app.on("carHistory", gang)) read(null);
  });

  function choose(c) {
    if (c.plate === chosen) return;
    app.sound();
    rides = null;
    more = false;
    plate = c.plate;
  }

  const ask = (kind) => app.ask({ kind, gang, car, members: view.members });
</script>

<div class="bar">
  <span class="soft">{data ? fill(t.cars_count, { count: rows.length, most: data.most }) : ""}{out ? fill(t.cars_out, { out }) : ""}</span>
  {#if put}
    <div class="right"><button type="button" class="btn slim" disabled={!data || rows.length >= data.most} onclick={() => app.ask({ kind: "car_put", gang })}><Icon name="plus" />{t.car_put}</button></div>
  {/if}
</div>
<div class="split">
  <div class="scroll">
    {#each rows as c (c.plate)}
      {@const now = carNow(c, t, app.dates)}
      <button type="button" class="car" class:chosen={c.plate === chosen} onclick={() => choose(c)}>
        <span class="art"><CarArt car={c} /></span>
        <span class="cut">
          <strong class="cut">{carName(c)}</strong>
          <small class="cut">{c.plate}{#if c.locked}<Icon name="lock" />{/if}</small>
        </span>
        <span class="cut end">
          <span class="cut" class:out={now.out}>{now.top}</span>
          <small class="cut">{now.small}</small>
        </span>
      </button>
    {:else}
      <p class="empty">{ready ? t.cars_empty : t.loading}</p>
    {/each}
  </div>
  {#if car}
    {#key chosen}
      <aside class="pane wide" in:rise={{ y: 0 }}>
        <div class="stand"><CarArt {car} /></div>
        <div class="scroll">
          <h2>{carName(car)}</h2>
          <div class="muted">{car.plate}{car.mine ? `, ${t.car_yours.toLowerCase()}` : ""}</div>
          <div class="facts">
            {#if car.state === "out"}
              <div><span>{t.car_with}</span><span class="cut">{car.with || t.car_nobody}{car.with && car.since ? `, ${app.dates.time(car.since)}` : ""}</span></div>
            {:else}
              <div><span>{t.car_where}</span><span class="cut">{car.state === "pound" ? t.car_pound : car.place || t.car_in}</span></div>
            {/if}
            {#if car.last}<div><span>{t.car_last}</span><span class="cut">{car.last}</span></div>{/if}
            {#if car.by}<div><span>{t.car_by}</span><span class="cut">{fill(car.given ? t.car_by_given : t.car_by_lent, { name: car.by })}</span></div>{/if}
            {#if car.engine != null}<div><span>{t.car_condition}</span><span class="cut">{fill(t.car_shape, car)}</span></div>{/if}
            {#if car.expires}<div><span>{t.car_until}</span><span class="cut">{app.dates.stamp(car.expires)}</span></div>{/if}
          </div>
          {#if app.on("carRules", gang)}
            <div class="label">{t.car_who}</div>
            {#if can.rules}
              <button type="button" class="field pressed" onclick={() => ask("car_rules")}><span class="cut">{carWho(app.config, gang, car, t)}</span><Icon name="pen" /></button>
            {:else}
              <div class="field"><span class="cut">{carWho(app.config, gang, car, t)}</span></div>
            {/if}
          {/if}
          {#if lock}
            <div class="lock">
              <span>{t.car_locked_on}</span>
              <Switch on={!!car.locked} locked={app.busy || (car.locked && !unlock)} label={t.car_locked_on} onchange={(on) => (on ? ask("car_lock") : app.act("car_unlock", id, chosen))} />
              <small>{t.car_locked_text}</small>
            </div>
          {/if}
          {#if app.on("carHistory", gang) && rides}
            <div class="label rides">{t.car_history}</div>
            {#each rides as row (row.id)}
              {@const ride = rideText(app.config, row, t)}
              <div class="ride" in:fade>
                <span class="muted">{app.dates.stamp(row.at)}</span>
                <span>{ride.text}{#if row.by}<small>{row.by}</small>{/if}{#if ride.small}<small>{ride.small}</small>{/if}</span>
              </div>
            {:else}
              <p class="muted">{t.history_empty}</p>
            {/each}
            {#if more}<button type="button" class="btn slim again" onclick={() => read(more)}>{t.more}</button>{/if}
          {/if}
        </div>
        {#if can.back}
          <div class="stack bottom">
            <button type="button" class="btn" disabled={app.busy} onclick={() => ask("car_back")}>{car.mine ? t.car_back_mine : t.car_back}</button>
          </div>
        {/if}
      </aside>
    {/key}
  {/if}
</div>

<style>
  .soft {
    padding-left: 0.6rem;
    color: var(--text-2);
  }

  .car {
    display: grid;
    grid-template-columns: 9.6rem minmax(0, 1fr) minmax(0, 20rem);
    align-items: center;
    gap: 1.6rem;
    width: 100%;
    height: 7.6rem;
    padding: 0 1.6rem;
    border-radius: 0.7rem;
    text-align: left;
    transition: background-color var(--fast) var(--ease);
  }

  .car + .car {
    box-shadow: 0 -1px 0 var(--line);
  }

  .car:hover {
    background: rgba(255, 255, 255, 0.04);
  }

  .car.chosen {
    background: rgba(var(--tone), 0.2);
    box-shadow: inset 0 0 0 1px rgba(var(--tone), 0.62);
  }

  .car strong,
  .car .end > span {
    display: block;
    font-weight: 500;
  }

  .art {
    height: 5rem;
  }

  small {
    display: block;
    color: var(--muted);
    font-size: 1.4rem;
  }

  small :global(.icon) {
    display: inline-block;
    width: 1.4rem;
    height: 1.4rem;
    margin-left: 0.7rem;
    vertical-align: -0.2rem;
  }

  .out {
    color: var(--text);
  }

  .car .end > span:not(.out) {
    color: var(--text-2);
  }

  .wide {
    width: 42rem;
    padding: 0 0 2.2rem;
  }

  .stand {
    flex: none;
    height: 13.4rem;
    padding: 1.6rem 6rem 1rem;
    background: linear-gradient(180deg, rgba(var(--tone), 0.34), rgba(var(--tone), 0.04));
  }

  .wide > .scroll {
    padding: 1.4rem 2.2rem 0;
  }

  .wide .bottom {
    margin-top: 0;
    padding: 1.6rem 2.2rem 0;
  }

  .wide .field {
    justify-content: space-between;
    width: 100%;
    height: 4.8rem;
    text-align: left;
  }

  .pressed:hover {
    box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.2);
  }

  .lock {
    display: grid;
    grid-template-columns: minmax(0, 1fr) auto;
    align-items: center;
    gap: 0.4rem 1rem;
    margin-top: 1.6rem;
  }

  .lock small {
    grid-column: 1 / -1;
    line-height: 1.5;
  }

  .rides {
    margin: 2rem 0 0.4rem;
  }

  .ride {
    display: grid;
    grid-template-columns: 11rem minmax(0, 1fr);
    gap: 1.2rem;
    padding: 0.8rem 0;
    font-size: 1.5rem;
    line-height: 1.5;
  }

  .ride + .ride {
    border-top: 1px solid var(--line);
  }

  .again {
    width: 100%;
    margin-top: 0.8rem;
  }
</style>
