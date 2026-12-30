<script>
  import { ui } from "../lib/state.svelte.js";
  import { keyOf, favOf, nameOf, fillIn, imagesOf, showsCount, formatAmount, formatShort, isShortened, formatTime, expiryOf, boundOf, timeLeft, formatDate, sc, weightOf, limitOf, formatWeight, rarityOf } from "../lib/items.js";
  import { pieceOf } from "../lib/uses.js";
  import { glyphOf } from "../lib/icons.js";
  import { clickOf, noRight, tileRefusal } from "../lib/moves.js";
  import { fadeBlur } from "../lib/motion.js";
  import Icon from "./Icon.svelte";
  import Picture from "./Picture.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import UsesBar from "./UsesBar.svelte";
  import { tooltip } from "../lib/tip.svelte.js";

  let { item, from, onpick, onmenu, oncancel, onquick, onmove } = $props();

  const key = $derived(keyOf(item));
  const refused = $derived(ui.secondary && from !== "slot" ? tileRefusal(ui.boxes, ui.bound, item, from) : null);
  const blocked = $derived(refused != null);
  const quiet = $derived(blocked && noRight(ui.boxes, from));
  const favorite = $derived(ui.favorites.includes(favOf(item)));
  const countdown = $derived(ui.countdowns[key]);
  const count = $derived(showsCount(ui.config, item));
  const piece = $derived(item.type === "items" ? pieceOf(ui.pieces, item.name) : null);
  const bar = $derived(piece && ui.config.uses?.bar ? piece : null);
  const srcs = $derived(imagesOf(ui.config, ui.images, ui.pieces, item));
  const expires = $derived(expiryOf(ui.expiry, item));
  const left = $derived(expires == null ? null : Math.max(0, expires - (ui.now + ui.expiry.offset)));
  const soon = $derived(left != null && left < ui.expiry.warn);
  const bound = $derived(boundOf(ui.bound, item));
  const dragging = $derived(!!ui.drag && ui.drag.from === from && ui.drag.item && keyOf(ui.drag.item) === key);
  const weight = $derived(weightOf(item));
  const limit = $derived(from === "primary" ? limitOf(item) : 0);
  const full = $derived(limit > 0 && (Number(item.count) || 0) >= limit);
  const ammo = $derived(item.type === "weapon");
  const qty = $derived(count && (item.type !== "items" || limit > 0 || (Number(item.count) || 0) !== 1));
  const t = $derived(ui.config.locale);
  const rarity = $derived(rarityOf(ui.config, item));
  const about = $derived(ui.config.descriptions?.[item.name] || ui.config.descriptions?.[nameOf(item)] || item.description);
  const hint = $derived({
    title: item.label || item.name,
    lines: [
      rarity?.label || null,
      about || null,
      piece ? fillIn(t.uses_left, piece.left, piece.max) : null,
      refused ? { text: t[refused === "take" ? "cannot_take" : refused === "put" ? "cannot_put" : "bound_take"], warn: true } : null,
      count && isShortened(item.count) ? formatAmount(item, item.count) : null,
      expires != null ? t.expires.replace("%s", formatDate(expires)) : null,
      bound ? t.bound : null,
      weight > 0 ? t.weight_hint.replace("%s", `${formatWeight(weight)} ${t.weight_unit}`).replace("%s", `${formatWeight(weight * (Number(item.count) || 0))} ${t.weight_unit}`) : null,
    ].filter(Boolean),
  });

  function down(e) {
    if (blocked || countdown != null) return;
    onpick(e, { item, from });
  }

  function context(e) {
    e.preventDefault();
    if (countdown != null || from !== "primary" || ui.drag) return;
    onmenu(e, item);
  }

  function click(e) {
    const how = ui.secondary && !blocked && countdown == null ? clickOf(e, ui.config.clicks) : null;
    if (how) onmove?.(item, from, how);
  }

  function double(e) {
    if (blocked || countdown != null || (ui.secondary && clickOf(e, ui.config.clicks))) return;
    onquick?.(item, from);
  }
</script>

