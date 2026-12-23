<script>
  import Icon from "../Icon.svelte";
  import Boxart from "./Boxart.svelte";
  import Pile from "./Pile.svelte";
  import { lead, promotions, setOf, shop, visit, w } from "../../lib/shop.svelte.js";
  import { ui } from "../../lib/state.svelte.js";
  import { fill, span } from "../../lib/format.js";
  import { dissolve, reduced } from "../../lib/motion.js";

  const TURN_MS = 8000;
  let at = $state(0);
  let held = $state(false);

  const slides = $derived.by(() => {
    const out = promotions().map((promo) => ({ key: promo.name, ...promo, to: lead(promo.go) }));
    if (out.length > 0) return out;
    const set = setOf(shop.store.featured[0]) ?? shop.store.sets[0];
    return set ? [{ key: set.name, label: set.label, description: set.description, color: set.color, seconds: null, to: { run: () => visit(set), label: w("look"), set } }] : [];
  });
  const now = $derived(slides[at % Math.max(1, slides.length)]);

  $effect(() => {
    if (slides.length < 2 || held || reduced()) return;
    void at;
    const id = setTimeout(() => (at = (at + 1) % slides.length), TURN_MS);
    return () => clearTimeout(id);
  });
</script>

{#if now}
  <div class="banner" role="group" onpointerenter={() => (held = true)} onpointerleave={() => (held = false)}>
    {#key now.key}
      <div class="slide" in:dissolve style={now.color ? `--accent:${now.color}` : ""}>
        {#if now.image}<img src={now.image} alt="" />{:else}
          <span class="beam"></span>
          <span class="art">{#if now.to?.set}<Boxart set={now.to.set} size={300} />{:else}<Pile level={5} size={430} color={now.color} />{/if}</span>
        {/if}
        <div class="words">
          <h1>{now.label}</h1>
          {#if now.description}<p>{now.description}</p>{/if}
          {#if now.seconds}<span class="clock"><Icon name="clock" size={18} />{fill(ui.locale.ends, span(now.seconds, ui.locale))}</span>{/if}
          {#if now.to}<button type="button" class="lead" onclick={now.to.run}>{now.to.label}</button>{/if}
        </div>
      </div>
    {/key}
    {#if slides.length > 1}
      <div class="dots">
        {#each slides as slide, i (slide.key)}<button type="button" class:on={i === at % slides.length} aria-label={slide.label} onclick={() => (at = i)}></button>{/each}
      </div>
    {/if}
  </div>
{/if}

<style>
  .banner {
    position: relative;
    min-height: 0;
    overflow: hidden;
    border-radius: calc(16 * var(--u));
    background: linear-gradient(100deg, #0c1019, #141a29);
  }
  .slide {
    position: absolute;
    inset: 0;
  }
  img {
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .beam {
    position: absolute;
    inset: 0;
    background: radial-gradient(46% 92% at 76% 62%, var(--accent), transparent);
    opacity: 0.5;
  }
  .art {
    position: absolute;
    right: calc(50 * var(--u));
    top: 50%;
    transform: translateY(-50%);
  }
  .words {
    position: absolute;
    left: calc(46 * var(--u));
    bottom: calc(46 * var(--u));
    max-width: 50%;
    display: flex;
    flex-direction: column;
    align-items: flex-start;
  }
  h1 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(54 * var(--u));
    font-weight: 600;
    line-height: 1.08;
  }
  p {
    margin: calc(12 * var(--u)) 0 0;
    font-size: calc(18 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }
  .clock {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    margin-top: calc(14 * var(--u));
    font-size: calc(16 * var(--u));
    color: var(--warn);
  }
  .lead {
    height: calc(52 * var(--u));
    margin-top: calc(26 * var(--u));
    padding: 0 calc(34 * var(--u));
    border: 0;
    border-radius: calc(10 * var(--u));
    background: var(--accent);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.28);
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
    color: #04121d;
    cursor: pointer;
    transition:
      transform var(--dur-fast) var(--ease),
      filter var(--dur-fast) var(--ease);
  }
  .lead:hover {
    filter: brightness(1.1);
  }
  .lead:active {
    transform: scale(0.97);
  }
  .dots {
    position: absolute;
    right: calc(28 * var(--u));
    bottom: calc(24 * var(--u));
    display: flex;
    gap: calc(8 * var(--u));
  }
  .dots button {
    width: calc(26 * var(--u));
    height: calc(18 * var(--u));
    padding: calc(7 * var(--u)) 0;
    border: 0;
    background: rgba(255, 255, 255, 0.28);
    background-clip: content-box;
    cursor: pointer;
    transition: background-color var(--dur) var(--ease);
  }
  .dots .on {
    background-color: var(--accent);
  }
</style>
