<script>
  import { untrack } from "svelte";
  import Icon from "./Icon.svelte";
  import CarImage from "./CarImage.svelte";
  import { imageList, garageText, chipOf, badgeOf, actionLabel, actionPrice, showPrice, refusedText, sc } from "../lib/vehicles.js";
  import { kindOf, showsTyres } from "../lib/art.js";
  import { fade } from "../lib/motion.js";

  let {
    v,
    t,
    images,
    actions,
    favorite,
    progress,
    renaming,
    now,
    warn,
    levels = { low: 25, mid: 60 },
    onmenu,
    onrun,
    onrename,
    oncancelrename,
    onfavorite,
    onsettle,
  } = $props();

  const badge = $derived(badgeOf(v, t, now, warn));
  const chip = $derived(chipOf(v, t));
  const refused = $derived(refusedText(v, t));
  const ready = $derived(actions.length > 0);
  const primary = $derived(actions.find((a) => a.id !== "rename") || null);
  const sources = $derived(imageList(images, v));
  const kind = $derived(kindOf(v));
  const tyres = $derived(showsTyres(v, kind));

  let draft = $state("");
  let input = $state(null);
  let moreBtn = $state(null);

  const trunkLeft = $derived(v.trunk ? Math.max(0, v.trunk.capacity - v.trunk.used) : 0);
  const trunkPct = $derived(v.trunk && v.trunk.capacity > 0 ? Math.min(100, Math.round((v.trunk.used / v.trunk.capacity) * 100)) : 0);
  const bars = $derived([
    { key: "fuel", icon: "fuel", value: v.fuel },
    { key: "engine", icon: "engine", value: v.engine },
    { key: "body", icon: "body", value: v.body },
  ]);
  const status = $derived(
    { stored: "--ok-rgb", impounded: "--warn-rgb", expires: "--warn-rgb", elsewhere: "--accent-rgb", rented: "--accent-rgb", expired: "--red-rgb" }[chip.kind]
  );
  const ringOffset = $derived(progress ? 100 - Math.max(0, Math.min(1, progress.value)) * 100 : 100);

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
    return value <= levels.low ? "low" : value <= levels.mid ? "mid" : "";
  }

  function more(e) {
    e.stopPropagation();
    const r = moreBtn.getBoundingClientRect();
    onmenu({ x: r.right, y: r.bottom + 6, align: "right" }, v);
  }
</script>

<article
  class="card r-card"
  class:idle={!ready}
  class:shell={v.shell}
  class:bad={v.shell}
  class:on={progress || renaming}
  oncontextmenu={(e) => {
    e.preventDefault();
    if (ready && !progress) onmenu({ x: e.clientX, y: e.clientY }, v);
  }}
  ondblclick={(e) => {
    e.preventDefault();
    if (primary && !progress) onrun(v, primary);
  }}
