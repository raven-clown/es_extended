<script>
  import Icon from "../components/Icon.svelte";
  import { clock } from "../lib/clock.svelte.js";
  import { phone, quiet, realMinute, t } from "../lib/phone.svelte.js";
  import { clockText, spanText } from "../lib/rules.js";

  let { ink } = $props();
  const real = $derived(phone.settings?.clock !== "game" || phone.city.minute == null);
  const minute = $derived(real ? realMinute() : phone.city.minute);
  const timer = $derived(clock.timers.filter((v) => v.ends).sort((a, b) => a.ends - b.ends)[0]);
  const wide = $derived(!phone.locked && !phone.ring && (timer || phone.light));

  const pull = (what) => {
    if (phone.ring || phone.code || !phone.booted) return;
    phone.sheet = null;
    phone.panel = phone.panel === what ? null : what;
  };
</script>

<div class="st" style:color={ink}>
  <button onclick={() => pull("notices")} aria-label={t("notices")}>
    {#if !phone.locked || phone.panel}<b>{clockText(minute, phone.settings?.hour24 !== false)}</b>{/if}
  </button>
  <button class="end" onclick={() => pull("control")} aria-label={t("silent")}>
    {#if quiet()}<Icon name="moon" size={17} solid />{:else if phone.settings?.silent}<Icon name="mute" size={18} width={2} />{/if}
    <svg width="20" viewBox="0 0 20 13" fill="currentColor"><rect y="8.500" width="3.800" height="4.500" rx="1.200" /><rect x="5.300" y="6" width="3.800" height="7" rx="1.200" /><rect x="10.600" y="3" width="3.800" height="10" rx="1.200" /><rect x="15.900" width="3.800" height="13" rx="1.200" /></svg>
    <svg width="19" viewBox="0 0 20 15"><g fill="none" stroke="currentColor" stroke-width="2.300" stroke-linecap="round"><path d="M1.500 5.300a12.500 12.500 0 0 1 17 0M4.700 8.800a7.800 7.800 0 0 1 10.600 0" /></g><circle cx="10" cy="12.600" r="1.900" fill="currentColor" /></svg>
    <svg width="29" viewBox="0 0 29 14" fill="currentColor"><rect width="26" height="14" rx="4.500" /><rect x="27" y="4.500" width="2" height="5" rx="1" opacity=".5" /></svg>
  </button>
</div>

<div class="isl" class:wide>
  {#if wide}
    <span class="l"><Icon name={timer ? "timer" : "torch"} size={18} width={2.1} /></span>
    {#if timer}<span class="r">{spanText(timer.ends - phone.now + 999)}</span>{/if}
  {/if}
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
  button {
    position: absolute;
    top: 0;
    left: 0;
    width: 150px;
    height: 52px;
    padding: 19px 0 0 44px;
    display: flex;
    align-items: flex-start;
  }
  button.end {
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
    transition: width 260ms var(--ease), margin 260ms var(--ease);
    pointer-events: none;
  }
  .isl.wide {
    width: 178px;
    margin-left: -89px;
  }
  .eye {
    position: absolute;
    left: 50%;
    top: 12px;
    width: 11px;
    height: 11px;
    margin-left: 21px;
    border-radius: 50%;
    background: radial-gradient(circle at 40% 40%, #28355a, #0a0d18 65%);
  }
  .wide .eye {
    margin-left: -5px;
  }
</style>
