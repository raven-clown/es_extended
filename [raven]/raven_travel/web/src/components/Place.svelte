<script>
  import Icon from "./Icon.svelte";
  import Scene from "./Scene.svelte";
  import { hms, pictureOf } from "../lib/rules.js";
  import { go, leftOf, money, say, states, t, ui } from "../lib/ui.svelte.js";

  let { card, on, point } = $props();

  let there = $state(false);

  const now = $derived(states.get(card.index));
  const why = $derived(now?.why);
  const seconds = $derived(leftOf(card.index));
  const reason = $derived(why === "closed" && seconds > 0 ? say("opens", hms(seconds)) : why === "wait" && seconds > 0 ? say("again", hms(seconds)) : (now?.text ?? ""));
  const picture = $derived(pictureOf(card.image, ui.images));
  const asked = $derived(ui.asked === card.index);
</script>

<!-- svelte-ignore a11y_no_static_element_interactions -->
<article class="r-card" class:on class:shut={why} onpointerenter={point} onfocusin={point}>
  <div class="picture">
    <Scene name={card.scene} />
    {#if picture}<img src={picture} alt="" class:there onload={() => (there = true)} onerror={() => (there = false)} />{/if}
    <span class="price">{card.price > 0 ? money(card.price) : t("free")}</span>
  </div>
  <h3 class="cut" title={card.label}>{card.label}</h3>
  <p class="cut" title={card.text}>{card.text ?? ""}</p>
  {#if why}
    <div class="why" title={reason}>{#if seconds > 0}<Icon name="clock" size={15} />{:else}<Icon name="lock" size={14} />{/if}<span class="cut">{reason}</span></div>
  {:else}
    <button type="button" class="r-pill" class:asked disabled={!!ui.asked} onclick={() => go(card.index)}>{t("go")}</button>
  {/if}
</article>

<style>
  article {
    display: flex;
    flex-direction: column;
    min-width: 0;
    padding: calc(10 * var(--u));
  }
  .picture {
    position: relative;
    height: calc(108 * var(--u));
    overflow: hidden;
    border-radius: calc(9 * var(--u));
    background: #0b0f18;
  }
  .picture::after {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.13);
    pointer-events: none;
  }
  .picture :global(svg),
  img {
    transition:
      opacity var(--dur) var(--ease),
      transform var(--dur) var(--ease);
  }
  img {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: cover;
    opacity: 0;
  }
  img.there {
    opacity: 1;
  }
  .on .picture :global(svg),
  .on img {
    transform: scale(1.04);
  }
  .shut .picture :global(svg),
  .shut img.there {
    opacity: 0.42;
  }
  .price {
    position: absolute;
    right: calc(7 * var(--u));
    bottom: calc(7 * var(--u));
    padding: 0 calc(9 * var(--u));
    border-radius: 999px;
    background: rgba(5, 7, 12, 0.86);
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    line-height: calc(22 * var(--u));
  }
  h3,
  p {
    margin: 0;
  }
  h3 {
    margin-top: calc(9 * var(--u));
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    line-height: calc(22 * var(--u));
  }
  p {
    height: calc(19 * var(--u));
    margin-bottom: calc(9 * var(--u));
    font-size: calc(12.5 * var(--u));
    line-height: calc(19 * var(--u));
    color: var(--muted);
    transition: color var(--dur) var(--ease);
  }
  .on p {
    color: var(--text-2);
  }
  button,
  .why {
    height: calc(30 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
  }
  button {
    position: relative;
    isolation: isolate;
    color: var(--text-2);
  }
  button::before {
    content: "";
    position: absolute;
    inset: 0;
    z-index: -1;
    border-radius: inherit;
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.3), rgba(var(--accent-rgb), 0.62)), #080b12;
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .on button {
    color: #ffffff;
  }
  .on button::before {
    opacity: 1;
  }
  button:active:not(:disabled) {
    transform: scale(0.98);
  }
  .asked::before {
    opacity: 0.5 !important;
  }
  .why {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(6 * var(--u));
    min-width: 0;
    padding: 0 calc(6 * var(--u));
    font-size: calc(12.5 * var(--u));
    font-weight: 500;
    color: var(--text-2);
  }
</style>
