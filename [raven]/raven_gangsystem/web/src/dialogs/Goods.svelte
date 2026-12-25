<script>
  import CarArt from "../components/CarArt.svelte";
  import Icon from "../components/Icon.svelte";
  import ItemArt from "../components/ItemArt.svelte";
  import { app } from "../lib/store.svelte.js";
  import { MONEY, VEHICLE, WEAPON, amountOf, fill, goodCount, goodName, outMost, timesOf, toneOf } from "../lib/logic.js";

  // How much: bought in the shop, handed in for tickets, or taken out of the welfare store
  let { dialog } = $props();

  const t = $derived(app.t);
  const tag = $derived(t.date_locale);
  const { kind, gang, good } = dialog;
  const buy = kind === "shop_buy";
  const trade = kind === "ticket_trade";
  const step = !buy && !trade && good.kind === MONEY ? 1000 : 1;
  const one = good.kind >= WEAPON;

  const tickets = $derived(app.own?.gang.tickets ?? gang.tickets ?? 0);
  const most = $derived(buy ? (one ? 1 : Math.max(1, timesOf(app.config, good.price, tickets))) : trade ? timesOf(app.config, good.count, good.have) : outMost(good));

  let text = $state(String(buy || trade || one ? 1 : Math.min(step, outMost(good))));
  let to = $state(good.to === "both" ? null : good.to);
  let done = $state.raw(null);

  const count = $derived(/^\d{1,12}$/.test(text) ? Number(text) : 0);
  const price = $derived(buy ? good.price * count : 0);
  const short = $derived(price > tickets);
  const ready = $derived(count >= 1 && count <= most && !short && (good.kind !== VEHICLE || !!to));

  const title = $derived(buy ? fill(t.shop_buy_title, { name: goodName(good) }) : trade ? t.trade_title : fill(t.welfare_out_title, { name: goodName(good) }));
  const go = $derived(buy ? t.shop_buy : trade ? t.trade_go : t.welfare_out);

  function set(value) {
    app.sound();
    text = String(Math.min(most, Math.max(1, value)));
  }

  async function run() {
    if (!ready || app.busy) return;
    const answer = buy
      ? await app.act(kind, gang.id, good.n, count, ...(good.kind === VEHICLE ? [to] : []))
      : trade
        ? await app.act(kind, gang.id, good.n, count)
        : await app.act(kind, gang.id, good.kind, good.name, count);
    if (!answer) return;
    app.shopTurn++;
    if (app.dialog !== dialog) return;
    if (answer.plate) done = answer;
    else app.dialog = null;
  }
</script>

