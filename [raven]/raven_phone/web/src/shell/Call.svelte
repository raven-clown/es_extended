<script>
  import Avatar from "../components/Avatar.svelte";
  import Icon from "../components/Icon.svelte";
  import { act, callFace, callLetters, callName, calls, DIALING, front, hang, HELD, RINGING, TALKING } from "../lib/calls.svelte.js";
  import { fold } from "../lib/motion.js";
  import { faceOf, nameOf } from "../lib/people.svelte.js";
  import { can, goHome, number, openApp, phone, pictureUrl, t, unlock } from "../lib/phone.svelte.js";
  import { spanText } from "../lib/rules.js";

  // It stays readable while the screen goes away
  let last = $state.raw(null);
  const now = $derived(front());
  $effect(() => {
    if (now) last = $state.snapshot(now);
  });
  const call = $derived(now || last);
  const other = $derived(calls.now.find((c) => c.id !== call?.id));
  const comes = $derived(call?.state === RINGING);
  const inside = $derived(call?.state === TALKING || call?.state === HELD);
  const face = $derived(call ? callFace(call) : null);
  const how = $derived.by(() => {
    if (!call) return "";
    if (comes) return call.service ? t("call_service_in", t(`service_${call.service}`)) : t("call_in");
    if (call.state === DIALING) return t("call_out");
    return call.state === HELD ? t("call_held") : spanText(phone.now - call.since + 999);
  });
  const only = $derived(call?.people.length === 1 ? call.people[0] : null);

  const away = (id) => {
    calls.big = false;
    const run = () => (id ? openApp(id, id === "calls" ? { page: "pad" } : {}) : goHome());
    if (phone.locked) unlock(run);
    else run();
  };
</script>

