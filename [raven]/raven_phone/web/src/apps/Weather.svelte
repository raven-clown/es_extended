<script>
  import Icon from "../components/Icon.svelte";
  import SkyIcon from "../components/SkyIcon.svelte";
  import { phone, realMinute, t } from "../lib/phone.svelte.js";
  import { clockOf, clockText, warmth } from "../lib/rules.js";
  import { days, hours, loadForecast, nowDegrees, nowType, today, wx } from "../lib/wx.svelte.js";

  let { active } = $props();
  const minute = $derived(realMinute());
  const type = $derived(nowType());
  const isNight = (at) => at < 330 || at >= 1170;
  const night = $derived(isNight(minute));
  const low = $derived(!night && (minute < 450 || minute >= 1050));
  const sky = $derived(type?.sky || "cloud");
  const h24 = $derived(phone.settings.hour24);
  const range = $derived(today());
  $effect(() => {
    if (active && phone.shown && phone.now) loadForecast();
  });

  const minuteOf = (at) => new Date(at).getHours() * 60;
  const next = $derived(hours().filter((h) => h.at > phone.now - 3600000).slice(0, phone.cfg.weather.hours + 1));
  const week = $derived(days());
  const span = $derived({ low: Math.min(...week.map((d) => d.low)), high: Math.max(...week.map((d) => d.high)) });
  const share = (degrees) => ((degrees - span.low) / Math.max(1, span.high - span.low)) * 100;
  const dayName = (at, i) => (i === 0 ? t("today") : new Date(at).toLocaleDateString(t("date_locale"), { weekday: "long" }));

  // Without a forecast only the weather of now is known, so the day is drawn as if it stayed like this
  const line = Array.from({ length: 49 }, (_, i) => [i * 8, 92 - warmth(0, 1, i * 30) * 74]);
  const path = `M${line.map(([x, y]) => `${x} ${y.toFixed(1)}`).join("L")}`;
  const spot = $derived({ x: (minute / 1440) * 384, y: 92 - warmth(0, 1, minute) * 74 });
  // The sun goes from the left to the right between half past five and half past seven, the moon the other half
  const way = $derived(night ? ((minute - 1170 + 1440) % 1440) / 600 : (minute - 330) / 840);
  const drops = Array.from({ length: 44 }, (_, i) => ({ x: (i * 37) % 100, d: (i * 53) % 100, s: 0.6 + ((i * 29) % 50) / 100 }));
</script>

