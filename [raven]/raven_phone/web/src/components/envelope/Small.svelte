<script>
  import Cover from "./Cover.svelte";
  import Icon from "../Icon.svelte";
  import { money } from "../../lib/bank.svelte.js";
  import { envelopes, mayOpen, needEnvelope, stateNow } from "../../lib/envelopes.svelte.js";
  import { fade, leave } from "../../lib/motion.js";
  import { t } from "../../lib/phone.svelte.js";

  // An envelope as a message
  let { room, message } = $props();
  $effect(() => {
    if (room && message) needEnvelope(room, message);
  });
  const one = $derived(message ? envelopes[message] : null);
  const state = $derived(one ? stateNow(one) : one === false ? "over" : "open");
  const done = $derived(state === "over" || state === "empty");
  const line = $derived.by(() => {
    if (one === false) return t("envelope_gone");
    if (state === "waiting") return t("envelope_waiting");
    if (state === "empty") return t(one.shares > 1 ? "envelope_empty" : "envelope_opened");
    if (state === "over") return t("envelope_over");
    if (one.mine === null && mayOpen(one)) return t(one.shares > 1 ? "envelope_tap_left" : "envelope_tap", one.left, one.shares);
    return one.shares > 1 ? t("envelope_left", one.left, one.shares) : t("envelope_not_yet");
  });
</script>

<!-- Which look it has is not known at first, and a wrong one would change under the eyes -->
<div>
  {#if one === null || one === undefined}<span class="wait" out:leave={{}}><Icon name="envelope" size={34} width={1.5} />{t("envelope")}</span>
  {:else}<span class="there" in:fade={{}}><Cover design={one?.design} open={!!one && (one.mine !== null || (done && !one.own))} paper={one && one.mine !== null ? money(one.mine) : done ? null : ""} faded={done && one?.mine == null}><b class="cut">{one?.wish || t("envelope")}</b><span class="line">{line}</span></Cover></span>{/if}
</div>

<style>
  div {
    position: relative;
    width: 256px;
    height: 164px;
  }
  .wait {
    display: grid;
    place-content: center;
    justify-items: center;
    gap: 8px;
    width: 256px;
    height: 164px;
    border-radius: 18px;
    color: var(--tx2);
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .there {
    display: block;
  }
  b {
    font: 600 calc(16px * var(--t)) / 1.45 var(--head);
  }
  .line {
    font-size: calc(13.5px * var(--t));
    line-height: 1.45;
  }
</style>
