<script>
  import { onMount } from "svelte";
  import CarArt from "./CarArt.svelte";
  import Icon from "./Icon.svelte";
  import ItemArt from "./ItemArt.svelte";
  import Search from "./Search.svelte";
  import Tabs from "./Tabs.svelte";
  import { app } from "../lib/store.svelte.js";
  import { VEHICLE, goodKey, goodName, kindsOf, pickList } from "../lib/logic.js";
  import { fade } from "../lib/motion.js";

  // Everything there is on this server, with its picture and name. rows are the picked ones, room how many there can be, off while nothing can be
  // picked
  let { title, rows, limits, room, off = false, onpick } = $props();

  const STEP = 48;
  const t = $derived(app.t);
  const all = $derived(app.goods || []);
  const kinds = $derived(kindsOf(all, limits));
  let chosen = $state(0);
  const kind = $derived(kinds.includes(chosen) ? chosen : kinds[0]);
  let query = $state("");
  let most = $state(STEP);
  const list = $derived(pickList(all, kind, query, t.date_locale));
  const picked = $derived(new Set(rows.map(goodKey)));
  const full = $derived(off || rows.length >= room);

  onMount(() => app.readGoods());

  let box = $state(null);
  $effect(() => {
    query;
    most = STEP;
    if (box) box.scrollTop = 0;
  });

  // A server can have thousands of items, so the rest comes when it is scrolled to
  function more() {
    if (box && box.scrollTop + box.clientHeight * 2 > box.scrollHeight && most < list.length) most += STEP;
  }

  function go(id) {
    app.sound();
    chosen = id;
    most = STEP;
  }
</script>

<div class="picker">
  <div class="ask">
    <div class="what cut">{title}</div>
    <Search bind:value={query} hint={t.rank_find} />
  </div>
  <Tabs items={kinds.map((id) => ({ id, label: t[`rank_kind_${id}`] }))} value={kind} onchange={go} wide />
  <div class="stack">
    {#key kind}
      <div class="scroll" bind:this={box} onscroll={more} transition:fade>
        <div class="grid">
          {#if !app.goods}
            {#each { length: 12 } as _, i (i)}<span class="tile wait"></span>{/each}
          {/if}
          {#each list.slice(0, most) as good (goodKey(good))}
            {@const on = picked.has(goodKey(good))}
            <button type="button" class="tile" class:on aria-pressed={on} disabled={off || (full && !on)} onclick={() => (app.sound(), onpick(good))}>
              <span class="art">{#if good.kind === VEHICLE}<CarArt car={good} />{:else}<ItemArt item={good.name} kind={good.kind} bare />{/if}</span>
              <span class="name">{goodName(good)}</span>
              {#if good.hint}<span class="hint cut">{good.hint}</span>{/if}
              <span class="mark"><Icon name="done" /></span>
            </button>
          {/each}
        </div>
        {#if app.goods && list.length === 0}<p class="empty">{t.rank_find_none}</p>{/if}
      </div>
    {/key}
  </div>
</div>

<style>
  .picker {
    display: flex;
    flex-direction: column;
    gap: 1.2rem;
    min-height: 0;
    padding: 1.6rem;
    border-radius: 0.8rem;
    background: rgba(0, 0, 0, 0.22);
    box-shadow: inset 0 1px 0 rgba(0, 0, 0, 0.3), inset 0 0 0 1px var(--line);
  }

  .ask {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 1.6rem;
  }

  .what {
    font: 600 1.75rem var(--font-ui);
  }

  .stack {
    position: relative;
    flex: 1;
    min-height: 0;
  }

  .scroll {
    position: absolute;
    inset: 0;
  }

  .grid {
    display: grid;
    grid-template-columns: repeat(4, minmax(0, 1fr));
    gap: 0.9rem;
  }

  .tile {
    position: relative;
    display: flex;
    flex-direction: column;
    align-items: center;
    height: 13.6rem;
    padding: 1.1rem 0.9rem 0.8rem;
    border-radius: 0.7rem;
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.07), rgba(255, 255, 255, 0.025));
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.06);
    text-align: center;
    transition: opacity var(--fast) var(--ease), background-color var(--fast) var(--ease);
  }

  .tile:hover:not(:disabled) {
    background-color: rgba(255, 255, 255, 0.05);
  }

  .tile:disabled {
    opacity: 0.4;
  }

  .tile::after {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    background: rgba(var(--accent-rgb), 0.12);
    box-shadow: inset 0 0 0 1.5px var(--accent);
    opacity: 0;
    transition: opacity var(--fast) var(--ease);
    pointer-events: none;
  }

  .on::after {
    opacity: 1;
  }

  .wait {
    opacity: 0.5;
  }

  .art {
    display: grid;
    place-items: center;
    flex: none;
    width: 100%;
    height: 6rem;
    margin-bottom: 0.7rem;
    --art: 6rem;
  }

  .art :global(.car-art) {
    width: 11rem;
    height: 5.4rem;
  }

  .name {
    display: -webkit-box;
    overflow: hidden;
    -webkit-box-orient: vertical;
    -webkit-line-clamp: 2;
    font-size: 1.5rem;
    line-height: 1.35;
    overflow-wrap: anywhere;
  }

  .hint {
    max-width: 100%;
    color: var(--muted);
    font-size: 1.3rem;
    line-height: 1.3;
  }

  .mark {
    position: absolute;
    top: 0.8rem;
    right: 0.8rem;
    display: grid;
    place-items: center;
    width: 2.2rem;
    height: 2.2rem;
    border-radius: 50%;
    background: var(--accent);
    color: var(--on-accent);
    opacity: 0;
    transform: scale(0.8);
    transition: opacity var(--fast) var(--ease), transform var(--slow) var(--ease);
  }

  .mark :global(.icon) {
    width: 1.5rem;
    height: 1.5rem;
    stroke-width: 2.6;
  }

  .on .mark {
    opacity: 1;
    transform: none;
  }
</style>