<div class="wx {sky}" class:night class:low class:still={!active || !phone.shown}>
  {#if sky !== "storm" && sky !== "rain"}
    <i class="orb" style:left="{wx.data ? (way < 0.5 ? 40 : 360) + way * 40 : 40 + way * 300}px" style:top="{(wx.data ? 214 : 470) - Math.sin(way * Math.PI) * 78}px"></i>
  {/if}
  {#if night && sky === "sun"}{#each drops as d, i (i)}<i class="star" style:left="{d.x}%" style:top="{d.d * 3.6}px" style:opacity={d.s - 0.3}></i>{/each}{/if}
  {#if sky !== "sun"}<i class="cloud a"></i><i class="cloud b"></i><i class="cloud c"></i>{/if}
  {#if sky === "rain" || sky === "storm"}{#each drops as d, i (i)}<i class="drop" style:left="{d.x}%" style:animation-delay="-{d.d * 13}ms" style:animation-duration="{d.s * 1000}ms"></i>{/each}{/if}
  {#if sky === "snow"}{#each drops as d, i (i)}<i class="flake" style:left="{d.x}%" style:animation-delay="-{d.d * 90}ms" style:animation-duration="{d.s * 9000}ms"></i>{/each}{/if}
  {#if sky === "storm"}<i class="flash"></i>{/if}

  <div class="flow">
    <div class="main">
      <h2>{t("city")}</h2>
      {#if type}
        <strong>{nowDegrees()}°</strong>
        <p>{t(night && sky === "sun" ? "sky_night" : `sky_${sky}`)}</p>
        {#if range}<small>{t("weather_range", `${range.low}°`, `${range.high}°`)}</small>{/if}
      {:else}<p>{t("weather_none")}</p>{/if}
    </div>

    {#if phone.city.blackout}<div class="gd card out"><Icon name="bolt" size={22} />{t("lights_out")}</div>{/if}
    {#if wx.data}
      <div class="gd card strip"><div class="hours" onwheel={(e) => { if (!e.deltaX) { e.preventDefault(); e.currentTarget.scrollLeft += e.deltaY; } }}>
        {#each next as h, i (h.at)}<span><small>{i ? clockOf(h.at, h24) : t("now")}</small><SkyIcon sky={h.sky} night={isNight(minuteOf(h.at))} size={32} /><em>{h.rain >= 10 ? `${h.rain}%` : ""}</em><b>{i ? h.degrees : nowDegrees()}°</b></span>{/each}
      </div></div>
      <div class="gd card week">
        {#each week as d, i (d.at)}
          <div><b>{dayName(d.at, i)}</b><SkyIcon sky={d.sky} size={30} /><em>{d.rain >= 10 ? `${d.rain}%` : ""}</em><small>{d.low}°</small><i class="scale"><i style:left="{share(d.low)}%" style:right="{100 - share(d.high)}%"></i></i><span>{d.high}°</span></div>
        {/each}
      </div>
      {#if wx.data.now}
        <div class="gd card facts">
          {#if wx.data.now.feels != null}<span><small>{t("weather_feels")}</small><b>{wx.data.now.feels}°</b></span>{/if}
          {#if wx.data.now.humidity != null}<span><small>{t("weather_humidity")}</small><b>{wx.data.now.humidity}%</b></span>{/if}
          {#if wx.data.now.wind != null}<span><small>{t("weather_wind")}</small><b>{wx.data.now.wind}</b> {t("weather_speed")}</span>{/if}
        </div>
      {/if}
      <p class="credit">{t("weather_credit")}</p>
    {:else if type && phone.city.degrees == null}
      <div class="gd card day">
        <h3>{t("weather_day")}</h3>
        <svg viewBox="-8 0 400 128">
          <defs><linearGradient id="warm" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffc46b" /><stop offset="1" stop-color="#6fb7ff" /></linearGradient></defs>
          <path d="{path}L384 104L0 104Z" fill="url(#warm)" opacity=".2" /><path d={path} fill="none" stroke="url(#warm)" stroke-width="3.6" stroke-linecap="round" />
          <path d="M{spot.x} {spot.y}V104" stroke="#fff" stroke-width="1.4" stroke-dasharray="3 4" opacity=".6" /><circle cx={spot.x} cy={spot.y} r="6.5" fill="#fff" stroke="#1a2333" stroke-width="3" />
          {#each [0, 360, 720, 1080, 1440] as at (at)}<text x={(at / 1440) * 384} y="124" text-anchor={at === 0 ? "start" : at === 1440 ? "end" : "middle"}>{clockText(at, h24)}</text>{/each}
        </svg>
      </div>
    {/if}
  </div>
</div>

<style>
  .wx {
    position: absolute;
    inset: 0;
    overflow: hidden;
    color: #fff;
    background: linear-gradient(#1f6fc4, #5aa6e4 55%, #a9d2f0);
  }
  .low {
    background: linear-gradient(#2c3f77, #a8648a 48%, #f5a86d);
  }
  .night {
    background: linear-gradient(#070b1d, #18224c 60%, #3a3f73);
  }
  .wx.cloud,
  .wx.fog {
    background: linear-gradient(#4a5f79, #7e93a8 60%, #aab8c4);
  }
  .wx.rain,
  .wx.storm {
    background: linear-gradient(#1d2a3c, #3c5167 60%, #5d7388);
  }
  .wx.snow {
    background: linear-gradient(#4f7197, #92afc9 60%, #d3e0ec);
  }
  .wx.night.cloud,
  .wx.night.fog,
  .wx.night.snow {
    background: linear-gradient(#10172a, #2a3550 60%, #46526d);
  }
  .wx.night.rain,
  .wx.night.storm {
    background: linear-gradient(#080d17, #1a2536 60%, #2c3a4e);
  }
  .wx > i {
    position: absolute;
    pointer-events: none;
  }
  .orb {
    width: 92px;
    height: 92px;
    margin: -46px 0 0 -46px;
    border-radius: 50%;
    background: radial-gradient(#fffbe8, #ffe79c 62%, #ffd873);
    box-shadow: 0 0 60px 26px rgba(255, 232, 160, 0.5), 0 0 170px 80px rgba(255, 222, 140, 0.28);
  }
  .night .orb {
    width: 66px;
    height: 66px;
    background: radial-gradient(circle at 36% 34%, #fdfdf6, #d8dcec 70%, #b9c0da);
    box-shadow: 0 0 50px 12px rgba(205, 215, 255, 0.28);
  }
  .star {
    width: 2.5px;
    height: 2.5px;
    border-radius: 50%;
    background: #fff;
  }
  .wx > .cloud {
    width: 420px;
    height: 120px;
    border-radius: 60px;
    background: radial-gradient(closest-side, rgba(255, 255, 255, 0.62), rgba(255, 255, 255, 0));
    filter: blur(6px);
    animation: float 34s ease-in-out infinite alternate;
  }
  .wx > .a {
    left: -140px;
    top: 90px;
  }
  .wx > .b {
    left: 130px;
    top: 170px;
    width: 460px;
    animation-duration: 46s;
    animation-direction: alternate-reverse;
  }
  .wx > .c {
    left: -60px;
    top: 290px;
    width: 520px;
    opacity: 0.6;
    animation-duration: 58s;
  }
  .rain > .cloud,
  .storm > .cloud {
    background: radial-gradient(closest-side, rgba(20, 28, 42, 0.75), rgba(20, 28, 42, 0));
  }
  .drop {
    top: -40px;
    width: 1.6px;
    height: 34px;
    border-radius: 1px;
    background: linear-gradient(transparent, rgba(205, 228, 255, 0.65));
    animation: rain linear infinite;
  }
  .flake {
    top: -10px;
    width: 6px;
    height: 6px;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.9);
    animation: snow linear infinite;
  }
  .flash {
    inset: 0;
    background: #dfe9ff;
    opacity: 0;
    animation: flash 9s linear infinite;
  }
  .still > i {
    animation-play-state: paused;
  }
  @keyframes float {
    to {
      transform: translateX(90px);
    }
  }
  @keyframes rain {
    to {
      transform: translate(-60px, 1000px);
    }
  }
  @keyframes snow {
    to {
      transform: translate(50px, 990px);
    }
  }
  @keyframes flash {
    0%,
    91%,
    94%,
    100% {
      opacity: 0;
    }
    92% {
      opacity: 0.4;
    }
    95.5% {
      opacity: 0.24;
    }
  }
  .flow {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    gap: 12px;
    padding: 0 16px 42px;
    overflow: hidden auto;
  }
  .flow > * {
    flex: none;
  }
  .main {
    position: relative;
    display: grid;
    justify-items: center;
    margin: 0 0 auto;
    padding: 84px 0 26px;
    text-shadow: 0 2px 18px rgba(10, 20, 40, 0.35);
  }
  h2 {
    font: 600 25px var(--head);
  }
  strong {
    margin-left: 30px;
    font: 500 138px/1.1 var(--head);
    letter-spacing: -6px;
  }
  .main p {
    font: 600 22px/1.4 var(--head);
  }
  .main small {
    font-size: 16.5px;
    font-weight: 500;
  }
  .card {
    position: relative;
    border-radius: 26px;
    padding: 16px 18px;
    background: rgba(14, 24, 44, 0.36);
  }
  .out {
    display: flex;
    gap: 11px;
    align-items: center;
    font-weight: 500;
    color: #ffd98c;
  }
  h3 {
    margin-bottom: 10px;
    font: 500 14px var(--body);
    color: rgba(255, 255, 255, 0.8);
  }
  svg {
    display: block;
    width: 100%;
  }
  text {
    font: 500 12.5px var(--body);
    fill: rgba(255, 255, 255, 0.75);
  }
  .strip {
    padding: 0;
  }
  .hours {
    display: flex;
    gap: 20px;
    padding: 16px 20px;
    overflow: auto hidden;
    -webkit-mask: linear-gradient(90deg, transparent, #000 20px, #000 calc(100% - 44px), transparent);
    mask: linear-gradient(90deg, transparent, #000 20px, #000 calc(100% - 44px), transparent);
  }
  .hours span {
    flex: none;
    display: grid;
    justify-items: center;
    min-width: 42px;
  }
  .card small {
    font-size: 13.5px;
    color: rgba(255, 255, 255, 0.78);
  }
  .card b {
    font: 600 20px var(--head);
  }
  .hours small {
    margin-bottom: 6px;
  }
  em {
    height: 19px;
    font: 600 12.5px/19px var(--head);
    color: #8fd2ff;
  }
  .week {
    padding: 6px 18px;
  }
  .week > div {
    display: grid;
    grid-template-columns: 104px 30px 42px 34px 1fr 38px;
    align-items: center;
    height: 47px;
  }
  .week > div + div {
    border-top: 1px solid rgba(255, 255, 255, 0.12);
  }
  .week b {
    font: 500 16px var(--body);
  }
  .week em {
    padding-left: 6px;
  }
  .week small,
  .week span {
    text-align: right;
    font: 600 16px var(--head);
  }
  .scale {
    position: relative;
    height: 5px;
    margin-left: 11px;
    border-radius: 3px;
    background: rgba(255, 255, 255, 0.16);
  }
  .scale i {
    position: absolute;
    top: 0;
    bottom: 0;
    min-width: 5px;
    border-radius: 3px;
    background: linear-gradient(90deg, #7cc4ff, #ffc46b);
  }
  .facts {
    display: flex;
    justify-content: space-between;
    font-size: 13.5px;
  }
  .facts small {
    display: block;
  }
  .facts b {
    font-size: 24px;
  }
  .credit {
    text-align: center;
    font-size: 12.5px;
    color: rgba(255, 255, 255, 0.72);
  }
</style>
