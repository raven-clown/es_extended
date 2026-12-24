<script>
  import { onMount } from "svelte";
  import Confirm from "../Confirm.svelte";
  import Empty from "../Empty.svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Skeleton from "../Skeleton.svelte";
  import Plate from "./Plate.svelte";
  import ShopForm from "./ShopForm.svelte";
  import { account, byNumber, nameOf } from "../../lib/bank.svelte.js";
  import { fade, fold } from "../../lib/motion.js";
  import { phone, say, t } from "../../lib/phone.svelte.js";
  import { endShop, leftText, loadShops, moveShop, shops } from "../../lib/shops.svelte.js";

  let { onclose } = $props();
  // null, "new", or the shop that is changed
  let form = $state(null);
  let sure = $state(null);
  let busy = $state(null);
  onMount(loadShops);

  const open = $derived((shops.rows || []).filter((s) => s.until > phone.now));
  const more = $derived(!!shops.rows && open.length < shops.most);
  const into = (shop) => (byNumber(shop.account) ? nameOf(byNumber(shop.account)) : account(shop.account));

  async function move(shop) {
    if (busy) return;
    busy = shop.id;
    const got = await moveShop(shop.id);
    busy = null;
    if (got.row) say(t("shop_moved"));
    else if (got.text) say(got.text, true);
  }
  async function end(shop) {
    const got = await endShop(shop.id);
    say(got.why ? got.text : t("shop_ended"), !!got.why);
  }
</script>

<Page title={t("shops")} onback={onclose}>
  {#snippet foot()}{#if more && open.length}<button class="btn main press wide" transition:fade={{}} onclick={() => (form = "new")}><Icon name="plus" size={20} width={2.2} />{t("shop_new")}</button>{/if}{/snippet}
  {#if shops.failed && !shops.rows}<Empty icon="shop" title={shops.failed} />
  {:else if !shops.rows}<Skeleton rows={1} height={379} />
  {:else}
    <div class="over">
      <div>
        {#each open as shop (shop.id)}
          <div out:fold={{}}>
            <div class="group shop">
              <Plate name={shop.name} account={shop.account} price={shop.price} />
              <div class="time"><span>{t("shop_left", leftText(shop.until))}</span><span class="cut">{t("shop_into", into(shop))}</span></div>
              <div class="do">
                <button class="press" onclick={() => move(shop)} disabled={busy !== null}><Icon name="pin" size={22} />{t("shop_move")}</button>
                <button class="press" onclick={() => (form = shop)} disabled={busy !== null}><Icon name="edit" size={22} />{t("edit")}</button>
                <button class="press" onclick={() => (sure = shop)} disabled={busy !== null}><Icon name="trash" size={22} />{t("shop_end")}</button>
              </div>
            </div>
          </div>
        {/each}
      </div>
      {#if !open.length}<div in:fade={{}}>
        {#if shops.most}<Empty icon="shop" title={t("shop_none")} text={t("shop_none_text")}><button class="btn main press" onclick={() => (form = "new")}><Icon name="pin" size={21} />{t("shop_setup")}</button></Empty>
        {:else}<Empty icon="shop" title={t("shop_not_you")} text={t("shop_not_you_text")} />{/if}
      </div>{/if}
    </div>
  {/if}
</Page>
{#if form}<ShopForm shop={form === "new" ? null : form} onclose={() => (form = null)} />{/if}
{#if sure}<Confirm text={t("shop_end_text", sure.name)} yes={t("shop_end")} onyes={() => end(sure)} onclose={() => (sure = null)} />{/if}

<style>
  .wide {
    width: 100%;
  }
  .over {
    display: grid;
    align-items: start;
  }
  .over > div {
    grid-area: 1 / 1;
    min-width: 0;
  }
  .shop {
    margin-bottom: 14px;
    padding: 24px 16px 14px;
  }
  .time {
    display: flex;
    justify-content: space-between;
    gap: 14px;
    margin: 22px 4px 0;
    color: var(--tx2);
  }
  .time span:first-child {
    flex: none;
    font-weight: 600;
    color: var(--tx);
  }
  .do {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 8px;
    margin-top: 16px;
  }
  .do button {
    display: grid;
    justify-items: center;
    gap: 4px;
    padding: 11px 4px 9px;
    border-radius: 14px;
    text-align: center;
    font-size: calc(14px * var(--t));
    background: var(--card2);
  }
</style>
