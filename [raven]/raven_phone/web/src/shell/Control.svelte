<script>
  import Icon from "../components/Icon.svelte";
  import { pop } from "../lib/motion.js";
  import { drag } from "../lib/drag.js";
  import { appById, can, change, changeDevice, installedApps, isDark, lockPhone, phone, quiet, realMinute, setLight, t, vibrates, visit } from "../lib/phone.svelte.js";
  import { clockOf, clockText, quietByHand } from "../lib/rules.js";
  import { buzz } from "../lib/sound.js";
  import Small from "../components/music/Small.svelte";
  import { music } from "../lib/music.svelte.js";
  import { nowDegrees, nowType } from "../lib/wx.svelte.js";

  const s = $derived(phone.settings);
  const type = $derived(nowType());
  const degrees = $derived(nowDegrees());
  const byHand = $derived(quietByHand(s.quiet, phone.now));
  const ends = $derived(!quiet() ? null : !byHand ? clockText(s.quiet.to, s.hour24) : s.quiet.until ? clockOf(s.quiet.until, s.hour24) : null);

  // Silent answers with a short tremble, so it is felt what a call will do
  function ring() {
    change({ silent: !s.silent });
    if (s.silent && vibrates()) buzz(phone.cfg.vibrate);
  }

  const slide = (key) => {
    let from = 0;
    return {
      start: () => ((from = phone.device[key]), true),
      move: (by) => changeDevice({ [key]: Math.round(Math.min(100, Math.max(key === "brightness" ? 10 : 0, from - (by.y / 190) * 100))) }),
    };
  };
  const wheel = (key) => (e) => changeDevice({ [key]: Math.min(100, Math.max(key === "brightness" ? 10 : 0, phone.device[key] - Math.sign(e.deltaY) * 5)) });
  const quick = $derived(["clock", "calculator", "notes"].filter((id) => installedApps().some((app) => app.id === id)));
  const ICONS = { clock: "watch", calculator: "grid", notes: "note" };
</script>

