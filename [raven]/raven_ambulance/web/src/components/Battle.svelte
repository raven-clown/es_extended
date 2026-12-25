<script>
  import Facts from "./Facts.svelte";
  import { clock, num, parts } from "../lib/format.js";
  import { lives } from "../lib/view.js";
  import { dissolve } from "../lib/motion.js";

  let { view, gone, config, team, watched } = $props();

  const L = $derived(config.locale);
  const people = $derived(parts(L.people, num(team?.alive ?? 0)).join(""));
</script>

<div class="row">
  <div class="grow">
    {#if view.killer}
      <small>{L.killed_by}</small>
      <span class="name">{view.killer}</span>
      <small class="how">
        {#if view.weapon}<span class="weapon">{view.weapon}</span>{/if}
        {#if view.health}<span class="hp"><i style:transform="scaleX({Math.min(1, view.health / 100)})"></i></span>{num(view.health)}{/if}
      </small>
    {:else}
      <span class="name">{view.mode.label}</span>
      <small>{lives(view.mode, L) ?? ""}</small>
    {/if}
  </div>
  {#if view.watch}
    <span class="cut"></span>
    <div class="end">
      <div class="top">
        {#if view.mode.team}
          <small>{L.team} <b class="later" class:here={team}>{people}</b></small>
        {:else}
          <small>{L.watching}</small>
        {/if}
        {#if view.mode.ends !== undefined}<small><b>{clock(Math.max(0, Math.ceil(view.mode.ends - gone)))}</b></small>{/if}
      </div>
      <div class="watch">
        <kbd>{view.keys.back}</kbd>
        <span class="who">
          {#key watched}<b in:dissolve={{ duration: 180 }} out:dissolve={{ duration: 120 }}>{watched || L.own}</b>{/key}
        </span>
        <kbd>{view.keys.next}</kbd>
      </div>
    </div>
  {:else}
    <Facts {L} mode={view.mode} {gone} {team} />
  {/if}
</div>

<style>
  .row {
    gap: calc(16 * var(--u));
  }

  .how {
    display: flex;
    align-items: center;
  }

  .weapon {
    min-width: 0;
    margin-right: calc(8 * var(--u));
    overflow: hidden;
    text-overflow: ellipsis;
  }

  .hp {
    flex: none;
    width: calc(74 * var(--u));
    height: calc(5 * var(--u));
    margin-right: calc(8 * var(--u));
    border-radius: calc(3 * var(--u));
    background: rgba(255, 255, 255, 0.12);
    overflow: hidden;
  }

  .hp i {
    display: block;
    height: 100%;
    border-radius: inherit;
    background: #f0924a;
    transform-origin: left;
  }

  .top {
    display: flex;
    justify-content: space-between;
    gap: calc(10 * var(--u));
  }

  .top b {
    font-weight: 500;
    color: var(--text);
  }

  .top .later {
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }

  .top .here {
    opacity: 1;
  }

  .watch {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    margin-top: calc(5 * var(--u));
  }

  .who {
    display: grid;
    width: calc(130 * var(--u));
    text-align: center;
  }

  .who b {
    grid-area: 1 / 1;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(18 * var(--u)) / 1.4 var(--font-head);
  }
</style>
