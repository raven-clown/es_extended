<script>
  import { fade, rise } from "../../lib/motion.js";
  import { t } from "../../lib/phone.svelte.js";
  import { aim } from "../../lib/shops.svelte.js";
  // As large as the phone is on this screen
  let { size = 1 } = $props();
</script>

{#if aim.on}
  <div class="aim on-game" class:ok={aim.ok} style:zoom={size} transition:rise={{}}>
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
    padding: 0 26px;
    border-radius: 999px;
    color: #f3f4f7;
    font: 400 16px/1.5 var(--body);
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
    padding: 3px 12px;
    border-radius: 999px;
    font: 600 14px/1.6 var(--head);
    color: #fff;
    background: rgba(255, 255, 255, 0.1);
    box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.18);
  }
</style>
