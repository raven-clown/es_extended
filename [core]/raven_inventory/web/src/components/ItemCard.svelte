<script>
  import { ui } from "../lib/state.svelte.js";
  import { keyOf, imageOf, hidesCount, formatCount, formatTime, isBlocked, expiryOf, boundOf, timeLeft, formatDate, FALLBACK_IMAGE } from "../lib/items.js";

  let { item, from, onpick, onmenu, oncancel } = $props();

  const key = $derived(keyOf(item));
  const blocked = $derived(ui.secondary && isBlocked(ui.block, item));
  const favorite = $derived(ui.favorites.includes(key));
  const countdown = $derived(ui.countdowns[key]);
  const noCount = $derived(hidesCount(ui.config, item));
  const src = $derived(imageOf(ui.config, ui.images, item));
  const expires = $derived(expiryOf(ui.expiry, item));
  const left = $derived(expires == null ? null : Math.max(0, expires - (ui.now + ui.expiry.offset)));
  const soon = $derived(left != null && left < ui.expiry.warn);
  const bound = $derived(boundOf(ui.bound, item));
  const hint = $derived(
    [expires != null ? ui.config.locale.expires.replace("%s", formatDate(expires)) : null, bound ? ui.config.locale.bound : null]
      .filter(Boolean)
      .join("\n") || undefined
  );

  function fallback(e) {
    if (!e.currentTarget.src.endsWith(FALLBACK_IMAGE)) e.currentTarget.src = FALLBACK_IMAGE;
  }

  function down(e) {
    if (blocked || countdown != null) return;
    onpick(e, { item, from });
  }

  function context(e) {
    e.preventDefault();
    if (blocked || countdown != null || from !== "primary") return;
    onmenu(e, item);
  }
</script>

<div
  class="raven-items"
  class:favorite
  class:block={blocked}
  class:cooldown={countdown != null}
  class:dragging={ui.drag && ui.drag.from === from && keyOf(ui.drag.item) === key}
  data-itemname={item.name}
  title={hint}
  role="button"
  tabindex="-1"
  onpointerdown={down}
  oncontextmenu={context}
>
  {#if countdown != null}
    <div class="cooldown">
      <div class="time">{formatTime(countdown)}</div>
      <iconify-icon icon="line-md:trash"></iconify-icon>
      <div class="button-cancel" role="button" tabindex="-1" onpointerdown={(e) => e.stopPropagation()} onclick={() => oncancel(key)}>
        {ui.config.locale.cancel}
      </div>
    </div>
  {/if}
  <div class="box">
    {#if !noCount}
      <div class="info-count"><div class="amount">{formatCount(item.count)}</div></div>
    {/if}
    {#if left != null || bound}
      <div class="info-expiry" class:soon>
        {#if bound}<iconify-icon class="lock" icon="material-symbols:lock-outline"></iconify-icon>{/if}
        {#if left != null}<span>{timeLeft(left)}</span>{/if}
      </div>
    {/if}
    <img {src} alt="" draggable="false" onerror={fallback} />
    <div class="name"><div class="label">{item.label || item.name}</div></div>
    <iconify-icon class="star" icon="material-symbols:star-rounded"></iconify-icon>
  </div>
</div>
