<script>
  import Badge from "../Badge.svelte";
  import Empty from "./Empty.svelte";
  import PersonArms from "./PersonArms.svelte";
  import PersonLook from "./PersonLook.svelte";
  import PersonPast from "./PersonPast.svelte";
  import Segmented from "../Segmented.svelte";
  import { book, person } from "../../lib/books.svelte.js";
  import { dissolve } from "../../lib/motion.js";
  import { nobody } from "../../lib/stats.js";
  import { fill, num } from "../../lib/text.js";

  let { L, back = true, onback, onperson, onmatch } = $props();

  const LENSES = { overview: PersonLook, weapons: PersonArms, matches: PersonPast };
  const data = $derived(book.person);
  // What was known when the name was clicked, until everything else is there
  const name = $derived(data?.name || book.who.name || "");
  const gang = $derived((data ? data.gang : book.who.gang) || null);
  const [matches, wins, losses] = $derived(data?.sum ?? [0, 0, 0]);
  const text = $derived(data && [gang?.name ?? L.no_gang, data.place && fill(L.place_of, num(data.place[0]), num(data.place[1])), `${fill(L.of_matches, num(matches))} ${fill(L.won_lost, num(wins), num(losses))}`].filter(Boolean).join(", "));
</script>

<div class="person">
  <header>
    {#if back}<button type="button" class="act" onclick={onback}>{L.back}</button>{/if}
    <Badge side={gang ?? nobody(L)} size={82} />
    <div class="who"><h2>{name}</h2>{#key text}<p in:dissolve={{ duration: 200 }}>{text ?? " "}</p>{/key}</div>
    <Segmented accent items={Object.keys(LENSES).map((lens) => ({ name: lens, label: L[`lens_${lens}`] }))} value={book.lens} onchange={(lens) => (book.lens = lens)} />
  </header>
  <div class="lenses">
    {#if data}
      {#each Object.entries(LENSES) as [lens, Lens] (lens)}
        <div class="lens" class:on={book.lens === lens} inert={book.lens !== lens} in:dissolve={{ duration: 200 }}><Lens {data} {name} {L} {onperson} {onmatch} /></div>
      {/each}
    {:else}
      <Empty waits={!book.failed.person} failed={book.failed.person} rows={8} height={72} {L} onagain={() => person(book.who)} />
    {/if}
  </div>
</div>

<style>
  .person {
    position: absolute;
    inset: calc(14 * var(--u)) calc(22 * var(--u)) calc(16 * var(--u));
    display: flex;
    flex-direction: column;
  }
  header {
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(24 * var(--u));
    height: calc(100 * var(--u));
  }
  .who {
    flex: 1;
    min-width: 0;
  }
  h2 {
    margin: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(31 * var(--u)) / 1.35 var(--font-head);
  }
  p {
    margin: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 400 calc(16.5 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .lenses {
    position: relative;
    flex: 1;
    min-height: 0;
    border-top: 1px solid var(--line-strong);
  }
  .lens {
    position: absolute;
    inset: 0;
    opacity: 0;
    visibility: hidden;
    transition: opacity 150ms var(--ease), visibility 0s 150ms;
  }
  .lens.on {
    opacity: 1;
    visibility: visible;
    transition: opacity 250ms var(--ease);
  }
</style>
