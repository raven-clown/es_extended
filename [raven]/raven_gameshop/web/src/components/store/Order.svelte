<script>
  import Icon from "../Icon.svelte";
  import Qr from "./Qr.svelte";
  import { baht, copy, send, shop, shopSay, w } from "../../lib/shop.svelte.js";
  import { kindOf, pictureOf, readSlip } from "../../lib/slip.js";
  import { fill, num, span } from "../../lib/format.js";
  import { ui } from "../../lib/state.svelte.js";

  const order = $derived(shop.order);
  const channel = $derived(shop.store.channels.find((one) => one.index === order.channel) ?? {});
  const pack = $derived(shop.store.packages.find((one) => one.index === order.package));
  const voucher = $derived(channel.kind === "voucher");
  const left = $derived(order.seconds - Math.max(0, ui.clock - shop.ordered));

  let text = $state("");
  let reading = $state(false);
  let over = $state(false);
  let copied = $state(false);
  let file = $state();

  async function picture(blob) {
    if (!blob || reading || shop.asking || voucher) return;
    reading = true;
    let found = null;
    try {
      found = await readSlip(blob);
    } catch (e) {
      console.error(e);
    }
    reading = false;
    if (!found) return shopSay(w("no_code"), "error");
    send("proof", { kind: 1, text: found });
  }

  function hand() {
    const kind = kindOf(text, voucher);
    if (kind) send("proof", { kind, text: text.trim() });
  }

  function paste(e) {
    const blob = pictureOf(e.clipboardData);
    if (!blob) return;
    e.preventDefault();
    picture(blob);
  }

  function take() {
    copied = copy(channel.account.replace(/[\s-]/g, ""));
    setTimeout(() => (copied = false), 1600);
  }
</script>

<svelte:window onpaste={paste} />

