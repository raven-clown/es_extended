<script>
  import { untrack } from "svelte";
  import Icon from "./Icon.svelte";
  import { call } from "../lib/nui.js";
  import { t, errorText } from "../lib/i18n.js";

  let { ctx, say, onworld } = $props();

  const ICONS = {
    EXTRASUNNY: "sun",
    CLEAR: "sun",
    NEUTRAL: "cloudsun",
    CLOUDS: "cloudsun",
    OVERCAST: "cloud",
    CLEARING: "cloudsun",
    RAIN: "rain",
    THUNDER: "storm",
    FOGGY: "fog",
    SMOG: "fog",
    SNOWLIGHT: "snowcloud",
    SNOW: "snowcloud",
    BLIZZARD: "snow",
    XMAS: "tree",
    HALLOWEEN: "pumpkin",
  };

  const PRESETS = [
    { key: "dawn", h: 6, m: 0 },
    { key: "noon", h: 12, m: 0 },
    { key: "dusk", h: 19, m: 30 },
    { key: "midnight", h: 0, m: 0 },
  ];

  const w = $derived(ctx.world);
  let hour = $state(untrack(() => ctx.world?.hour ?? 12));
  let minute = $state(untrack(() => ctx.world?.minute ?? 0));
  let pending = $state(null);
  let seq = 0;

  const pad = (n) => String(n).padStart(2, "0");

  async function apply(change, quiet) {
    const id = ++seq;
    pending = change.weather ?? ("freeze" in change ? "freeze" : "time");
    const res = await call("world", change);
    if (id !== seq) return;
    pending = null;
    if (!res || !res.ok) return say(errorText(res?.error), true);
    onworld(res.world);
    if (!quiet) say(t("worldSaved"));
  }

  function preset(p) {
    hour = p.h;
    minute = p.m;
    apply({ hour: p.h, minute: p.m });
  }
</script>

{#if !w}
  <div class="view">
    <div class="panel" style="flex: 1">
      <div class="empty"><span class="ring"><Icon name="globe" size={22} /></span>{t("worldOff")}</div>
    </div>
  </div>
{:else}
  <div class="view">
    <div class="panel pad scroll" style="flex: 1">
      <div class="sec"><span class="cap">{t("weather")}</span><span class="rule"></span><span class="cap">{t(`w_${w.weather}`)}</span></div>
      <div class="grid g5">
        {#each w.types as type (type)}
          <button class="wx" class:on={w.weather === type} class:pending={pending === type} onclick={() => apply({ weather: type }, true)}>
            <Icon name={ICONS[type] ?? "cloud"} size={26} />
            <span>{t(`w_${type}`)}</span>
          </button>
        {/each}
      </div>
    </div>

    <div class="panel pad" style="flex: none; width: calc(400 * var(--u))">
      <div class="stack">
        <div>
          <div class="sec"><span class="cap">{t("time")}</span><span class="rule"></span></div>
          <div class="clock">{pad(hour)}:{pad(minute)}<small>{w.freeze ? t("freezeTime") : `${pad(w.hour)}:${pad(w.minute)}`}</small></div>
        </div>
        <div class="field">
          <span class="cap">{t("hour")}</span>
          <input class="range" type="range" min="0" max="23" bind:value={hour} style="--fill: {(hour / 23) * 100}%" />
          <span class="cap">{t("minute")}</span>
          <input class="range" type="range" min="0" max="59" bind:value={minute} style="--fill: {(minute / 59) * 100}%" />
        </div>
        <div class="chiprow">
          {#each PRESETS as p (p.key)}
            <button class="chip" class:on={hour === p.h && minute === p.m} onclick={() => preset(p)}>{t(p.key)}</button>
          {/each}
        </div>
        <button class="btn primary" class:pending={pending === "time"} onclick={() => apply({ hour: Number(hour), minute: Number(minute) })}><Icon name="clock" size={14} />{t("setTime")}</button>
        <div class="stack" style="gap: calc(6 * var(--u))">
          <button class="toggle-row" onclick={() => apply({ freeze: !w.freeze }, true)}>
            <span style="display: flex; align-items: center; gap: calc(8 * var(--u))"><Icon name={w.freeze ? "pause" : "play"} size={15} />{t("freezeTime")}</span>
            <span class="switch" class:on={w.freeze}></span>
          </button>
          <button class="toggle-row" onclick={() => apply({ blackout: !w.blackout }, true)}>
            <span style="display: flex; align-items: center; gap: calc(8 * var(--u))"><Icon name="lightoff" size={15} />{t("blackout")}</span>
            <span class="switch" class:on={w.blackout}></span>
          </button>
        </div>
      </div>
    </div>
  </div>
{/if}
