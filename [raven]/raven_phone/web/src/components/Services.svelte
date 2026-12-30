<script>
  import Avatar from "./Avatar.svelte";
  import Icon from "./Icon.svelte";
  import { calls, dial } from "../lib/calls.svelte.js";
  import { fade } from "../lib/motion.js";
  import { can, openApp, phone, t } from "../lib/phone.svelte.js";
  import { label, loadStaff, onDuty, sendPlace, sending } from "../lib/services.svelte.js";

  // The same rows in the contacts and in the phone. Every button does its thing at once
  let { list, active } = $props();
  const EVERY_MS = 30000;
  const seen = $derived(active && phone.shown && !phone.locked);
  $effect(() => {
    if (!seen) return;
    loadStaff();
    const timer = setInterval(loadStaff, EVERY_MS);
    return () => clearInterval(timer);
  });
  const write = (s) => openApp("messages", { page: "chat", data: { number: s.number } });
</script>

<div class="group">
  {#each list as s (s.number)}
    {@const on = onDuty(s)}
    <div class="row">
      <Avatar name={label(s)} size={44} />
      <span class="mid">
        <b class="cut">{label(s)}</b>
        <small><span>{s.number}</span>{#if on !== null}<i class:on in:fade={{}}></i><span class="cut" in:fade={{}}>{t(on ? "service_on" : "service_off")}</span>{/if}</small>
      </span>
      {#if s.write && can("places")}<button class="rnd press" disabled={!!sending()} onclick={() => sendPlace(s)} aria-label={t("service_place")} title={t("service_place")}><Icon name="pin" size={21} /></button>{/if}
      {#if s.write}<button class="rnd press" onclick={() => write(s)} aria-label={t("do_write")} title={t("do_write")}><Icon name="chat" size={21} /></button>{/if}
      {#if s.call}<button class="rnd press blue" disabled={!!calls.trying} onclick={() => dial(s.number)} aria-label={t("do_call")} title={t("do_call")}><Icon name="phone" size={21} solid /></button>{/if}
    </div>
  {/each}
</div>

<style>
  .row {
    position: relative;
    display: flex;
    align-items: center;
    gap: 8px;
    min-height: 66px;
    padding: 9px 12px 9px 16px;
  }
  .row + .row::before {
    content: "";
    position: absolute;
    left: 16px;
    right: 16px;
    top: 0;
    height: 1px;
    background: var(--line);
  }
  .mid {
    flex: 1;
    min-width: 0;
    margin-left: 5px;
  }
  b {
    display: block;
    font-weight: 500;
    font-size: calc(16.5px * var(--t));
  }
  small {
    display: flex;
    align-items: center;
    gap: 6px;
    font-size: calc(13.5px * var(--t));
    line-height: 1.45;
    color: var(--tx2);
  }
  i {
    flex: none;
    width: 7px;
    height: 7px;
    margin-left: 2px;
    border-radius: 50%;
    background: var(--tx3);
  }
  i.on {
    background: var(--ok);
  }
  .rnd {
    width: 42px;
    height: 42px;
    color: var(--link);
    background: var(--card2);
  }
  .rnd.blue {
    color: #fff;
    background: linear-gradient(180deg, #36bcff, #0a94ee);
  }
  .rnd:not(.blue):hover:not(:disabled) {
    filter: none;
    background: var(--line);
  }
  .rnd:disabled {
    opacity: 0.5;
  }
</style>
