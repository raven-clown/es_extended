<script>
  import Icon from "../components/Icon.svelte";
  import { calls, front, RINGING } from "../lib/calls.svelte.js";
  import { drag } from "../lib/drag.js";
  import { fold } from "../lib/motion.js";
  import { appById, can, openApp, phone, realMinute, setLight, t, unlock, wallUrl } from "../lib/phone.svelte.js";
  import { clockText } from "../lib/rules.js";
  import Small from "../components/music/Small.svelte";
  import { music } from "../lib/music.svelte.js";
  import Notice from "./Notice.svelte";

  let up = $state(0);
  let pulling = $state(false);
  const s = $derived(phone.settings);
  const city = $derived(phone.city.minute);
  const gameFirst = $derived(s?.clock === "game" && city != null);
  const big = $derived(clockText(gameFirst ? city : realMinute(), s?.hour24 !== false));
  const other = $derived(gameFirst ? t("here_time", clockText(realMinute(), s?.hour24 !== false)) : city == null ? "" : t("city_time", clockText(city, s?.hour24 !== false)));
  const date = $derived(new Date(phone.now).toLocaleDateString(t("date_locale"), { weekday: "long", day: "numeric", month: "long" }));

  const pull = {
    start: (e) => !e.target.closest(".quick, .list, .tune"),
    move: (by) => {
      pulling = true;
      up = Math.min(0, by.y);
    },
    end: (by, { moved }) => {
      pulling = false;
      up = 0;
      if (!moved || by.y < -90) unlock();
    },
  };
  const key = (e) => {
    if ((e.key !== "Enter" && e.key !== " ") || e.target.closest?.("button")) return;
    const call = front() && (calls.big || front().state === RINGING);
    if (phone.shown && !phone.code && !phone.panel && !phone.ring && !call) unlock();
  };
</script>

<svelte:window onkeydown={key} />

<div class="lock" class:pulling style:transform="translateY({up}px)" use:drag={pull}>
  <img src={wallUrl(s?.lock)} alt="" />
  <div class="time">
    <p>{date}</p>
    <strong>{big}</strong>
    {#if other}<span class="gl">{other}</span>{/if}
  </div>
  {#if music.song}<div class="tune"><Small /></div>{/if}
  <div class="list" class:short={music.song}>
    {#each phone.notices.slice(0, 12) as notice (notice.id)}
      <div out:fold={{}}><Notice {notice} secret /></div>
    {/each}
  </div>
  <div class="quick">
    {#if can("light")}<button class="rnd gl press" class:lit={phone.light} onclick={() => setLight(!phone.light)} aria-label={t("torch")} aria-pressed={phone.light}><Icon name="torch" size={28} solid={phone.light} /></button>{:else}<span></span>{/if}
    {#if appById("camera")}<button class="rnd gl press" onclick={() => unlock(() => openApp("camera"))} aria-label={t("app_camera")}><Icon name="camera" size={28} /></button>
    {:else if appById("notes")}<button class="rnd gl press" onclick={() => unlock(() => openApp("notes", { page: "new" }))} aria-label={t("note_new")}><Icon name="edit" size={27} /></button>{/if}
  </div>
  <p class="hint2">{t("unlock_hint")}</p>
  <i class="hb"></i>
</div>

<style>
  .lock {
    position: absolute;
    inset: 0;
    color: #fff;
    overflow: hidden;
    transition: transform var(--d-lock) var(--ease);
  }
  .lock.pulling {
    transition: none;
  }
  img {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .time {
    position: absolute;
    left: 0;
    right: 0;
    top: 76px;
    display: grid;
    justify-items: center;
    text-shadow: 0 2px 22px rgba(0, 0, 0, 0.35);
  }
  .time p {
    font-size: 21px;
    font-weight: 600;
  }
  strong {
    font: 600 132px/1 var(--head);
    letter-spacing: -4px;
    color: rgba(255, 255, 255, 0.93);
  }
  .time span {
    margin-top: 12px;
    padding: 6px 16px;
    border-radius: 18px;
    font-weight: 500;
    font-size: 15.5px;
    text-shadow: none;
  }
  .list {
    position: absolute;
    left: 14px;
    right: 14px;
    top: 330px;
    bottom: 138px;
    display: flex;
    flex-direction: column;
    gap: 9px;
    overflow: hidden auto;
    padding: 40px 0 6px;
    -webkit-mask: linear-gradient(transparent, #000 40px, #000 calc(100% - 14px), transparent);
    mask: linear-gradient(transparent, #000 40px, #000 calc(100% - 14px), transparent);
  }
  .tune {
    position: absolute;
    left: 14px;
    right: 14px;
    bottom: 126px;
  }
  .list.short {
    bottom: 280px;
  }
  .list > div {
    flex: none;
  }
  .list > div:first-child {
    margin-top: auto;
  }
  .quick {
    position: absolute;
    left: 46px;
    right: 46px;
    bottom: 46px;
    display: flex;
    justify-content: space-between;
  }
  .quick button {
    width: 60px;
    height: 60px;
  }
  .quick .lit {
    color: #1b1d24;
    background: #fff;
  }
  .hint2 {
    position: absolute;
    left: 110px;
    right: 110px;
    bottom: 24px;
    text-align: center;
    font-size: 14px;
    font-weight: 500;
    opacity: 0.85;
    pointer-events: none;
  }
  .hb {
    position: absolute;
    left: 50%;
    bottom: 8px;
    width: 148px;
    height: 5px;
    margin-left: -74px;
    border-radius: 3px;
    background: rgba(255, 255, 255, 0.9);
  }
</style>