>
  <div class="r-hang"><span class="card-title">{v.name || v.label}</span></div>
  <div class="card-id"><span class="plate">{v.plate}</span><span class="card-sub">{v.name ? v.label : v.display || v.label}</span></div>
  <div class="card-media" class:less={badge}>
    <i class="r-floor"></i>
    <CarImage {sources} {kind} onsettle={() => onsettle?.(v.plate)} />
    <span class="chip" style={status ? `--c:var(${status})` : ""}><span class="chip-dot"></span>{chip.text}</span>
    <button
      class="star r-bite t-icon-swap"
      class:on={favorite}
      data-state={favorite ? "b" : "a"}
      aria-label="Favorite"
      onclick={(e) => {
        e.stopPropagation();
        onfavorite(v, !favorite);
      }}
      ondblclick={(e) => e.stopPropagation()}
    >
      <span class="t-icon" data-icon="a"><Icon name="star" /></span>
      <span class="t-icon" data-icon="b"><Icon name="star-fill" /></span>
    </button>
    {#if badge}
      <div class="badge {badge.kind}" class:soon={badge.soon}>
        <span class="badge-icon"><Icon name={badge.kind === "rent" ? "key" : badge.kind === "group" ? "group" : badge.kind === "expired" ? "timer-off" : "timer"} /></span>
        <div class="badge-text">
          <span>{badge.text}</span>
          {#if badge.sub}<small>{badge.sub}</small>{/if}
        </div>
      </div>
    {/if}
  </div>

  <div class="where" class:refused><Icon name={refused ? "lock" : "pin"} /><span>{refused || garageText(v, t)}</span></div>

  <div class="meters">
    {#each bars as b (b.key)}
      <div class="meter {level(b.value)}">
        <Icon name={b.icon} />
        <span class="m-name">{sc(t[b.key])}</span>
        <div class="r-bar"><i style:transform="translateX({Math.max(0, Math.min(100, b.value)) - 100}%)"></i></div>
        <b>{b.value}%</b>
      </div>
    {/each}
  </div>

  {#if tyres}
    <div class="tyres" title={sc(t.tyres)}>
      <span class="r-disc off" style="--size:26"><Icon name="tire" /></span>
      <div class="tyre-grid" class:two={v.tyres.length === 2}>
        {#each v.tyres as tyre (tyre.pos)}
          <div class="tyre {tyre.state}">
            <span class="pos">{t["pos_" + tyre.pos] || tyre.pos.toUpperCase()}</span>
            <span class="txt">{sc(t["tyre_" + tyre.state])}{tyre.state === "leak" ? ` ${tyre.health}%` : ""}</span>
          </div>
        {/each}
      </div>
    </div>
  {/if}

  <div class="trunk" class:full={v.trunk && trunkLeft === 0} class:none={!v.trunk}>
    <div class="line">
      <Icon name="trunk" />
      <span class="m-name">{sc(t.trunk_space)}</span>
      <b>{v.trunk ? `${v.trunk.used} / ${v.trunk.capacity}` : "-"}</b>
    </div>
    <div class="room-left">
      <div class="r-bar"><i style:transform="translateX({trunkPct - 100}%)"></i></div>
      {#if v.trunk}<span class="left">{trunkLeft === 0 ? sc(t.trunk_full) : sc(t.trunk_left).replace("%s", trunkLeft)}</span>{/if}
    </div>
  </div>

  <div class="card-foot">
    {#if primary}
      <button class="r-go" disabled={!!progress} onclick={(e) => { e.stopPropagation(); onrun(v, primary); }} ondblclick={(e) => e.stopPropagation()}>
        <span>{actionLabel(primary, t)}</span>
        {#if showPrice(primary)}<small>{actionPrice(primary, t)}</small>{/if}
      </button>
    {/if}
    {#if ready}
      <button class="r-pill more" bind:this={moreBtn} aria-label="More" disabled={!!progress} onclick={more} ondblclick={(e) => e.stopPropagation()}>
        <Icon name="dots" />
      </button>
    {/if}
  </div>

  {#if progress}
    <div class="progress-overlay" transition:fade={{ duration: 150 }}>
      <div class="ring">
        <svg viewBox="0 0 36 36">
          <circle class="bg" cx="18" cy="18" r="16"></circle>
          <circle class="fg {progress.action}" cx="18" cy="18" r="16" pathLength="100" stroke-dasharray="100" stroke-dashoffset={ringOffset}></circle>
        </svg>
        <div class="pct">{Math.round(progress.value * 100)}%</div>
      </div>
      <div class="act-label">{progress.action === "wait" ? sc(t.wait) : actionLabel({ id: progress.action, target: progress.target }, t)}</div>
      {#if progress.action !== "wait"}<div class="esc-hint"><kbd>ESC</kbd> {sc(t.cancel)}</div>{/if}
    </div>
  {/if}

  {#if renaming}
    <div
      class="rename"
      transition:fade={{ duration: 150 }}
      onclick={(e) => e.stopPropagation()}
      ondblclick={(e) => e.stopPropagation()}
      oncontextmenu={(e) => {
        e.stopPropagation();
        e.preventDefault();
      }}
    >
      <div class="rename-title">{sc(t.rename)}</div>
      <input class="text-input" bind:this={input} bind:value={draft} maxlength="24" placeholder={v.label} onkeydown={key} />
      <div class="hint">{t.rename_hint}</div>
    </div>
  {/if}
</article>
