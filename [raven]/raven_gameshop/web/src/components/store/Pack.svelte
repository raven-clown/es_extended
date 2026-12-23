<script>
  import Art from "../Art.svelte";
  import Pile from "./Pile.svelte";
  import { baht, shop, w } from "../../lib/shop.svelte.js";
  import { ui } from "../../lib/state.svelte.js";
  import { fill, num, span } from "../../lib/format.js";
  import { amountOf } from "../../lib/rules.js";

  let { pack, level = 1, on = false, art = 122, onpick } = $props();

  const over = $derived(pack.left === 0);
  const note = $derived(
    over ? (pack.seconds ? fill(w("again"), span(pack.seconds, ui.locale)) : w("bought")) : pack.seconds ? fill(ui.locale.ends, span(pack.seconds, ui.locale)) : pack.left != null ? fill(w("left"), pack.left) : "",
  );
</script>

<button type="button" class="pack" class:on class:over disabled={over} aria-pressed={on} style={pack.color ? `--accent:${pack.color}` : ""} onclick={() => onpick(pack)}>
  <span class="art">
    {#if pack.image}
      <img src={pack.image} alt="" />
    {:else}
      {#if pack.points > 0}<Pile {level} size={art} color={pack.color} />{/if}
      {#each pack.gives.slice(0, 2) as thing (thing.id)}
        <span class="with"><Art prize={thing} size={pack.points > 0 ? art * 0.46 : art * 0.62} tone="var(--accent)" />{#if amountOf(thing)}<em>{amountOf(thing)}</em>{/if}</span>
      {/each}
    {/if}
  </span>
  <span class="body">
    <b>{pack.label}</b>
    <span class="points">
      {#if pack.points > 0}{num(pack.points)}{/if}
      {#if pack.bonus > 0}<i>+{num(pack.bonus)} {w("bonus")}</i>{/if}
    </span>
    <span class="foot"><strong>{baht(pack.price)}</strong>{#if pack.was}<s>{baht(pack.was)}</s>{/if}{#if note}<small class:soon={!over && pack.seconds}>{note}</small>{/if}</span>
  </span>
  {#if pack.tag && !over}<span class="flag">{pack.tag}</span>{/if}
</button>

<style>
  .pack {
    position: relative;
    display: flex;
    flex-direction: column;
    min-width: 0;
    padding: 0;
    overflow: hidden;
    border: 0;
    border-radius: calc(12 * var(--u));
    background: linear-gradient(180deg, rgba(30, 36, 52, 0.86), rgba(15, 18, 28, 0.92));
    color: var(--text);
    font: inherit;
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur) var(--ease);
  }
  .pack::after {
    content: "";
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    height: calc(3 * var(--u));
    background: var(--accent);
    transform: scaleX(0);
    transform-origin: left;
    transition: transform var(--dur) var(--ease);
  }
  .on::after {
    transform: scaleX(1);
  }
  .art {
    position: relative;
    display: flex;
    flex: 1;
    align-items: flex-end;
    justify-content: center;
    gap: calc(4 * var(--u));
    min-height: 0;
    padding: calc(16 * var(--u)) calc(10 * var(--u)) calc(4 * var(--u));
    background: radial-gradient(70% 80% at 50% 100%, var(--accent), transparent);
    background-size: 100% 100%;
  }
  .art::before {
    content: "";
    position: absolute;
    inset: 0;
    background: rgba(17, 21, 32, 0.8);
    transition: opacity var(--dur) var(--ease);
  }
  .pack:hover .art::before {
    opacity: 0.86;
  }
  .on .art::before,
  .on:hover .art::before {
    opacity: 0.66;
  }
  .art > :global(*) {
    position: relative;
    flex-shrink: 0;
  }
  img {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .with {
    display: grid;
    justify-items: center;
    padding-bottom: calc(8 * var(--u));
  }
  .with em {
    margin-top: calc(-14 * var(--u));
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-style: normal;
    font-weight: 600;
    text-shadow: 0 0 calc(4 * var(--u)) #05070c, 0 0 calc(8 * var(--u)) #05070c;
  }
  .body {
    display: flex;
    flex-direction: column;
    padding: calc(12 * var(--u)) calc(16 * var(--u)) calc(15 * var(--u));
    line-height: 1.35;
  }
  b {
    overflow: hidden;
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .points {
    min-height: calc(22 * var(--u));
    font-size: calc(15 * var(--u));
    color: var(--text-2);
  }
  i {
    font-style: normal;
    color: var(--accent);
  }
  .foot {
    display: flex;
    align-items: baseline;
    gap: calc(8 * var(--u));
    margin-top: calc(6 * var(--u));
    white-space: nowrap;
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(22 * var(--u));
    font-weight: 600;
  }
  s {
    font-size: calc(15 * var(--u));
    color: var(--muted);
  }
  small {
    margin-left: auto;
    font-size: calc(13 * var(--u));
    color: var(--text-2);
  }
  .soon {
    color: var(--warn);
  }
  .over {
    cursor: default;
  }
  .over .art,
  .over b,
  .over strong,
  .over .points {
    opacity: 0.4;
  }
  .flag {
    position: absolute;
    left: 0;
    top: calc(12 * var(--u));
    padding: calc(2 * var(--u)) calc(11 * var(--u)) calc(2 * var(--u)) calc(16 * var(--u));
    border-radius: 0 calc(6 * var(--u)) calc(6 * var(--u)) 0;
    background: var(--accent);
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: #04121d;
  }
</style>
