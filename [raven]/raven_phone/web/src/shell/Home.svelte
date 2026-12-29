<script>
  import AppIcon from "../components/AppIcon.svelte";
  import Icon from "../components/Icon.svelte";
  import { deskCount } from "../lib/desk.svelte.js";
  import { drag } from "../lib/drag.js";
  import { fade } from "../lib/motion.js";
  import { appById, arrange, can, change, hide, openApp, phone, place, realMinute, t } from "../lib/phone.svelte.js";
  import { FIRST_PAGE, PER_PAGE, clockText, move } from "../lib/rules.js";
  import { loadForecast, nowDegrees, nowType, today } from "../lib/wx.svelte.js";
  import Finder from "./Finder.svelte";

  // Requests of the own service wait in the messages
  const badge = (id) => (phone.badges[id] || 0) + (id === "messages" ? deskCount() : 0);

  const WIDE = 440;
  const s = $derived(phone.settings);
  let page = $state(0);
  let shift = $state(0);
  let pulling = $state(false);
  let held = $state(null);
  let draft = $state(null);
  let press = null;
  let edge = null;

  const wide = $derived(!!s?.widgets && can("widgets"));
  const spots = $derived(draft || place());
  const pages = $derived(phone.edit && spots.pages.length < 6 && spots.pages[spots.pages.length - 1].length ? [...spots.pages, []] : spots.pages);
  const cells = $derived(pages.flatMap((ids, at) => ids.map((id, i) => ({ id, page: at, i }))));
  $effect(() => {
    if (page >= pages.length) page = pages.length - 1;
  });

  const top = (at) => (at === 0 && wide ? 300 : 84);
  const cellX = (i) => 18 + (i % 4) * 101;
  const cellY = (at, i) => top(at) + Math.floor(i / 4) * 109;
  const type = $derived(nowType());
  const range = $derived(today());
  const minute = $derived(phone.city.minute);
  // The sky is the one outside, so its night is too
  const dusk = $derived(realMinute() < 360 || realMinute() >= 1140);
  $effect(() => {
    if (phone.shown && phone.booted && wide && phone.city.degrees != null) loadForecast(3600000);
  });

  function tap(id, e) {
    if (phone.edit) return;
    const tile = e.currentTarget.querySelector(".ti");
    const box = tile.getBoundingClientRect();
    const all = tile.closest(".screen").getBoundingClientRect();
    const k = all.width / WIDE;
    openApp(id, { from: { x: (box.left - all.left) / k, y: (box.top - all.top) / k, size: box.width / k } });
  }

  const target = (x, y) => {
    if (y > 800) return { page: "dock", i: Math.min(3, Math.max(0, Math.floor((x - 18) / 101))) };
    const i = Math.max(0, Math.floor((y - top(page)) / 109)) * 4 + Math.min(3, Math.max(0, Math.floor((x - 18) / 101)));
    return { page, i: Math.min(i, (page === 0 && wide ? FIRST_PAGE : PER_PAGE) - 1) };
  };
  const turn = (by) => {
    page = Math.min(pages.length - 1, Math.max(0, page + by));
  };

  const grip = (id) => ({
    start(e) {
      if (e.target.closest(".off")) return false;
      const cell = e.currentTarget.getBoundingClientRect();
      const all = e.currentTarget.closest(".home").getBoundingClientRect();
      const k = all.width / WIDE;
      press = { id, x: (cell.left - all.left) / k, y: (cell.top - all.top) / k };
      clearTimeout(press.timer);
      if (!phone.edit) press.timer = setTimeout(() => (phone.edit = true), 480);
    },
    move(by) {
      clearTimeout(press.timer);
      if (!phone.edit) return swipe.move(by);
      if (!held) draft = place();
      held = { id, x: press.x + by.x, y: press.y + by.y };
      const middle = { x: held.x + 50, y: held.y + 40 };
      const to = target(middle.x, middle.y);
      draft = move(draft, id, to.page, to.i);
      const side = middle.x < 26 ? -1 : middle.x > WIDE - 26 ? 1 : 0;
      if (side && !edge) edge = setTimeout(() => ((edge = null), turn(side)), 520);
      if (!side) edge = void clearTimeout(edge);
    },
    end(by, info) {
      clearTimeout(press?.timer);
      clearTimeout(edge);
      edge = null;
      if (held) {
        arrange(draft);
        held = null;
        draft = null;
      } else if (!phone.edit) swipe.end(by, info);
    },
  });

  const swipe = {
    start: (e) => !e.target.closest(".cell"),
    move(by) {
      pulling = true;
      const end = (page === 0 && by.x > 0) || (page === pages.length - 1 && by.x < 0);
      shift = end ? by.x * 0.25 : by.x;
    },
    end(by, { moved, speed }) {
      pulling = false;
      shift = 0;
      if (moved && (Math.abs(by.x) > 110 || (Math.abs(by.x) > 40 && Math.abs(by.x) / speed > 0.4)) && Math.abs(by.x) > Math.abs(by.y)) turn(by.x < 0 ? 1 : -1);
      else if (moved && by.y > 90 && Math.abs(by.y) > Math.abs(by.x)) phone.search = true;
    },
  };
  let rolled = 0;
  function roll(e) {
    if (Date.now() - rolled < 320 || pages.length < 2) return;
    rolled = Date.now();
    turn(Math.sign(e.deltaY || e.deltaX));
  }
