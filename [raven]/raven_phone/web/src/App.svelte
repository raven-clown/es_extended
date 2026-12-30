<script>
  import { onMount, untrack } from "svelte";
  import { inGame, onGame, send, setMock } from "./lib/nui.js";
  import { cityMinute, load as loadClock } from "./lib/clock.svelte.js";
  import { applyMotion, can, dropUnsaved, goHome, isDark, lockPhone, notify, phone, putAway, quietAt, t, vibrates, visit } from "./lib/phone.svelte.js";
  import { calls, onCalls, shows, tone } from "./lib/calls.svelte.js";
  import { forgetChats, onLive, onPlanned } from "./lib/chats.svelte.js";
  import { forgetDesk, onDesk, onDesks } from "./lib/desk.svelte.js";
  import { forgetWork, onWork } from "./lib/work.svelte.js";
  import { bank, forgetBank, onBank, onBanks } from "./lib/bank.svelte.js";
  import { forgetBills, onBill } from "./lib/bills.svelte.js";
  import { forgetEnvelopes, onEnvelope } from "./lib/envelopes.svelte.js";
  import { forgetDues, onDue, onDueCard, onDues } from "./lib/dues.svelte.js";
  import { forgetShare, onShare } from "./lib/share.svelte.js";
  import { aim, forgetShops } from "./lib/shops.svelte.js";
  import { forgetFeed, onFeed } from "./lib/feed.svelte.js";
  import { forgetMusic, hearMusic, holdMusic, music, musicVolume, stopMusic } from "./lib/music.svelte.js";
  import { forgetStories } from "./lib/stories.svelte.js";
  import { setPlayer } from "./lib/tube.js";
  import { forgetPlans, onPlan, plansChanged } from "./lib/plans.svelte.js";
  import { forgetPeople } from "./lib/people.svelte.js";
  import { forgetPhotos } from "./lib/photos.svelte.js";
  import { moves } from "./lib/motion.js";
  import { buzz, hearNear, onShake } from "./lib/sound.js";
  import { lens } from "./lib/lens.svelte.js";
  import Lens from "./components/camera/Lens.svelte";
  import Aim from "./components/share/Aim.svelte";
  import Screen from "./shell/Screen.svelte";

  let height = $state(window.innerHeight);
  let away = 0;
  const HEIGHT = 986;
  const scale = $derived((Math.min(1, height / 1080) * Math.max(1, height / 1080) * 0.86 * 1080 * (phone.device.size / 100)) / HEIGHT);
  const finish = $derived(phone.cfg?.finishes.find((f) => f.name === phone.settings?.finish) || phone.cfg?.finishes[0]);
  // The camera has the whole screen, the phone waits below it
  const up = $derived(phone.shown && !lens.on);
  const place = $derived(up ? 0 : phone.peek ? HEIGHT - 232 : HEIGHT + 90);

  function onOpen(light) {
    phone.now = Date.now();
    phone.light = !!light && can("light");
    phone.shown = true;
    phone.peek = false;
    phone.banner = null;
    calls.big = true;
    if (aim.waits) return;
    if (away && Date.now() - away < phone.cfg.lockAfter * 1000) return;
    goHome();
    lockPhone();
  }

  function onClose() {
    away = Date.now();
    phone.shown = false;
    phone.banner = null;
    phone.panel = null;
    if (phone.ring || shows()) phone.peek = true;
    document.activeElement?.blur?.();
  }

  const goTo = ({ id, page, data }) => visit(id, { page, data });

  function forget() {
    dropUnsaved();
    phone.notices = [];
    phone.badges = {};
    calls.history = null;
    forgetPeople();
    forgetChats();
    forgetPlans();
    forgetBank();
    forgetBills();
    forgetEnvelopes();
    forgetDues();
    forgetShare();
    forgetShops();
    forgetFeed();
    forgetStories();
    forgetMusic();
    forgetPhotos();
    forgetDesk();
    forgetWork();
  }
  onPlanned(plansChanged);

  let shaker = $state();
  onShake((long) => {
    const far = phone.cfg.vibrate.shake;
    if (far > 0 && moves()) shaker?.animate([0, -far, far, 0].map((x) => ({ transform: `translateX(${x}px)` })), { duration: 64, iterations: Math.max(1, Math.round(long / 64)) });
  });
  $effect(() => {
    if (phone.cfg) applyMotion(phone.settings?.still);
  });
  $effect(() => {
    if (phone.settings) [phone.settings.silent, phone.settings.vibrate, phone.settings.around].length && untrack(() => calls.now.length && tone());
  });

  $effect(() => {
    const talks = calls.now.length > 0;
    untrack(() => holdMusic("call", talks));
  });
  $effect(() => {
    const away = phone.ready && !phone.shown && !can("musicAway");
    untrack(() => holdMusic("away", away));
  });
  $effect(() => {
    const { volume } = phone.device;
    untrack(() => musicVolume(volume));
  });

  const on = {
    open: (m) => onOpen(m.light),
    close: onClose,
    boot({ data }) {
      const { settings, uid, number, name, about, picture, named, code } = data;
      phone.settings = { ...settings, mute: Array.isArray(settings.mute) ? {} : settings.mute };
      phone.me = { uid, number, name, about: about || "", picture: picture || null, named: named || null, code: code || null };
      phone.bank = data.bank === true;
      phone.wraps = data.wraps === true;
      phone.shops = data.shops === true;
      phone.dues = data.dues || null;
      if (data.sign || data.dues?.sign) bank.sign = data.sign || data.dues.sign;
      if (data.format) bank.format = data.format;
      phone.services = Array.isArray(data.services) ? data.services : null;
      if (data.work) onWork({ rows: data.work[0], quiet: data.work[1], now: data.work[2] });
      onDesks({ places: data.desks?.[0], rows: data.desks?.[1], done: data.desks?.[2] });
      phone.booted = true;
      phone.opened = [];
      phone.app = null;
      phone.locked = true;
      away = 0;
    },
    character(m) {
      phone.booted = false;
      phone.job = m.job || null;
      forget();
      phone.badges = m.badges && !Array.isArray(m.badges) ? m.badges : {};
      loadClock(m.clock);
    },
    logout() {
      onClose();
      phone.booted = false;
      forget();
      loadClock(null);
    },
    apps(m) {
      phone.addons = Array.isArray(m.apps) ? m.apps : [];
      if (m.gone) {
        if (phone.app === m.gone) goHome();
        phone.opened = phone.opened.filter((id) => id !== m.gone);
      }
    },
    city(m) {
      phone.city = { minute: m.minute, length: m.length, weather: m.weather || null, blackout: !!m.blackout, degrees: m.degrees ?? null };
      cityMinute(m.minute);
    },
    job: (m) => (phone.job = m.job),
    number: (m) => (phone.me.number = m.number),
    badge: (m) => (phone.badges = { ...phone.badges, [m.id]: m.count }),
    notice: (m) => notify(m.notice),
    calls: onCalls,
    live(m) {
      const run = { plan: onPlan, bank: onBank, bill: onBill, envelope: onEnvelope, due: onDue, duecard: onDueCard, share: onShare, feed: onFeed }[m.what];
      if (run) run(m.args, m.has);
      else onLive(m);
    },
    banks(m) {
      onBanks(m.on === true);
      forgetEnvelopes();
    },
    dues: (m) => onDues(m.on || null),
    desk: onDesk,
    desks: onDesks,
    work: onWork,
    // A notice of a job script, which shows it itself
    buzz: () => vibrates() && !quietAt() && !phone.tone && !phone.ring && buzz(phone.cfg.vibrate),
    goto: goTo,
    aim: (m) => Object.assign(aim, { on: m.on === true, ok: m.ok === true }),
    refresh: (m) => (phone.refresh = { ...m, seq: Math.random() }),
    near: (m) => hearNear(phone.cfg.tones, m),
    music: hearMusic,
    camera: (m) => window.dispatchEvent(new CustomEvent("phone:camera", { detail: m })),
    // The phone is not in the bag any more
    gone: () => music.song && stopMusic(),
    toApp: (m) => window.dispatchEvent(new CustomEvent("phone:to-app", { detail: m })),
  };

  onMount(() => {
    const off = onGame((m) => on[m.action]?.(m));
    const tick = setInterval(() => phone.shown && (phone.now = Date.now()), 1000);
    (async () => {
      if (import.meta.env.DEV && !inGame) {
        const { start } = await import("./lib/mock.js");
        start(setMock, (m) => on[m.action]?.(m));
      }
      const { locale, device, config } = await send("ready");
      phone.L = locale;
      phone.cfg = config;
      setPlayer(config.music.player);
      applyMotion();
      const { size, side, volume, brightness } = config.defaults;
      phone.device = { size, side, volume, brightness };
      try {
        Object.assign(phone.device, JSON.parse(device || "{}"));
      } catch {}
      phone.ready = true;
    })();
    return () => {
      off();
      clearInterval(tick);
    };
  });

  const isText = (el) => el?.matches?.("input:not([type=range]):not([type=file]), textarea");
  const typing = (value) => send("typing", { on: value });

  function key(e) {
    // Escape still held from leaving the camera does not close the phone as well
    if (!phone.shown || lens.on || (e.repeat && e.key === "Escape")) return;
    const text = isText(document.activeElement);
    if (e.key === "Escape") {
      if (text) document.activeElement.blur();
      else putAway();
    } else if (text && phone.cfg.key.length > 1 && e.key === phone.cfg.key) putAway();
  }
