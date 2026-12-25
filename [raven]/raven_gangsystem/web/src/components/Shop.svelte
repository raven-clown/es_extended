<script>
  import CarArt from "./CarArt.svelte";
  import Icon from "./Icon.svelte";
  import ItemArt from "./ItemArt.svelte";
  import { app } from "../lib/store.svelte.js";
  import { MONEY, VEHICLE, WEAPON, amountOf, fill, goodCount, goodName, has, mayBuy } from "../lib/logic.js";
  import { fade } from "../lib/motion.js";

  // What the gang buys with its tickets, and what members hand in for them. Without the shop only the tickets are here
  let { view, shown = true } = $props();

  const t = $derived(app.t);
  const tag = $derived(t.date_locale);
  const gang = $derived(view.gang);
  const id = $derived(view.gang.id);
  const tier = $derived(view.gang.tier);
  const sells = $derived(app.on("shop", gang) && !app.away.shop);
  const buys = $derived(!app.viewOnly && mayBuy(app.config, gang, view.me));
  const trades = $derived(has(app.config, view.me.mask, "ticket_trade") && !app.away.trade);

  let data = $state.raw(null);
  let turn = 0;

  const rows = $derived([...(data?.rows || [])].sort((a, b) => (a.kind === VEHICLE) - (b.kind === VEHICLE)));
  const none = $derived(trades && (data?.trades.length ?? 1) === 0);

  $effect(() => {
    app.shopTurn;
    app.away;
    tier;
    if (!shown) return;
    const mine = ++turn;
    app.look("shop", id).then((answer) => {
      if (mine === turn && (answer || !data)) data = answer || { rows: [], trades: [] };
    });
  });

  function small(good) {
    if (good.low) return good.tier ? fill(t.shop_from_tier, { tier: good.tier }) : t.shop_tier;
    if (good.kind === VEHICLE) return good.to === "both" ? "" : t[`shop_to_${good.to}`];
    if (good.kind === WEAPON) return good.ammo ? fill(t.shop_ammo, { count: amountOf(good.ammo, tag) }) : "";
    return good.kind === MONEY || good.count > 1 ? goodCount(good.kind, good.count, tag) : "";
  }

  const ask = (kind, good) => app.ask({ kind, gang, good });
</script>

