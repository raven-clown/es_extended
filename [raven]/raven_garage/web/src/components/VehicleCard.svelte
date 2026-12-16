<script>
  import { untrack } from "svelte";
  import { imageList, garageText, stateText, badgeOf } from "../lib/vehicles.js";

  let { v, t, images, ready, favorite, progress, renaming, now, warn, onmenu, onquick, onrename, oncancelrename, onfavorite } = $props();

  const badge = $derived(badgeOf(v, t, now, warn));

  let attempt = $state(0);
  let draft = $state("");
  let input = $state(null);

  const sources = $derived(imageList(images, v));
  const src = $derived(sources[Math.min(attempt, sources.length - 1)]);
  const circ = 2 * Math.PI * 16;
  const trunkLeft = $derived(v.trunk ? Math.max(0, v.trunk.capacity - v.trunk.used) : 0);
  const trunkPct = $derived(v.trunk ? Math.min(100, Math.round((v.trunk.used / v.trunk.capacity) * 100)) : 0);
  const bars = $derived([
    { key: "fuel", icon: "mdi:fuel", value: v.fuel },
    { key: "engine", icon: "mdi:engine", value: v.engine },
    { key: "body", icon: "mdi:car-wrench", value: v.body },
  ]);

  $effect(() => {
    if (renaming) {
      draft = untrack(() => v.name || "");
      queueMicrotask(() => input?.focus());
    }
  });

  function key(e) {
    e.stopPropagation();
    if (e.key === "Enter") onrename(v, draft);
    else if (e.key === "Escape") oncancelrename();
  }

  function level(value) {
    return value <= 25 ? "low" : value <= 60 ? "mid" : "";
  }
</script>

<div
  class="raven-item"
  class:out={!ready}
  class:shell={v.shell}
  class:busy={progress}
  oncontextmenu={(e) => {
    e.preventDefault();
    if (ready && !progress) onmenu(e, v);
  }}
  ondblclick={(e) => {
    e.preventDefault();
    if (ready && !progress) onquick(v);
  }}
>
  <div class="img">
    <img {src} alt="" onerror={() => attempt++} />
    <div class="state {v.state}">{stateText(v, t)}</div>
    {#if badge}
      <div class="badge {badge.kind}" class:soon={badge.soon}>
        <iconify-icon icon={badge.kind === "rent" ? "mdi:key-chain-variant" : badge.kind === "expired" ? "mdi:timer-off-outline" : "mdi:timer-sand"}></iconify-icon>
        <div class="badge-text">
          <span>{badge.text}</span>
          <small>{badge.sub}</small>
        </div>
      </div>
    {/if}
    <button
      class="star"
      class:on={favorite}
      onclick={(e) => {
        e.stopPropagation();
        onfavorite(v, !favorite);
      }}
      ondblclick={(e) => e.stopPropagation()}
    >
      <iconify-icon icon={favorite ? "mdi:star" : "mdi:star-outline"}></iconify-icon>
    </button>
  </div>

  <div class="box information">
    <div>
      <div class="title">{t.plate}</div>
      <div class="label plate">{v.plate}</div>
    </div>
    <div>
      <div class="title">{t.model}</div>
      <div class="label">{v.label}</div>
    </div>
    <div>
      <div class="title">{t.name}</div>
      <div class="label" class:dim={!v.name}>{v.name || "-"}</div>
    </div>
    <div>
      <div class="title">{t.garage}</div>
      <div class="label">{garageText(v, t)}</div>
    </div>
  </div>

  <div class="box condition">
    {#each bars as b (b.key)}
      <div class="meter">
        <div class="icon"><iconify-icon icon={b.icon}></iconify-icon></div>
        <div class="name">{t[b.key]}</div>
        <div class="bar"><div class="fill {level(b.value)}" style:transform="scaleX({Math.max(0, Math.min(100, b.value)) / 100})"></div></div>
        <div class="value">{b.value}%</div>
      </div>
    {/each}
  </div>

  <div class="box tyres">
    <div class="head">
      <iconify-icon icon="mdi:tire"></iconify-icon>
      <span>{t.tyres}</span>
    </div>
    <div class="grid" class:two={v.tyres?.length === 2}>
      {#each v.tyres || [] as tyre (tyre.pos)}
        <div class="tyre {tyre.state}">
          <span class="pos">{t["pos_" + tyre.pos] || tyre.pos.toUpperCase()}</span>
          <span class="dot"></span>
          <span class="txt">{t["tyre_" + tyre.state]}{tyre.state === "leak" ? ` ${tyre.health}%` : ""}</span>
        </div>
      {/each}
    </div>
  </div>

  <div class="box trunk" class:full={v.trunk && trunkLeft === 0} class:none={!v.trunk}>
    <div class="head">
      <iconify-icon icon="mdi:car-back"></iconify-icon>
      <span>{t.trunk_space}</span>
      <span class="nums">{v.trunk ? `${v.trunk.used} / ${v.trunk.capacity}` : "-"}</span>
    </div>
    <div class="bar"><div class="fill" style:transform="scaleX({trunkPct / 100})"></div></div>
    <div class="left">
      {#if v.trunk}{trunkLeft === 0 ? t.trunk_full : t.trunk_left.replace("%s", trunkLeft)}{:else}&nbsp;{/if}
    </div>
  </div>

  {#if progress}
    <div class="progress-overlay">
      <div class="ring">
        <svg viewBox="0 0 36 36">
          <circle class="bg" cx="18" cy="18" r="16"></circle>
          <circle
            class="fg {progress.action}"
            cx="18"
            cy="18"
            r="16"
            stroke-dasharray="{(circ * progress.value).toFixed(2)} {circ}"
          ></circle>
        </svg>
        <div class="pct">{Math.round(progress.value * 100)}%</div>
        <div class="act-label">{t[progress.action] || ""}</div>
      </div>
    </div>
  {/if}

  {#if renaming}
    <div
      class="rename"
      onclick={(e) => e.stopPropagation()}
      ondblclick={(e) => e.stopPropagation()}
      oncontextmenu={(e) => {
        e.stopPropagation();
        e.preventDefault();
      }}
    >
      <input bind:this={input} bind:value={draft} maxlength="24" placeholder={v.label} onkeydown={key} />
      <div class="hint">{t.rename_hint}</div>
    </div>
  {/if}
</div>
