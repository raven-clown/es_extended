<script>
  import CarArt from "./CarArt.svelte";
  import Icon from "./Icon.svelte";
  import Switch from "./Switch.svelte";
  import { app } from "../lib/store.svelte.js";
  import { carActions, carName, carNow, carWho, fill, joined, mayPut, rideText } from "../lib/logic.js";
  import { fade, shuffle } from "../lib/motion.js";

  // The vehicles of one gang and the chosen one next to them. office: seen by the council, which only looks
  let { view, office = false, shown = true } = $props();

  const t = $derived(app.t);
  const gang = $derived(view.gang);
  const id = $derived(view.gang.id);
  const me = $derived(office || app.viewOnly ? null : view.me);
  const history = $derived(app.on("carHistory", gang));

  let data = $state.raw(null);
  let wanted = $state(null);
  // The one on the right with its history. It changes when the history is there, so nothing is empty in between
  let pane = $state.raw(null);
  let asking = $state(false);
  let turn = 0;
  let page = 0;

  const rows = $derived(data?.rows || []);
  const chosen = $derived(rows.some((c) => c.plate === wanted) ? wanted : rows[0]?.plate);
  const car = $derived(rows.find((c) => c.plate === pane?.plate));
  const out = $derived(rows.filter((c) => c.state === "out").length);
  const can = $derived(car && !app.viewOnly ? carActions(app.config, gang, me, car) : {});
  const lock = $derived(car?.given && app.on("carLock", gang) && (car.locked || can.lock));
  const unlock = $derived(app.admin && !app.viewOnly);
  const put = $derived(me && mayPut(app.config, gang, me));

  $effect(() => {
    app.carTurn;
    if (!shown) return;
    const mine = ++turn;
    app.look("cars", id).then((answer) => {
      if (mine === turn && (answer || !data)) data = answer || { rows: [], most: 0, failed: true };
    });
  });

  async function read(plate, before) {
    const mine = ++page;
    const answer = history ? await app.look("rides", id, plate, before) : null;
    if (mine !== page || (before && !answer)) return;
    const old = pane?.plate === plate ? pane : { rows: [], more: false };
    const next = answer || { rows: [], more: false };
    pane = before ? { plate, rows: [...old.rows, ...next.rows], more: next.more } : { plate, ...joined(old, next) };
  }

  $effect(() => {
    app.carTurn;
    if (shown && chosen) read(chosen, null);
  });

  function choose(c) {
    if (c.plate === chosen) return;
    app.sound();
    wanted = c.plate;
  }

  const ask = (kind) => app.ask({ kind, gang, car, members: view.members });

  async function choices() {
    if (asking) return;
    asking = true;
    const answer = await app.look("choices", id);
    asking = false;
    if (answer) app.ask({ kind: "car_put", gang, cars: answer.rows });
  }
</script>

