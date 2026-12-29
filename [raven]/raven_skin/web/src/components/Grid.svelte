<script>
  import { untrack } from "svelte";
  import Icon from "./Icon.svelte";
  import { more } from "../lib/scroll.js";
  import { windowOf } from "../lib/rules.js";
  import { nameOf, pictureOf, t, ui } from "../lib/ui.svelte.js";

  // Numbers as tiles. Only what can be seen is there, so a thousand pieces cost as much as twenty
  let { part, list, value, owned, onpick, lock, live = true, columns = 5 } = $props();

  let box = $state();
  let wide = $state(0);
  let high = $state(0);
  let top = $state(0);
  let broken = $state({});

  const gap = $derived(wide / 62);
  const size = $derived((wide - gap * (columns - 1)) / columns);
  const row = $derived(size * (ui.pictures ? 1.12 : 0.74) + gap);
  const rows = $derived(Math.ceil(list.length / columns));
  const seen = $derived(row > 0 ? windowOf({ top, height: high, rowHeight: row, rows }) : { first: 0, last: 0 });
  const cells = $derived(list.slice(seen.first * columns, seen.last * columns));

  // The one that is picked with the arrows or typed in comes into view, a click never moves the list
  $effect(() => {
    const at = list.indexOf(value);
    if (at < 0 || !live || !box || !row) return;
    untrack(() => {
      const y = Math.floor(at / columns) * row;
      if (y < box.scrollTop) box.scrollTop = Math.max(0, y - row * 0.5);
      else if (y + row > box.scrollTop + high) box.scrollTop = y + row * 1.5 - high;
    });
  });
</script>

<div class="grid fade" bind:this={box} bind:clientWidth={wide} bind:clientHeight={high} onscroll={() => (top = box.scrollTop)} use:more role="listbox" aria-label={part.name}>
  <div class="all" style="height:{Math.max(0, rows * row - gap)}px">
    {#each cells as n, i (n)}
      {@const at = seen.first * columns + i}
      {@const name = nameOf(part.name, n)}
      {@const shut = n >= 0 ? lock(n) : null}
      {@const picture = pictureOf(part.name, n)}
      <button
        type="button"
        role="option"
        aria-selected={n === value}
        class:on={n === value}
        class:shut
        class:named={name}
        title={name}
        style="width:{size}px;height:{row - gap}px;transform:translate({(at % columns) * (size + gap)}px,{Math.floor(at / columns) * row}px)"
        onclick={() => onpick(n)}
      >
        {#if picture && !broken[picture]}
          <img src={picture} alt="" loading="lazy" onerror={() => (broken[picture] = true)} />
          <small class="corner">{n}</small>
        {:else if n < 0}
          <Icon name="x" size={18} /><small class="cut">{t("none")}</small>
        {:else}
          <b>{n}</b>{#if name}<small class="cut">{name}</small>{/if}
        {/if}
        {#if n === owned}<span class="worn" title={t("worn")}></span>{/if}
        {#if shut}<span class="lock"><Icon name="lock" size={14} /></span>{/if}
      </button>
    {/each}
  </div>
  {#if list.length === 0}<p>{t("nothing_found")}</p>{/if}
</div>

<style>
  .grid {
    position: relative;
    height: 100%;
    overflow-y: auto;
  }
  .all {
    position: relative;
  }
  button {
    position: absolute;
    top: 0;
    left: 0;
    display: grid;
    place-content: center;
    justify-items: center;
    padding: calc(4 * var(--u));
    border: 0;
    border-radius: calc(13 * var(--u));
    background: var(--glass-card);
    color: var(--text-2);
    overflow: hidden;
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease), box-shadow var(--dur-fast) var(--ease);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  button:hover {
    color: var(--text);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.26);
  }
  .on,
  .on:hover {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
    color: var(--text);
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.5), rgba(var(--accent-rgb), 0.2) 60%, rgba(5, 12, 20, 0.6));
  }
  b {
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
    line-height: 1.3;
  }
  small {
    max-width: 100%;
    font-size: calc(13 * var(--u));
    line-height: 1.35;
  }
  .named {
    grid-template-columns: minmax(0, 1fr);
  }
  .shut b,
  .shut small,
  .shut img {
    opacity: 0.45;
  }
  img {
    position: absolute;
    inset: calc(4 * var(--u));
    width: calc(100% - 8 * var(--u));
    height: calc(100% - 8 * var(--u));
    object-fit: contain;
  }
  .corner {
    position: absolute;
    left: calc(7 * var(--u));
    bottom: calc(4 * var(--u));
    font-family: var(--font-head);
    font-weight: 600;
  }
  .worn {
    position: absolute;
    top: calc(8 * var(--u));
    right: calc(8 * var(--u));
    width: calc(7 * var(--u));
    height: calc(7 * var(--u));
    border-radius: 50%;
    background: var(--ok);
  }
  .lock {
    position: absolute;
    top: calc(6 * var(--u));
    left: calc(6 * var(--u));
    color: var(--warn);
  }
  p {
    position: absolute;
    inset: calc(40 * var(--u)) 0 auto;
    margin: 0;
    color: var(--muted);
    font-size: calc(14.5 * var(--u));
    text-align: center;
  }
</style>
