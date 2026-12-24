<script>
  import Avatar from "../components/Avatar.svelte";
  import Icon from "../components/Icon.svelte";
  import { clock } from "../lib/clock.svelte.js";
  import { can, phone, quiet, realMinute, t, vibrates, visit } from "../lib/phone.svelte.js";
  import { act, callFace, callLetters, callName, calls, DIALING, front, hang, HELD, onScreen, onTop, RINGING, TALKING } from "../lib/calls.svelte.js";
  import Cover from "../components/music/Cover.svelte";
  import { music } from "../lib/music.svelte.js";
  import { fade } from "../lib/motion.js";
  import { clockText, spanText } from "../lib/rules.js";

  let { ink } = $props();
  const real = $derived(phone.settings?.clock !== "game" || phone.city.minute == null);
  const minute = $derived(real ? realMinute() : phone.city.minute);
  const timer = $derived(clock.timers.filter((v) => v.ends).sort((a, b) => a.ends - b.ends)[0]);
  const call = $derived(onScreen() ? null : front());
  const comes = $derived(onTop() ? [call] : []);
  const how = (c) => {
    if (c.state === RINGING) return c.service ? t("call_service_in", t(`service_${c.service}`)) : t("call_in");
    return c.state === TALKING ? spanText(phone.now - c.since + 999) : t(c.state === DIALING ? "call_out" : "call_held");
  };
  // Music is on the lock screen and in its own app anyway
  const tune = $derived(music.song && music.on && phone.app !== "music" && phone.panel !== "control" ? music.song : null);
  let island;
  const press = () => {
    if (onTop()) [calls.big, calls.open] = [true, false];
    else calls.open = true;
  };
  const outside = (e) => {
    if (calls.open && !island.contains(e.target)) calls.open = false;
  };
  const wide = $derived(!phone.ring && !onTop() && !onScreen() && (call || (!phone.locked && (timer || phone.light || tune))));

  const pull = (what) => {
    if ((what === "control" && !can("control")) || phone.ring || phone.code || !phone.booted || onScreen()) return;
    phone.sheet = null;
    phone.panel = phone.panel === what ? null : what;
  };
</script>

