<script>
  import Icon from "./Icon.svelte";
  import Art from "./Art.svelte";
  import Fill from "./Fill.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Stepper from "./Stepper.svelte";
  import TextSwap from "./TextSwap.svelte";
  import TicketRoll from "./TicketRoll.svelte";
  import { ui, t } from "../lib/state.svelte.js";
  import { makeDeal } from "../lib/deal.svelte.js";
  import { held, entryLabel, rewards, toneOf } from "../lib/offers.js";
  import { num, short, countOf, fullOf } from "../lib/format.js";
  import { pageIn, fadeBlur, sideways, tearOff } from "../lib/motion.js";

  const SEARCH_FROM = 7;

  let { offer, offers, visible, title, subtitle, rotates, resetting, query = $bindable(""), frame = $bindable(), roll = $bindable(), onpick, onclose, ontrade } = $props();

  let torn = $state(null);
  let tears = 0;

  const deal = makeDeal(() => offer, (id, times) => ontrade(id, times), tear);
  const view = $derived(ui.view);
  const gets = $derived(offer ? rewards(offer) : null);
  const still = $derived(!!offer && (deal.state === "locked" || offer.max <= 1));

  function sizeOf(o, e) {
    const length = countOf(e)(e.count * (o.max ?? 1)).length + (e.t === "tickets" ? 2 : 0);
    return length > 10 || (length > 8 && e.t !== "tickets") ? "s" : length > 5 ? "m" : "l";
  }

  function tear(o, times) {
    const { main } = rewards(o);
    torn = { key: ++tears, text: "+" + countOf(main)(main.count * times), size: sizeOf(o, main), icon: main.t === "tickets", tone: toneOf(main) };
  }

  const name = (e) => entryLabel(e, view, ui.accounts, t("tickets"));
</script>

