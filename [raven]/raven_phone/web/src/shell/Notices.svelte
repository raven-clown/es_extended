<script>
  import { fold } from "../lib/motion.js";
  import { phone, realMinute, t } from "../lib/phone.svelte.js";
  import { clockText } from "../lib/rules.js";
  import Notice from "./Notice.svelte";
  const h24 = $derived(phone.settings?.hour24 !== false);
</script>

<div class="shade">
  <button class="out" tabindex="-1" aria-hidden="true" onclick={() => (phone.panel = null)}></button>
  <div class="two">
    <p><strong>{clockText(realMinute(), h24)}</strong>{t("here")}</p>
    {#if phone.city.minute != null}<p><strong>{clockText(phone.city.minute, h24)}</strong>{t("city")}</p>{/if}
  </div>
  <div class="head">
    <h3>{t(phone.notices.length ? "notices" : "notices_none")}</h3>
    {#if phone.notices.length}<button class="gd press" onclick={() => (phone.notices = [])}>{t("notices_clear")}</button>{/if}
  </div>
  <div class="list">
    {#each phone.notices as notice (notice.id)}<div out:fold={{}}><Notice {notice} glass="gd" /></div>{/each}
  </div>
</div>

<style>
  .shade {
    position: absolute;
    inset: 0;
    display: flex;
    flex-direction: column;
    padding: 84px 16px 40px;
    color: #fff;
    background: rgba(8, 9, 14, 0.62);
    backdrop-filter: blur(28px) saturate(1.3);
  }
  .out {
    position: absolute;
    inset: 0;
    cursor: default;
  }
  .two {
    display: flex;
    gap: 34px;
    padding: 0 12px;
    font-weight: 500;
    font-size: 15px;
    color: rgba(255, 255, 255, 0.72);
  }
  strong {
    display: block;
    font: 600 54px/1.05 var(--head);
    letter-spacing: -1.5px;
    color: #fff;
  }
  .head {
    position: relative;
    display: flex;
    align-items: center;
    justify-content: space-between;
    min-height: 38px;
    margin: 30px 10px 12px;
  }
  h3 {
    font: 600 18px var(--head);
  }
  .head button {
    height: 36px;
    padding: 0 16px;
    border-radius: 18px;
    font-weight: 500;
    font-size: 14.5px;
  }
  .list {
    position: relative;
    min-height: 0;
    overflow: hidden auto;
    border-radius: 26px;
  }
  .list > div {
    padding-bottom: 9px;
  }
</style>
