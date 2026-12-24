<script>
  import Empty from "../components/Empty.svelte";
  import Icon from "../components/Icon.svelte";
  import Page from "../components/Page.svelte";
  import Row from "../components/Row.svelte";
  import Segment from "../components/Segment.svelte";
  import Wheel from "../components/Wheel.svelte";
  import { clock, keep } from "../lib/clock.svelte.js";
  import { phone, realMinute, t } from "../lib/phone.svelte.js";
  import { clockText, spanText } from "../lib/rules.js";

  let { active } = $props();
  let tab = $state("alarms");
  let form = $state(null);
  let hm = $state({ h: 0, m: 5, s: 0 });
  let now = $state(Date.now());
  const most = phone.cfg.limits;
  const h24 = $derived(phone.settings.hour24);
  const alarms = $derived([...clock.alarms].sort((a, b) => a.at - b.at));
  // Monday first, a bit for each day with Sunday as the first
  const days = [1, 2, 3, 4, 5, 6, 0].map((d) => ({ bit: 1 << d, short: new Date(2023, 0, 1 + d).toLocaleDateString(t("date_locale"), { weekday: "narrow" }), name: new Date(2023, 0, 1 + d).toLocaleDateString(t("date_locale"), { weekday: "short" }) }));
  const when = (a) => (!a.days ? t("alarm_once") : a.days === 127 ? t("alarm_daily") : days.filter((d) => a.days & d.bit).map((d) => d.name).join(" "));

  const running = $derived(clock.timers.some((v) => v.ends) || clock.watch.from !== null);
  $effect(() => {
    if (!active || !phone.shown || !running) return;
    let frame;
    const step = () => {
      now = Date.now();
      frame = requestAnimationFrame(step);
    };
    step();
    return () => cancelAnimationFrame(frame);
  });

  const newAlarm = () => (form = { id: null, at: (Math.floor(realMinute() / 5) * 5 + 480) % 1440, days: 0, city: false, label: "" });
  function saveAlarm() {
    const { id, at, days: d, city, label } = form;
    const next = { id: id ?? Date.now(), at, days: d, city, label: label.trim(), on: true, snooze: 0 };
    clock.alarms = [...clock.alarms.filter((a) => a.id !== id), next];
    form = null;
    keep();
  }
  function dropAlarm() {
    clock.alarms = clock.alarms.filter((a) => a.id !== form.id);
    form = null;
    keep();
  }
  function flip(alarm) {
    const a = clock.alarms.find((v) => v.id === alarm.id);
    a.on = !a.on;
    a.snooze = 0;
    keep();
  }

  const length = $derived((hm.h * 3600 + hm.m * 60 + hm.s) * 1000);
  function startTimer(total = length) {
    if (!total || clock.timers.length >= most.timers) return;
    now = Date.now();
    clock.timers = [{ id: now, total, ends: now + total, left: null, label: "" }, ...clock.timers];
    keep();
  }
  function pause(v) {
    now = Date.now();
    if (v.ends) Object.assign(v, { left: v.ends - now, ends: null });
    else Object.assign(v, { ends: now + v.left, left: null });
    keep();
  }
  const rest = (v) => (v.ends ? Math.max(0, v.ends - now) : v.left);
  const dropTimer = (v) => {
    clock.timers = clock.timers.filter((x) => x.id !== v.id);
    keep();
  };

  const gone = $derived(clock.watch.gone + (clock.watch.from === null ? 0 : Math.max(0, now - clock.watch.from)));
  function watchGo() {
    const w = clock.watch;
    now = Date.now();
    if (w.from === null) w.from = now;
    else Object.assign(w, { gone: w.gone + now - w.from, from: null });
    keep();
  }
  function watchLap() {
    if (clock.watch.from === null) clock.watch = { from: null, gone: 0, laps: [] };
    else clock.watch.laps = [gone, ...clock.watch.laps].slice(0, 99);
    keep();
  }
  const lap = (i) => clock.watch.laps[i] - (clock.watch.laps[i + 1] || 0);
  const marks = Array.from({ length: 60 }, (_, i) => i);
</script>

