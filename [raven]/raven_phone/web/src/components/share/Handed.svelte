<script>
  import Avatar from "../Avatar.svelte";
  import { money } from "../../lib/bank.svelte.js";
  import { band } from "../../lib/money.js";
  import { pictureUrl, t } from "../../lib/phone.svelte.js";
  import { cardName, cardNumber } from "../../lib/share.svelte.js";

  // What goes from one phone to the other, as a card
  let { card } = $props();
</script>

<div class="handed" class:money={card.what === "account"}>
  {#if card.what === "account"}<svg class="lines" viewBox="0 0 376 150" preserveAspectRatio="none" aria-hidden="true"><path d={band(card.value, 376, 150)} /></svg>
  {:else if card.picture}<img src={pictureUrl(card.picture, true)} alt="" />{/if}
  <Avatar name={cardName(card)} picture={card.picture} icon={card.what === "account" ? "bank" : "user"} size={card.what === "account" ? 58 : 92} />
  <span><b class="cut">{cardName(card) || t("scan_account")}</b>{cardNumber(card)}{#if card.amount}<strong>{t("share_asks", money(card.amount))}</strong>{/if}</span>
</div>

<style>
  .handed {
    position: relative;
    display: flex;
    align-items: center;
    gap: 17px;
    min-height: 132px;
    padding: 20px;
    border-radius: 24px;
    overflow: hidden;
    color: #fff;
    background: linear-gradient(120deg, #35404f, #1c222c);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.24), 0 18px 28px -18px rgba(0, 0, 0, 0.7);
  }
  .money {
    background: linear-gradient(125deg, #1d8fdc, #0b4f86);
  }
  img {
    position: absolute;
    inset: -30px;
    width: calc(100% + 60px);
    height: calc(100% + 60px);
    object-fit: cover;
    filter: blur(22px) brightness(0.6) saturate(1.2);
  }
  .lines {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    fill: none;
    stroke: rgba(255, 255, 255, 0.17);
  }
  .handed > :global(.av) {
    position: relative;
    box-shadow: 0 0 0 3px rgba(255, 255, 255, 0.22);
  }
  span {
    position: relative;
    flex: 1;
    min-width: 0;
    font: 500 calc(17px * var(--t)) / 1.5 var(--head);
  }
  b {
    display: block;
    font: 600 calc(21px * var(--t)) / 1.4 var(--head);
  }
  strong {
    display: block;
    font-weight: 600;
  }
</style>