<div class="order">
  <div class="pay">
    {#if order.code}
      <Qr text={order.code} size={388} />
    {:else if channel.image}
      <img src={channel.image} alt="" />
    {:else}
      <span class="sign"><Icon name={voucher ? "gift" : channel.kind === "wallet" ? "wallet" : "bank"} size={150} /></span>
    {/if}
    <div class="to">
      <strong>{baht(order.amount)}</strong>
      {#if !voucher}
        {#if channel.bank}<span>{channel.bank}</span>{/if}
        {#if channel.account && !order.code}
          <button type="button" class="number" onclick={take}><b>{channel.account}</b><small>{copied ? w("copied") : w("copy")}</small></button>
        {/if}
        {#if channel.holder}<span>{channel.holder}</span>{/if}
      {/if}
    </div>
  </div>

  <div class="side">
    <header>
      <h2>{pack?.label ?? w("own")}</h2>
      {#if order.points > 0}<span>{fill(w("brings"), num(order.points))}</span>{/if}
    </header>

    <ol>
      {#if voucher}
        <li>{fill(w("gift_1"), baht(order.amount))}</li><li>{w("gift_2")}</li>
      {:else}
        <li>{order.code ? w("step_scan") : w("step_send")}</li><li>{w("step_slip")}</li>
      {/if}
    </ol>

    {#if !voucher}
      <button
        type="button"
        class="drop"
        class:over
        disabled={reading || shop.asking}
        onclick={() => file.click()}
        ondragover={(e) => (e.preventDefault(), (over = true))}
        ondragleave={() => (over = false)}
        ondrop={(e) => (e.preventDefault(), (over = false), picture(pictureOf(e.dataTransfer)))}
      >
        <Icon name="qr" size={38} />
        <b>{reading ? w("reading") : shop.asking ? w("checking") : w("drop")}</b>
        <small>{w("drop_hint")}</small>
      </button>
      <input type="file" accept="image/*" hidden bind:this={file} onchange={() => (picture(file.files[0]), (file.value = ""))} />
    {/if}

    <form onsubmit={(e) => (e.preventDefault(), hand())}>
      <input type="text" autocomplete="off" spellcheck="false" maxlength="500" placeholder={voucher ? w("gift_field") : w("slip_field")} aria-label={voucher ? w("gift_field") : w("slip_field")} bind:value={text} />
      <button type="submit" disabled={shop.asking || reading || !text.trim()}>{shop.asking ? w("checking") : w("hand_in")}</button>
    </form>

    <footer>
      <span class:late={left <= 0}><Icon name="clock" size={18} />{left > 0 ? fill(w("time"), span(left, ui.locale)) : w("time_over")}</span>
      <button type="button" disabled={shop.asking || reading} onclick={() => send("cancel")}>{w("cancel")}</button>
    </footer>
  </div>
</div>

<style>
  .order {
    height: 100%;
    display: grid;
    grid-template-columns: calc(520 * var(--u)) minmax(0, calc(640 * var(--u)));
    align-content: center;
    justify-content: center;
    gap: calc(76 * var(--u));
  }
  .pay {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(22 * var(--u));
  }
  img {
    max-width: 100%;
    max-height: calc(420 * var(--u));
    border-radius: calc(10 * var(--u));
  }
  .sign {
    color: var(--accent);
  }
  .to {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(4 * var(--u));
    font-size: calc(17 * var(--u));
    color: var(--text-2);
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(52 * var(--u));
    font-weight: 600;
    line-height: 1.15;
    color: var(--text);
  }
  .number {
    display: flex;
    align-items: baseline;
    gap: calc(12 * var(--u));
    padding: calc(4 * var(--u)) calc(12 * var(--u));
    border: 0;
    border-radius: calc(8 * var(--u));
    background: rgba(17, 21, 32, 0.88);
    color: var(--text);
    font: inherit;
    cursor: pointer;
  }
  .number b {
    font-family: var(--font-head);
    font-size: calc(24 * var(--u));
    font-weight: 600;
  }
  .number small {
    color: var(--accent);
  }
  .side {
    display: flex;
    flex-direction: column;
    justify-content: center;
    gap: calc(20 * var(--u));
  }
  h2 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(32 * var(--u));
    font-weight: 600;
    line-height: 1.2;
  }
  header span {
    font-size: calc(17 * var(--u));
    color: var(--accent);
  }
  ol {
    margin: 0;
    padding-left: calc(22 * var(--u));
    font-size: calc(17 * var(--u));
    line-height: 1.6;
    color: var(--text-2);
  }
  small {
    font-size: calc(15 * var(--u));
    color: var(--text-2);
  }
  .drop {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: calc(4 * var(--u));
    padding: calc(30 * var(--u)) calc(24 * var(--u));
    border: calc(1.5 * var(--u)) dashed rgba(255, 255, 255, 0.24);
    border-radius: calc(12 * var(--u));
    background: rgba(17, 21, 32, 0.7);
    color: var(--text);
    font: inherit;
    cursor: pointer;
    transition:
      background-color var(--dur) var(--ease),
      border-color var(--dur) var(--ease);
  }
  .drop:hover:not(:disabled),
  .over {
    border-color: var(--accent);
    background: rgba(var(--accent-rgb), 0.12);
  }
  .drop b {
    margin-top: calc(6 * var(--u));
    font-family: var(--font-head);
    font-size: calc(19 * var(--u));
    font-weight: 600;
  }
  .drop :global(.icon) {
    color: var(--accent);
  }
  form {
    display: flex;
    gap: calc(8 * var(--u));
  }
  form input {
    flex: 1;
    min-width: 0;
    height: calc(50 * var(--u));
    padding: 0 calc(16 * var(--u));
    border: 0;
    border-radius: calc(10 * var(--u));
    background: #0b0e16;
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
    color: var(--text);
    font: inherit;
    font-size: calc(16 * var(--u));
  }
  form input:focus {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent-line);
  }
  form input::placeholder {
    color: var(--muted);
  }
  form button {
    padding: 0 calc(26 * var(--u));
    border: 0;
    border-radius: calc(10 * var(--u));
    background: var(--accent);
    color: #04121d;
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
    cursor: pointer;
  }
  form button:disabled {
    background: var(--surface-3);
    color: var(--muted);
    cursor: default;
  }
  footer {
    display: flex;
    align-items: center;
    justify-content: space-between;
    font-size: calc(16 * var(--u));
    color: var(--text-2);
  }
  footer span {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
  }
  .late {
    color: var(--warn);
  }
  footer button {
    padding: calc(6 * var(--u)) 0;
    border: 0;
    background: none;
    color: var(--text-2);
    font: inherit;
    cursor: pointer;
  }
  footer button:hover:not(:disabled) {
    color: var(--text);
  }
</style>
