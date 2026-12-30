<script>
  import { tick } from "svelte";
  import Picture from "./Picture.svelte";
  import { press, t, ui } from "../lib/ui.svelte.js";

  let { on } = $props();

  const list = $derived(ui.parts.banners);
  let at = $state(0);
  let place = $state({});
  let still = $state(-1);
  let held = $state(false);
  let focused = $state(false);
  let frame = $state();

  // The next one waits beside the frame first, then both glide
  async function go(to, way = Math.sign(to - at)) {
    if (to === at || !list[to]) return;
    const from = at;
    at = to;
    const node = frame?.children[to];
    if (node && node.getAnimations().length === 0) {
      still = to;
      place[to] = way;
      await tick();
      void node.offsetWidth;
      still = -1;
    }
    if (at !== to) return;
    place[from] = -way;
    place[to] = 0;
  }

  $effect(() => {
    if (at >= list.length) {
      at = 0;
      place = {};
    }
  });

  $effect(() => {
    if (!on || held || focused || !ui.visible || ui.seconds <= 0 || list.length < 2) return;
    const id = setTimeout(() => go((at + 1) % list.length, 1), ui.seconds * 1000);
    return () => clearTimeout(id);
  });
</script>

<div class="frame" role="group" onpointerenter={() => (held = true)} onpointerleave={() => (held = false)} onfocusin={(e) => (focused = e.target.matches(":focus-visible"))} onfocusout={() => (focused = false)}>
  <div class="track" bind:this={frame}>
    {#each list as banner, i (banner.id)}
      <button
        type="button"
        class="banner"
        class:still={still === i}
        style="transform:translateX({(i === at && still !== i ? 0 : (place[i] ?? (i === at ? 0 : 1))) * 100}%)"
        inert={i !== at}
        disabled={!banner.does}
        onclick={() => press(banner.id)}
      >
        <Picture image={banner.image} scene={banner.scene} />
        {#if banner.title || banner.text}
          <span class="words">
            {#if banner.title}<strong class="two">{banner.title}</strong>{/if}
            {#if banner.text}<span class="two">{banner.text}</span>{/if}
          </span>
        {/if}
        {#if banner.tag}<span class="r-hang tag"><span class="cut">{banner.tag}</span></span>{/if}
      </button>
    {/each}
  </div>
  {#if list.length > 1}
    <div class="dots">
      {#each list as banner, i (banner.id)}
        <button type="button" class:on={i === at} aria-label={banner.title ?? `${t("next")} ${i + 1}`} onclick={() => go(i)}><i></i></button>
      {/each}
    </div>
  {/if}
</div>

<style>
  .frame {
    position: relative;
    overflow: hidden;
    min-width: 0;
    border-radius: calc(16 * var(--u));
    background: var(--deep);
  }
  .frame::after {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: inherit;
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.14);
    pointer-events: none;
  }
  .track {
    position: absolute;
    inset: 0;
  }
  .banner {
    position: absolute;
    inset: 0;
    width: 100%;
    padding: 0;
    border: 0;
    background: none;
    text-align: left;
    color: var(--text);
    cursor: pointer;
    transition: transform 350ms var(--ease);
  }
  .banner:disabled {
    cursor: default;
  }
  .banner:focus-visible {
    outline-offset: calc(-5 * var(--u));
    border-radius: calc(16 * var(--u));
  }
  .still {
    transition: none;
  }
  .words {
    position: absolute;
    bottom: 0;
    left: 0;
    display: grid;
    gap: calc(5 * var(--u));
    width: 100%;
    padding: calc(70 * var(--u)) calc(150 * var(--u)) calc(26 * var(--u)) calc(30 * var(--u));
    background: linear-gradient(transparent, rgba(4, 7, 14, 0.72) 55%, rgba(4, 7, 14, 0.92));
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(31 * var(--u));
    font-weight: 700;
    line-height: 1.25;
    text-shadow: 0 calc(2 * var(--u)) calc(16 * var(--u)) rgba(0, 0, 0, 0.6);
  }
  .words > span {
    font-size: calc(15 * var(--u));
    line-height: 1.5;
    color: #d5dbe6;
  }
  .tag {
    --tab: #0a0d15;
    font-size: calc(13.5 * var(--u));
  }
  .tag span {
    max-width: 100%;
  }
  .dots {
    position: absolute;
    right: calc(16 * var(--u));
    bottom: calc(14 * var(--u));
    display: flex;
    padding: calc(3 * var(--u)) calc(7 * var(--u));
    border-radius: 999px;
    background: rgba(5, 8, 14, 0.62);
  }
  .dots button {
    padding: calc(6 * var(--u)) calc(3.5 * var(--u));
    border: 0;
    background: none;
    cursor: pointer;
  }
  .dots i {
    display: block;
    width: calc(16 * var(--u));
    height: calc(5 * var(--u));
    border-radius: 999px;
    background: rgba(255, 255, 255, 0.3);
    transition: background-color var(--dur) var(--ease);
  }
  .dots .on i {
    background: var(--accent);
  }
</style>