{#snippet face(k)}
  {#if k === "busy"}
    <span class="t-shimmer" data-text={t("working")}>{t("working")}</span>
  {:else if k === "flash"}
    <Icon name="check" size={16} /><span>{t("traded")}</span>
  {:else if k.startsWith("lock|")}
    <Icon name="lock" size={14} /><span class="ell">{k.slice(5)}</span>
  {:else if k.startsWith("count|")}
    <span class="ell">{k.slice(6)} x<SubtleNumber value={deal.times} format={num} /></span>
  {:else}
    <span class="ell">{k.slice(5)}</span>
  {/if}
{/snippet}

<div class="voucher t-modal" class:is-open={ui.visible} class:is-closing={ui.closing} bind:this={frame}>
  <div class="ticket">
    <div class="shape"><div class="sheet"></div></div>
    {#if torn}
      {#key torn.key}
        <div class="torn" in:tearOff|global onintroend={() => (torn = null)} aria-hidden="true">
          <div class="sheet"></div>
          <span class="big {torn.size} tone-{torn.tone}">{#if torn.icon}<Icon name="ticket" />{/if}<span>{torn.text}</span></span>
        </div>
      {/key}
    {/if}

    <section class="give">
      <header>
        <span class="shop ell">{title}</span>
        {#if subtitle}<span class="about ell">{subtitle}</span>{/if}
        {#if rotates}<span class="rotates" transition:fadeBlur><Icon name="clock" size={12} /><span>{rotates}</span></span>{/if}
        {#if offers.length >= SEARCH_FROM || query.trim()}
          <label class="search" transition:fadeBlur>
            <Icon name="search" size={14} />
            <input type="text" placeholder={t("search")} bind:value={query} spellcheck="false" />
            {#if query.trim()}
              <button type="button" class="clear" transition:fadeBlur onclick={() => (query = "")} aria-label="Clear"><Icon name="x" size={12} /></button>
            {/if}
          </label>
        {/if}
      </header>

      <div class="t-skel fill" class:is-revealed={!ui.loading} class:is-resetting={resetting}>
        <div class="t-skel-skeleton is-pulsing">
          <div class="sk-give">
            <span class="sk sk-name"></span>
            <div class="sk-goods"><span class="sk sk-good"></span><span class="sk sk-good"></span></div>
            <span class="sk sk-step"></span>
          </div>
        </div>
        <div class="t-skel-content">
          {#if offer}
            <div class="swap">
              {#key offer.id}
                <div class="page" in:pageIn out:pageIn={{ from: -1 }}>
                  <div class="offer">
                    <h2 class="ell">{offer.label}</h2>
                    <p class="ell" title={offer.description}>{offer.description ?? ""}</p>
                  </div>
                  {#if offer.give.length > 1}<span class="hand">{t("you_give")}</span>{/if}
                  <div class="goods" class:solo={offer.give.length === 1} class:many={offer.give.length > 3} use:sideways>
                    {#each offer.give as e, i (e.t + e.name)}
                      {@const need = e.count * deal.times}
                      {@const have = held(view, e)}
                      {#if i > 0}<span class="plus"><Icon name="plus" size={14} /></span>{/if}
                      <div class="good" class:lack={have < need}>
                        <span class="pic"><Art {e} /></span>
                        <div class="facts">
                          {#if offer.give.length === 1}<span class="hand">{t("you_give")}</span>{/if}
                          <span class="need" title={fullOf(e, need)}><SubtleNumber value={need} format={countOf(e)} /></span>
                          {#if name(e) !== offer.label}<span class="what ell" title={name(e)}>{name(e)}</span>{/if}
                          <span class="have ell" title={fullOf(e, have)}><Fill tpl={t("have")} value={have} format={countOf(e)} /></span>
                        </div>
                      </div>
                    {/each}
                  </div>
                </div>
              {/key}
            </div>
            <footer>
              <div class="amount" class:off={still} inert={still}>
                <Stepper bind:value={deal.times} min={1} max={Math.max(1, deal.max)} disabled={deal.max < 1 || deal.busy} maxLabel={t("max")} />
              </div>
              <div class="notes">
                {#if offer.left != null}<span transition:fadeBlur><Icon name="user" size={13} /><Fill tpl={t(deal.leftKey)} value={offer.left} format={num} /></span>{/if}
                {#if offer.stock != null}
                  <span transition:fadeBlur>
                    <Icon name="stack" size={13} />
                    <TextSwap value={offer.stock === 0}>
                      {#snippet children(out)}{#if out}{t("sold_out")}{:else}<Fill tpl={t("stock")} value={offer.stock} format={short} />{/if}{/snippet}
                    </TextSwap>
                  </span>
                {/if}
                {#if deal.countdown}<span transition:fadeBlur><Icon name="clock" size={13} /><span>{deal.countdown}</span></span>{/if}
              </div>
            </footer>
          {:else if !ui.loading}
            <div class="none">{t("empty")}</div>
          {/if}
        </div>
      </div>
    </section>

    <section class="stub">
      <header>
        <div class="gang">
          {#if view?.gang}
            <span class="gang-name ell" title={view.gang.name} transition:fadeBlur>{view.gang.name}</span>
            <span class="gang-has" transition:fadeBlur><Icon name="ticket" size={13} /><SubtleNumber value={view.gang.tickets} format={num} /></span>
          {/if}
        </div>
        <button type="button" class="close" onclick={onclose} aria-label={t("close")}><Icon name="x" size={16} /></button>
      </header>

      <div class="t-skel fill" class:is-revealed={!ui.loading} class:is-resetting={resetting}>
        <div class="t-skel-skeleton is-pulsing">
          <div class="sk-stub"><span class="sk sk-big"></span><span class="sk sk-word"></span><span class="sk sk-btn"></span></div>
        </div>
        <div class="t-skel-content">
          {#if offer}
            <div class="swap">
              {#key offer.id}
                {@const main = gets.main}
                <div class="page reward" in:pageIn out:pageIn={{ from: -1 }}>
                  {#if main.t === "item"}<span class="prize"><Art e={main} /></span>{/if}
                  <span class="big {sizeOf(offer, main)} tone-{toneOf(main)}" title={fullOf(main, main.count * deal.times)}>
                    {#if main.t === "tickets"}<Icon name="ticket" />{/if}
                    <span>+<SubtleNumber value={main.count * deal.times} format={countOf(main)} /></span>
                  </span>
                  <span class="word ell">{name(main)}</span>
                  {#if gets.more.length}
                    <ul>
                      {#each gets.more as e (e.t + e.name)}
                        <li class="tone-{toneOf(e)}">
                          <span class="mini"><Art {e} /></span>
                          <span class="ell">{name(e)}</span>
                          <b title={fullOf(e, e.count * deal.times)}>+<SubtleNumber value={e.count * deal.times} format={countOf(e)} /></b>
                        </li>
                      {/each}
                    </ul>
                  {/if}
                </div>
              {/key}
            </div>
            <div class="error"><TextSwap value={deal.error}>{#snippet children(msg)}{msg}{/snippet}</TextSwap></div>
            <button type="button" class="confirm" class:quiet={!deal.can && !deal.flash && !deal.busy} disabled={!deal.can && !deal.flash} title={offer.locked} onclick={deal.confirm}>
              <span class="face"><TextSwap value={deal.face} children={face} /></span>
            </button>
          {/if}
        </div>
      </div>
    </section>
  </div>

  <TicketRoll offers={visible} selectedId={offer?.id} {resetting} {onpick} bind:roll />
</div>

<style>
  .voucher {
    --seam: calc(630 * var(--u));
    --notch: calc(14 * var(--u));
    --pad: calc(28 * var(--u));
    pointer-events: auto;
    display: flex;
    flex-direction: column;
    gap: calc(10 * var(--u));
    width: calc(940 * var(--u));
  }
  .ticket {
    position: relative;
    display: flex;
    height: calc(404 * var(--u));
  }
  .shape {
    position: absolute;
    inset: 0;
    filter: drop-shadow(0 0 calc(0.7 * var(--u)) rgba(255, 255, 255, 0.34)) drop-shadow(0 calc(22 * var(--u)) calc(26 * var(--u)) rgba(0, 0, 0, 0.5));
  }
  .sheet {
    position: absolute;
    inset: 0;
    border-radius: calc(16 * var(--u));
    background:
      linear-gradient(90deg, transparent var(--seam), rgba(var(--accent-rgb), 0.24) var(--seam), rgba(var(--accent-rgb), 0.07)),
      repeating-radial-gradient(circle at 100% 118%, transparent 0 calc(9 * var(--u)), rgba(var(--accent-rgb), 0.13) calc(9.6 * var(--u)), transparent calc(10.6 * var(--u))) right / calc(100% - var(--seam)) 100% no-repeat,
      linear-gradient(180deg, rgba(255, 255, 255, 0.05), transparent 45%),
      linear-gradient(var(--glass-panel), var(--glass-panel)),
      linear-gradient(var(--surface-1), var(--surface-1));
    -webkit-mask-image:
      radial-gradient(circle at var(--seam) 50%, transparent calc(2 * var(--u)), #000 calc(2.6 * var(--u))),
      radial-gradient(circle at var(--seam) 0, transparent var(--notch), #000 calc(var(--notch) + 0.6px)),
      radial-gradient(circle at var(--seam) 100%, transparent var(--notch), #000 calc(var(--notch) + 0.6px));
    -webkit-mask-size: 100% calc(12 * var(--u)), 100% 51%, 100% 51%;
    -webkit-mask-position: center, top, bottom;
    -webkit-mask-repeat: repeat-y, no-repeat, no-repeat;
    -webkit-mask-composite: source-in, source-over;
  }
  .torn {
    position: absolute;
    inset: 0 0 0 var(--seam);
    z-index: 3;
    display: flex;
    align-items: center;
    justify-content: center;
    pointer-events: none;
    transform-origin: 100% 100%;
    filter: drop-shadow(0 calc(12 * var(--u)) calc(16 * var(--u)) rgba(0, 0, 0, 0.45));
  }
  .torn .sheet {
    --seam: 0px;
  }
  .torn .big {
    position: relative;
  }

  .give,
  .stub {
    position: relative;
    min-width: 0;
    display: flex;
    flex-direction: column;
    padding: calc(20 * var(--u)) var(--pad) calc(24 * var(--u));
  }
  .give {
    width: var(--seam);
    flex-shrink: 0;
  }
  .stub {
    flex: 1;
  }
  .fill {
    flex: 1;
    min-height: 0;
  }
  .fill > .t-skel-content {
    display: flex;
    flex-direction: column;
  }
  header {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    height: calc(36 * var(--u));
    min-width: 0;
  }
  .ell {
    min-width: 0;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .shop {
    max-width: 60%;
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .about {
    flex: 1;
    font-size: calc(12 * var(--u));
    color: var(--muted);
  }
  .rotates {
    margin-left: auto;
  }
  .search {
    flex: 0 0 calc(190 * var(--u));
    min-width: 0;
    height: calc(34 * var(--u));
    margin-left: auto;
  }

  .swap {
    flex: 1;
    min-height: 0;
    display: grid;
    grid-template: minmax(0, 1fr) / minmax(0, 1fr);
  }
  .page {
    grid-area: 1 / 1;
    min-width: 0;
    min-height: 0;
    display: flex;
    flex-direction: column;
  }
  .offer {
    margin-top: calc(8 * var(--u));
  }
  h2 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(26 * var(--u));
    font-weight: 700;
    line-height: 1.6;
    letter-spacing: -0.01em;
    color: var(--text);
  }
  p {
    margin: 0;
    font-size: calc(12.5 * var(--u));
    line-height: 1.5;
    min-height: 1.5em;
    color: var(--muted);
  }
  .hand {
    font-size: calc(12.5 * var(--u));
    font-weight: 500;
    line-height: 1.5;
    color: var(--text-2);
  }
  .page > .hand {
    margin-top: calc(8 * var(--u));
  }
  .goods {
    flex: 1;
    min-height: 0;
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
    overflow-x: auto;
  }
  .plus {
    flex-shrink: 0;
    margin-bottom: calc(72 * var(--u));
    color: var(--muted);
  }
  .good {
    --size: calc(84 * var(--u));
    flex: 0 0 auto;
    width: calc(104 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
  }
  .facts {
    min-width: 0;
    display: flex;
    flex-direction: column;
    align-items: flex-start;
  }
  .many {
    gap: calc(8 * var(--u));
  }
  .many .good {
    --size: calc(72 * var(--u));
    width: calc(84 * var(--u));
  }
  .solo .good {
    --size: calc(148 * var(--u));
    width: auto;
    max-width: 100%;
    flex-direction: row;
    align-items: center;
    gap: calc(26 * var(--u));
  }
  .pic {
    width: var(--size);
    height: var(--size);
    flex-shrink: 0;
  }
  .pic :global(.ph) {
    width: 100%;
    height: 100%;
    max-width: none;
    max-height: none;
    border-radius: calc(14 * var(--u));
  }
  .pic :global(.ph span) {
    font-size: calc(var(--size) * 0.36);
  }
  .solo .need {
    font-size: calc(56 * var(--u));
    font-weight: 700;
    line-height: 1.1;
    letter-spacing: -0.02em;
  }
  .solo .what {
    font-size: calc(14 * var(--u));
  }
  .solo .have {
    font-size: calc(13.5 * var(--u));
  }
  .need {
    font-family: var(--font-head);
    font-size: calc(22 * var(--u));
    font-weight: 600;
    line-height: 1.2;
    color: var(--text);
    transition: color var(--dur-fast) var(--ease);
  }
  .what {
    max-width: 100%;
    font-size: calc(12.5 * var(--u));
    font-weight: 500;
    line-height: 1.5;
    color: var(--text-2);
  }
  .have {
    max-width: 100%;
    font-family: var(--font-head);
    font-size: calc(11.5 * var(--u));
    color: var(--muted);
    transition: color var(--dur-fast) var(--ease);
  }
  .lack .need,
  .lack .have {
    color: var(--red);
  }

  footer {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    gap: calc(18 * var(--u));
    height: calc(44 * var(--u));
  }
  .amount {
    flex: 0 0 calc(236 * var(--u));
    transition: opacity var(--dur-fast) var(--ease);
  }
  .amount.off {
    opacity: 0.35;
  }
  .notes {
    flex: 1;
    min-width: 0;
    display: flex;
    flex-wrap: wrap;
    justify-content: flex-end;
    gap: calc(2 * var(--u)) calc(16 * var(--u));
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 500;
    color: var(--text-2);
    white-space: nowrap;
  }
  .notes > span {
    display: inline-flex;
    align-items: center;
    gap: calc(6 * var(--u));
  }
  .none {
    margin: auto;
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    color: var(--muted);
  }

  .gang {
    flex: 1;
    min-width: 0;
    display: flex;
    flex-direction: column;
    font-family: var(--font-head);
    line-height: 1.3;
  }
  .gang-name {
    font-size: calc(14 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .gang-has {
    display: inline-flex;
    align-items: center;
    gap: calc(5 * var(--u));
    font-size: calc(12.5 * var(--u));
    font-weight: 500;
    color: var(--text-2);
  }
  .reward {
    align-items: center;
    justify-content: center;
    text-align: center;
  }
  .prize {
    width: calc(64 * var(--u));
    height: calc(64 * var(--u));
  }
  .big {
    display: inline-flex;
    align-items: center;
    gap: 0.14em;
    font-family: var(--font-head);
    font-weight: 700;
    line-height: 1.15;
    letter-spacing: -0.02em;
    color: var(--text);
    white-space: nowrap;
  }
  .big :global(.icon) {
    width: 0.8em;
    height: 0.8em;
    color: var(--accent);
    transform: rotate(-12deg);
  }
  .big.l {
    font-size: calc(66 * var(--u));
  }
  .big.m {
    font-size: calc(44 * var(--u));
  }
  .big.s {
    font-size: calc(30 * var(--u));
  }
  .word {
    max-width: 100%;
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 500;
    color: var(--text-2);
  }
  ul {
    align-self: stretch;
    margin: calc(14 * var(--u)) 0 0;
    padding: 0;
    list-style: none;
    overflow-y: auto;
  }
  li {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    height: calc(30 * var(--u));
    font-size: calc(12.5 * var(--u));
    color: var(--text-2);
  }
  li b {
    margin-left: auto;
    font-family: var(--font-head);
    font-weight: 600;
    color: var(--text);
  }
  .mini {
    width: calc(24 * var(--u));
    height: calc(24 * var(--u));
    flex-shrink: 0;
  }
  .mini :global(.ph) {
    width: 100%;
    height: 100%;
    border-radius: calc(6 * var(--u));
  }
  .mini :global(.ph span) {
    font-size: calc(12 * var(--u));
  }
  .mini :global(.ph .icon) {
    width: 62%;
    height: 62%;
  }
  .big.tone-ok,
  li.tone-ok b {
    color: var(--ok);
  }
  .big.tone-warn,
  li.tone-warn b {
    color: var(--warn);
  }

  .error {
    display: flex;
    align-items: flex-end;
    justify-content: center;
    min-height: calc(34 * var(--u));
    margin-bottom: calc(6 * var(--u));
    text-align: center;
    font-size: calc(12 * var(--u));
    line-height: 1.4;
    color: var(--red);
  }
  .confirm {
    position: relative;
    flex-shrink: 0;
    height: calc(44 * var(--u));
    border: 0;
    border-radius: calc(10 * var(--u));
    background: var(--accent);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.22);
    color: #061420;
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease),
      transform var(--dur-fast) var(--ease);
  }
  .confirm:active:not(:disabled) {
    transform: scale(0.98);
  }
  .confirm:disabled {
    cursor: default;
  }
  .confirm.quiet {
    background: rgba(255, 255, 255, 0.07);
    box-shadow: var(--hi);
    color: var(--text-2);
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

  .sk-give,
  .sk-stub {
    height: 100%;
    display: flex;
    flex-direction: column;
  }
  .sk-stub {
    align-items: center;
    justify-content: center;
    position: relative;
    padding-bottom: calc(68 * var(--u));
  }
  .sk-name {
    width: 38%;
    height: calc(26 * var(--u));
    margin-top: calc(18 * var(--u));
  }
  .sk-goods {
    flex: 1;
    display: flex;
    align-items: center;
    gap: calc(48 * var(--u));
  }
  .sk-good {
    width: calc(84 * var(--u));
    height: calc(120 * var(--u));
    border-radius: calc(10 * var(--u));
  }
  .sk-step {
    width: calc(236 * var(--u));
    height: calc(42 * var(--u));
    border-radius: calc(10 * var(--u));
  }
  .sk-big {
    width: calc(130 * var(--u));
    height: calc(56 * var(--u));
    border-radius: calc(10 * var(--u));
  }
  .sk-word {
    width: calc(90 * var(--u));
    height: calc(12 * var(--u));
    margin-top: calc(14 * var(--u));
  }
  .sk-stub .sk-btn {
    position: absolute;
    inset: auto 0 0;
    height: calc(44 * var(--u));
    margin: 0;
    border-radius: calc(10 * var(--u));
  }

  @media (prefers-reduced-motion: reduce) {
    .confirm,
    .need,
    .have,
    .amount {
      transition: none;
    }
  }
</style>
