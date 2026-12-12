<script>
  import { imageList, money } from "../lib/vehicles.js";

  let { v, t, images, selected, busy, actions, onselect, onaction, onrename } = $props();

  let attempt = $state(0);
  let renaming = $state(false);
  let draft = $state("");

  const sources = $derived(imageList(images, v));
  const src = $derived(sources[Math.min(attempt, sources.length - 1)]);
  const status = $derived(
    v.state === "elsewhere" ? t.elsewhere.replace("%s", v.parking || t.garage) : t[v.state] || v.state
  );

  $effect(() => {
    if (!selected) renaming = false;
  });

  function startRename(e) {
    e.stopPropagation();
    draft = v.name || "";
    renaming = true;
  }

  function save(e) {
    e?.stopPropagation();
    onrename(v, draft);
    renaming = false;
  }

  function key(e) {
    e.stopPropagation();
    if (e.key === "Enter") save();
    if (e.key === "Escape") renaming = false;
  }

  function act(e, a) {
    e.stopPropagation();
    if (a.id === "rename") return startRename(e);
    onaction(v, a);
  }

  function priceOf(a) {
    if (a.price == null) return "";
    return a.price > 0 ? money(a.price) : t.free;
  }
</script>

<div class="card" class:selected class:busy class:dim={!actions.length} onclick={() => onselect(v)}>
  <div class="row">
    <div class="shot">
      <img {src} alt="" onerror={() => attempt++} />
    </div>
    <div class="info">
      <div class="name">{v.name || v.label}</div>
      {#if v.name}<div class="model">{v.label}</div>{/if}
      <div class="meta">
        <span class="plate">{v.plate}</span>
        <span class="state {v.state}">{status}</span>
      </div>
    </div>
  </div>

  <div class="bars">
    <div class="bar" title={t.fuel}>
      <iconify-icon icon="mdi:gas-station"></iconify-icon>
      <div class="track"><div class="fill fuel" style:width="{v.fuel}%"></div></div>
    </div>
    <div class="bar" title={t.engine}>
      <iconify-icon icon="mdi:engine"></iconify-icon>
      <div class="track"><div class="fill engine" style:width="{v.engine}%"></div></div>
    </div>
    <div class="bar" title={t.body}>
      <iconify-icon icon="mdi:car-wrench"></iconify-icon>
      <div class="track"><div class="fill body" style:width="{v.body}%"></div></div>
    </div>
  </div>

  {#if selected && actions.length}
    <div class="actions">
      {#if renaming}
        <input
          class="rename"
          maxlength="24"
          bind:value={draft}
          onkeydown={key}
          onclick={(e) => e.stopPropagation()}
          placeholder={v.label}
          autofocus
        />
        <button class="btn primary" onclick={save}>{t.save}</button>
        <button class="btn" onclick={(e) => { e.stopPropagation(); renaming = false; }}>{t.cancel}</button>
      {:else}
        {#each actions as a (a.id)}
          <button class="btn" class:primary={a.primary} disabled={busy} onclick={(e) => act(e, a)}>
            <iconify-icon icon={a.icon}></iconify-icon>
            <span>{t[a.id]}</span>
            {#if priceOf(a)}<small>{priceOf(a)}</small>{/if}
          </button>
        {/each}
      {/if}
    </div>
  {/if}
</div>