</script>

<svelte:window bind:innerHeight={height} onkeydown={key} onfocusin={(e) => isText(e.target) && typing(true)} onfocusout={(e) => isText(e.target) && typing(false)} />

{#if phone.ready}<Aim size={Math.max(0.8, height / 1080)} />{/if}
{#if phone.ready && lens.on}{#key lens.run}<Lens />{/key}{/if}
{#if phone.ready && finish}
  <div class="stand {phone.device.side}" class:off={!up} style:--k={scale}>
    <div class="shaker" bind:this={shaker}>
    <div class="dev" class:away={!up && !phone.peek} style:transform="translateY({place}px)" style:--edge={finish.edge} style:--light={finish.light} style:--dark={finish.dark}>
      <i class="b b1"></i><i class="b b2"></i><i class="b b3"></i><i class="b b4"></i>
      <div class="bez">
        {#if phone.settings || phone.shown || phone.peek}
          <div class="screen" class:dark={isDark()} class:light={!isDark()} style:--t={[0.93, 1, 1.09, 1.18][phone.settings?.text ?? 1]}>
            <Screen />
            <i class="dim" style:opacity={(100 - phone.device.brightness) * 0.0065}></i>
          </div>
        {/if}
      </div>
    </div>
    </div>
  </div>
{/if}

<style>
  .stand {
    position: absolute;
    bottom: calc(26px * var(--k) + 1.6vh);
    width: 471px;
    height: 986px;
    transform: scale(var(--k));
    transform-origin: bottom right;
  }
  .stand.off {
    pointer-events: none;
  }
  .stand.right {
    right: 2.2vw;
  }
  .stand.left {
    left: 2.2vw;
    transform-origin: bottom left;
  }
  .stand.center {
    left: 50%;
    margin-left: -235px;
    transform-origin: bottom center;
  }
  .shaker {
    position: absolute;
    inset: 0;
  }
  .dev {
    position: absolute;
    inset: 0;
    padding: 5px;
    border-radius: 80px;
    background: linear-gradient(90deg, var(--light) 0, var(--edge) 2.6%, var(--dark) 50%, var(--edge) 97.4%, var(--light) 100%);
    box-shadow: 0 60px 80px -34px rgba(0, 0, 0, 0.85), 0 20px 44px rgba(0, 0, 0, 0.4), inset 0 0 2px 1px rgba(255, 255, 255, 0.35);
    transition: transform var(--d-open) var(--ease), visibility 0s;
  }
  .dev.away {
    visibility: hidden;
    transition: transform var(--d-close) var(--ease), visibility 0s var(--d-close);
  }
  .b {
    position: absolute;
    width: 4px;
    border-radius: 3px;
    background: linear-gradient(var(--light), var(--dark));
  }
  .b1 {
    left: -3px;
    top: 196px;
    height: 36px;
  }
  .b2 {
    left: -3px;
    top: 262px;
    height: 68px;
  }
  .b3 {
    left: -3px;
    top: 346px;
    height: 68px;
  }
  .b4 {
    right: -3px;
    top: 300px;
    height: 108px;
  }
  .bez {
    position: relative;
    width: 100%;
    height: 100%;
    border-radius: 75px;
    background: #020203;
    box-shadow: 0 0 0 1px rgba(0, 0, 0, 0.7), inset 0 0 0 1px rgba(255, 255, 255, 0.05);
  }
  .screen {
    position: absolute;
    inset: 10.5px;
    border-radius: 65px;
    overflow: hidden;
    background: #05070c;
    isolation: isolate;
  }
  .dim {
    position: absolute;
    inset: 0;
    z-index: 90;
    background: #000;
    pointer-events: none;
  }
</style>
