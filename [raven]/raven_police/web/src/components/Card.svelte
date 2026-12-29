<script>
  import { birth, fill, legible, letters } from "../lib/format.js";
  import { dissolve, rise } from "../lib/motion.js";

  let { config, card } = $props();

  const L = $derived(config.locale);
  const groups = $derived(card.groups ?? []);
  const tone = $derived(legible(groups[0]?.color) ?? "var(--accent)");
  const body = $derived([L[card.sex] ?? card.sex, card.height ? fill(L.cm, { n: Math.round(card.height) }) : ""].filter(Boolean).join(", "));
  let photo = $state(false);
  let logo = $state(true);
</script>

<div class="hud card" in:rise out:dissolve={{ duration: 150 }}>
  {#if groups.length}
    <span class="tint" style="color:{tone}"></span>
    {#if card.logo && logo}<img class="mark" src={card.logo} alt="" onerror={() => (logo = false)} />{:else}<span class="mark tag" style="color:{tone}">{groups[0].tag}</span>{/if}
  {/if}
  <div class="face">
    {letters(card.name)}
    {#if config.card.photo && card.photo}<img class:here={photo} src={card.photo} alt="" onload={() => (photo = true)} />{/if}
  </div>
  <div class="who">
    <h1>{card.name}</h1>
    {#each groups as group, i (i)}<p class="group"><b style="color:{legible(group.color) ?? 'var(--accent)'}">{group.tag}</b><span>{group.name}</span></p>{/each}
    <dl>
      {#if card.birth}<div><dt>{L.born}</dt><dd>{birth(card.birth, L)}</dd></div>{/if}
      {#if body}<div><dt>{L.body}</dt><dd>{body}</dd></div>{/if}
      {#if card.job}<div><dt>{L.job}</dt><dd>{card.job}</dd></div>{/if}
    </dl>
  </div>
</div>

<style>
  .card {
    position: relative;
    display: grid;
    grid-template-columns: calc(140 * var(--u)) minmax(0, 1fr);
    gap: calc(24 * var(--u));
    width: calc(560 * var(--u));
    padding: calc(24 * var(--u));
    overflow: hidden;
    border-radius: calc(20 * var(--u));
  }
  .face,
  .who {
    position: relative;
  }
  .face {
    display: grid;
    place-items: center;
    width: calc(140 * var(--u));
    height: calc(176 * var(--u));
    overflow: hidden;
    border-radius: calc(14 * var(--u));
    background: radial-gradient(circle at 50% 0, #1b202c, #05070c 75%);
    font: 600 calc(40 * var(--u)) / 1 var(--font-head);
    color: var(--text);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .face img {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: cover;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .face .here {
    opacity: 1;
  }
  h1 {
    margin: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(25 * var(--u)) / 1.35 var(--font-head);
  }
  .group {
    display: flex;
    align-items: baseline;
    gap: calc(10 * var(--u));
    margin: 0;
    font-size: calc(15.5 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }
  .group b {
    flex: none;
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
  }
  .group span {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  dl {
    margin: calc(8 * var(--u)) 0 0;
  }
  dl div {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    gap: calc(20 * var(--u));
    box-shadow: inset 0 1px 0 var(--line-strong);
    font-size: calc(15 * var(--u));
    line-height: calc(36 * var(--u));
  }
  dt {
    flex: none;
    color: var(--text-2);
  }
  dd {
    margin: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(15.5 * var(--u)) / calc(36 * var(--u)) var(--font-head);
  }
  .tint {
    position: absolute;
    inset: 0;
    background: radial-gradient(90% 130% at 100% 0, currentColor, transparent 70%);
    opacity: 0.09;
  }
  .mark {
    position: absolute;
    right: calc(-26 * var(--u));
    top: calc(-38 * var(--u));
    width: calc(300 * var(--u));
    height: calc(300 * var(--u));
    object-fit: contain;
    transform: rotate(-14deg);
    opacity: 0.11;
    -webkit-mask-image: linear-gradient(255deg, #000 35%, transparent 92%);
    mask-image: linear-gradient(255deg, #000 35%, transparent 92%);
  }
  .tag {
    display: grid;
    place-items: center;
    font: 600 calc(138 * var(--u)) / 1 var(--font-head);
    white-space: nowrap;
    opacity: 0.08;
  }
</style>