<Page title={t("app_clock")}>
  {#snippet right()}{#if tab === "alarms"}<button class="rnd bar press" style="width:46px;height:46px" onclick={newAlarm} disabled={clock.alarms.length >= most.alarms} aria-label={t("alarm_new")}><Icon name="plus" size={25} width={2} /></button>{/if}{/snippet}
  <Segment value={tab} onchange={(v) => (tab = v)} options={[{ value: "alarms", label: t("clock_alarms") }, { value: "timers", label: t("clock_timers") }, { value: "watch", label: t("clock_watch") }]} />

  {#if tab === "alarms"}
    {#if !alarms.length}
      <Empty icon="bell" title={t("alarm_none")} text={t("alarm_none_text")}><button class="btn main press" onclick={newAlarm}>{t("alarm_new")}</button></Empty>
    {:else}
      <div class="alarms">
        {#each alarms as a (a.id)}
          <div class="alarm" class:off={!a.on}>
            <button onclick={() => (form = { ...a })}>
              <strong>{clockText(a.at, h24)}</strong>
              <span>{a.label ? `${a.label}, ` : ""}{when(a)}</span>
              {#if a.city}<em><Icon name="city" size={15} width={2} />{t("alarm_city")}</em>{/if}
            </button>
            <button class="sw" class:on={a.on} role="switch" aria-checked={a.on} aria-label={t("alarm")} onclick={() => flip(a)}></button>
          </div>
        {/each}
      </div>
    {/if}
  {:else if tab === "timers"}
    <div class="wheels">
      <Wheel value={hm.h} count={24} label={t("hours")} onchange={(v) => (hm.h = v)} />
      <Wheel value={hm.m} count={60} label={t("minutes")} onchange={(v) => (hm.m = v)} />
      <Wheel value={hm.s} count={60} label={t("seconds")} onchange={(v) => (hm.s = v)} />
    </div>
    <button class="btn main press wide" onclick={() => startTimer()} disabled={!length || clock.timers.length >= most.timers}>{t("timer_start")}</button>
    <div class="fast">{#each phone.cfg.alarm.quick as m (m)}<button class="press" onclick={() => startTimer(m * 60000)} disabled={clock.timers.length >= most.timers}>{m} {t("minutes")}</button>{/each}</div>
    {#each clock.timers as v (v.id)}
      <div class="timer">
        <svg width="62" height="62" viewBox="0 0 62 62"><circle cx="31" cy="31" r="27" fill="none" stroke="var(--card2)" stroke-width="5" /><circle cx="31" cy="31" r="27" fill="none" stroke="#ffb03a" stroke-width="5" stroke-linecap="round" pathLength="100" stroke-dasharray="{(rest(v) / v.total) * 100} 100" transform="rotate(-90 31 31)" /></svg>
        <span><strong>{spanText(rest(v) + (v.ends ? 999 : 0))}</strong>{spanText(v.total)}</span>
        <button class="rnd press" onclick={() => pause(v)} aria-label={t(v.ends ? "timer_pause" : "timer_go_on")}><Icon name={v.ends ? "pause" : "play"} size={23} width={v.ends ? 3 : 1.6} solid={!v.ends} /></button>
        <button class="rnd press" onclick={() => dropTimer(v)} aria-label={t("remove")}><Icon name="x" size={22} width={2.2} /></button>
      </div>
    {:else}<p class="hint mid">{t("timer_none", most.timers)}</p>{/each}
  {:else}
    <div class="dial">
      <svg viewBox="0 0 300 300">
        {#each marks as i (i)}<path d="M150 {i % 5 ? 12 : 10}V{i % 5 ? 21 : 27}" transform="rotate({i * 6} 150 150)" stroke={i % 5 ? "var(--tx3)" : "var(--tx)"} stroke-width={i % 5 ? 1.6 : 3} stroke-linecap="round" />{/each}
        <g transform="rotate({(gone / 60000) * 360} 150 150)"><path d="M150 172V16" stroke="#0aaffb" stroke-width="2.4" stroke-linecap="round" opacity=".9" /><circle cx="150" cy="16" r="4.500" fill="#0aaffb" /></g>
      </svg>
      <strong>{spanText(gone, true)}</strong>
    </div>
    <div class="two">
      <button class="btn press" onclick={watchLap} disabled={gone === 0}>{t(clock.watch.from === null ? "watch_reset" : "watch_lap")}</button>
      <button class="btn press" class:main={clock.watch.from === null} class:bad={clock.watch.from !== null} onclick={watchGo}>{t(clock.watch.from === null ? "watch_start" : "watch_stop")}</button>
    </div>
    {#if clock.watch.laps.length}<div class="group">{#each clock.watch.laps as total, i (clock.watch.laps.length - i)}<Row label={t("lap", clock.watch.laps.length - i)} text={spanText(total, true)} value={spanText(lap(i), true)} />{/each}</div>{/if}
  {/if}
</Page>

{#if form}
  <Page title={t(form.id ? "alarm_edit" : "alarm_new")} onback={() => (form = null)}>
    {#snippet foot()}<button class="btn main press wide" onclick={saveAlarm}>{t("save")}</button>{/snippet}
    <div class="wheels big">
      <Wheel value={Math.floor(form.at / 60)} count={24} onchange={(v) => (form.at = v * 60 + (form.at % 60))} /><b>:</b>
      <Wheel value={form.at % 60} count={60} onchange={(v) => (form.at = Math.floor(form.at / 60) * 60 + v)} />
    </div>
    <div class="days">{#each days as d (d.bit)}<button class="rnd press" class:blue={form.days & d.bit} aria-pressed={(form.days & d.bit) !== 0} aria-label={d.name} onclick={() => (form.days ^= d.bit)}>{d.short}</button>{/each}</div>
    <p class="hint mid">{when(form)}</p>
    <div class="group" style="margin-top:20px">
      <label class="field"><span>{t("alarm_label")}</span><input bind:value={form.label} maxlength="40" placeholder={t("alarm")} /></label>
    </div>
    <div class="group" style="margin-top:14px"><Row icon="city" label={t("alarm_city")} text={t("alarm_city_text")} on={form.city} onclick={() => (form.city = !form.city)} /></div>
    {#if form.id}<div class="group" style="margin-top:22px"><Row label={t("delete")} bad onclick={dropAlarm} /></div>{/if}
  </Page>
{/if}

<style>
  strong {
    font-family: var(--head);
    font-weight: 600;
    letter-spacing: -0.8px;
  }
  .alarms {
    margin-top: 12px;
  }
  .alarm {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding: 12px 6px 14px;
    border-bottom: 1px solid var(--line);
  }
  .alarm > button:first-child {
    flex: 1;
    display: block;
    color: var(--tx);
    transition: color var(--dur) var(--ease);
  }
  .alarm.off > button:first-child {
    color: var(--tx3);
  }
  .alarm strong {
    display: block;
    font-size: 56px;
    line-height: 1.12;
    letter-spacing: -1.8px;
  }
  .alarm span {
    font-size: calc(15px * var(--t));
  }
  em {
    display: flex;
    align-items: center;
    gap: 6px;
    margin-top: 3px;
    font-style: normal;
    font-size: 13.5px;
    color: var(--link);
  }
  .off em {
    color: inherit;
  }
  .sw {
    position: relative;
    width: 58px;
    height: 34px;
    border-radius: 17px;
    background: var(--card2);
    box-shadow: inset 0 0 0 1px var(--line);
    transition: background-color var(--dur) var(--ease);
  }
  .sw::after {
    content: "";
    position: absolute;
    left: 3px;
    top: 3px;
    width: 28px;
    height: 28px;
    border-radius: 50%;
    background: #fff;
    box-shadow: 0 3px 6px rgba(0, 0, 0, 0.3);
    transition: transform var(--dur) var(--ease);
  }
  .sw.on {
    background-color: #0a9cf2;
  }
  .sw.on::after {
    transform: translateX(24px);
  }
  .wheels {
    display: flex;
    justify-content: center;
    align-items: center;
    gap: 2px;
    margin: 8px 0 6px;
    background: linear-gradient(var(--card), var(--card)) center / 100% 50px no-repeat;
    border-radius: 16px;
  }
  .wheels b {
    font: 600 30px var(--head);
  }
  .wheels.big {
    gap: 14px;
  }
  .wide {
    width: 100%;
  }
  .fast {
    display: flex;
    justify-content: space-between;
    margin: 12px 0 18px;
  }
  .fast button {
    padding: 8px 13px;
    border-radius: 14px;
    font-weight: 500;
    font-size: 14px;
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .timer {
    display: flex;
    align-items: center;
    gap: 14px;
    padding: 14px 16px;
    margin-top: 10px;
    border-radius: 22px;
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .timer span {
    flex: 1;
    font-size: 13.5px;
    line-height: 1.3;
    color: var(--tx2);
  }
  .timer strong {
    display: block;
    font-size: 31px;
    line-height: 1.2;
    color: var(--tx);
  }
  .timer .rnd {
    width: 46px;
    height: 46px;
    background: var(--card2);
  }
  .mid {
    text-align: center;
  }
  .dial {
    position: relative;
    display: grid;
    place-items: center;
    width: 330px;
    margin: 26px auto 24px;
  }
  .dial svg {
    width: 330px;
    filter: drop-shadow(0 14px 22px rgba(0, 0, 0, 0.25));
  }
  .dial strong {
    position: absolute;
    top: 196px;
    padding: 0 10px;
    font-size: 43px;
    line-height: 1.2;
    background: var(--bg);
    border-radius: 12px;
  }
  .two {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 12px;
    margin-bottom: 18px;
  }
  .days {
    display: flex;
    justify-content: space-between;
    margin-top: 12px;
  }
  .days button {
    width: 48px;
    height: 48px;
    text-align: center;
    font-weight: 600;
  }
  .days button:not(.blue) {
    background: var(--card);
    box-shadow: var(--card-hi);
  }
</style>