<div class="steps" style="--tone:{toneOf(gang.color)}">
  <div class="step" class:open={!done}>
    <h2>{title}</h2>
    {#if !buy && !trade}<p class="text">{t.welfare_out_text}</p>{/if}
    <div class="show" class:car={good.kind === VEHICLE}>
      {#if good.kind === VEHICLE}<CarArt car={good} />{:else}<ItemArt item={good.name} kind={good.kind || 1} bare />{/if}
    </div>
    {#if !one}
      <div class="count">
        <button type="button" class="btn square" aria-label={t.count_less} disabled={count <= 1} onclick={() => set(count - step)}><Icon name="minus" /></button>
        <label class="field"><input type="text" inputmode="numeric" maxlength="12" bind:value={text} onkeydown={(e) => e.key === "Enter" && run()} /></label>
        <button type="button" class="btn square" aria-label={t.count_more} disabled={count >= most} onclick={() => set(count + step)}><Icon name="plus" /></button>
        <button type="button" class="btn slim" disabled={count === most} onclick={() => set(most)}>{t.count_most}</button>
      </div>
    {/if}
    {#if good.to === "both"}
      <div class="label where">{t.shop_to_title}</div>
      <div class="ways">
        {#each ["gang", "buyer"] as place (place)}
          <button type="button" class="way" class:chosen={place === to} onclick={() => (app.sound(), (to = place))}><strong>{t[`shop_to_${place}`]}</strong><span>{t[`shop_to_${place}_text`]}</span></button>
        {/each}
      </div>
    {:else if good.kind === VEHICLE}
      <p class="text">{t[`shop_to_${good.to}_text`]}</p>
    {/if}
    {#if buy || trade}
      <div class="facts">
        {#if buy}
          {#if !one}<div><span>{t.shop_get}</span><span>{goodCount(good.kind, good.count * count, tag)}</span></div>{/if}
          <div><span>{t.shop_price}</span><span class="tickets"><Icon name="ticket" />{amountOf(price, tag)}</span></div>
          <div><span>{short ? t.shop_short : t.shop_left}</span><span class:bad-text={short}>{amountOf(Math.abs(tickets - price), tag)}</span></div>
        {:else}
          <div><span>{goodName(good)}</span><span>{fill(t.count_of, { count: amountOf(good.count * count, tag), most: amountOf(good.have, tag) })}</span></div>
          <div><span>{t.trade_get}</span><span class="tickets"><Icon name="ticket" />{amountOf(good.tickets * count, tag)}</span></div>
        {/if}
      </div>
    {/if}
    <div class="ends">
      <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
      <button type="button" class="btn main-one" disabled={!ready || app.busy} onclick={run}>{go}</button>
    </div>
  </div>
  {#if good.kind === VEHICLE}
    <div class="step" class:open={done}>
      <h2>{t.shop_bought}</h2>
      <p class="text">{done ? t[`shop_to_${done.to}_text`] : ""}</p>
      <div class="show car"><CarArt car={good} /></div>
      <p class="plate">{done?.plate || ""}</p>
      <div class="ends"><button type="button" class="btn" onclick={() => app.back()}>{t.close}</button></div>
    </div>
  {/if}
</div>

<style>
  .steps {
    display: grid;
    min-height: 0;
  }

  .step {
    display: flex;
    grid-area: 1 / 1;
    flex-direction: column;
    min-width: 0;
    opacity: 0;
    visibility: hidden;
    transition: opacity var(--fast) var(--ease), visibility 0s var(--fast);
  }

  .step.open {
    opacity: 1;
    visibility: visible;
    transition: opacity var(--slow) var(--ease), visibility 0s;
  }

  .step > .ends {
    margin-top: auto;
    padding-top: 2.4rem;
  }

  .show {
    display: grid;
    flex: none;
    place-items: center;
    height: 13rem;
    margin: 1.8rem 0;
    border-radius: 0.8rem;
    background: radial-gradient(60% 90% at 50% 40%, rgba(255, 255, 255, 0.1), rgba(255, 255, 255, 0.03));
    --art: 9.4rem;
  }

  .show.car {
    place-items: stretch;
    height: 17rem;
    padding: 1.8rem 8rem;
  }

  .count {
    display: flex;
    align-items: center;
    gap: 1rem;
  }

  .count .field {
    flex: 1;
    height: 4.8rem;
  }

  .count input {
    text-align: center;
  }

  .count .square {
    width: 4.8rem;
    height: 4.8rem;
  }

  .count .slim {
    height: 4.8rem;
  }

  .facts {
    margin: 1.6rem 0 0;
  }

  .tickets {
    display: flex;
    align-items: center;
    gap: 0.7rem;
  }

  .tickets :global(.icon) {
    width: 1.9rem;
    height: 1.9rem;
    color: rgb(var(--tone));
  }

  .bad-text {
    color: var(--red-text);
  }

  .ways {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 1rem;
  }

  .way {
    display: flex;
    flex-direction: column;
    justify-content: flex-start;
    min-height: 11rem;
    padding: 1.3rem 1.5rem;
    border-radius: 0.7rem;
    background: rgba(255, 255, 255, 0.045);
    text-align: left;
    transition: background-color var(--fast) var(--ease), box-shadow var(--fast) var(--ease);
  }

  .way.chosen {
    background: rgba(255, 255, 255, 0.075);
    box-shadow: inset 0 0 0 1.5px var(--accent);
  }

  .way strong {
    font-weight: 500;
  }

  .way span {
    color: var(--muted);
    font-size: 1.45rem;
    line-height: 1.5;
  }

  .plate {
    align-self: center;
    padding: 0.4rem 1.8rem;
    border-radius: 0.6rem;
    background: rgba(0, 0, 0, 0.34);
    font: 600 2rem var(--font-ui);
    letter-spacing: 0.08em;
  }
</style>
