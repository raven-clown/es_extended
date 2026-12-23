<script>
  import { onMount } from "svelte";
  import { inGame, onGame, send, setMock } from "./lib/nui.js";
  import { cityMinute, load as loadClock } from "./lib/clock.svelte.js";
  import { appById, changeDevice, goHome, isDark, lockPhone, notify, openApp, phone, putAway, say, t, unlock } from "./lib/phone.svelte.js";
  import Screen from "./shell/Screen.svelte";

  let height = $state(window.innerHeight);
  let away = 0;
  const HEIGHT = 986;
  const scale = $derived((Math.min(1, height / 1080) * Math.max(1, height / 1080) * 0.86 * 1080 * (phone.device.size / 100)) / HEIGHT);
  const finish = $derived(phone.cfg?.finishes.find((f) => f.name === phone.settings?.finish) || phone.cfg?.finishes[0]);
  const place = $derived(phone.shown ? 0 : phone.peek ? HEIGHT - 232 : HEIGHT + 90);

  function onOpen(light) {
    phone.now = Date.now();
    phone.light = !!light;
    phone.shown = true;
    phone.peek = false;
    phone.banner = null;
    if (away && Date.now() - away < phone.cfg.lockAfter * 1000) return;
    goHome();
    lockPhone();
  }

  function onClose() {
    away = Date.now();
    phone.shown = false;
    phone.banner = null;
    phone.panel = null;
    if (phone.ring) phone.peek = true;
    document.activeElement?.blur?.();
  }

  function goTo({ id, page, data }) {
    const run = () => openApp(id, { page, data });
    if (phone.locked) unlock(run);
    else run();
  }

  const on = {
    open: (m) => onOpen(m.light),
    close: onClose,
    boot({ data }) {
      const { settings, now, number, name, about, picture, named, code } = data;
      phone.settings = { ...settings, mute: Array.isArray(settings.mute) ? {} : settings.mute };
      phone.me = { number, name, about: about || "", picture: picture || null, named: named || null, code: code || null };
      phone.booted = true;
      phone.opened = [];
      phone.app = null;
      phone.locked = true;
      away = 0;
    },
    character(m) {
      phone.booted = false;
      phone.job = m.job || null;
      phone.notices = [];
      phone.badges = {};
      loadClock(m.clock);
    },
    logout() {
      onClose();
      phone.booted = false;
      phone.notices = [];
      phone.badges = {};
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
      phone.city = { minute: m.minute, length: m.length, weather: m.weather || null, blackout: !!m.blackout };
      cityMinute(m.minute);
    },
    job: (m) => (phone.job = m.job),
    number: (m) => (phone.me.number = m.number),
    badge: (m) => (phone.badges = { ...phone.badges, [m.id]: m.count }),
    notice: (m) => notify(m.notice),
    goto: goTo,
    refresh: (m) => (phone.refresh = { ...m, seq: Math.random() }),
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
    if (!phone.shown) return;
    const text = isText(document.activeElement);
    if (e.key === "Escape") {
      if (text) document.activeElement.blur();
      else putAway();
    } else if (text && e.key === phone.cfg.key) putAway();
  }
</script>

<svelte:window bind:innerHeight={height} onkeydown={key} onfocusin={(e) => isText(e.target) && typing(true)} onfocusout={(e) => isText(e.target) && typing(false)} />

{#if phone.ready && finish}
  <div class="stand {phone.device.side}" class:off={!phone.shown} style:--k={scale}>
    <div class="dev" class:away={!phone.shown && !phone.peek} style:transform="translateY({place}px)" style:--edge={finish.edge} style:--light={finish.light} style:--dark={finish.dark}>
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
  .dev {
    position: absolute;
    inset: 0;
    padding: 5px;
    border-radius: 80px;
    background: linear-gradient(90deg, var(--light) 0, var(--edge) 2.6%, var(--dark) 50%, var(--edge) 97.4%, var(--light) 100%);
    box-shadow: 0 60px 80px -34px rgba(0, 0, 0, 0.85), 0 20px 44px rgba(0, 0, 0, 0.4), inset 0 0 2px 1px rgba(255, 255, 255, 0.35);
    transition: transform 320ms var(--ease), visibility 0s;
  }
  .dev.away {
    visibility: hidden;
    transition: transform 250ms var(--ease), visibility 0s 250ms;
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
