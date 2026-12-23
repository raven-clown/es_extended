<script>
  import Art from "../Art.svelte";
  import Mark from "../Mark.svelte";
  import Pack from "./Pack.svelte";
  import { baht, channels, levels, openLink, ownSatang, packages, send, shop, shopSay, w } from "../../lib/shop.svelte.js";
  import { fill, num } from "../../lib/format.js";
  import { amountOf } from "../../lib/rules.js";
  import { more } from "../../lib/scroll.js";

  const ICONS = { promptpay: "qr", bank: "bank", wallet: "wallet", voucher: "gift", link: "globe" };

  const packs = $derived(packages());
  const levelOf = $derived(levels(packs));
  const ways = $derived(channels());
  const own = $derived(shop.store.topup?.own);
  const custom = $derived(shop.store.topup?.custom);
  const pack = $derived(shop.pack ? packs.find((one) => one.index === shop.pack && one.left !== 0) : null);
  const typed = $derived(shop.pack === 0 ? ownSatang() : null);
  const way = $derived(ways.find((one) => one.index === shop.channel) ?? ways[0] ?? null);
  const extra = $derived(way?.bonus ?? 0);
  const amount = $derived(pack ? pack.price : typed);
  const points = $derived(pack ? pack.points : typed ? Math.floor((typed * shop.store.topup.rate) / 100) : 0);
  const bonus = $derived(points > 0 ? (pack ? pack.bonus : Math.floor((points * shop.numbers.bonus) / 100)) + Math.floor((points * extra) / 100) : 0);
  const fits = $derived(!way || !amount || way.kind === "link" || ((way.least == null || amount >= way.least) && (way.most == null || amount <= way.most)));

  function pay() {
    if (way.kind === "link") {
      openLink(way.url);
      return shopSay(w("link_open"));
    }
    send("buy", { package: pack?.index ?? 0, amount: pack ? null : typed, channel: way.index });
  }
</script>

