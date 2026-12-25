<script>
  import { flip } from "svelte/animate";
  import { dissolve, glide, rise } from "../lib/motion.js";

  let { list, keys, hold, columns = 4, centre = false } = $props();
</script>

<div class="row" class:centre class:many={list.length > 4} style:--columns={Math.max(columns, list.length)}>
  {#each list as card (card.key)}
    <div class="card" class:main={card.main} class:waits={card.wait > 0} animate:flip={glide()} in:rise={{ delay: 90 }} out:dissolve={{ duration: 120 }}>
      <kbd>{keys[card.key]}</kbd>
      <div class="text">
        <b>{card.title}</b>
        <small>{card.note ?? ""}</small>
      </div>
      <i class="bar" class:on={hold.key === card.key && hold.ms > 0} class:danger={card.danger} style:--hold="{hold.key === card.key && hold.ms > 0 ? hold.ms : 150}ms"></i>
    </div>
  {/each}
</div>

<style>
  .row {
    --gap: calc(14 * var(--u));
    position: absolute;
    left: var(--edge);
    right: var(--edge);
    bottom: calc(52 * var(--u));
    display: flex;
    gap: var(--gap);
  }

  .row.centre {
    justify-content: center;
  }

  .card {
    position: relative;
    flex: 0 0 calc((100% - (var(--columns) - 1) * var(--gap)) / var(--columns));
    min-width: 0;
    height: calc(132 * var(--u));
    padding: 0 calc(26 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(20 * var(--u));
    border-radius: calc(12 * var(--u));
    background: var(--card);
    box-shadow: inset 0 0 0 1px var(--card-ring);
    overflow: hidden;
  }

  .card.main::before {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    background: radial-gradient(75% 130% at 50% 135%, rgba(var(--accent-rgb), 0.6), rgba(var(--accent-rgb), 0.08) 78%), linear-gradient(180deg, #24405a, #16283b);
    box-shadow: inset 0 0 0 1.5px rgba(var(--accent-rgb), 0.6);
    transition: opacity var(--dur) var(--ease);
  }

  .card.main.waits::before {
    opacity: 0.4;
  }

  kbd {
    position: relative;
    flex: none;
    display: grid;
    place-items: center;
    min-width: calc(52 * var(--u));
    height: calc(52 * var(--u));
    padding: 0 calc(10 * var(--u));
    border-radius: calc(9 * var(--u));
    background: #0c0f16;
    box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.17), inset 0 calc(-3 * var(--u)) 0 rgba(255, 255, 255, 0.07);
    font: 600 calc(24 * var(--u)) var(--font-head);
    transition: opacity var(--dur) var(--ease);
  }

  .text {
    position: relative;
    min-width: 0;
    transition: opacity var(--dur) var(--ease);
  }

  .waits kbd,
  .waits .text {
    opacity: 0.62;
  }

  b,
  small {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }

  b {
    font: 600 calc(22 * var(--u)) / 1.45 var(--font-head);
  }

  small {
    font-size: calc(17 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }

  .many .card {
    padding: 0 calc(18 * var(--u));
    gap: calc(14 * var(--u));
  }

  .bar {
    position: absolute;
    left: 0;
    bottom: 0;
    width: 100%;
    height: calc(5 * var(--u));
    background: var(--accent);
    transform: scaleX(0);
    transform-origin: left;
    transition: transform var(--hold) linear;
  }

  .bar.danger {
    background: var(--red);
  }

  .bar.on {
    transform: scaleX(1);
  }
</style>