<svelte:window onpointerdown={outside} />
<div class="st" style:color={ink}>
  <button onclick={() => pull("notices")} aria-label={t("notices")}>
    {#if !phone.locked || phone.panel || onScreen()}<b>{clockText(minute, phone.settings?.hour24 !== false)}</b>{/if}
  </button>
  <button class="end" onclick={() => pull("control")} aria-label={t("silent")}>
    {#if quiet()}<Icon name="moon" size={17} solid />{:else if phone.settings?.silent}<Icon name={vibrates() ? "buzz" : "mute"} size={18} width={2} />{/if}
    <svg width="20" viewBox="0 0 20 13" fill="currentColor"><rect y="8.500" width="3.800" height="4.500" rx="1.200" /><rect x="5.300" y="6" width="3.800" height="7" rx="1.200" /><rect x="10.600" y="3" width="3.800" height="10" rx="1.200" /><rect x="15.900" width="3.800" height="13" rx="1.200" /></svg>
    <svg width="19" viewBox="0 0 20 15"><g fill="none" stroke="currentColor" stroke-width="2.300" stroke-linecap="round"><path d="M1.500 5.300a12.500 12.500 0 0 1 17 0M4.700 8.800a7.800 7.800 0 0 1 10.600 0" /></g><circle cx="10" cy="12.600" r="1.900" fill="currentColor" /></svg>
    <svg width="29" viewBox="0 0 29 14" fill="currentColor"><rect width="26" height="14" rx="4.500" /><rect x="27" y="4.500" width="2" height="5" rx="1" opacity=".5" /></svg>
  </button>
</div>

<div class="isl" bind:this={island} class:wide class:open={onTop()} class:call={!!call} class:tune={wide && !call && !timer && tune}>
  {#if wide && call}
    <span class="l"><Icon name="phone" size={18} width={2.1} solid /></span>
    <span class="r">{how(call)}</span>
  {:else if wide && !timer && tune}
    <span class="l"><Cover id={tune.id} size={23} round={7} /></span>
    <span class="r waves"><b></b><b></b><b></b><b></b></span>
  {:else if wide}
    <span class="l"><Icon name={timer ? "timer" : "torch"} size={18} width={2.1} /></span>
    {#if timer}<span class="r">{spanText(timer.ends - phone.now + 999)}</span>{/if}
  {/if}
  {#if call}<button class="all" onclick={press} aria-label={callName(call)}></button>{/if}
  {#if wide && !call && !timer && tune}<button class="all" onclick={() => visit("music", { page: "now" })} aria-label={t("music_now")}></button>{/if}
  {#each comes as c (c.id)}
    <div class="comes" transition:fade={{}}>
      <Avatar name={callLetters(c)} picture={callFace(c)} size={56} />
      <div><small class="cut">{how(c)}</small><b class="cut">{callName(c)}</b></div>
      {#if (c.state === TALKING || c.state === HELD) && phone.cfg.calls.speaker}<button class="rnd mic press" class:on={c.speaker} aria-pressed={c.speaker} onclick={() => act("speaker", c.id, !c.speaker)} aria-label={t("call_speaker")}><Icon name="speaker" size={27} width={2} /></button>
      {:else if c.state === TALKING || c.state === HELD}<button class="rnd mic press" class:on={c.muted} aria-pressed={c.muted} onclick={() => act("mute", c.id, !c.muted)} aria-label={t("call_mute")}><Icon name={c.muted ? "micoff" : "mic"} size={27} width={2} /></button>{/if}
      {#if c.state !== RINGING}<button class="rnd no press" onclick={() => hang(c)} aria-label={t("call_end")}><Icon name="x" size={29} width={2.8} /></button>
      {:else}<button class="rnd no press" onclick={() => hang(c)} aria-label={t("call_no")}><Icon name="hang" size={31} solid width={0.6} /></button>
      <button class="rnd yes press" onclick={() => act("answer", c.id)} aria-label={t(calls.now.length > 1 ? "call_yes_hold" : "call_yes")}><Icon name="phone" size={28} solid /></button>{/if}
    </div>
  {/each}
  <i class="eye"></i>
</div>

<style>
  .st {
    position: absolute;
    left: 0;
    right: 0;
    top: 0;
    z-index: 50;
    height: 0;
    font: 600 18px/24px var(--head);
    transition: color var(--dur) var(--ease);
  }
  .st button {
    position: absolute;
    top: 0;
    left: 0;
    width: 150px;
    height: 52px;
    padding: 19px 0 0 44px;
    display: flex;
    align-items: flex-start;
  }
  .st button.end {
    left: auto;
    right: 0;
    padding: 0 32px 0 0;
    align-items: center;
    height: 62px;
    justify-content: flex-end;
    gap: 6px;
  }
  .isl {
    position: absolute;
    left: 50%;
    top: 13px;
    z-index: 51;
    display: flex;
    align-items: center;
    justify-content: space-between;
    width: 114px;
    height: 35px;
    padding: 0 13px;
    margin-left: -57px;
    border-radius: 18px;
    font: 600 14px var(--head);
    color: #ffc35c;
    background: #000;
    overflow: hidden;
    transition: width var(--d-island) var(--ease), height var(--d-island) var(--ease), margin var(--d-island) var(--ease), border-radius var(--d-island) var(--ease);
    pointer-events: none;
  }
  .isl.wide {
    width: 178px;
    margin-left: -89px;
  }
  .isl.open {
    width: calc(100% - 24px);
    height: 92px;
    margin-left: calc(-50% + 12px);
    border-radius: 40px;
    box-shadow: 0 0 0 1px rgba(255, 255, 255, 0.09), 0 22px 40px -14px rgba(0, 0, 0, 0.75);
  }
  .all {
    position: absolute;
    inset: 0;
    border-radius: inherit;
  }
  .comes {
    position: absolute;
    inset: 0;
    display: flex;
    align-items: center;
    gap: 12px;
    padding: 0 16px 0 18px;
    color: #fff;
    pointer-events: none;
  }
  .comes > div:nth-child(2) {
    flex: 1;
    min-width: 0;
    padding-top: 14px;
  }
  .comes small,
  .comes b {
    display: block;
  }
  .comes small {
    font: 400 14px/1.4 var(--body, inherit);
    color: rgba(255, 255, 255, 0.72);
  }
  .comes b {
    font: 600 19px/1.4 var(--head);
  }
  .comes .rnd {
    width: 56px;
    height: 56px;
    color: #fff;
    pointer-events: auto;
  }
  .no {
    background: var(--call-no);
  }
  .yes {
    background: var(--call-yes);
  }
  .mic {
    background: #2c2c2e;
  }
  .mic.on {
    color: #111;
    background: #fff;
  }
  .isl > span {
    display: grid;
    line-height: 1;
  }
  .isl.tune {
    padding: 0 13px 0 8px;
    color: #54c8ff;
    pointer-events: auto;
    cursor: pointer;
  }
  .isl > .waves {
    display: flex;
    align-items: center;
    gap: 2.5px;
  }
  .waves b {
    width: 3px;
    height: 15px;
    border-radius: 2px;
    background: currentColor;
    animation: wave 800ms ease-in-out infinite alternate;
  }
  .waves b:nth-child(2) {
    animation-delay: -300ms;
  }
  .waves b:nth-child(3) {
    animation-delay: -620ms;
    animation-duration: 650ms;
  }
  .waves b:nth-child(4) {
    animation-delay: -150ms;
    animation-duration: 950ms;
  }
  @keyframes wave {
    from {
      transform: scaleY(0.3);
    }
  }
  .isl.call {
    color: var(--call-yes);
    pointer-events: auto;
    cursor: pointer;
  }
  .eye {
    position: absolute;
    left: 50%;
    top: 12px;
    width: 11px;
    height: 11px;
    margin-left: 21px;
    border-radius: 50%;
    pointer-events: none;
    background: radial-gradient(circle at 40% 40%, #28355a, #0a0d18 65%);
  }
  .wide .eye {
    margin-left: -5px;
  }
</style>