<div class="topup">
  <div class="left scroll" use:more>
    <div class="grid">
      {#each packs as one (one.index)}<Pack pack={one} level={levelOf(one)} art={150} on={shop.pack === one.index} onpick={(got) => (shop.pack = got.index)} />{/each}
    </div>
    {#if own}
      <div class="own" class:on={shop.pack === 0}>
        <label for="own"><b>{w("own")}</b><small>{fill(w("own_range"), baht(own.least), baht(own.most))}</small></label>
        <span class="field"><i>{shop.store.topup.symbol}</i><input id="own" inputmode="decimal" autocomplete="off" maxlength="9" bind:value={shop.own} onfocus={() => (shop.pack = 0)} /></span>
        <span class="quick">{#each own.quick ?? [] as satang (satang)}<button type="button" onclick={() => ((shop.pack = 0), (shop.own = String(satang / 100)))}>{baht(satang)}</button>{/each}</span>
      </div>
    {/if}
  </div>

  <aside>
    <div class="scroll in" use:more>
      <h3>{w("get")}</h3>
      {#if amount}
        <ul>
          {#if points > 0}
            <li><Art prize={{ kind: "custom", name: custom, label: "" }} size={38} tone="var(--accent)" /><b>{num(points + bonus)}</b>{#if bonus > 0}<small>{fill(w("with_bonus"), num(bonus))}</small>{/if}</li>
          {/if}
          {#each pack?.gives ?? [] as thing (thing.id)}<li><Art prize={thing} size={38} tone="var(--accent)" /><b>{thing.label}</b><small>{amountOf(thing)}</small></li>{/each}
        </ul>
        {#if pack?.description}<p>{pack.description}</p>{/if}
      {:else}
        <p>{w("choose_first")}</p>
      {/if}

      <h3>{w("way")}</h3>
      <div class="ways" role="radiogroup" aria-label={w("way")}>
        {#each ways as one (one.index)}
          <button type="button" role="radio" aria-checked={way === one} class:on={way === one} onclick={() => (shop.channel = one.index)}>
            <Mark icon={one.icon ?? ICONS[one.kind]} size={24} />
            <span><b>{one.label}</b>{#if one.description}<small>{one.description}</small>{/if}</span>
            {#if one.bonus}<em>+{one.bonus}%</em>{/if}
          </button>
        {:else}<p>{w("no_way")}</p>{/each}
      </div>
    </div>
    {#if !fits}<p class="warn">{w("way_amount")}</p>{/if}
    <button type="button" class="pay" disabled={!way || shop.asking || (way.kind !== "link" && !amount) || !fits} onclick={pay}>
      {way?.kind === "link" ? w("to_web") : amount ? fill(w("pay"), baht(amount)) : w("pay_none")}
    </button>
  </aside>
</div>

<style>
  .topup {
    height: 100%;
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(400 * var(--u));
    gap: calc(28 * var(--u));
  }
  .left {
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(16 * var(--u));
    padding-bottom: calc(20 * var(--u));
  }
  .grid {
    flex: 1 0 auto;
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    grid-auto-rows: minmax(calc(290 * var(--u)), 1fr);
    gap: calc(14 * var(--u));
  }
  .own {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    gap: calc(18 * var(--u));
    padding: calc(16 * var(--u)) calc(20 * var(--u));
    border-radius: calc(12 * var(--u));
    background: rgba(17, 21, 32, 0.88);
    box-shadow: inset calc(3 * var(--u)) 0 0 transparent;
    transition: box-shadow var(--dur) var(--ease);
  }
  .own.on {
    box-shadow: inset calc(3 * var(--u)) 0 0 var(--accent);
  }
  label {
    display: flex;
    flex-direction: column;
    line-height: 1.35;
  }
  label b {
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
  }
  small {
    font-size: calc(14 * var(--u));
    color: var(--text-2);
  }
  .field {
    display: flex;
    align-items: center;
    width: calc(170 * var(--u));
    height: calc(46 * var(--u));
    padding: 0 calc(14 * var(--u));
    border-radius: calc(10 * var(--u));
    background: #0b0e16;
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
  }
  .field:focus-within {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent-line);
  }
  .field i {
    margin-right: calc(8 * var(--u));
    font-style: normal;
    color: var(--muted);
  }
  input {
    min-width: 0;
    flex: 1;
    border: 0;
    background: none;
    color: var(--text);
    font: inherit;
    font-weight: 600;
  }
  .quick {
    display: flex;
    flex-wrap: wrap;
    gap: calc(8 * var(--u));
    margin-left: auto;
  }
  .quick button {
    height: calc(38 * var(--u));
    padding: 0 calc(14 * var(--u));
    border: 0;
    border-radius: calc(8 * var(--u));
    background: var(--surface-3);
    color: var(--text);
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .quick button:hover {
    background: #2a3146;
  }
  aside {
    min-height: 0;
    display: flex;
    flex-direction: column;
    gap: calc(14 * var(--u));
  }
  .in {
    flex: 1;
    min-height: 0;
  }
  h3 {
    margin: 0 0 calc(10 * var(--u));
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
  }
  ul {
    margin: 0;
    padding: 0;
    list-style: none;
  }
  li {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    min-height: calc(48 * var(--u));
  }
  li b {
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
  }
  li small {
    margin-left: auto;
  }
  p {
    margin: calc(6 * var(--u)) 0 0;
    font-size: calc(15 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
  }
  ul ~ h3,
  p ~ h3 {
    margin-top: calc(26 * var(--u));
  }
  .ways {
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
  }
  .ways button {
    display: flex;
    align-items: center;
    gap: calc(14 * var(--u));
    min-height: calc(56 * var(--u));
    padding: calc(8 * var(--u)) calc(16 * var(--u));
    border: 0;
    border-radius: calc(10 * var(--u));
    background: rgba(17, 21, 32, 0.88);
    color: var(--text-2);
    font: inherit;
    text-align: left;
    cursor: pointer;
    transition:
      background-color var(--dur) var(--ease),
      color var(--dur) var(--ease);
  }
  .ways button:hover {
    background: rgba(31, 37, 54, 0.92);
  }
  .ways .on,
  .ways .on:hover {
    background: rgba(var(--accent-rgb), 0.2);
    color: var(--text);
  }
  .ways .on :global(.icon) {
    color: var(--accent);
  }
  .ways span {
    display: flex;
    flex-direction: column;
    line-height: 1.35;
  }
  .ways b {
    font-size: calc(16 * var(--u));
    font-weight: 500;
  }
  em {
    margin-left: auto;
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-style: normal;
    font-weight: 600;
    color: var(--accent);
  }
  .warn {
    margin: 0;
    color: var(--warn);
  }
  .pay {
    flex-shrink: 0;
    height: calc(58 * var(--u));
    border: 0;
    border-radius: calc(10 * var(--u));
    background: var(--accent);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.28);
    color: #04121d;
    font-family: var(--font-head);
    font-size: calc(20 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition:
      transform var(--dur-fast) var(--ease),
      filter var(--dur-fast) var(--ease);
  }
  .pay:hover:not(:disabled) {
    filter: brightness(1.1);
  }
  .pay:active:not(:disabled) {
    transform: scale(0.98);
  }
  .pay:disabled {
    background: var(--surface-3);
    box-shadow: none;
    color: var(--muted);
    cursor: default;
  }
</style>
