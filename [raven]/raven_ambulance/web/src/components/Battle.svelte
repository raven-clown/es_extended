<script>
  import Cards from "./Cards.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { distance, fill, num } from "../lib/format.js";
  import { dissolve } from "../lib/motion.js";

  let { view, config, team, watched, hold, list } = $props();

  const L = $derived(config.locale);
  const about = $derived([view.weapon, view.health ? fill(L.left_health, { n: num(view.health) }) : null].filter(Boolean));
  const near = $derived(team && team.meters !== false && team.meters !== undefined ? distance(team.meters, L) : null);
</script>

<div class="shade"></div>

<div class="facts">
  <section>
    {#if view.killer}
      <span class="label">{L.killed_by}</span>
      <b class="name">{view.killer}</b>
      {#if about.length}
        <span class="about">{#each about as fact, i (i)}<span>{fact}</span>{/each}</span>
      {/if}
    {/if}
  </section>

  <section class="middle">
    {#if view.watch}
      <span class="label">{L.watching}</span>
      <div class="watch">
        <kbd>{view.keys.back}</kbd>
        <span class="who">
          {#key watched}<b in:dissolve={{ duration: 180 }} out:dissolve={{ duration: 120 }}>{watched || L.own}</b>{/key}
        </span>
        <kbd>{view.keys.next}</kbd>
      </div>
    {/if}
  </section>

  <section class="right">
    {#if near}
      <span class="label">{L.nearest}</span>
      <b class="name">{near[0]}<SubtleNumber value={team.meters} format={() => near[1]} />{near[2]}</b>
      <span class="about">{team.name || ""}</span>
    {:else if team && team.alive === 0}
      <span class="label">{L.alone}</span>
    {/if}
  </section>
</div>

<Cards {list} keys={view.keys} {hold} columns={3} />

<style>
  .shade {
    position: absolute;
    inset: 0;
    background: radial-gradient(90% 90% at 50% 35%, transparent 50%, rgba(4, 6, 11, 0.6)),
      linear-gradient(0deg, #04070c 4%, rgba(4, 7, 12, 0.9) 26%, transparent 48%);
  }

  .facts {
    position: absolute;
    left: var(--edge);
    right: var(--edge);
    bottom: calc(222 * var(--u));
    display: grid;
    grid-template-columns: minmax(0, 1fr) minmax(0, 1fr) minmax(0, 1fr);
    align-items: end;
    gap: calc(40 * var(--u));
  }

  section {
    min-width: 0;
  }

  .middle {
    text-align: center;
  }

  .right {
    text-align: right;
  }

  .label,
  .about {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-size: calc(19 * var(--u));
    line-height: 1.6;
    color: var(--text-2);
  }

  .about span + span {
    margin-left: calc(18 * var(--u));
  }

  .name {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(48 * var(--u)) / 1.35 var(--font-head);
  }

  .watch {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(24 * var(--u));
  }

  .who {
    display: grid;
    min-width: calc(150 * var(--u));
    max-width: calc(380 * var(--u));
  }

  .who b {
    grid-area: 1 / 1;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(34 * var(--u)) / 1.5 var(--font-head);
  }

  kbd {
    flex: none;
    display: grid;
    place-items: center;
    min-width: calc(34 * var(--u));
    height: calc(34 * var(--u));
    padding: 0 calc(8 * var(--u));
    border-radius: calc(6 * var(--u));
    background: #0c0f16;
    box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.17), inset 0 calc(-3 * var(--u)) 0 rgba(255, 255, 255, 0.07);
    font: 600 calc(16 * var(--u)) var(--font-head);
  }
</style>
