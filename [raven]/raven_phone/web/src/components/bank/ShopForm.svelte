<script>
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Row from "../Row.svelte";
  import Segment from "../Segment.svelte";
  import PickAccount from "./PickAccount.svelte";
  import Plate from "./Plate.svelte";
  import { account, bank, byNumber, money, nameOf } from "../../lib/bank.svelte.js";
  import { MOST_DIGITS } from "../../lib/money.js";
  import { fold } from "../../lib/motion.js";
  import { phone, say, t } from "../../lib/phone.svelte.js";
  import { digits } from "../../lib/rules.js";
  import { changeShop, pinShop, shops } from "../../lib/shops.svelte.js";

  // shop is the one that is changed, without it a new one is pinned
  let { shop = null, onclose } = $props();
  let name = $state(shop?.name || "");
  let into = $state(byNumber(shop?.account) ? shop.account : bank.at);
  let fixed = $state(!!shop?.price);
  let typed = $state(shop?.price ? money(shop.price, "") : "");
  let hours = $state(shops.hours[0]);
  let choosing = $state(false);
  let busy = $state(false);

  const mine = $derived(byNumber(into));
  const price = $derived(fixed ? Number(digits(typed)) || null : null);
  const ready = $derived(name.trim() !== "" && !!mine && (!fixed || price));
  const typing = (e) => (typed = e.currentTarget.value = digits(e.currentTarget.value) ? money(digits(e.currentTarget.value).slice(0, MOST_DIGITS), "") : "");

  async function submit() {
    if (!ready || busy) return;
    busy = true;
    const value = { name: name.trim(), account: into, price, hours };
    const got = await (shop ? changeShop(shop.id, value) : pinShop(value));
    busy = false;
    if (got.away) return;
    if (got.why) {
      if (got.text) say(got.text, true);
      if (got.why === "shop_gone") onclose();
      return;
    }
    say(t(shop ? "shop_saved" : "shop_pinned"));
    onclose();
  }
</script>

<Page title={t(shop ? "shop_edit" : "shop_setup")} onback={onclose}>
  {#snippet foot()}<button class="btn main press wide" onclick={submit} disabled={!ready || busy}>{#if !shop}<Icon name="pin" size={21} />{/if}{t(shop ? "save" : "shop_pick")}</button>{/snippet}
  <Plate name={name.trim()} account={into} {price} />
  <div class="group first">
    <label class="line"><Icon name="shop" size={20} /><input bind:value={name} maxlength={phone.cfg.shops.name} placeholder={t("shop_name_hint")} disabled={busy} /></label>
    <Row label={mine ? nameOf(mine) : ""} text={mine ? account(mine.number) : ""} value={t("bill_into")} go={bank.accounts.length > 1} onclick={bank.accounts.length > 1 ? () => (choosing = true) : null}>{#snippet lead()}<i class="chip" style:--c={mine?.color}></i>{/snippet}</Row>
  </div>
  <p class="lead">{t("shop_price_label")}</p>
  <Segment value={fixed} onchange={(v) => (fixed = v)} options={[{ value: false, label: t("shop_price_any") }, { value: true, label: t("shop_price_own") }]} />
  {#if fixed}<div transition:fold={{}}><div class="group sum"><label class="line"><b>{bank.sign}</b><input inputmode="numeric" value={typed} oninput={typing} placeholder="0" disabled={busy} /></label></div></div>{/if}
  {#if !shop}
    <p class="lead">{t("shop_hours")}</p>
    <div class="hours" role="radiogroup" aria-label={t("shop_hours")}>
      {#each shops.hours as hour (hour)}<button class="press" class:on={hours === hour} role="radio" aria-checked={hours === hour} disabled={busy} onclick={() => (hours = hour)}>{t("shop_hour", hour)}</button>{/each}
    </div>
    <p class="hint">{t("shop_setup_text")}</p>
  {/if}
</Page>
{#if choosing}<PickAccount title={t("bill_into")} at={into} onpick={(v) => (into = v)} onclose={() => (choosing = false)} />{/if}

<style>
  .wide {
    width: 100%;
  }
  .first {
    margin-top: 18px;
  }
  .line {
    display: flex;
    align-items: center;
    gap: 13px;
    height: 54px;
    padding: 0 16px 0 23px;
    color: var(--tx3);
  }
  .line input {
    padding-left: 9px;
    color: var(--tx);
  }
  .line + :global(.row) {
    border-top: 1px solid var(--line);
  }
  .sum {
    margin-top: 10px;
  }
  .sum b {
    width: 20px;
    text-align: center;
    font: 600 calc(19px * var(--t)) / 1 var(--head);
  }
  .sum input {
    font: 600 calc(19px * var(--t)) / 1.5 var(--head);
  }
  .lead {
    margin: 18px 6px 9px;
  }
  .hours {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(70px, 1fr));
    gap: 8px;
  }
  .hours button {
    height: 46px;
    border-radius: 14px;
    text-align: center;
    font: 500 calc(15.5px * var(--t)) / 1 var(--head);
    background: var(--card);
    box-shadow: var(--card-hi), 0 0 0 2px transparent;
    transition: box-shadow var(--dur) var(--ease), color var(--dur) var(--ease), transform var(--dur-fast) var(--ease);
  }
  .hours .on {
    color: var(--link);
    box-shadow: var(--card-hi), 0 0 0 2px var(--link);
  }
  .chip {
    width: 42px;
    height: 28px;
    border-radius: 7px;
    background: linear-gradient(160deg, rgba(255, 255, 255, 0.3), transparent 60%), linear-gradient(rgba(6, 10, 20, 0.2), rgba(6, 10, 20, 0.4)), var(--c);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35);
  }
</style>
