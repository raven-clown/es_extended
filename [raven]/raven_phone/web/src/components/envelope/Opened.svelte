<script>
  import { onMount, untrack } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Icon from "../Icon.svelte";
  import Sheet from "../Sheet.svelte";
  import Skeleton from "../Skeleton.svelte";
  import Cover from "./Cover.svelte";
  import { money } from "../../lib/bank.svelte.js";
  import { envelopes, mayOpen, openEnvelope, peopleOf, stateNow } from "../../lib/envelopes.svelte.js";
  import { fade } from "../../lib/motion.js";
  import { phone, t } from "../../lib/phone.svelte.js";
  import { clockOf } from "../../lib/rules.js";

  // One envelope of a chat: opening it, and who got what. from is the name of who sent it
  let { room, message, from, onclose } = $props();
  let people = $state(null);
  let failed = $state("");
  let busy = $state(false);
  const one = $derived(envelopes[message]);
  const state = $derived(stateNow(one));
  const got = $derived(one.mine !== null);
  const closed = $derived(!got && mayOpen(one) && state === "open");

  async function look() {
    const answer = await peopleOf(room, message);
    if (!answer) return;
    people = answer.people || people || [];
    failed = answer.why || "";
  }
  onMount(look);
  // Somebody else opened it while it is on the screen
  let before = untrack(() => one.left);
  $effect(() => {
    if (one.left === before) return;
    before = one.left;
    look();
  });
  async function open() {
    busy = true;
    if (await openEnvelope(room, message)) look();
    busy = false;
  }
  const under = $derived.by(() => {
    if (state === "waiting") return t("envelope_waiting");
    if (got && one.shares === 1) return t("envelope_yours");
    const count = one.shares > 1 ? t("envelope_taken", one.shares - one.left, one.shares) : "";
    const sum = one.amount !== null ? t("envelope_sum", money(one.amount)) : "";
    const end = state === "over" ? t("envelope_over") : state === "open" ? t("envelope_until", new Date(one.till * 1000).toLocaleString(t("date_locale"), { weekday: "short", hour: "2-digit", minute: "2-digit", hour12: phone.settings?.hour24 === false })) : "";
    return [count, sum, end].filter(Boolean);
  });
</script>

<Sheet {onclose}>
  <div class="top">
    <Cover design={one.design} wide={336} open={!closed && state !== "waiting"} paper={got ? money(one.mine) : one.own ? money(one.amount) : closed ? "" : null}>
      <b class="cut">{one.wish || t("envelope")}</b><span class="cut">{one.own ? t("envelope_mine") : t("envelope_from", from)}</span>
    </Cover>
  </div>
  <p class="says">{#each [under].flat() as line (line)}<span>{line}</span>{/each}</p>
  <div class="rest">
    {#if !people}<Skeleton rows={3} height={58} />
    {:else if people.length}
      <div class="group" in:fade={{}}>
        {#each people as p, i (i)}
          <div class="one"><Avatar name={p.me ? phone.me.name : p.name} picture={p.me ? phone.me.picture : null} size={38} /><span><b class="cut">{p.me ? t("bill_yours") : p.name}</b><small>{p.at ? clockOf(p.at * 1000, phone.settings?.hour24 !== false) : ""}{#if p.best}<em><Icon name="star" size={14} width={2.2} />{t("envelope_best")}</em>{/if}</small></span><strong>{p.amount !== null ? money(p.amount) : t("envelope_secret")}</strong></div>
        {/each}
      </div>
    {:else}<p class="hint none" in:fade={{}}>{failed || t(state === "over" ? "envelope_nobody_over" : "envelope_nobody")}</p>{/if}
  </div>
  <div class="do">{#if closed}<button class="btn main press" onclick={open} disabled={busy}>{t("envelope_open")}</button>{:else}<button class="btn press" onclick={onclose}>{t("done")}</button>{/if}</div>
</Sheet>

<style>
  .top {
    display: grid;
    justify-items: center;
  }
  .top b {
    font: 600 calc(20px * var(--t)) / 1.45 var(--head);
  }
  .top span {
    font-size: calc(15px * var(--t));
    line-height: 1.45;
  }
  .says {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: 2px 14px;
    min-height: 24px;
    margin: 14px 8px;
    color: var(--tx2);
  }
  .rest {
    height: 236px;
    border-radius: 20px;
    overflow: hidden auto;
  }
  .none {
    padding-top: 74px;
    text-align: center;
  }
  .one {
    position: relative;
    display: flex;
    align-items: center;
    gap: 13px;
    min-height: 58px;
    padding: 8px 16px;
  }
  .one + .one::before {
    content: "";
    position: absolute;
    left: 67px;
    right: 16px;
    top: 0;
    height: 1px;
    background: var(--line);
  }
  .one span {
    flex: 1;
    min-width: 0;
  }
  .one b {
    display: block;
    font-weight: 500;
  }
  .one small {
    display: flex;
    gap: 9px;
    font-size: calc(13.5px * var(--t));
    line-height: 1.45;
    color: var(--tx2);
  }
  em {
    display: flex;
    align-items: center;
    gap: 4px;
    font-style: normal;
    color: #d99a2b;
  }
  strong {
    font: 600 calc(16.5px * var(--t)) / 1.4 var(--head);
  }
  .do {
    display: grid;
    margin-top: 16px;
  }
</style>
