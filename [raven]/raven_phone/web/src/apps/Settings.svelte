<script>
  import Avatar from "../components/Avatar.svelte";
  import AppIcon from "../components/AppIcon.svelte";
  import Confirm from "../components/Confirm.svelte";
  import Icon from "../components/Icon.svelte";
  import Pad from "../components/Pad.svelte";
  import Page from "../components/Page.svelte";
  import PickPicture from "../components/PickPicture.svelte";
  import Row from "../components/Row.svelte";
  import Segment from "../components/Segment.svelte";
  import Slider from "../components/Slider.svelte";
  import Profile from "./Profile.svelte";
  import { ask } from "../lib/nui.js";
  import { change, changeDevice, complain, installedApps, number, phone, quiet, realMinute, say, t, unhide, wallUrl } from "../lib/phone.svelte.js";
  import { loadPhotos, photos } from "../lib/photos.svelte.js";
  import { clockText } from "../lib/rules.js";
  import { hush, play } from "../lib/sound.js";

  let open = $state(null);
  let picking = $state(null);
  let asking = $state(false);
  let code = $state(null);
  const s = $derived(phone.settings);
  const d = $derived(phone.device);
  const tones = phone.cfg.tones;
  const back = () => {
    hush();
    open = null;
  };
  $effect(() => {
    if (open === "about") loadPhotos();
  });

  const hear = (list, key, name) => {
    change({ [key]: name });
    play(list, name, Math.max(20, d.volume));
  };
  const time = (e, key) => {
    const [h, m] = e.currentTarget.value.split(":").map(Number);
    if (Number.isFinite(h) && Number.isFinite(m)) change({ quiet: { ...s.quiet, [key]: h * 60 + m } });
  };
  const planned = $derived(s.quiet.from !== s.quiet.to);
  const muteNext = (id) => {
    const next = { ...s.mute, [id]: ((s.mute[id] || 0) + 1) % 4 };
    if (!next[id]) delete next[id];
    change({ mute: next });
  };

  // The passcode: the old one when there is one, then the new one twice
  function startCode(goal) {
    code = { goal, old: null, first: null, step: phone.me.code ? "old" : "new" };
  }
  const codeTitle = $derived(!code ? "" : t(code.step === "old" ? "code_old" : code.step === "new" ? "code_new" : "code_again"));
  async function codeCheck(value) {
    if (code.step === "old") {
      if (code.goal === "wipe") return wipe(value);
      const { value: got, why } = await ask("self", "unlock", value);
      if (why) return complain(why), false;
      if (!got[0]) {
        if (got[1]) {
          complain("code_wait");
          code = null;
        }
        return false;
      }
      if (code.goal === "off") return send(value, null);
      code = { ...code, old: value, step: "new" };
      return true;
    }
    if (code.step === "new") {
      code = { ...code, first: value, step: "again" };
      return true;
    }
    if (value !== code.first) {
      complain("code_differs");
      code = { ...code, first: null, step: "new" };
      return false;
    }
    return send(code.old, value);
  }
  async function send(old, next) {
    const { why } = await ask("self", "passcode", old, next);
    code = null;
    if (why) return complain(why), false;
    phone.me.code = next ? next.length : null;
    say(t(next ? "code_set" : "code_gone"));
    return true;
  }
  async function wipe(value = null) {
    const { value: data, why } = await ask("self", "wipe", value);
    code = null;
    if (why) return complain(why), false;
    phone.settings = { ...data.settings, mute: {} };
    Object.assign(phone.me, { name: data.name, about: "", picture: null, code: null });
    photos.list = null;
    phone.app = null;
    phone.opened = [];
    phone.notices = [];
    phone.locked = true;
    return true;
  }
</script>

<Page title={t("app_settings")}>
  <button class="group me press" onclick={() => (open = "profile")}><Avatar name={phone.me.name} picture={phone.me.picture} size={64} /><span><b class="cut">{phone.me.name}</b>{number(phone.me.number)}</span><Icon name="next1" size={18} width={2.2} /></button>
  <button class="walls press" onclick={() => (open = "wallpaper")}>
    <i><img src={wallUrl(s.lock, true)} alt="" /><b>{clockText(realMinute(), s.hour24)}</b></i><i><img src={wallUrl(s.home, true)} alt="" /></i>
    <span><b>{t("set_wallpaper")}</b>{t("photo_lock")}<br />{t("photo_home")}</span>
  </button>
  <div class="group">
    <Row icon="half" label={t("set_look")} value={t(`look_${s.theme}`)} go onclick={() => (open = "look")} />
    <Row icon="clock" label={t("set_clock")} value={t(s.clock === "game" ? "city" : "here")} go onclick={() => (open = "clock")} />
    <Row icon="vol" label={t("set_sound")} value={s.silent ? t("silent") : `${d.volume}%`} go onclick={() => (open = "sound")} />
    <Row icon="bell" label={t("set_notices")} go onclick={() => (open = "notices")} />
    <Row icon="moon" label={t("quiet")} value={t(quiet() ? "on" : "off")} go onclick={() => (open = "quiet")} />
  </div>
  <div class="group">
    <Row icon="lock" label={t("set_code")} value={t(phone.me.code ? "on" : "off")} go onclick={() => (open = "code")} />
    <Row icon="size" label={t("set_place")} value="{d.size}%" go onclick={() => (open = "place")} />
    <Row icon="info" label={t("set_about")} go onclick={() => (open = "about")} />
  </div>
