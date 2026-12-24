<script>
  import Icon from "../Icon.svelte";
  import { fade } from "../../lib/motion.js";
  import { money } from "../../lib/bank.svelte.js";
  import { t } from "../../lib/phone.svelte.js";
  import { SIZE, dots, encode } from "../../lib/qr.js";

  // The sign of a shop the way it stands on a table
  let { name = "", account = "", price = null } = $props();
  const spots = $derived(dots(encode(`RAVEN:${account}`)));
  const EYES = [[0, 0], [SIZE - 7, 0], [0, SIZE - 7]];
</script>

<div class="stand">
  <div class="plate">
    <p><Icon name="shop" size={19} /><b class="cut" class:none={!name}>{name || t("shop_name_hint")}</b></p>
    <svg viewBox="0 0 {SIZE} {SIZE}" aria-hidden="true">
      {#each EYES as [x, y] (`${x}:${y}`)}
        <rect x={x + 0.5} y={y + 0.5} width="6" height="6" rx="2" fill="none" stroke="currentColor" />
        <rect x={x + 2} y={y + 2} width="3" height="3" rx="1.05" fill="#0a94ee" />
      {/each}
      {#each spots as [x, y] (x * SIZE + y)}<circle cx={x + 0.5} cy={y + 0.5} r="0.43" />{/each}
    </svg>
    <div class="price">{#key price ? "sum" : "any"}<strong class:any={!price} class="cut" in:fade={{}}>{price ? money(price) : t("shop_any")}</strong>{/key}</div>
  </div>
  <i class="foot"></i>
</div>

<style>
  .stand {
    position: relative;
    display: grid;
    justify-items: center;
    padding-bottom: 15px;
  }
  .plate {
    position: relative;
    z-index: 1;
    width: 176px;
    border-radius: 14px 14px 5px 5px;
    overflow: hidden;
    color: #121823;
    background: linear-gradient(105deg, #fff 0 46%, #f1f5fa 46.4% 62%, #fff 62.4%);
    box-shadow: inset 0 1px 0 #fff, 0 0 0 1px rgba(16, 26, 44, 0.08), 0 22px 26px -20px rgba(0, 0, 0, 0.85);
  }
  p {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 7px;
    height: 40px;
    padding: 0 12px;
    color: #fff;
    background: linear-gradient(180deg, #2fb0f5, #0a84da);
  }
  b {
    font: 600 16px / 1.6 var(--head);
    transition: opacity var(--dur) var(--ease);
  }
  .none {
    opacity: 0.72;
  }
  svg {
    display: block;
    width: 112px;
    height: 112px;
    margin: 13px auto 0;
    fill: currentColor;
  }
  .price {
    display: grid;
    place-items: center;
    height: 40px;
    padding: 0 10px;
  }
  .price > * {
    grid-area: 1 / 1;
  }
  strong {
    max-width: 100%;
    font: 600 20px / 1.5 var(--head);
  }
  .any {
    font-size: 15px;
    font-weight: 500;
    color: #4e5a6c;
  }
  .foot {
    position: absolute;
    bottom: 0;
    width: 214px;
    height: 24px;
    border-radius: 7px;
    background: linear-gradient(180deg, #d9e2ec, #9aa9bb);
    box-shadow: inset 0 1px 0 #fff, 0 14px 18px -10px rgba(0, 0, 0, 0.6);
    clip-path: polygon(7% 0, 93% 0, 100% 72%, 98.6% 100%, 1.4% 100%, 0 72%);
  }
</style>
