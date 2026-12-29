<script>
  import { flip } from "svelte/animate";
  import Pick from "./Pick.svelte";
  import { far, groups, span } from "../../lib/desk.js";
  import { desk, op } from "../../lib/desk.svelte.js";
  import { clock, fill, num } from "../../lib/format.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";

  let { board, setup, L } = $props();

  const queue = $derived(setup.dispatch?.queue && setup.pick !== "manual");
  const all = $derived(groups(board));
  const mine = $derived(board.medics.get(board.me.id));
  const inside = $derived(mine?.state === "queue" || mine?.state === "asked");
  const glide = { duration: () => (reduced() ? 0 : 250), easing: glideOut };

  const ago = (medic) => span(desk.now - medic.since, L);
  function under(medic) {
    if (medic.state === "asked") return L.is_asked;
    if (medic.state === "busy") return fill(L.goes_to, { name: medic.goes?.name ?? "" });
    if (medic.state === "out") return queue ? fill(L.break_for, { time: ago(medic) }) : fill(L.free_for, { time: ago(medic) });
    const zone = setup.pick === "zone" && setup.zones?.[medic.zone - 1]?.label;
    return zone || fill(L.free_for, { time: ago(medic) });
  }
  const right = (medic) => (medic.state === "asked" ? fill(L.seconds, { n: Math.max(0, medic.till - desk.now) }) : far(medic.meters, L));

  const parts = $derived([
    { name: "queue", label: L.queue, list: all.queue, shown: queue },
    { name: "busy", label: L.busy, list: all.busy, shown: true },
    { name: "out", label: queue ? L.outside : L.on_duty, list: all.out, shown: true },
  ]);
</script>

<section>
  {#if queue}
    <button type="button" class="auto" role="switch" aria-checked={board.info.auto} disabled={!board.me.leads} onclick={() => op("auto", !board.info.auto)}><span>{L.auto}</span><i class:on={board.info.auto}></i></button>
  {/if}
  <div class="people" use:more>
    {#each parts as part (part.name)}
      {#if part.shown && (part.list.length || part.name === "queue")}
        <h4>{part.label}</h4>
        {#each part.list as medic, i (medic.id)}
          <div class="one {part.name}" class:me={medic.me} animate:flip={glide} in:dissolve>
            <span class="sign">{#if part.name === "queue"}{i + 1}{:else if part.name === "busy"}<svg viewBox="-9 -11 18 20"><path d="M0 -10L8 8L0 4L-8 8Z" /></svg>{/if}</span>
            <span class="who"><b>{medic.me ? L.you : medic.name}</b><small>{under(medic)}</small></span>
            <span class="far">{right(medic)}</span>
          </div>
        {/each}
        {#if !part.list.length}<p in:dissolve>{L.queue_empty}</p>{/if}
      {/if}
    {/each}
  </div>
  <footer>
    <div><span>{L.cases_today}</span><b>{num(board.info.today)}</b></div>
    <div><span>{L.average}</span><b>{board.info.average === false ? "-" : clock(board.info.average)}</b></div>
    {#if queue}
      {#if setup.pick === "zone" && setup.zones?.length}
        <Pick up title={L.own_zone} value={mine?.zone ?? 0} items={[{ value: 0, label: L.every_zone }, ...setup.zones.map((zone, i) => ({ value: i + 1, label: zone.label }))]} onpick={(place) => op("zone", place)} />
      {/if}
      <button type="button" class="act" class:go={!inside && mine?.state === "out"} disabled={!mine || mine.state === "busy"} onclick={() => op(inside ? "leave" : "enter")}>{inside ? L.queue_leave : L.queue_enter}</button>
    {/if}
  </footer>
</section>

<style>
  section {
    position: absolute;
    right: calc(18 * var(--u));
    top: calc(18 * var(--u));
    bottom: calc(20 * var(--u));
    width: calc(310 * var(--u));
    display: flex;
    flex-direction: column;
    font-size: calc(14.5 * var(--u));
  }
  .auto {
    flex: none;
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(42 * var(--u));
    margin-bottom: calc(6 * var(--u));
    padding: 0 calc(4 * var(--u));
    border: 0;
    border-radius: 999px;
    background: none;
    color: var(--text);
    font: 600 calc(15 * var(--u)) / 1.6 var(--font-head);
    cursor: pointer;
  }
  .auto:disabled {
    cursor: default;
  }
  .auto i {
    position: relative;
    width: calc(44 * var(--u));
    height: calc(24 * var(--u));
    border-radius: calc(12 * var(--u));
    background: rgba(255, 255, 255, 0.14);
    transition: background-color 250ms var(--ease);
  }
  .auto i::after {
    content: "";
    position: absolute;
    left: calc(3 * var(--u));
    top: calc(3 * var(--u));
    width: calc(18 * var(--u));
    height: calc(18 * var(--u));
    border-radius: 50%;
    background: #fff;
    transition: transform 250ms var(--ease);
  }
  .auto i.on {
    background: var(--accent);
  }
  .auto i.on::after {
    transform: translateX(calc(20 * var(--u)));
  }
  .auto:disabled i {
    opacity: 0.6;
  }
  .people {
    position: relative;
    flex: 1;
    min-height: 0;
    overflow-y: auto;
  }
  h4 {
    margin: calc(12 * var(--u)) calc(4 * var(--u)) calc(6 * var(--u));
    font: 500 calc(13.5 * var(--u)) / 1.6 var(--font-body);
    color: var(--muted);
  }
  p {
    margin: 0 calc(4 * var(--u));
    line-height: calc(34 * var(--u));
    color: var(--faint);
  }
  .one {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    height: calc(56 * var(--u));
    margin-bottom: calc(5 * var(--u));
    padding: 0 calc(14 * var(--u));
    border-radius: calc(14 * var(--u));
    background: linear-gradient(180deg, rgba(30, 36, 50, 0.94), rgba(12, 15, 23, 0.94));
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .one.me.queue {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent-line);
  }
  .one.out {
    background: rgba(12, 15, 23, 0.66);
    color: var(--text-2);
  }
  .sign {
    flex: none;
    width: calc(16 * var(--u));
    font: 600 calc(17 * var(--u)) / 1 var(--font-head);
    text-align: center;
  }
  .sign svg {
    display: block;
    width: 100%;
    fill: var(--medic);
  }
  .out .sign {
    display: none;
  }
  .who {
    flex: 1;
    min-width: 0;
  }
  .who b,
  .who small {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .who b {
    font: 600 calc(15 * var(--u)) / 1.5 var(--font-head);
  }
  .who small {
    font-size: calc(13 * var(--u));
    line-height: 1.4;
    color: var(--muted);
  }
  .far {
    flex: none;
    color: var(--text-2);
  }
  footer {
    flex: none;
    display: grid;
    gap: calc(8 * var(--u));
    padding-top: calc(12 * var(--u));
  }
  footer > div {
    display: flex;
    justify-content: space-between;
    padding: 0 calc(4 * var(--u));
    color: var(--text-2);
  }
  footer b {
    color: var(--text);
    font-family: var(--font-head);
  }
</style>
