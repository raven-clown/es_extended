<script>
  import Icon from "../components/Icon.svelte";
  import { stopRing } from "../lib/clock.svelte.js";
  import { phone, t } from "../lib/phone.svelte.js";
  import { clockText, spanText } from "../lib/rules.js";
  const ring = $derived(phone.ring || {});
  // It stays readable while the screen goes away
  let last = $state({});
  $effect(() => {
    if (phone.ring) last = phone.ring;
  });
  const now = $derived(phone.ring ? ring : last);
</script>

<div class="ringing" class:edge={!phone.shown}>
  <i class="wave"></i><i class="wave two"></i>
  <div class="what">
    <Icon name={now.kind === "timer" ? "timer" : "bell"} size={phone.shown ? 38 : 26} width={1.6} />
    <p class="cut">{now.title}</p>
    <strong>{now.kind === "timer" ? spanText(now.total || 0) : clockText(now.at || 0, phone.settings?.hour24 !== false)}</strong>
    {#if now.city}<small>{t("alarm_city")}</small>{/if}
  </div>
  <div class="do">
    {#if now.kind === "alarm"}<button class="btn gl press" onclick={() => stopRing(true)}>{t("alarm_snooze", phone.cfg.alarm.snooze)}</button>{/if}
    <button class="btn main press" onclick={() => stopRing()}>{t("alarm_stop")}</button>
  </div>
</div>

<style>
  .ringing {
    position: absolute;
    inset: 0;
    overflow: hidden;
    color: #fff;
    background: radial-gradient(120% 60% at 50% 30%, #173a5c, #0a1420 62%, #06090f);
  }
  .what {
    position: absolute;
    left: 24px;
    right: 24px;
    top: 210px;
    display: grid;
    justify-items: center;
  }
  .edge .what {
    top: 62px;
  }
  p {
    max-width: 100%;
    margin-top: 12px;
    font-size: 21px;
    font-weight: 500;
  }
  strong {
    font: 600 104px/1.1 var(--head);
    letter-spacing: -3px;
  }
  .edge p {
    margin: 2px 0 0;
    font-size: 17px;
  }
  .edge strong {
    font-size: 58px;
    letter-spacing: -1px;
  }
  .do {
    position: absolute;
    left: 34px;
    right: 34px;
    bottom: 80px;
    display: grid;
    gap: 14px;
  }
  .btn {
    min-height: 64px;
    border-radius: 24px;
    font-size: 19px;
  }
  .wave {
    position: absolute;
    left: 50%;
    top: 330px;
    width: 620px;
    height: 620px;
    margin: -310px;
    border-radius: 50%;
    box-shadow: inset 0 0 0 1.5px rgba(90, 190, 255, 0.5), inset 0 0 70px rgba(10, 175, 251, 0.25);
    animation: wave var(--d-wave) var(--ease) infinite;
  }
  .wave.two {
    animation-delay: calc(var(--d-wave) / 2);
  }
  .edge .wave {
    top: 130px;
  }
  @keyframes wave {
    from {
      transform: scale(0.35);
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