{#snippet handIn()}
  {#each data.trades as trade (trade.n)}
    <button type="button" class="trade" disabled={app.viewOnly || trade.have < trade.count} onclick={() => ask("ticket_trade", trade)}>
      <ItemArt item={trade.name} kind={1} />
      <span class="cut"><strong class="cut">{goodName(trade)}</strong><small class="cut">{fill(t.trade_line, { count: amountOf(trade.count, tag), have: amountOf(trade.have, tag) })}</small></span>
      <span class="price in"><Icon name="ticket" />{amountOf(trade.tickets, tag)}</span>
    </button>
  {/each}
{/snippet}

<div class="split shop">
  {#if !data}
    {#if sells}<div class="scroll later" aria-label={t.loading}><div class="goods">{#each [0, 1, 2, 3, 4, 5, 6, 7] as i (i)}<div class="good"></div>{/each}</div></div>{/if}
  {:else if sells}
    <div class="scroll" in:fade>
      <div class="goods">
        {#each rows as good (good.n)}
          <button type="button" class="good" class:wide={good.kind === VEHICLE} class:low={good.low} disabled={!buys || good.low} onclick={() => ask("shop_buy", good)}>
            <span class="art">
              {#if good.kind === VEHICLE}<CarArt car={good} />{:else}<ItemArt item={good.name} kind={good.kind} bare />{/if}
            </span>
            <span class="price" class:short={!good.low && good.price > gang.tickets}><Icon name="ticket" />{amountOf(good.price, tag)}</span>
            <span class="cut"><strong class="cut">{goodName(good)}</strong><small class="cut">{#if good.low}<Icon name="lock" />{/if}{small(good)}</small></span>
          </button>
        {:else}
          <p class="empty">{t.shop_empty}</p>
        {/each}
      </div>
    </div>
  {/if}
  <aside class="pane" class:only={!sells}>
    <div class="ticket">
      <svg viewBox="0 0 320 108" aria-hidden="true">
        <defs>
          <linearGradient id="ticket" x1="0" y1="0" x2="1" y2="1"><stop offset="0" class="from" /><stop offset="1" class="to" /></linearGradient>
        </defs>
        <path fill="url(#ticket)" d="M10 0H310a10 10 0 0 1 10 10V42a12 12 0 0 0 0 24V98a10 10 0 0 1-10 10H10a10 10 0 0 1-10-10V66a12 12 0 0 0 0-24V10A10 10 0 0 1 10 0z" />
        <path class="edge" d="M10 .7H310" />
        <path class="tear" d="M238 12V96" />
      </svg>
      <span class="cut"><small>{t.tickets_have}</small><b>{amountOf(gang.tickets, tag)}</b></span>
      <em>{gang.tag}</em>
    </div>
    {#if trades && data && !none}
      <div class="label">{t.trade_title}</div>
      <div class="scroll" in:fade>{@render handIn()}</div>
    {/if}
  </aside>
</div>

<style>
  .shop {
    padding-top: 0.2rem;
  }

  .goods {
    display: grid;
    grid-template-columns: repeat(4, minmax(0, 1fr));
    gap: 1.2rem;
  }

  .goods .empty {
    grid-column: 1 / -1;
  }

  .good {
    position: relative;
    display: flex;
    flex-direction: column;
    height: 20rem;
    padding: 1.4rem 1.6rem 1.3rem;
    border-radius: 0.9rem;
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.07), rgba(255, 255, 255, 0.028));
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.07);
    text-align: left;
    transition: background-color var(--fast) var(--ease), box-shadow var(--fast) var(--ease);
  }

  .good.wide {
    grid-column: span 2;
  }

  .good:hover:not(:disabled) {
    background-color: rgba(var(--tone), 0.13);
    box-shadow: inset 0 0 0 1px rgba(var(--tone), 0.5);
  }

  .good .art {
    display: grid;
    flex: 1;
    place-items: center;
    min-height: 0;
    padding: 0.6rem 0 0.8rem;
    --art: 8.4rem;
  }

  .good.wide .art {
    place-items: stretch;
    padding: 0.8rem 3rem 1rem;
  }

  .good.low .art {
    opacity: 0.34;
  }

  .good.low strong {
    color: var(--text-2);
  }

  .price {
    position: absolute;
    top: 1.1rem;
    right: 1.1rem;
    z-index: 1;
    display: flex;
    align-items: center;
    gap: 0.6rem;
    height: 2.9rem;
    padding: 0 1rem 0 0.8rem;
    border-radius: 0.6rem;
    background: rgba(6, 8, 14, 0.62);
    font: 600 1.5rem var(--font-ui);
  }

  .price :global(.icon) {
    width: 1.8rem;
    height: 1.8rem;
    color: rgb(var(--tone));
  }

  .price.in {
    position: static;
  }

  .price.short {
    color: var(--red-text);
  }

  strong {
    display: block;
    font: 600 1.65rem/1.5 var(--font-ui);
  }

  small {
    display: block;
    min-height: 2.1rem;
    color: var(--muted);
    font-size: 1.4rem;
    line-height: 1.5;
  }

  small :global(.icon) {
    display: inline-block;
    width: 1.4rem;
    height: 1.4rem;
    margin-right: 0.6rem;
    vertical-align: -0.2rem;
  }

  .pane {
    width: 36rem;
    padding: 1.8rem 1.8rem 0;
  }

  .pane.only {
    width: 52rem;
    margin: 0 auto;
  }

  .ticket {
    position: relative;
    display: grid;
    flex: none;
    grid-template-columns: minmax(0, 1fr) 8.2rem;
    align-items: center;
    width: 32.4rem;
    height: 10.9rem;
    filter: drop-shadow(0 1rem 1.6rem rgba(0, 0, 0, 0.34));
  }

  .only .ticket {
    margin: 0 auto;
  }

  .ticket svg {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
  }

  .ticket > span,
  .ticket em {
    position: relative;
  }

  .ticket > span {
    padding-left: 2.6rem;
  }

  .ticket small {
    color: rgba(255, 255, 255, 0.8);
  }

  .ticket b {
    display: block;
    font: 600 2.5rem/1.3 var(--font-ui);
  }

  .ticket em {
    color: rgba(255, 255, 255, 0.86);
    font: 600 1.9rem var(--font-ui);
    letter-spacing: 0.06em;
    text-align: center;
    transform: rotate(-90deg);
  }

  .from {
    stop-color: rgba(var(--tone), 0.92);
  }

  .to {
    stop-color: rgba(var(--tone), 0.5);
  }

  .edge {
    fill: none;
    stroke: rgba(255, 255, 255, 0.34);
    stroke-width: 1.4;
  }

  .tear {
    fill: none;
    stroke: rgba(8, 10, 18, 0.5);
    stroke-dasharray: 1 7;
    stroke-linecap: round;
    stroke-width: 3.4;
  }

  .pane .label {
    margin: 2.2rem 0 0.6rem;
  }

  .trade {
    display: grid;
    grid-template-columns: 4rem minmax(0, 1fr) auto;
    align-items: center;
    gap: 1.3rem;
    width: 100%;
    min-height: 6.4rem;
    padding: 0 0.8rem;
    border-radius: 0.6rem;
    text-align: left;
    transition: background-color var(--fast) var(--ease), opacity var(--fast) var(--ease);
  }

  .trade + .trade {
    box-shadow: 0 -1px 0 var(--line);
  }

  .trade:hover:not(:disabled) {
    background-color: rgba(255, 255, 255, 0.05);
  }

  .trade:disabled {
    opacity: 0.55;
  }

  /* Only when the answer takes long enough to see it */
  .later {
    animation: later 0.15s 0.2s both;
  }

  @keyframes later {
    from {
      opacity: 0;
    }
  }

  @media (prefers-reduced-motion: reduce) {
    .later {
      animation-duration: 0s;
    }
  }
</style>