<div class="cc">
  <button class="out" tabindex="-1" aria-hidden="true" onclick={() => (phone.panel = null)}></button>

  <div class="gd box four">
    <button class="rnd press" class:blue={!s.silent} onclick={ring} aria-pressed={!s.silent} aria-label={t(!s.silent ? "ring_on" : vibrates() ? "vibrates" : "silent")}>{#key s.silent}<i in:pop={{}}><Icon name={!s.silent ? "bell" : vibrates() ? "buzz" : "mute"} size={31} /></i>{/key}</button>
    {#if can("light")}<button class="rnd press" class:lit={phone.light} onclick={() => setLight(!phone.light)} aria-pressed={phone.light} aria-label={t("torch")}><Icon name="torch" size={31} solid={phone.light} /></button>{/if}
    <button class="rnd press" class:lit={!isDark()} onclick={() => change({ theme: isDark() ? "light" : "dark" })} aria-label={t(isDark() ? "look_dark" : "look_light")}><Icon name="half" size={31} /></button>
    <button class="rnd press" onclick={lockPhone} aria-label={t("lock")}><Icon name="lock" size={30} /></button>
  </div>

  <button class="gd box city press" onclick={() => visit("weather")} disabled={!installedApps().some((app) => app.id === "weather")}>
    <small>{t("city")}</small>
    <strong>{phone.city.minute == null ? "--:--" : clockText(phone.city.minute, s.hour24)}</strong>
    <span>{!type ? t("weather_none") : `${degrees}° ${t(`sky_${type.sky}`)}`}</span>
    <small class="here">{t("here_time", clockText(realMinute(), s.hour24))}</small>
  </button>

  {#if can("quiet")}<button class="gd quiet press" onclick={() => change({ quiet: { ...s.quiet, on: !byHand, until: 0 } })} aria-pressed={quiet()}>
    <i class="rnd" class:on={quiet()}><Icon name="moon" size={29} solid={quiet()} /></i>
    <span><b>{t("quiet")}</b><small>{ends ? t("quiet_until", ends) : t(quiet() ? "on" : "off")}</small></span>
  </button>{/if}

  {#each [["brightness", "sun", 228], ["volume", "vol", 328]] as [key, icon, left] (key)}
    <div class="gd slide" style:left="{left}px" use:drag={slide(key)} onwheel={wheel(key)} role="slider" tabindex="0" aria-label={t(key)} aria-valuenow={phone.device[key]} aria-valuemin="0" aria-valuemax="100" onkeydown={(e) => (e.key === "ArrowUp" || e.key === "ArrowDown") && wheel(key)({ deltaY: e.key === "ArrowUp" ? -1 : 1 })}>
      <i style:transform="scaleY({phone.device[key] / 100})"></i>
      <span class:over={phone.device[key] > 22}><Icon name={icon} size={32} width={2} /></span>
    </div>
  {/each}

  <div class="apps" class:high={!can("quiet")}>
    {#each quick as id (id)}<button class="rnd gd press" onclick={() => visit(id)} aria-label={appById(id).label}><Icon name={ICONS[id]} size={33} /></button>{/each}
  </div>
  {#if music.song}<div class="tune" class:lower={phone.city.blackout}><Small glass="gd" /></div>{/if}
  {#if phone.city.blackout}<p class="gd dark"><Icon name="bolt" size={22} />{t("lights_out")}</p>{/if}
</div>

<style>
  .cc {
    position: absolute;
    inset: 0;
    color: #fff;
    background: rgba(8, 9, 14, 0.5);
    backdrop-filter: blur(26px) brightness(0.8);
  }
  .out {
    position: absolute;
    inset: 0;
    cursor: default;
  }
  .gd {
    backdrop-filter: none;
    background: rgba(70, 74, 88, 0.42);
  }
  .box {
    position: absolute;
    top: 74px;
    width: 190px;
    height: 186px;
    border-radius: 36px;
  }
  .four {
    left: 22px;
    padding: 14px;
    display: grid;
    grid-template-columns: 74px 74px;
    gap: 10px;
    place-content: space-between;
  }
  .four .rnd {
    width: 74px;
    height: 74px;
  }
  .four .rnd:not(.blue):not(.lit) {
    background: rgba(255, 255, 255, 0.15);
  }
  .four .rnd > i {
    display: grid;
  }
  .lit {
    color: #1b1d24;
    background: #fff;
  }
  .city {
    right: 22px;
    padding: 18px 20px;
    display: flex;
    flex-direction: column;
    opacity: 1;
  }
  strong {
    font: 600 46px/1.15 var(--head);
    letter-spacing: -1px;
  }
  small {
    font-size: 14px;
    color: rgba(255, 255, 255, 0.72);
  }
  .city span {
    font-weight: 500;
    font-size: 15px;
  }
  .here {
    margin-top: auto;
    line-height: 1.35;
  }
  .quiet {
    position: absolute;
    left: 22px;
    top: 276px;
    width: 190px;
    height: 87px;
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 0 13px;
    border-radius: 44px;
  }
  .quiet .rnd {
    width: 60px;
    height: 60px;
    background: rgba(255, 255, 255, 0.15);
    transition: background-color var(--dur) var(--ease);
  }
  .quiet .rnd.on {
    background: #7a5cff;
  }
  .quiet b {
    display: block;
    font: 600 15.5px/1.3 var(--head);
  }
  .slide {
    position: absolute;
    top: 276px;
    width: 90px;
    height: 190px;
    border-radius: 36px;
    overflow: hidden;
    cursor: ns-resize;
    touch-action: none;
  }
  .slide i {
    position: absolute;
    inset: 0;
    background: #fff;
    transform-origin: bottom;
  }
  .slide span {
    position: absolute;
    left: 29px;
    bottom: 15px;
    transition: color var(--dur-fast) var(--ease);
  }
  .slide .over {
    color: #2b2f3a;
  }
  .apps {
    position: absolute;
    left: 22px;
    top: 379px;
    width: 190px;
    display: flex;
    justify-content: space-between;
    height: 87px;
    align-items: center;
  }
  .apps.high {
    top: 276px;
  }
  .apps button {
    width: 58px;
    height: 58px;
  }
  .apps :global(svg) {
    width: 28px;
  }
  .tune {
    position: absolute;
    left: 22px;
    right: 22px;
    top: 484px;
  }
  .tune.lower {
    top: 562px;
  }
  .tune :global(.small) {
    border-radius: 36px;
  }
  .dark {
    position: absolute;
    left: 22px;
    right: 22px;
    top: 484px;
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 16px 20px;
    border-radius: 26px;
    font-weight: 500;
    color: #ffd27a;
  }
</style>