{#if call}
  <div class="call" class:edge={!phone.shown}>
    {#if face}<img class="back" src={pictureUrl(face, true)} alt="" />{/if}
    <i class="veil"></i>
    {#if comes}<i class="wave"></i><i class="wave two"></i>{/if}

    {#if other && !comes}
      <button class="gl other press" transition:fold={{}} onclick={() => act("hold", other.id, false)}><Avatar name={callLetters(other)} picture={callFace(other)} size={34} /><span class="cut">{callName(other)}</span><small>{t("call_held")}</small><Icon name="swap" size={20} width={2} /></button>
    {/if}

    <div class="who">
      {#if call.people.length > 1}
        <div class="many">{#each call.people.slice(0, 5) as p (p.uid)}<Avatar name={p.number ? nameOf(p.number, p.name) : ""} picture={p.number ? faceOf(p.number, p.picture) : null} size={86} />{/each}</div>
      {:else}<Avatar name={callLetters(call)} picture={face} size={phone.shown ? 164 : 74} />{/if}
      <div>
        <h2 class:small={callName(call).length > 18}>{callName(call)}</h2>
        <p>{how}</p>
        {#if only?.muted && inside}<small><Icon name="micoff" size={16} width={2} />{t("call_quiet")}</small>
        {:else if only?.number && comes && phone.shown}<small>{number(only.number)}</small>{/if}
        {#if !phone.shown}<small>{t("call_open", phone.cfg.key)}</small>{/if}
      </div>
    </div>

    {#if inside}
      <div class="does">
        <button class="press" class:on={call.muted} aria-pressed={call.muted} onclick={() => act("mute", call.id, !call.muted)}><i class="rnd gl"><Icon name={call.muted ? "micoff" : "mic"} size={29} /></i>{t("call_mute")}</button>
        {#if phone.cfg.calls.speaker}<button class="press" class:on={call.speaker} aria-pressed={call.speaker} onclick={() => act("speaker", call.id, !call.speaker)}><i class="rnd gl"><Icon name="speaker" size={29} /></i>{t("call_speaker")}</button>{/if}
        {#if other && !comes}
          <button class="press" onclick={() => act("merge")}><i class="rnd gl"><Icon name="merge" size={29} /></i>{t("call_merge")}</button>
          <button class="press" onclick={() => act("hold", other.id, false)}><i class="rnd gl"><Icon name="swap" size={29} /></i>{t("call_swap")}</button>
        {:else}
          <button class="press" class:on={call.state === HELD} aria-pressed={call.state === HELD} onclick={() => act("hold", call.id, call.state !== HELD)}><i class="rnd gl"><Icon name="pause" size={29} width={2.4} /></i>{t("call_hold")}</button>
          {#if can("twoCalls")}<button class="press" onclick={() => away("calls")}><i class="rnd gl"><Icon name="plus" size={29} width={2} /></i>{t("call_add")}</button>{/if}
        {/if}
      </div>
    {/if}

    <div class="foot" class:two={comes}>
      {#if comes}
        <button class="press" onclick={() => hang(call)}><i class="rnd red"><Icon name="hang" size={42} solid width={0.6} /></i>{t("call_no")}</button>
        <button class="press" onclick={() => act("answer", call.id)}><i class="rnd green"><Icon name="phone" size={38} solid /></i>{t(other ? "call_yes_hold" : "call_yes")}</button>
      {:else}
        <button class="press" onclick={() => away("messages")} aria-label={t("app_messages")}><i class="rnd gl plain"><Icon name="chat" size={26} /></i></button>
        <button class="press" onclick={() => hang(call)} aria-label={t("call_end")}><i class="rnd red"><Icon name="x" size={38} width={2.6} /></i></button>
        <button class="press" onclick={() => away(null)} aria-label={t("call_small")}><i class="rnd gl plain"><Icon name="min" size={25} /></i></button>
      {/if}
    </div>
  </div>
{/if}

<style>
  .call {
    position: absolute;
    inset: 0;
    overflow: hidden;
    color: #fff;
    background: linear-gradient(170deg, #1d3a4d, #0c1722 60%, #070c13);
  }
  .back {
    position: absolute;
    inset: -60px;
    width: calc(100% + 120px);
    height: calc(100% + 120px);
    object-fit: cover;
    filter: blur(34px) saturate(1.25);
  }
  .veil {
    position: absolute;
    inset: 0;
    background: linear-gradient(rgba(5, 9, 15, 0.42), rgba(5, 9, 15, 0.62) 55%, rgba(5, 9, 15, 0.84));
  }
  .who {
    position: absolute;
    left: 24px;
    right: 24px;
    top: 158px;
    display: grid;
    justify-items: center;
    gap: 22px;
    text-align: center;
  }
  .who :global(.av) {
    box-shadow: inset 0 1px 1px rgba(255, 255, 255, 0.35), 0 26px 44px -18px rgba(0, 0, 0, 0.75);
  }
  h2 {
    font: 600 34px/1.3 var(--head);
    letter-spacing: -0.4px;
    overflow-wrap: anywhere;
  }
  h2.small {
    font-size: 25px;
  }
  p {
    font: 500 19px/1.5 var(--head);
    color: rgba(255, 255, 255, 0.82);
  }
  .who small {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 6px;
    margin-top: 4px;
    font-size: 15px;
    color: rgba(255, 255, 255, 0.82);
  }
  .many {
    display: flex;
    justify-content: center;
    height: 164px;
    align-items: center;
  }
  .many > :global(.av + .av) {
    margin-left: -22px;
  }
  .edge .who {
    top: 58px;
    left: 30px;
    display: flex;
    gap: 18px;
    text-align: left;
  }
  .edge h2 {
    font-size: 23px;
  }
  .edge p {
    font-size: 16px;
  }
  .edge .who small {
    justify-content: flex-start;
  }
  .other {
    position: absolute;
    left: 16px;
    right: 16px;
    top: 66px;
    z-index: 2;
    display: flex;
    align-items: center;
    gap: 11px;
    height: 54px;
    padding: 0 18px 0 10px;
    border-radius: 27px;
    font-weight: 500;
  }
  .other span {
    flex: 1;
  }
  .other small {
    opacity: 0.8;
  }
  .does {
    position: absolute;
    left: 24px;
    right: 24px;
    bottom: 226px;
    display: grid;
    grid-auto-flow: column;
    grid-auto-columns: minmax(0, 1fr);
  }
  .does button,
  .foot button {
    display: grid;
    justify-items: center;
    align-content: start;
    gap: 10px;
    font-size: 14.5px;
    font-weight: 500;
    text-align: center;
  }
  i.rnd {
    width: 72px;
    height: 72px;
    transition: background-color var(--dur) var(--ease), color var(--dur) var(--ease);
  }
  .does .on i {
    color: #14202b;
    background: #fff;
  }
  .foot {
    position: absolute;
    left: 40px;
    right: 40px;
    bottom: 74px;
    display: flex;
    align-items: center;
    justify-content: space-between;
  }
  .foot.two {
    left: 58px;
    right: 58px;
    align-items: flex-start;
    bottom: 60px;
  }
  .foot i.rnd {
    width: 82px;
    height: 82px;
  }
  .foot i.plain {
    width: 58px;
    height: 58px;
  }
  .red {
    background: var(--call-no);
  }
  .green {
    background: var(--call-yes);
  }
  .wave {
    position: absolute;
    left: 50%;
    top: 240px;
    width: 640px;
    height: 640px;
    margin: -320px;
    border-radius: 50%;
    box-shadow: inset 0 0 0 1.5px rgba(255, 255, 255, 0.34), inset 0 0 60px rgba(255, 255, 255, 0.1);
    animation: wave var(--d-wave) var(--ease) infinite;
  }
  .wave.two {
    animation-delay: calc(var(--d-wave) / 2);
  }
  .edge .wave {
    display: none;
  }
  @keyframes wave {
    from {
      transform: scale(0.3);
      opacity: 0;
    }
    30% {
      opacity: 1;
    }
    to {
      transform: scale(1.05);
      opacity: 0;
    }
  }
</style>
