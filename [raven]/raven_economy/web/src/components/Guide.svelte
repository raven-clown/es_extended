<script>
  import Icon from "./Icon.svelte";
  import ItemImg from "./ItemImg.svelte";
  import { ui, t } from "../lib/state.svelte.js";
  import { accountIcon } from "../lib/offers.js";
  import { num } from "../lib/format.js";

  let { onwaypoint } = $props();
  let openId = $state(null);
  let query = $state("");

  const shops = $derived.by(() => {
    const list = ui.guide?.shops ?? [];
    const q = query.trim().toLowerCase();
    if (!q) return list;
    return list
      .map((s) => ({ ...s, offers: s.offers.filter((o) => o.label.toLowerCase().includes(q) || o.item.toLowerCase().includes(q)) }))
      .filter((s) => s.label.toLowerCase().includes(q) || s.offers.length > 0);
  });

  $effect(() => {
    if (openId == null && shops.length > 0) openId = shops[0].id;
  });
</script>

<div class="guide">
  <div class="guide-bar">
    <label class="search">
      <Icon name="search" size={14} />
      <input placeholder={t("search")} bind:value={query} />
    </label>
  </div>
  <div class="guide-list">
    {#each shops as s (s.id)}
      <div class="acc" class:open={openId === s.id || !!query.trim()}>
        <div class="acc-head">
          <button type="button" class="acc-toggle" onclick={() => (openId = openId === s.id ? "" : s.id)}>
            <span class="acc-icon"><Icon name={s.icon ?? "cart"} size={18} /></span>
            <span class="acc-text">
              <strong>{s.label}</strong>
              {#if s.description}<small>{s.description}</small>{/if}
            </span>
            <span class="acc-count">{s.offers.length}</span>
            <span class="acc-chev"><Icon name="chev" size={14} /></span>
          </button>
          <button type="button" class="ghost" onclick={() => onwaypoint(s.coords)}><Icon name="pin" size={13} />{t("go")}</button>
        </div>
        <div class="acc-body">
          <div class="acc-inner">
            {#each s.offers as o (o.id)}
              <div class="price-row">
                <span class="mini"><ItemImg base={ui.images} name={o.item} label={o.label} /></span>
                <span class="row-label">{o.label}{#if o.count > 1}<em> x{o.count}</em>{/if}</span>
                <span class="caption">{o.trade === "sell" ? t("sells_for") : t("costs")}</span>
                <span class="amount" class:dirty={o.account === "black_money"}><Icon name={accountIcon(o.account, ui.accounts)} size={13} />{num(o.price)}</span>
                {#if ui.guide?.sources?.[o.item]}
                  <button type="button" class="ghost small" onclick={() => onwaypoint(ui.guide.sources[o.item])}><Icon name="map" size={12} />{t("find")}</button>
                {:else}
                  <span class="spacer"></span>
                {/if}
              </div>
            {/each}
            {#if s.exchanges > 0}
              <div class="price-row more"><Icon name="swap" size={13} /><span>+{s.exchanges} {t("trade")}</span></div>
            {/if}
          </div>
        </div>
      </div>
    {/each}
    {#if shops.length === 0}
      <div class="empty">{t("empty")}</div>
    {/if}
  </div>
</div>
