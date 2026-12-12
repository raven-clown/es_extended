<script>
  import { ui } from "../lib/state.svelte.js";
  import { keyOf, imageOf, hidesCount, formatCount, FALLBACK_IMAGE } from "../lib/items.js";

  let { fake = false, onpick, onswitch } = $props();

  const counts = $derived.by(() => {
    const map = new Map();
    for (const it of ui.items) map.set(keyOf(it), it.count);
    return map;
  });

  const slots = $derived(Array.from({ length: ui.config.slots || 0 }, (_, i) => ui.shortcuts[ui.row - 1]?.[i] || null));

  function fallback(e) {
    if (!e.currentTarget.src.endsWith(FALLBACK_IMAGE)) e.currentTarget.src = FALLBACK_IMAGE;
  }
</script>

<div id="raven-shortcuts-frame" class={fake ? "fake" : "real"} style={fake ? `opacity:${ui.flash ? 1 : 0}` : ""}>
  <div class="raven-tab" data-tab={ui.row === 1 ? "one" : "two"}>
    {#each slots as item, i}
      {@const count = item ? counts.get(keyOf(item)) || 0 : 0}
      <div
        class="slot"
        class:active={!!item}
        data-drop={fake ? undefined : "slot"}
        data-row={ui.row}
        data-slot={i + 1}
        role="button"
        tabindex="-1"
        onpointerdown={(e) => !fake && item && onpick(e, { item, from: "slot", row: ui.row, slot: i + 1 })}
      >
        <div class="background">
          {#if item}
            {#if !hidesCount(ui.config, item)}
              <div class="info-count" style={count > 0 ? "" : "opacity:0"}><div class="amount">{formatCount(count)}</div></div>
            {/if}
            <img
              src={imageOf(ui.config, ui.images, item)}
              alt=""
              draggable="false"
              onerror={fallback}
              style={count > 0 ? "" : "filter:grayscale(1);opacity:.7"}
            />
            <div class="name" style={count > 0 ? "" : "opacity:0"}><span>{item.label || item.name}</span></div>
          {/if}
        </div>
        <div class="number"><div class="label"><span>{i + 1}</span></div></div>
      </div>
    {/each}
    {#if !fake}
      <div class="raven-swtich">
        <div class="raven-swtich-left" role="button" tabindex="-1" onclick={onswitch}><img src="img/assets/left-icon.svg" alt="" /></div>
        <div class="raven-keyslot">{ui.row}</div>
        <div class="raven-swtich-right" role="button" tabindex="-1" onclick={onswitch}><img src="img/assets/right-icon.svg" alt="" /></div>
      </div>
    {/if}
  </div>
</div>
