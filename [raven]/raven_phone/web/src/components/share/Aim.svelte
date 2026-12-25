<script>
  import { fade, rise } from "../../lib/motion.js";
  import { t } from "../../lib/phone.svelte.js";
  import { aim } from "../../lib/shops.svelte.js";
  // As large as the phone is on this screen
  let { size = 1 } = $props();
</script>

{#if aim.on}
  <div class="aim" class:ok={aim.ok} style:zoom={size} transition:rise={{}}>
    <i></i>
    <p>{#key aim.ok}<span transition:fade={{}}>{t(aim.ok ? "shop_aim" : "shop_aim_far")}</span>{/key}</p>
    <span class="key" class:off={!aim.ok}><kbd>{t("shop_key_pin")}</kbd>{t("shop_aim_pin")}</span>
    <span class="key"><kbd>{t("shop_key_cancel")}</kbd>{t("cancel")}</span>
  </div>
{/if}

<style>
  .aim {
    position: absolute;
    left: 50%;
    bottom: 7vh;
    display: flex;
    align-items: center;
    gap: 16px;
    height: 58px;
    margin-left: -310px;
    width: 620px;
    padding: 0 20px;
    border-radius: 14px;
    color: #f3f4f7;
    font: 400 16px/1.5 var(--body);
    background: linear-gradient(180deg, rgba(30, 36, 50, 0.84), rgba(14, 17, 25, 0.84));
    box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.13), inset 0 1px 0 rgba(255, 255, 255, 0.14), 0 18px 34px -18px rgba(0, 0, 0, 0.8);
  }
  i {
    flex: none;
    width: 12px;
    height: 12px;
    border-radius: 50%;
    background: #aab0ba;
    box-shadow: 0 0 0 5px rgba(170, 176, 186, 0.2);
    transition: background-color var(--dur) var(--ease), box-shadow var(--dur) var(--ease);
  }
  .ok i {
    background: #0aaffb;
    box-shadow: 0 0 0 5px rgba(10, 175, 251, 0.25);
  }
  p {
    flex: 1;
    display: grid;
    min-width: 0;
  }
  p span {
    grid-area: 1 / 1;
    white-space: nowrap;
  }
  .key {
    flex: none;
    display: flex;
    align-items: center;
    gap: 8px;
    color: #c3c9d4;
    transition: opacity var(--dur) var(--ease);
  }
  .off {
    opacity: 0.4;
  }
  kbd {
    padding: 3px 10px;
    border-radius: 7px;
    font: 600 14px/1.6 var(--head);
    color: #fff;
    background: rgba(255, 255, 255, 0.13);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.2), 0 2px 0 rgba(0, 0, 0, 0.35);
  }
</style>
