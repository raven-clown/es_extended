<script>
  import Icon from "./Icon.svelte";
  import Art from "./Art.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Stepper from "./Stepper.svelte";
  import PaneHead from "./PaneHead.svelte";

  const KIND_ICONS = { sell: "sell", buy: "cart", trade: "swap", mission: "mission" };
  import { ui, t } from "../lib/state.svelte.js";
  import { makeDeal } from "../lib/deal.svelte.js";
  import { primary, held, entryLabel, toneOf } from "../lib/offers.js";
  import { num, short, countOf, fullOf } from "../lib/format.js";
  import { pageIn, fadeBlur } from "../lib/motion.js";
  import Fill from "./Fill.svelte";
  import TextSwap from "./TextSwap.svelte";

  let { offer, ontrade } = $props();

  const deal = makeDeal(() => offer, (id, times) => ontrade(id, times));
  const view = $derived(ui.view);
  const main = $derived(offer ? primary(offer) : null);
</script>

<div class="detail">
  {#if !offer}
    <div class="empty" transition:fadeBlur>
      <span class="ic"><Icon name="tag" size={22} /></span>
      <b>{t("pick")}</b>
    </div>
  {:else}
    <div class="body" transition:fadeBlur>
      <PaneHead icon={KIND_ICONS[offer.kind] ?? "tag"} title={t("kind_" + offer.kind)}>
        {#if deal.countdown}<span class="reset" transition:fadeBlur><Icon name="clock" size={12} /><span>{deal.countdown}</span></span>{/if}
      </PaneHead>
      <div class="offer-swap">
        {#key offer.id}
          <div class="content" in:pageIn out:pageIn={{ from: -1 }}>
            <div class="head">
              <span class="pic"><Art e={main} /></span>
              <div class="info">
                <span class="name">{offer.label}</span>
                {#if offer.description}<span class="desc">{offer.description}</span>{/if}
              </div>
            </div>

            <div class="lists">
              <section>
                <h3>{t("you_give")}</h3>
                {#each offer.give as e (e.t + e.name)}
                  {@const need = e.count * deal.times}
                  {@const have = held(view, e)}
                  <div class="row" class:short={have < need}>
                    <span class="well"><Art {e} /></span>
                    <span class="text">
                      <span class="rl">{entryLabel(e, view, ui.accounts)}</span>
                      <span class="rh" title={fullOf(e, have)}><Fill tpl={t("have")} value={have} format={countOf(e)} /></span>
                    </span>
                    <span class="need" title={fullOf(e, need)}><SubtleNumber value={need} format={countOf(e)} /></span>
                  </div>
                {/each}
              </section>
              <div class="arrow"><Icon name="arrow" size={13} /></div>
              <section>
                <h3>{t("you_get")}</h3>
                {#each offer.get as e (e.t + e.name)}
                  <div class="row get tone-{toneOf(e)}">
                    <span class="well"><Art {e} /></span>
                    <span class="text"><span class="rl">{entryLabel(e, view, ui.accounts)}</span></span>
                    <span class="need" title={fullOf(e, e.count * deal.times)}>+<SubtleNumber value={e.count * deal.times} format={countOf(e)} /></span>
                  </div>
                {/each}
              </section>
            </div>

            {#if offer.left != null || offer.stock != null}
              <div class="meta">
                {#if offer.left != null}<span class="chip warn"><Icon name="user" size={11} /><Fill tpl={t(deal.leftKey)} value={offer.left} format={num} /></span>{/if}
                {#if offer.stock != null}
                  <span class="chip" class:red={offer.stock === 0} class:warn={offer.stock > 0}>
                    <Icon name="stack" size={11} />
                    <TextSwap value={offer.stock === 0}>
                      {#snippet children(out)}{#if out}{t("sold_out")}{:else}<Fill tpl={t("stock")} value={offer.stock} format={short} />{/if}{/snippet}
                    </TextSwap>
                  </span>
                {/if}
              </div>
            {/if}
          </div>
        {/key}
      </div>

      <div class="action">
        <div class="step-slot" class:off={deal.state === "locked" || offer.max <= 1} inert={deal.state === "locked" || offer.max <= 1}>
          <Stepper bind:value={deal.times} min={1} max={Math.max(1, deal.max)} disabled={deal.max < 1 || deal.busy} maxLabel={t("max")} />
        </div>
        <button type="button" class="confirm" disabled={!deal.can && !deal.flash} onclick={deal.confirm}>
          <span class="face">
            <TextSwap value={deal.face}>
              {#snippet children(k)}
                {#if k === "busy"}
                  <span class="t-shimmer" data-text={t("working")}>{t("working")}</span>
                {:else if k === "flash"}
                  <Icon name="check" size={15} /><span>{t("traded")}</span>
                {:else if k.startsWith("lock|")}
                  <Icon name="lock" size={14} /><span class="ell">{k.slice(5)}</span>
                {:else if k.startsWith("count|")}
                  <span class="ell">{k.slice(6)} x<SubtleNumber value={deal.times} format={num} /></span>
                {:else}
                  <span class="ell">{k.slice(5)}</span>
                {/if}
              {/snippet}
            </TextSwap>
          </span>
        </button>
        <div class="error">
          <TextSwap value={deal.error}>
            {#snippet children(msg)}{msg}{/snippet}
          </TextSwap>
        </div>
      </div>
    </div>
  {/if}
</div>

<style>
  .detail {
    position: relative;
    flex: 1;
    min-height: 0;
    display: grid;
  }
  .detail > * {
    grid-area: 1 / 1;
    min-width: 0;
  }
  .empty {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(10 * var(--u));
    color: var(--muted);
  }
  .empty .ic {
    width: calc(46 * var(--u));
    height: calc(46 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: calc(12 * var(--u));
    background: var(--surface-2);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .empty b {
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  .body {
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
  }
  .offer-swap {
    flex: 1;
    min-height: 0;
    display: grid;
    grid-template-rows: minmax(0, 1fr);
  }
  .content {
    grid-area: 1 / 1;
    min-width: 0;
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
  }
  .step-slot {
    transition:
      opacity var(--dur-fast) var(--ease),
      filter var(--dur-fast) var(--ease);
  }
  .step-slot.off {
    opacity: 0;
    filter: blur(2px);
    pointer-events: none;
  }
  .ell {
    min-width: 0;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .head {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .pic {
    width: calc(64 * var(--u));
    height: calc(64 * var(--u));
    flex-shrink: 0;
    padding: calc(7 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--surface-2);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .info {
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
  }
  .reset {
    display: inline-flex;
    align-items: center;
    gap: calc(5 * var(--u));
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 500;
    font-variant-numeric: tabular-nums;
    color: var(--muted);
    white-space: nowrap;
  }
  .name {
    font-family: var(--font-body);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    color: var(--text);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .desc {
    font-family: var(--font-body);
    font-size: calc(11.5 * var(--u));
    line-height: 1.35;
    color: var(--muted);
    display: -webkit-box;
    -webkit-line-clamp: 2;
    -webkit-box-orient: vertical;
    overflow: hidden;
  }
  .lists {
    --bleed: calc(4 * var(--u));
    flex: 1;
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
    margin: calc(var(--bleed) * -1);
    padding: var(--bleed);
    overflow-y: auto;
  }
  section {
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
  }
  h3 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-weight: 600;
    color: var(--muted);
  }
  .row {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    height: calc(46 * var(--u));
    padding: 0 calc(10 * var(--u)) 0 calc(6 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--glass-card);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  .row.short {
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) rgba(var(--red-rgb), 0.3);
  }
  .well {
    width: calc(34 * var(--u));
    height: calc(34 * var(--u));
    flex-shrink: 0;
    padding: calc(4 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--surface-2);
    box-shadow: 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .well :global(.ph) {
    border-radius: calc(6 * var(--u));
  }
  .well :global(.ph span) {
    font-size: calc(12 * var(--u));
  }
  .text {
    flex: 1;
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(1 * var(--u));
  }
  .rl {
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
    font-weight: 500;
    color: var(--text);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .rh {
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-variant-numeric: tabular-nums;
    color: var(--muted);
    white-space: nowrap;
    transition: color var(--dur-fast) var(--ease);
  }
  .need {
    flex-shrink: 0;
    display: inline-flex;
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
    color: var(--text);
    white-space: nowrap;
    transition: color var(--dur-fast) var(--ease);
  }
  .row.short .need,
  .row.short .rh {
    color: var(--red);
  }
  .tone-ok .need {
    color: var(--ok);
  }
  .tone-warn .need {
    color: var(--warn);
  }
  .arrow {
    display: flex;
    justify-content: center;
    color: var(--faint);
    transform: rotate(90deg);
  }
  .meta {
    display: flex;
    flex-wrap: wrap;
    gap: calc(6 * var(--u));
  }
  .chip {
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
    height: calc(22 * var(--u));
    padding: 0 calc(8 * var(--u));
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--text-2);
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 500;
    font-variant-numeric: tabular-nums;
    white-space: nowrap;
    transition:
      background-color var(--dur-fast) var(--ease),
      box-shadow var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .chip.warn {
    background: rgba(245, 181, 69, 0.12);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(245, 181, 69, 0.3);
    color: var(--warn);
  }
  .chip.red {
    background: rgba(var(--red-rgb), 0.12);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--red-rgb), 0.3);
    color: var(--red);
  }
  .action {
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
  }
  .confirm {
    position: relative;
    height: calc(40 * var(--u));
    border: 0;
    border-radius: calc(8 * var(--u));
    background: var(--accent);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.2), 0 calc(8 * var(--u)) calc(18 * var(--u)) calc(-10 * var(--u)) rgba(var(--accent-rgb), 0.6);
    color: #061420;
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    cursor: pointer;
    overflow: hidden;
    transition:
      opacity var(--dur-fast) var(--ease),
      transform var(--dur-fast) var(--ease);
  }
  .confirm:active:not(:disabled) {
    transform: scale(0.98);
  }
  .confirm:disabled {
    opacity: 0.4;
    cursor: default;
  }
  .face {
    position: absolute;
    inset: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 0 calc(12 * var(--u));
  }
  .face :global(.t-text-swap) {
    min-width: 0;
    max-width: 100%;
    display: inline-flex;
    align-items: center;
    gap: calc(6 * var(--u));
  }
  .t-shimmer {
    --shimmer-base: rgba(6, 20, 32, 0.55);
    --shimmer-highlight: #061420;
  }
  .error {
    min-height: calc(16 * var(--u));
    font-family: var(--font-body);
    font-size: calc(11.5 * var(--u));
    color: var(--red);
  }
  @media (prefers-reduced-motion: reduce) {
    .confirm,
    .rh,
    .need,
    .chip,
    .step-slot {
      transition: none;
    }
  }
</style>