<div
  class="tile r-card"
  class:fav={favorite}
  class:blocked={blocked && !quiet}
  class:bad={blocked && !quiet}
  class:quiet
  class:dragging
  class:cooling={countdown != null}
  class:rare={rarity != null}
  class:pieced={bar != null}
  style:--rarity={rarity?.color}
  data-key={key}
  data-from={from}
  use:tooltip={hint}
  role="button"
  tabindex="-1"
  onpointerdown={down}
  oncontextmenu={context}
  onclick={click}
  ondblclick={double}
>
  <div class="top">
    <div class="meta" class:soon>
      {#if favorite}<span class="star"><Icon name="star-fill" size={11} /></span>{/if}
      {#if bound}<Icon name="lock" size={10} />{/if}
      {#if left != null}
        <span>{timeLeft(left)}</span>
      {:else if weight > 0}
        <span><SubtleNumber value={weight * (Number(item.count) || 0)} format={formatWeight} /> {t.weight_unit}</span>
      {/if}
    </div>
    {#if qty}
      <span class="qty" class:money={item.type === "accounts"} class:full>
        {#if ammo}<span class="bullet"><Icon name="ammo" size={11} /></span>{/if}
        <SubtleNumber value={item.count} format={(n) => formatShort(item, n)} />
        {#if limit > 0}<span class="cap">/ {limit}</span>{/if}
      </span>
    {/if}
  </div>
  <i class="r-floor ground"></i>
  <div class="art"><Picture {srcs} label={item.label || item.name} glyph={glyphOf(item)} /></div>
  {#if bar}<div class="bar"><UsesBar piece={bar} number={ui.config.uses.number} /></div>{/if}
  <div class="label">{item.label || item.name}</div>
  {#if blocked && !quiet}
    <div class="deny" transition:fadeBlur><Icon name="x" size={13} /></div>
  {/if}

  {#if countdown != null}
    <div class="cool" transition:fadeBlur>
      <span class="time">{formatTime(countdown)}</span>
      <button type="button" class="cancel" onpointerdown={(e) => e.stopPropagation()} onclick={() => oncancel(key)}>
        {sc(ui.config.locale.cancel)}
      </button>
    </div>
  {/if}
</div>

<style>
  .tile {
    position: relative;
    width: var(--tile);
    height: var(--tile);
    display: grid;
    grid-template-rows: calc(13 * var(--u)) minmax(0, 1fr) auto;
    justify-items: center;
    row-gap: calc(2 * var(--u));
    padding: calc(7 * var(--u)) calc(8 * var(--u)) 0;
    border-radius: calc(12 * var(--u));
    cursor: grab;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .tile.pieced {
    grid-template-rows: calc(13 * var(--u)) minmax(0, 1fr) calc(10 * var(--u)) auto;
  }
  .tile.pieced .ground {
    bottom: calc(31 * var(--u));
  }
  .bar {
    width: 100%;
    height: 100%;
    display: flex;
    align-items: center;
    pointer-events: none;
    transition:
      opacity var(--dur) var(--ease),
      filter var(--dur) var(--ease);
  }
  .tile.blocked .bar {
    opacity: 0.34;
    filter: grayscale(1);
  }
  .tile.quiet .bar {
    opacity: 0.6;
  }
  .tile:hover:not(.bad)::before {
    opacity: 0.85;
  }
  .tile.rare::after {
    content: "";
    position: absolute;
    inset: auto 28% 0;
    height: calc(3 * var(--u));
    border-radius: calc(3 * var(--u)) calc(3 * var(--u)) 0 0;
    background: var(--rarity);
    box-shadow: 0 0 calc(10 * var(--u)) var(--rarity);
    pointer-events: none;
  }
  .tile.fav {
    box-shadow:
      inset 0 0 0 calc(1 * var(--u)) rgba(var(--warn-rgb), 0.34),
      inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.13);
  }
  .ground {
    bottom: calc(19 * var(--u));
    width: 62%;
    height: calc(13 * var(--u));
    opacity: 0.55;
    transition: opacity var(--dur) var(--ease);
  }
  .rare .ground {
    background: radial-gradient(closest-side, var(--rarity), transparent);
  }
  .tile:hover .ground {
    opacity: 1;
  }
  .tile.blocked .ground,
  .tile.quiet .ground {
    opacity: 0.2;
  }
  .tile.dragging {
    opacity: 0.32;
  }
  .tile.blocked {
    cursor: not-allowed;
  }
  .top,
  .art,
  .label {
    transition:
      opacity var(--dur) var(--ease),
      filter var(--dur) var(--ease);
  }
  .tile.blocked .top,
  .tile.blocked .art,
  .tile.blocked .label {
    opacity: 0.34;
    filter: grayscale(1);
  }
  .tile.quiet {
    cursor: default;
  }
  .tile.quiet .top,
  .tile.quiet .art,
  .tile.quiet .label {
    opacity: 0.6;
  }
  .deny {
    position: absolute;
    left: 50%;
    top: 46%;
    width: calc(24 * var(--u));
    height: calc(24 * var(--u));
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: radial-gradient(circle at 50% 12%, var(--red), rgba(var(--red-rgb), 0.34) 95%) var(--deep);
    box-shadow:
      0 0 0 calc(3 * var(--u)) var(--deep),
      0 0 0 calc(4 * var(--u)) rgba(var(--red-rgb), 0.7);
    color: #ffffff;
    transform: translate(-50%, -50%);
    pointer-events: none;
  }
  .tile.cooling {
    cursor: default;
  }
  .top {
    width: 100%;
    height: calc(13 * var(--u));
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(4 * var(--u));
    min-width: 0;
    font-family: var(--font-head);
    font-variant-numeric: tabular-nums;
    line-height: 1;
    white-space: nowrap;
    pointer-events: none;
  }
  .meta {
    display: flex;
    align-items: center;
    gap: calc(3 * var(--u));
    min-width: 0;
    overflow: hidden;
    font-size: calc(9.5 * var(--u));
    font-weight: 500;
    color: var(--muted);
    transition: color var(--dur) var(--ease);
  }
  .meta.soon {
    color: var(--red);
  }
  .tile:hover:not(.bad) .meta {
    color: var(--text);
  }
  .star {
    display: flex;
    color: var(--warn);
  }
  .qty {
    flex-shrink: 0;
    display: inline-flex;
    align-items: center;
    gap: calc(3 * var(--u));
    font-size: calc(11 * var(--u));
    font-weight: 600;
    color: var(--text);
    transition: color var(--dur) var(--ease);
  }
  .qty.money {
    color: #8fe6bb;
  }
  .cap {
    font-size: calc(10 * var(--u));
    font-weight: 500;
    color: var(--muted);
  }
  .qty.full,
  .qty.full .cap {
    color: var(--warn);
  }
  .bullet {
    display: flex;
    color: var(--muted);
  }
  .art {
    width: 100%;
    height: 100%;
    min-height: 0;
    pointer-events: none;
  }
  .label {
    width: calc(100% + 16 * var(--u));
    height: calc(22 * var(--u));
    margin: 0 calc(-8 * var(--u));
    padding: 0 calc(7 * var(--u));
    border-radius: 0 0 calc(12 * var(--u)) calc(12 * var(--u));
    background: linear-gradient(180deg, rgba(3, 5, 9, 0.1), rgba(3, 5, 9, 0.52));
    text-align: center;
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    font-weight: 500;
    line-height: calc(21 * var(--u));
    color: var(--text-2);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .tile:hover .label {
    color: var(--text);
  }
  .cool {
    position: absolute;
    inset: 0;
    z-index: 2;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(6 * var(--u));
    border-radius: inherit;
    background: rgba(11, 13, 19, 0.92);
  }
  .time {
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
    color: var(--red);
  }
  .cancel {
    height: calc(22 * var(--u));
    padding: 0 calc(10 * var(--u));
    border: 0;
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.14);
    color: var(--text-2);
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  .cancel:hover {
    color: var(--text);
  }
</style>