</Page>

{#if open === "profile"}<Profile onback={back} />{/if}

{#if open === "look"}
  <Page title={t("set_look")} onback={back}>
    <p class="lead">{t("set_theme")}</p>
    <Segment value={s.theme} onchange={(theme) => change({ theme })} options={["dark", "light", "auto"].map((v) => ({ value: v, label: t(`look_${v}`) }))} />
    <p class="lead">{t("set_finish")}</p>
    <div class="finish">{#each phone.cfg.finishes as f (f.name)}<button class="press" class:on={s.finish === f.name} onclick={() => change({ finish: f.name })} aria-pressed={s.finish === f.name}><i style:background="linear-gradient(135deg, {f.light}, {f.edge} 45%, {f.dark})"></i>{t(`finish_${f.name}`)}</button>{/each}</div>
    <p class="lead">{t("set_text")}</p>
    <div class="group pad"><small>A</small><Slider value={s.text} min={0} max={3} label={t("set_text")} onchange={(text) => change({ text })} /><big>A</big></div>
    <p class="lead">{t("photo_home")}</p>
    <div class="group">
      <Row label={t("set_widgets")} on={s.widgets} onclick={() => change({ widgets: !s.widgets })} />
      {#each installedApps().filter((app) => s.away.includes(app.id)) as app (app.id)}<Row label={app.label} value={t("add")} onclick={() => unhide(app.id)}>{#snippet lead()}<AppIcon {app} size={38} />{/snippet}</Row>{/each}
    </div>
  </Page>
{/if}

{#if open === "wallpaper"}
  <Page title={t("set_wallpaper")} onback={back}>
    <div class="pair">
      {#each [["lock", "photo_lock"], ["home", "photo_home"]] as [key, label] (key)}
        <button class="press" onclick={() => (picking = key)}><i><img src={wallUrl(s[key])} alt="" />{#if key === "lock"}<b>{clockText(realMinute(), s.hour24)}</b>{/if}<em class="rnd gd"><Icon name="photo" size={22} /></em></i>{t(label)}</button>
      {/each}
    </div>
    <div class="given">
      {#each phone.cfg.wallpapers as name (name)}<button class="press" class:on={s.lock === name && s.home === name} onclick={() => change({ lock: name, home: name })} aria-label={name}><img src={wallUrl(name)} alt="" loading="lazy" /></button>{/each}
    </div>
  </Page>
{/if}

{#if open === "clock"}
  <Page title={t("set_clock")} onback={back}>
    <p class="lead">{t("set_bigclock")}</p>
    <div class="clocks">
      {#each [["real", "here", realMinute()], ["game", "city", phone.city.minute]] as [value, label, minute] (value)}
        <button class="group press" class:on={s.clock === value} aria-pressed={s.clock === value} onclick={() => change({ clock: value })}><strong>{minute == null ? "--:--" : clockText(minute, s.hour24)}</strong>{t(label)}</button>
      {/each}
    </div>
    <p class="hint">{t("set_bigclock_text")}</p>
    <div class="group" style="margin-top:22px"><Row label={t("set_24")} on={s.hour24} onclick={() => change({ hour24: !s.hour24 })} /></div>
  </Page>
{/if}

{#if open === "sound"}
  <Page title={t("set_sound")} onback={back}>
    <div class="group"><Row icon="mute" label={t("silent")} on={s.silent} onclick={() => change({ silent: !s.silent })} /></div>
    <p class="lead">{t("volume")}</p>
    <div class="group pad"><Icon name="vol" size={22} /><Slider value={d.volume} label={t("volume")} onchange={(volume) => changeDevice({ volume })} onend={() => play(tones.pings, s.ping, d.volume)} /></div>
    <p class="lead">{t("set_ring")}</p>
    <div class="group">{#each tones.rings as tone (tone.name)}<Row label={t(`tone_${tone.name}`)} check={s.ring === tone.name} onclick={() => hear(tones.rings, "ring", tone.name)} />{/each}</div>
    <p class="lead">{t("set_ping")}</p>
    <div class="group">{#each tones.pings as tone (tone.name)}<Row label={t(`tone_${tone.name}`)} check={s.ping === tone.name} onclick={() => hear(tones.pings, "ping", tone.name)} />{/each}</div>
  </Page>
{/if}

{#if open === "notices"}
  <Page title={t("set_notices")} onback={back}>
    <div class="group"><Row label={t("set_peek")} text={t("set_peek_text")} on={s.peek} onclick={() => change({ peek: !s.peek })} /></div>
    <div class="group" style="margin-top:18px">
      {#each installedApps() as app (app.id)}<Row label={app.label} value={t(`mute_${s.mute[app.id] || 0}`)} onclick={() => muteNext(app.id)}>{#snippet lead()}<AppIcon {app} size={38} />{/snippet}</Row>{/each}
    </div>
  </Page>
{/if}

{#if open === "quiet"}
  <Page title={t("quiet")} onback={back}>
    <div class="group"><Row icon="moon" label={t("quiet")} on={s.quiet.on} onclick={() => change({ quiet: { ...s.quiet, on: !s.quiet.on } })} /></div>
    <p class="hint">{t("set_quiet_text")}</p>
    <div class="group" style="margin-top:20px">
      <Row icon="clock" label={t("set_quiet_plan")} on={planned} onclick={() => change({ quiet: { ...s.quiet, from: planned ? 0 : 1320, to: planned ? 0 : 420 } })} />
      {#if planned}
        <label class="when">{t("set_from")}<input type="time" value={clockText(s.quiet.from)} onchange={(e) => time(e, "from")} /></label>
        <label class="when">{t("set_to")}<input type="time" value={clockText(s.quiet.to)} onchange={(e) => time(e, "to")} /></label>
      {/if}
    </div>
  </Page>
{/if}

{#if open === "code"}
  <Page title={t("set_code")} onback={back}>
    <div class="group">
      {#if phone.me.code}
        <Row label={t("code_change")} go onclick={() => startCode("set")} />
        <Row label={t("code_off")} go onclick={() => startCode("off")} />
      {:else}<Row label={t("code_on")} go onclick={() => startCode("set")} />{/if}
    </div>
    <p class="hint">{t("code_text")}</p>
  </Page>
{/if}

{#if open === "place"}
  <Page title={t("set_place")} onback={back}>
    <p class="lead">{t("set_size")}</p>
    <div class="group pad"><small>{d.size}%</small><Slider value={d.size} min={70} max={110} step={5} label={t("set_size")} onchange={(size) => changeDevice({ size })} /></div>
    <p class="lead">{t("set_side")}</p>
    <Segment value={d.side} onchange={(side) => changeDevice({ side })} options={["left", "center", "right"].map((v) => ({ value: v, label: t(`side_${v}`) }))} />
    <p class="lead">{t("brightness")}</p>
    <div class="group pad"><Icon name="sun" size={22} /><Slider value={d.brightness} min={10} label={t("brightness")} onchange={(brightness) => changeDevice({ brightness })} /></div>
  </Page>
{/if}

{#if open === "about"}
  <Page title={t("set_about")} onback={back}>
    <div class="group">
      <Row label={t("about_model")} value={phone.cfg.model} />
      <Row label={t("about_number")} value={number(phone.me.number)} />
      <Row label={t("about_apps")} value={String(installedApps().length)} />
      <Row label={t("about_pictures")} value={photos.list ? t("photos_count", photos.list.length, phone.cfg.pictures.most) : ""} />
    </div>
    <div class="group" style="margin-top:22px"><Row label={t("wipe")} bad onclick={() => (asking = true)} /></div>
    <p class="hint">{t("wipe_text")}</p>
  </Page>
{/if}

{#if code}
  <Page onback={() => (code = null)}>
    <div class="pin">{#key `${code.step}${code.first}`}<Pad title={codeTitle} size={code.step === "old" ? phone.me.code : 4} check={codeCheck} oncancel={() => (code = null)} />{/key}</div>
  </Page>
{/if}
{#if picking}<PickPicture onclose={() => (picking = null)} onpick={(name) => change({ [picking]: `p:${name}` })} />{/if}
{#if asking}<Confirm text={t("wipe_text")} yes={t("wipe_do")} onyes={() => (phone.me.code ? startCode("wipe") : wipe())} onclose={() => (asking = false)} />{/if}

<style>
  .group + .group {
    margin-top: 16px;
  }
  .me {
    display: flex;
    align-items: center;
    gap: 15px;
    width: 100%;
    padding: 14px 16px;
    color: var(--tx2);
  }
  .me span {
    flex: 1;
    min-width: 0;
  }
  .me b {
    display: block;
    font: 600 calc(20px * var(--t)) / 1.35 var(--head);
    color: var(--tx);
  }
  .walls {
    display: flex;
    align-items: flex-end;
    width: 100%;
    height: 178px;
    margin: 16px 0;
    padding: 0 20px;
    border-radius: 24px;
    overflow: hidden;
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .walls i {
    position: relative;
    width: 104px;
    height: 160px;
    border-radius: 18px 18px 0 0;
    overflow: hidden;
    box-shadow: 0 0 0 4px #0a0b0e, 0 10px 22px rgba(0, 0, 0, 0.4);
  }
  .walls i + i {
    height: 136px;
    margin-left: 14px;
  }
  .walls img {
    width: 104px;
    height: 226px;
    object-fit: cover;
  }
  .walls i b {
    position: absolute;
    left: 0;
    right: 0;
    top: 24px;
    text-align: center;
    font: 600 28px/1 var(--head);
    color: #fff;
  }
  .walls span {
    align-self: center;
    margin-left: 20px;
    font-size: 13.5px;
    line-height: 1.6;
    color: var(--tx2);
  }
  .walls span b {
    display: block;
    font: 600 calc(18px * var(--t)) / 1.4 var(--head);
    color: var(--tx);
  }
  .finish {
    display: flex;
    justify-content: space-between;
  }
  .finish button {
    display: grid;
    justify-items: center;
    gap: 7px;
    width: 88px;
    font-size: 14px;
    font-weight: 500;
    color: var(--tx2);
  }
  .finish i {
    width: 58px;
    height: 58px;
    border-radius: 50%;
    box-shadow: inset 0 1px 1px rgba(255, 255, 255, 0.4), 0 8px 14px -8px rgba(0, 0, 0, 0.7);
    transition: box-shadow var(--dur) var(--ease);
  }
  .finish .on {
    color: var(--tx);
  }
  .finish .on i {
    box-shadow: 0 0 0 3px var(--bg), 0 0 0 5.5px var(--accent);
  }
  .pad {
    display: flex;
    align-items: center;
    gap: 14px;
    padding: 11px 18px;
    color: var(--tx2);
  }
  .pad small {
    min-width: 14px;
  }
  .pad big {
    font-size: 24px;
  }
  .pair {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 16px;
  }
  .pair button {
    text-align: center;
    font-weight: 500;
  }
  .pair i {
    position: relative;
    display: block;
    height: 392px;
    margin-bottom: 9px;
    border-radius: 34px;
    overflow: hidden;
    box-shadow: 0 0 0 5px #08090c, 0 0 0 6px rgba(150, 156, 170, 0.5), 0 20px 30px -16px rgba(0, 0, 0, 0.7);
  }
  .pair img,
  .given img {
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
  .pair {
    padding: 8px 6px 0;
  }
  .pair i b {
    position: absolute;
    left: 0;
    right: 0;
    top: 46px;
    font: 600 54px/1 var(--head);
    letter-spacing: -2px;
    color: #fff;
  }
  .pair em {
    position: absolute;
    right: 14px;
    bottom: 14px;
    width: 44px;
    height: 44px;
  }
  .given {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 12px;
    margin-top: 26px;
  }
  .given button {
    height: 168px;
    border-radius: 20px;
    overflow: hidden;
    transition: box-shadow var(--dur) var(--ease);
  }
  .given .on {
    box-shadow: 0 0 0 3px var(--bg), 0 0 0 5.5px var(--accent);
  }
  .clocks {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 14px;
  }
  .clocks .group {
    margin: 0;
    padding: 20px 10px 18px;
    text-align: center;
    color: var(--tx2);
    transition: box-shadow var(--dur) var(--ease);
  }
  .clocks .on {
    color: var(--tx);
    box-shadow: inset 0 0 0 2.5px var(--accent);
  }
  .clocks strong {
    display: block;
    font: 600 46px/1.2 var(--head);
    letter-spacing: -1px;
  }
  .when {
    display: flex;
    align-items: center;
    justify-content: space-between;
    min-height: 54px;
    padding: 0 16px;
    border-top: 1px solid var(--line);
    font-weight: 500;
  }
  .when input {
    width: auto;
    font: 600 19px var(--head);
    color: var(--link);
  }
  .when input::-webkit-calendar-picker-indicator {
    display: none;
  }
  .pin {
    padding-top: 60px;
  }
</style>