<div class="bar">
  <span class="soft">{data && !data.failed ? fill(t.cars_count, { count: rows.length, most: data.most }) : ""}{out ? fill(t.cars_out, { out }) : ""}</span>
  {#if put}
    <div class="right"><button type="button" class="btn slim" disabled={!data || rows.length >= data.most} onclick={choices}><Icon name="plus" />{t.car_put}</button></div>
  {/if}
</div>
<div class="split">
  {#if !data}
    <div class="scroll later" aria-label={t.loading}>{#each [0, 1, 2, 3] as i (i)}<div class="shape-row"><i></i><b></b><b></b></div>{/each}</div>
    <aside class="pane wide later"></aside>
  {:else}
    <div class="scroll" in:fade>
      {#each rows as c (c.plate)}
        {@const now = carNow(c, t, app.dates)}
        <button type="button" class="car" class:chosen={c.plate === chosen} onclick={() => choose(c)} animate:shuffle in:fade>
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
        <p class="empty">{t.cars_empty}</p>
      {/each}
    </div>
    {#if rows.length > 0}
      <aside class="pane wide">
        {#if car}
          {#key car.plate}
            <div class="leaf" in:fade out:fade>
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
                    <Switch on={!!car.locked} locked={app.busy || (car.locked && !unlock)} label={t.car_locked_on} onchange={(on) => (on ? ask("car_lock") : app.act("car_unlock", id, car.plate))} />
                    <small>{t.car_locked_text}</small>
                  </div>
                {/if}
                {#if history}
                  <div class="label rides">{t.car_history}</div>
                  {#each pane.rows as row (row.id)}
                    {@const ride = rideText(app.config, row, t)}
                    <div class="ride">
                      <span class="muted">{app.dates.stamp(row.at)}</span>
                      <span>{ride.text}{#if row.by}<small>{row.by}</small>{/if}{#if ride.small}<small>{ride.small}</small>{/if}</span>
                    </div>
                  {:else}
                    <p class="muted">{t.history_empty}</p>
                  {/each}
                  {#if pane.more}<button type="button" class="btn slim again" onclick={() => read(car.plate, pane.more)}>{t.more}</button>{/if}
                {/if}
              </div>
              {#if can.back}
                <div class="stack bottom">
                  <button type="button" class="btn" disabled={app.busy} onclick={() => ask("car_back")}>{car.mine ? t.car_back_mine : t.car_back}</button>
                </div>
              {/if}
            </div>
          {/key}
        {/if}
      </aside>
    {/if}
  {/if}
</div>

<style>
  .soft {
    height: 4rem;
    padding-left: 0.6rem;
    color: var(--text-2);
    line-height: 4rem;
  }

  .car,
  .shape-row {
    display: grid;
    grid-template-columns: 9.6rem minmax(0, 1fr) minmax(0, 20rem);
    align-items: center;
    gap: 1.6rem;
    width: 100%;
    height: 7.2rem;
    padding: 0 1.6rem;
    border-radius: 1.4rem;
    text-align: left;
    margin-bottom: 0.5rem;
  }

  .car {
    transition: background-color var(--fast) var(--ease), box-shadow var(--fast) var(--ease);
    background: rgba(255, 255, 255, 0.03);
  }

  .car:hover {
    background: rgba(255, 255, 255, 0.07);
  }

  .car.chosen {
    background: rgba(var(--tone), 0.3);
    box-shadow: inset 0 0 0 0.15rem rgba(var(--tone), 0.95), 0 0 0 0.3rem rgba(150, 170, 200, 0.12);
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

  /* Only when the answer takes long enough to see it */
  .later {
    animation: later 0.15s 0.2s both;
  }

  @keyframes later {
    from {
      opacity: 0;
    }
  }

  .shape-row i,
  .shape-row b {
    height: 1.6rem;
    border-radius: 0.4rem;
    background: rgba(255, 255, 255, 0.05);
  }

  .shape-row i {
    height: 4.4rem;
  }

  .shape-row b {
    width: 60%;
  }

  .shape-row b:last-child {
    justify-self: end;
  }

  .wide {
    position: relative;
    width: 42rem;
    padding: 0;
  }

  .leaf {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    padding-bottom: 2.2rem;
  }

  .stand {
    flex: none;
    height: 13.4rem;
    padding: 1.6rem 6rem 1rem;
    background: radial-gradient(20rem 5rem at 50% 84%, rgba(var(--tone), 0.7), transparent 72%), linear-gradient(180deg, rgba(var(--tone), 0.3), rgba(var(--tone), 0.03));
  }

  .leaf > .scroll {
    padding: 1.4rem 2.2rem 0;
  }

  .leaf .bottom {
    margin-top: 0;
    padding: 1.6rem 2.2rem 0;
  }

  .leaf .field {
    justify-content: space-between;
    width: 100%;
    height: 4.8rem;
    text-align: left;
  }

  .pressed {
    transition: box-shadow var(--fast) var(--ease);
  }

  .pressed:hover {
    box-shadow: inset 0 0 0 0.1rem rgba(255, 255, 255, 0.3);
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

  @media (prefers-reduced-motion: reduce) {
    .later {
      animation-duration: 0s;
    }
  }
</style>