</script>

{#if phone.booted && s}
  <div class="home" class:edit={phone.edit} inert={!!phone.app || phone.locked}>
    <div class="track" class:pulling use:drag={swipe} onwheel={roll} style:transform="translateX({shift - page * WIDE}px)" style:width="{pages.length * WIDE}px" role="presentation">
      {#if wide}
        <button class="wid time" onclick={() => !phone.edit && openApp("clock")} tabindex={page === 0 ? 0 : -1}>
          <small>{t("city")}</small>
          <strong>{minute == null ? "--:--" : clockText(minute, s.hour24)}</strong>
          <i class="track24"><i style:left="{((minute ?? 0) / 1440) * 100}%"></i></i>
          <span><b>{clockText(realMinute(), s.hour24)}</b> {t("here")}</span>
        </button>
        <button class="wid sky {type?.sky || 'cloud'}" class:night={dusk} onclick={() => !phone.edit && openApp("weather")} tabindex={page === 0 ? 0 : -1}>
          {#if type}
            <small>{t(type.sky === "sun" && dusk ? "sky_night" : `sky_${type.sky}`)}</small>
            <strong>{nowDegrees()}°</strong>
            <span>{range ? t("weather_range", `${range.low}°`, `${range.high}°`) : ""}</span>
          {:else}<span class="none">{t("weather_none")}</span>{/if}
        </button>
      {/if}
      {#each cells as cell (cell.id)}
        {@const app = appById(cell.id)}
        {#if app}
          <div class="cell" class:gone={held?.id === cell.id} style:transform="translate({cell.page * WIDE + cellX(cell.i)}px, {cellY(cell.page, cell.i)}px)" use:drag={grip(cell.id)}>
            <button class="ap" onclick={(e) => tap(cell.id, e)} tabindex={cell.page === page ? 0 : -1}>
              <AppIcon {app} />
              <span class="cut">{app.label}</span>
              {#if badge(cell.id)}<em>{badge(cell.id)}</em>{/if}
            </button>
            {#if phone.edit}<button class="off" transition:fade={{}} onclick={() => hide(cell.id)} aria-label={t("remove")}><Icon name="minus" size={15} width={3} /></button>{/if}
          </div>
        {/if}
      {/each}
    </div>

    <div class="mid">
      {#if phone.edit}
        <button class="gl pill press" onclick={() => (phone.edit = false)}>{t("home_done")}</button>
        {#if can("widgets")}<button class="gl pill press" onclick={() => change({ widgets: !wide })}>{t("set_widgets")}</button>{/if}
      {:else if pages.length > 1}
        <button class="gl pill press dots" onclick={() => (phone.search = true)} aria-label={t("search")}><Icon name="search" size={15} width={2.6} />{#each pages as _, i (i)}<i class:on={i === page}></i>{/each}</button>
      {:else}
        <button class="gl pill press" onclick={() => (phone.search = true)}><Icon name="search" size={15} width={2.6} />{t("search")}</button>
      {/if}
    </div>

    <div class="gl dock">
      {#each spots.dock as id, i (id)}
        {@const app = appById(id)}
        {#if app}
          <div class="cell docked" class:gone={held?.id === id} style:transform="translate({(4 - spots.dock.length) * 50.5 + 5 + i * 101}px, 17px)" use:drag={grip(id)}>
            <button class="ap" onclick={(e) => tap(id, e)} aria-label={app.label}>
              <AppIcon {app} />
              {#if badge(id)}<em>{badge(id)}</em>{/if}
            </button>
          </div>
        {/if}
      {/each}
    </div>

    {#if held && appById(held.id)}<div class="ghost" style:transform="translate({held.x + 16}px, {held.y}px) scale(1.1)"><AppIcon app={appById(held.id)} /></div>{/if}
  </div>
  {#if phone.search}<Finder />{/if}
{/if}

<style>
  .home {
    position: absolute;
    inset: 0;
    overflow: hidden;
    color: #fff;
  }
  .track {
    position: absolute;
    inset: 0;
    transition: transform var(--d-app) var(--ease);
    touch-action: none;
  }
  .track.pulling {
    transition: none;
  }
  .cell {
    position: absolute;
    left: 0;
    top: 0;
    width: 101px;
    transition: transform var(--d-icons) var(--ease), opacity var(--dur-fast) var(--ease);
  }
  .cell.gone {
    opacity: 0.25;
  }
  .ap {
    position: relative;
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 6px;
    width: 100%;
    font-size: 13px;
    font-weight: 500;
    line-height: 1.45;
    text-shadow: 0 1px 4px rgba(0, 0, 0, 0.55);
  }
  .ap :global(.ti) {
    transition: transform var(--dur-fast) var(--ease), filter var(--dur-fast) var(--ease);
  }
  .ap:active :global(.ti) {
    transform: scale(0.94);
    filter: brightness(0.85);
  }
  .edit .ap :global(.ti) {
    transform: scale(0.93);
  }
  .ap > span {
    max-width: 97px;
  }
  em {
    position: absolute;
    top: -7px;
    left: 50%;
    margin-left: 19px;
    min-width: 24px;
    height: 24px;
    padding: 0 7px;
    border-radius: 12px;
    font: 600 14px/24px var(--head);
    text-align: center;
    text-shadow: none;
    background: #0aaffb;
    box-shadow: 0 2px 5px rgba(0, 0, 0, 0.35);
  }
  .off {
    position: absolute;
    left: 8px;
    top: -8px;
    display: grid;
    place-items: center;
    width: 27px;
    height: 27px;
    border-radius: 50%;
    color: #1c1f28;
    background: rgba(245, 246, 250, 0.95);
    box-shadow: 0 3px 8px rgba(0, 0, 0, 0.4);
  }
  .wid {
    position: absolute;
    top: 76px;
    width: 186px;
    height: 192px;
    padding: 18px 20px;
    border-radius: 30px;
    display: flex;
    flex-direction: column;
    overflow: hidden;
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.25), 0 14px 26px -14px rgba(0, 0, 0, 0.7);
  }
  .wid small {
    font-size: 14.5px;
    font-weight: 500;
    color: rgba(255, 255, 255, 0.78);
  }
  .wid strong {
    font: 600 48px/1.15 var(--head);
    letter-spacing: -1.4px;
  }
  .wid span {
    margin-top: auto;
    font-size: 14.5px;
    color: rgba(255, 255, 255, 0.85);
  }
  .wid span b {
    font: 600 16px var(--head);
    color: #fff;
  }
  .time {
    left: 24px;
    background: linear-gradient(170deg, #23262f, #101218);
  }
  .track24 {
    position: relative;
    display: block;
    height: 6px;
    margin-top: 16px;
    border-radius: 3px;
    background: linear-gradient(90deg, #2c3c74, #6b5b93 22%, #f2a65e 27%, #ffdf8e 50%, #f09a55 74%, #54487f 80%, #2c3c74);
  }
  .track24 i {
    position: absolute;
    top: -4px;
    width: 14px;
    height: 14px;
    margin-left: -7px;
    border-radius: 50%;
    background: #fff;
    box-shadow: 0 0 0 4px #1a1d24;
    transition: left 600ms linear;
  }
  .sky {
    left: 230px;
    background: linear-gradient(170deg, #2b7fd2, #79bbea);
  }
  .sky.cloud,
  .sky.fog {
    background: linear-gradient(170deg, #55687f, #93a4b5);
  }
  .sky.rain,
  .sky.storm {
    background: linear-gradient(170deg, #26364b, #57718b);
  }
  .sky.snow {
    background: linear-gradient(170deg, #5d7ea3, #b9d0e4);
  }
  .sky.night {
    background: linear-gradient(170deg, #0e1736, #37427a);
  }
  .sky strong {
    font-size: 58px;
  }
  .none {
    font-size: 15px;
  }
  .mid {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 132px;
    display: flex;
    justify-content: center;
    gap: 9px;
  }
  .pill {
    display: flex;
    align-items: center;
    gap: 7px;
    height: 35px;
    padding: 0 16px;
    border-radius: 18px;
    font-size: 14px;
    font-weight: 500;
  }
  .dots i {
    width: 7px;
    height: 7px;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.4);
    transition: background-color var(--dur) var(--ease);
  }
  .dots i.on {
    background: #fff;
  }
  .dock {
    position: absolute;
    left: 13px;
    right: 13px;
    bottom: 14px;
    height: 102px;
    border-radius: 50px;
  }
  .ghost {
    position: absolute;
    left: 0;
    top: 0;
    z-index: 4;
    pointer-events: none;
    filter: drop-shadow(0 18px 18px rgba(0, 0, 0, 0.5));
  }
</style>
