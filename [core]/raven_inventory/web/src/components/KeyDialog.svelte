<script>
  import { ui } from "../lib/state.svelte.js";
  import { carImages, nextImage, timeLeft, formatDate, money, rentQuote, stateLabel } from "../lib/keys.js";

  let { onsend, onclose, onretry } = $props();

  let target = $state("");
  let hours = $state("24");
  let price = $state("");
  let bad = $state("");

  const d = $derived(ui.keyDialog);
  const k = $derived(d?.k);
  const t = $derived(ui.config.locale);
  const list = $derived(k ? carImages(ui.keys?.images, k) : []);
  const now = $derived(ui.now + (ui.keys?.offset || 0));
  const rent = $derived(ui.keys?.rent || {});
  const quote = $derived(rentQuote(price, rent));
  const info = $derived(d?.info);

  $effect(() => {
    if (d?.mode) {
      target = "";
      hours = "24";
      price = "";
      bad = "";
    }
  });

  function flag(field) {
    bad = field;
    setTimeout(() => (bad = ""), 600);
  }

  function int(v) {
    const n = Number(v);
    return Number.isInteger(n) ? n : NaN;
  }

  function send() {
    const id = int(target);
    if (!(id > 0)) return flag("target");
    if (d.mode === "give") return onsend("give", k, { target: id });
    const h = int(hours), p = int(price);
    if (!(h >= 1 && h <= (rent.maxHours || 168))) return flag("hours");
    if (!(p >= 1 && p <= (rent.maxPrice || 1e9))) return flag("price");
    onsend("rent", k, { target: id, hours: h, price: p });
  }

  function key(e) {
    if (e.key === "Enter") send();
  }

  function reasonOf(h) {
    if (!h.ended_at) return t.key_active;
    if (h.end_reason === "passed") return t.key_passed;
    if (h.end_reason === "replaced") return t.key_replaced;
    if (String(h.end_reason || "").startsWith("admin")) return t.key_admin;
    return t.key_ended;
  }
</script>

