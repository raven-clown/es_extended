<script>
  import Icon from "./Icon.svelte";
  import ItemImg from "./ItemImg.svelte";
  import Num from "./Num.svelte";
  import { ui, t } from "../lib/state.svelte.js";
  import { primary, held, stateOf, maxTimes, entryLabel, accountIcon } from "../lib/offers.js";
  import { fill, num } from "../lib/format.js";

  let { offer, selected = false, onpick } = $props();

  const view = $derived(ui.view);
  const main = $derived(primary(offer));
  const state = $derived(stateOf(offer, view));
  const simple = $derived((offer.trade === "sell" || offer.trade === "buy") && offer.give.length === 1 && offer.get.length === 1);
  const price = $derived(offer.trade === "sell" ? offer.get[0] : offer.give[0]);
  const have = $derived(main && main.t === "item" ? held(view, main) : null);
  const ready = $derived(maxTimes(offer, view));

  const badge = $derived.by(() => {
    if (state === "locked") return { icon: "lock", text: t("locked"), tone: "muted" };
    if (state === "done") return { icon: "check", text: t("done"), tone: "ok" };
    if (state === "sold_out") return { icon: "stack", text: t("sold_out"), tone: "muted" };
    if (offer.left != null) return { icon: "user", text: fill(t("left"), num(offer.left)), tone: "accent" };
    if (offer.stock != null) return { icon: "stack", text: fill(t("stock"), num(offer.stock)), tone: "accent" };
    return null;
  });
</script>

<button type="button" class="card {state}" class:selected class:mission={offer.kind === "mission"} onclick={() => onpick?.(offer.id)}>
  <div class="card-top">
    <span class="well">
      <ItemImg base={ui.images} name={main.name} kind={main.t} label={entryLabel(main, view, ui.accounts)} icon={accountIcon(main.name, ui.accounts)} />
      {#if main.count > 1}<em class="qty">x{num(main.count)}</em>{/if}
    </span>
    {#if badge}
      <span class="badge {badge.tone}"><Icon name={badge.icon} size={11} stroke={2.2} />{badge.text}</span>
    {/if}
  </div>

  <div class="card-name">{offer.label}</div>

  {#if simple}
    <div class="card-price">
      <span class="caption">{offer.kind === "mission" ? t("reward") : offer.trade === "sell" ? t("sells_for") : t("costs")}</span>
      <span class="amount" class:dirty={price.name === "black_money"}>
        <Icon name={accountIcon(price.name, ui.accounts)} size={14} />
        {num(price.count)}
      </span>
    </div>
  {:else}
    <div class="card-flow">
      <span class="stack">
        {#each offer.give.slice(0, 5) as e (e.t + e.name)}
          <span class="avatar" class:short={held(view, e) < e.count}>
            <ItemImg base={ui.images} name={e.name} kind={e.t} label={entryLabel(e, view, ui.accounts)} icon={accountIcon(e.name, ui.accounts)} />
          </span>
        {/each}
        {#if offer.give.length > 5}<span class="avatar more">+{offer.give.length - 5}</span>{/if}
      </span>
      <Icon name="arrow" size={13} />
      <span class="chips">
        {#each offer.get.slice(0, 2) as e (e.t + e.name)}
          <span class="chip get">
            <span class="mini"><ItemImg base={ui.images} name={e.name} kind={e.t} label={entryLabel(e, view, ui.accounts)} icon={accountIcon(e.name, ui.accounts)} /></span>
            {num(e.count)}
          </span>
        {/each}
      </span>
    </div>
  {/if}

  {#if simple && have != null}
    <div class="card-have" class:none={have === 0}>{t("have").split("%s")[0]}<Num value={have} />{t("have").split("%s")[1] ?? ""}</div>
  {:else if !simple && state === "ok"}
    <div class="card-have ready">{t("ready").split("%s")[0]}<Num value={ready} />{t("ready").split("%s")[1] ?? ""}</div>
  {:else if !simple && state === "missing"}
    <div class="card-have none">{t("not_ready")}</div>
  {/if}
</button>
