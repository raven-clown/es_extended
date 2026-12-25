<script>
  import { onMount, untrack } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Icon from "../Icon.svelte";
  import Sheet from "../Sheet.svelte";
  import Code from "./Code.svelte";
  import { money } from "../../lib/bank.svelte.js";
  import { MOST_DIGITS } from "../../lib/money.js";
  import { pop } from "../../lib/motion.js";
  import { ask } from "../../lib/nui.js";
  import { can, complain, phone, request, t } from "../../lib/phone.svelte.js";
  import { digits } from "../../lib/rules.js";
  import { share } from "../../lib/share.svelte.js";

  // what is "contact" or "account", value its number. The page only names it, the server knows the rest
  let { what, value, title = t("share"), name = "", picture = null, children = null, onclose } = $props();
  const LOOK_MS = 2500;
  let token = $state(null);
  let typed = $state("");
  let near = $state(null);
  let given = $state({});
  const amount = $derived(Number(digits(typed).slice(0, MOST_DIGITS)) || null);
  const codes = can("codes");

  let turn = 0;
  async function show(sum) {
    const mine = ++turn;
    const { value: got, why } = await ask("share", "show", what, value, sum);
    if (mine !== turn) return;
    if (why) complain(why);
    token = why ? null : got;
  }
  $effect(() => {
    if (!codes) return;
    const sum = amount;
    const first = untrack(() => !token);
    const timer = setTimeout(() => show(sum), first ? 0 : 500);
    const again = setInterval(() => show(sum), Math.max(1, phone.cfg.share.minutes - 1) * 60000);
    return () => {
      clearTimeout(timer);
      clearInterval(again);
    };
  });

  async function look() {
    if (!phone.shown) return;
    const { value: list, why } = await ask("share", "near");
    if (!why) near = (Array.isArray(list) ? list : []).map(([uid, name_, picture_, metres]) => ({ uid, name: name_ || null, picture: picture_ || null, metres }));
    else near ||= [];
  }
  onMount(() => {
    let timer;
    if (can("near")) {
      look();
      timer = setInterval(look, LOOK_MS);
    }
    return () => {
      clearInterval(timer);
      turn += 1;
      if (codes) ask("share", "hide");
    };
  });

  async function give(one) {
    if (stateOf(one.uid) === "waits") return;
    const id = await request("share", "give", one.uid, what, value, amount);
    if (id === null) return;
    given[one.uid] = { id, till: Date.now() + phone.cfg.share.wait * 1000 };
  }
  function stateOf(uid) {
    const one = given[uid];
    if (!one) return null;
    const said = share.answers[one.id];
    if (said !== undefined) return said ? "yes" : "no";
    return phone.now < one.till ? "waits" : "no";
  }
  const typing = (e) => (typed = e.currentTarget.value = digits(e.currentTarget.value) ? money(digits(e.currentTarget.value).slice(0, MOST_DIGITS), "") : "");
</script>

<Sheet {title} {onclose}>
  {#if codes}
    <Code text={token && `RAVEN:${token}`} {name} {picture} icon={what === "account" ? "bank" : "user"} />
    <p class="says">{t(`share_code_${what}`)}</p>
  {/if}
  {#if what === "account"}<div class="group"><label class="sum"><span>{t("share_amount")}</span><input inputmode="numeric" value={typed} oninput={typing} placeholder={t("share_amount_none")} /></label></div>{/if}
  {#if can("near")}
    <p class="lead">{t("share_near")}</p>
    {#if near?.length}
      <div class="faces">
        {#each near as one (one.uid)}
          {@const state = stateOf(one.uid)}
          <button class="press" onclick={() => give(one)} in:pop={{}}>
            <span class="face" class:waits={state === "waits"} class:yes={state === "yes"}><Avatar name={one.name || ""} picture={one.picture} size={62} />{#if state === "yes" || state === "no"}<i class="rnd {state}" in:pop={{}}><Icon name={state === "yes" ? "check" : "x"} size={14} width={3} /></i>{/if}</span>
            <b class="cut">{one.name || t("share_somebody")}</b>
            <small>{state ? t(`share_${state}`) : t("metres", one.metres)}</small>
          </button>
        {/each}
      </div>
    {:else}<div class="nobody"><i class="rnd"></i><p>{t("share_nobody")}</p></div>{/if}
  {/if}
  {@render children?.()}
</Sheet>

<style>
  .says {
    margin: 14px 20px 16px;
    text-align: center;
    color: var(--tx2);
  }
  .sum {
    display: flex;
    align-items: center;
    gap: 14px;
    height: 54px;
    padding: 0 16px;
  }
  .sum span {
    flex: none;
    font-weight: 500;
  }
  .sum input {
    text-align: right;
    font: 600 calc(18px * var(--t)) / 1.4 var(--head);
    color: var(--tx);
  }
  .faces {
    display: flex;
    gap: 4px;
    margin: 0 -16px;
    padding: 4px 16px 6px;
    overflow: auto hidden;
  }
  button {
    flex: none;
    display: grid;
    justify-items: center;
    width: 86px;
    text-align: center;
  }
  .face {
    position: relative;
    margin-bottom: 8px;
    border-radius: 50%;
    box-shadow: 0 0 0 0 transparent;
    transition: box-shadow var(--dur) var(--ease);
  }
  .face.waits {
    box-shadow: 0 0 0 3px var(--bg), 0 0 0 5.5px rgba(10, 175, 251, 0.75);
    animation: ask 1.8s var(--ease) infinite;
  }
  .face.yes {
    box-shadow: 0 0 0 3px var(--bg), 0 0 0 5.5px var(--ok);
  }
  .face i {
    position: absolute;
    right: -3px;
    bottom: -2px;
    width: 24px;
    height: 24px;
    color: #fff;
    background: #7a8494;
    box-shadow: 0 0 0 3px var(--bg);
  }
  .face .yes {
    background: #1f9d62;
  }
  @keyframes ask {
    50% {
      box-shadow: 0 0 0 3px var(--bg), 0 0 0 5.5px rgba(10, 175, 251, 0.25);
    }
  }
  b {
    max-width: 84px;
    font-weight: 500;
    font-size: 14px;
  }
  small {
    font-size: 12.5px;
    color: var(--tx2);
  }
  .nobody {
    display: flex;
    align-items: center;
    gap: 16px;
    padding: 6px 8px 10px;
    color: var(--tx2);
  }
  .nobody i {
    position: relative;
    flex: none;
    width: 46px;
    height: 46px;
    background: radial-gradient(circle, #0aaffb 0 5px, transparent 5.5px);
  }
  .nobody i::before,
  .nobody i::after {
    content: "";
    position: absolute;
    inset: 0;
    border-radius: 50%;
    border: 1.5px solid #0aaffb;
    animation: wave 2.6s linear infinite;
  }
  .nobody i::after {
    animation-delay: -1.3s;
  }
  @keyframes wave {
    from {
      transform: scale(0.25);
      opacity: 0.9;
    }
    to {
      transform: scale(1);
      opacity: 0;
    }
  }
  :global(.still) .face.waits,
  :global(.still) .nobody i::before,
  :global(.still) .nobody i::after {
    animation: none;
  }
</style>
