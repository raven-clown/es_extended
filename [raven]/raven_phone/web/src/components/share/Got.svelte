<script>
  import { untrack } from "svelte";
  import Sheet from "../Sheet.svelte";
  import Handed from "./Handed.svelte";
  import { copyText } from "../../lib/copy.js";
  import { can, say, t } from "../../lib/phone.svelte.js";
  import { accept, canPay, cardNumber } from "../../lib/share.svelte.js";

  // no: what the other button does. onyes comes before the card is opened
  let { card: given, title, no, onno, onyes = () => {}, onclose } = $props();
  // The offer is gone from the phone as soon as it is answered
  const card = untrack(() => given);
  const opens = $derived(card.what === "contact" ? can("contacts") : canPay());
  const copies = $derived(card.what === "account" || !opens);
  function take(run) {
    onyes();
    run(card);
  }
  const copy = () => {
    copyText(cardNumber(card));
    say(t("copied"));
  };
</script>

<Sheet {title} {onclose}>
  <Handed {card} />
  <div class="buttons">
    {#if opens}<button class="btn main press" onclick={() => take(accept)}>{t(card.what === "contact" ? "share_save" : "bank_send")}</button>{/if}
    {#if copies}<button class="btn press" class:main={!opens} onclick={() => take(copy)}>{t("share_copy")}</button>{/if}
    <button class="btn press quiet" onclick={onno}>{no}</button>
  </div>
</Sheet>

<style>
  .buttons {
    display: grid;
    gap: 9px;
    margin-top: 16px;
  }
  .btn:not(.main) {
    background: var(--card);
    box-shadow: var(--card-hi);
  }
  .btn.quiet {
    color: var(--tx2);
    background: none;
    box-shadow: none;
  }
</style>