{#if d && k}
  <div class="key-dialog-backdrop" role="presentation" onclick={(e) => e.target === e.currentTarget && onclose()}>
    <div class="key-dialog" class:wide={d.mode === "info"}>
      <div class="head">
        <img src={list[0]} alt="" data-i="0" onerror={(e) => nextImage(e, list)} />
        <div class="title">
          <div class="label">{k.label || k.display || k.plate}</div>
          <div class="sub">
            <span class="plate">{k.plate}</span>
            <span>{stateLabel(k, t)}{k.parking ? " · " + k.parking : ""}</span>
          </div>
        </div>
        <div class="x" role="button" tabindex="-1" onclick={onclose}><iconify-icon icon="mdi:close"></iconify-icon></div>
      </div>

      {#if d.mode === "give" || d.mode === "rent"}
        <div class="form">
          <label class="field" class:bad={bad === "target"}>
            <span>{t.player_id}</span>
            <input type="number" min="1" bind:value={target} onkeydown={key} />
          </label>
          {#if d.mode === "rent"}
            <div class="row">
              <label class="field" class:bad={bad === "hours"}>
                <span>{t.rent_hours}</span>
                <input type="number" min="1" max={rent.maxHours} bind:value={hours} onkeydown={key} />
              </label>
              <label class="field" class:bad={bad === "price"}>
                <span>{t.rent_price}</span>
                <input type="number" min="1" max={rent.maxPrice} bind:value={price} onkeydown={key} />
              </label>
            </div>
            <div class="sum">
              <div><span>{t.rent_fee}</span><b class="neg">-{money(quote.fee)}</b></div>
              <div><span>{t.rent_get}</span><b>{money(quote.gets)}</b></div>
              <div class="muted">
                <span>{t.key_until}</span><b>{int(hours) > 0 ? formatDate(now + int(hours) * 3600) : "-"}</b>
              </div>
            </div>
          {:else if k.role === "renter"}
            <div class="note">{t.key_give_rented}</div>
          {:else if ui.keys?.transferFee > 0}
            <div class="note">{t.key_give_fee.replace("%s", money(ui.keys.transferFee))}</div>
          {/if}
          <div class="confirm" role="button" tabindex="-1" onclick={send}>
            {d.mode === "give" ? t.key_give : t.rent_send}
          </div>
        </div>
      {:else}
        <div class="grid">
          <div class="cell"><span>{t.key_owner_name}</span><b>{info?.owner || "-"}</b></div>
          <div class="cell"><span>{t.key_status}</span><b>{stateLabel(k, t)}</b></div>
          {#if info?.renter}
            <div class="cell"><span>{t.key_renter_name}</span><b>{info.renter}</b></div>
            <div class="cell" class:soon={info.rentUntil - now < (ui.expiry.warn || 86400)}>
              <span>{t.key_until}</span><b>{formatDate(info.rentUntil)} · {timeLeft(Math.max(0, info.rentUntil - now), t)}</b>
            </div>
          {/if}
          {#if k.expires}
            <div class="cell" class:soon={k.expires - now < (ui.expiry.warn || 86400)}>
              <span>{t.key_expires}</span><b>{formatDate(k.expires)} · {timeLeft(Math.max(0, k.expires - now), t)}</b>
            </div>
          {/if}
          {#if k.parking || info?.rentGarage}
            <div class="cell"><span>{t.key_where}</span><b>{info?.rentGarage || k.parking}</b></div>
          {/if}
        </div>
        <div class="history">
          <div class="h-title">{t.key_history}</div>
          {#if info?.error}
            <button class="empty retry" onclick={() => onretry(k)}>{t.key_retry}</button>
          {:else if !info}
            <div class="empty">...</div>
          {:else if !info.history?.length}
            <div class="empty">{t.key_no_history}</div>
          {:else}
            <div class="rows">
              {#each info.history as h, i (i)}
                <div class="h-row" class:active={!h.ended_at}>
                  <div class="who">
                    <b>{h.renter_name || "-"}</b>
                    <span>{formatDate(h.started_at)} → {formatDate(h.ended_at || h.ends_at)}</span>
                  </div>
                  <div class="meta">
                    <span>{h.hours}h</span>
                    <b>{money(h.price)}</b>
                    <span class="tag">{reasonOf(h)}</span>
                  </div>
                </div>
              {/each}
            </div>
          {/if}
        </div>
      {/if}
    </div>
  </div>
{/if}

<style>
  .key-dialog-backdrop {
    position: fixed;
    inset: 0;
    z-index: 9500;
    display: flex;
    align-items: center;
    justify-content: center;
    background: rgba(5, 6, 14, 0.45);
  }
  .key-dialog {
    width: calc(320 * var(--px-to-vh));
    padding: calc(14 * var(--px-to-vh));
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--px-to-vh));
    border-radius: calc(12 * var(--px-to-vh));
    border: calc(1 * var(--px-to-vh)) solid rgba(255, 255, 255, 0.08);
    background:
      linear-gradient(180deg, rgba(255, 255, 255, 0.05) 0%, rgba(255, 255, 255, 0.01) 100%),
      rgba(14, 16, 34, 0.97);
    box-shadow: 0 calc(20 * var(--px-to-vh)) calc(50 * var(--px-to-vh)) rgba(0, 0, 0, 0.55);
    font-family: Bai Jamjuree;
    color: #fff;
  }
  .key-dialog.wide {
    width: calc(420 * var(--px-to-vh));
  }
  .head {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--px-to-vh));
  }
  .head img {
    width: calc(84 * var(--px-to-vh));
    height: calc(48 * var(--px-to-vh));
    object-fit: contain;
    border-radius: calc(6 * var(--px-to-vh));
    background: radial-gradient(60% 60% at 50% 55%, rgba(10, 175, 251, 0.18), rgba(10, 175, 251, 0));
  }
  .title {
    flex: 1;
    min-width: 0;
  }
  .label {
    font-size: calc(14 * var(--px-to-vh));
    font-weight: 700;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .sub {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--px-to-vh));
    margin-top: calc(3 * var(--px-to-vh));
    font-size: calc(9 * var(--px-to-vh));
    color: rgba(255, 255, 255, 0.55);
  }
  .plate {
    padding: calc(1 * var(--px-to-vh)) calc(4 * var(--px-to-vh));
    border-radius: calc(3 * var(--px-to-vh));
    background: rgba(255, 255, 255, 0.9);
    color: #12142b;
    font-weight: 700;
    letter-spacing: 0.06em;
  }
  .x {
    align-self: flex-start;
    font-size: calc(14 * var(--px-to-vh));
    color: rgba(255, 255, 255, 0.5);
    cursor: pointer;
    transition: color 260ms cubic-bezier(0.22, 0.61, 0.36, 1);
  }
  .x:hover {
    color: #0aaffb;
  }
  .form {
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--px-to-vh));
  }
  .row {
    display: flex;
    gap: calc(8 * var(--px-to-vh));
  }
  .row .field {
    flex: 1;
  }
  .field {
    display: flex;
    flex-direction: column;
    gap: calc(4 * var(--px-to-vh));
    font-size: calc(8 * var(--px-to-vh));
    font-weight: 700;
    letter-spacing: 0.06em;
    color: rgba(255, 255, 255, 0.5);
  }
  .field input {
    height: calc(28 * var(--px-to-vh));
    padding: 0 calc(10 * var(--px-to-vh));
    border-radius: calc(6 * var(--px-to-vh));
    border: calc(1 * var(--px-to-vh)) solid rgba(255, 255, 255, 0.08);
    background: rgba(255, 255, 255, 0.05);
    color: #fff;
    font-family: Bai Jamjuree;
    font-size: calc(11 * var(--px-to-vh));
    font-weight: 600;
    outline: none;
    transition: border-color 260ms cubic-bezier(0.22, 0.61, 0.36, 1);
  }
  .field input:focus {
    border-color: rgba(10, 175, 251, 0.6);
  }
  .field.bad input {
    border-color: #e12a29;
  }
  .sum {
    display: flex;
    flex-direction: column;
    gap: calc(4 * var(--px-to-vh));
    padding: calc(8 * var(--px-to-vh)) calc(10 * var(--px-to-vh));
    border-radius: calc(6 * var(--px-to-vh));
    background: rgba(10, 175, 251, 0.06);
    font-size: calc(9 * var(--px-to-vh));
  }
  .sum div {
    display: flex;
    justify-content: space-between;
  }
  .sum span {
    color: rgba(255, 255, 255, 0.55);
  }
  .sum .neg {
    color: #ff7a7a;
  }
  .sum .muted b {
    color: rgba(255, 255, 255, 0.75);
    font-weight: 600;
  }
  .note {
    font-family: "Noto Sans Thai";
    font-size: calc(9 * var(--px-to-vh));
    color: rgba(255, 255, 255, 0.6);
  }
  .confirm {
    height: calc(30 * var(--px-to-vh));
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: calc(6 * var(--px-to-vh));
    background: linear-gradient(180deg, #23bbff 0%, #0aaffb 100%);
    box-shadow: 0 calc(6 * var(--px-to-vh)) calc(16 * var(--px-to-vh)) rgba(10, 175, 251, 0.3);
    color: #06131f;
    font-size: calc(11 * var(--px-to-vh));
    font-weight: 700;
    letter-spacing: 0.06em;
    cursor: pointer;
    transition: filter 260ms cubic-bezier(0.22, 0.61, 0.36, 1);
  }
  .confirm:hover {
    filter: brightness(1.1);
  }
  .grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: calc(6 * var(--px-to-vh));
  }
  .cell {
    display: flex;
    flex-direction: column;
    gap: calc(3 * var(--px-to-vh));
    padding: calc(7 * var(--px-to-vh)) calc(9 * var(--px-to-vh));
    border-radius: calc(6 * var(--px-to-vh));
    background: rgba(255, 255, 255, 0.04);
  }
  .cell span {
    font-size: calc(8 * var(--px-to-vh));
    font-weight: 700;
    letter-spacing: 0.06em;
    color: rgba(255, 255, 255, 0.45);
  }
  .cell b {
    font-family: "Noto Sans Thai", Bai Jamjuree;
    font-size: calc(10 * var(--px-to-vh));
    font-weight: 600;
  }
  .cell.soon b {
    color: #ff5a5a;
  }
  .history {
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--px-to-vh));
  }
  .h-title {
    font-size: calc(9 * var(--px-to-vh));
    font-weight: 700;
    letter-spacing: 0.08em;
    color: #0aaffb;
  }
  .empty {
    padding: calc(10 * var(--px-to-vh)) 0;
    text-align: center;
    font-family: "Noto Sans Thai";
    font-size: calc(9 * var(--px-to-vh));
    color: rgba(255, 255, 255, 0.4);
  }
  .retry {
    width: 100%;
    border: 0;
    background: none;
    cursor: pointer;
    color: #0aaffb;
    transition: opacity 260ms cubic-bezier(0.22, 0.61, 0.36, 1);
  }
  .retry:hover {
    opacity: 0.75;
  }
  .rows {
    display: flex;
    flex-direction: column;
    gap: calc(4 * var(--px-to-vh));
    max-height: calc(220 * var(--px-to-vh));
    overflow-y: auto;
  }
  .h-row {
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: calc(8 * var(--px-to-vh));
    padding: calc(6 * var(--px-to-vh)) calc(9 * var(--px-to-vh));
    border-radius: calc(6 * var(--px-to-vh));
    background: rgba(255, 255, 255, 0.03);
    border: calc(1 * var(--px-to-vh)) solid transparent;
  }
  .h-row.active {
    border-color: rgba(10, 175, 251, 0.35);
    background: rgba(10, 175, 251, 0.06);
  }
  .who {
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--px-to-vh));
    min-width: 0;
  }
  .who b {
    font-family: "Noto Sans Thai", Bai Jamjuree;
    font-size: calc(10 * var(--px-to-vh));
    font-weight: 600;
  }
  .who span {
    font-size: calc(8 * var(--px-to-vh));
    color: rgba(255, 255, 255, 0.45);
  }
  .meta {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--px-to-vh));
    font-size: calc(9 * var(--px-to-vh));
    color: rgba(255, 255, 255, 0.6);
    flex-shrink: 0;
  }
  .meta b {
    color: #fff;
  }
  .tag {
    padding: calc(2 * var(--px-to-vh)) calc(5 * var(--px-to-vh));
    border-radius: calc(3 * var(--px-to-vh));
    background: rgba(255, 255, 255, 0.08);
    font-size: calc(8 * var(--px-to-vh));
  }
  .active .tag {
    background: rgba(10, 175, 251, 0.18);
    color: #0aaffb;
  }
</style>
