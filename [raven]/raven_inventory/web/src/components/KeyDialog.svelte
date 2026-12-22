<script>
  import { untrack } from "svelte";
  import { ui } from "../lib/state.svelte.js";
  import { carImages, timeLeft, formatDate, money, rentQuote, stateLabel } from "../lib/keys.js";
  import { sc } from "../lib/items.js";
  import Modal from "./Modal.svelte";
  import Picture from "./Picture.svelte";
  import Stepper from "./Stepper.svelte";
  import Icon from "./Icon.svelte";

  let { onsend, onclose, onretry } = $props();

  let snap = $state(null);
  let target = $state("");
  let hours = $state(24);
  let price = $state("");
  let bad = $state("");
  let targetField = $state();

  const d = $derived(ui.keyDialog);
  const formKey = $derived(d ? `${d.mode}|${d.k?.plate}` : "");
  const view = $derived(ui.keyDialog || snap);
  const k = $derived(view?.k);
  const t = $derived(ui.config.locale);
  const list = $derived(k ? carImages(ui.keys?.images, k) : []);
  const now = $derived(ui.now + (ui.keys?.offset || 0));
  const rent = $derived(ui.keys?.rent || {});
  const maxHours = $derived(Math.max(1, Number(rent.maxHours) || 168));
  const quote = $derived(rentQuote(price, rent));
  const info = $derived(view?.info);

  $effect(() => {
    const cur = d;
    if (cur) snap = cur;
  });

  $effect(() => {
    if (!formKey) return;
    const mode = formKey.split("|")[0];
    untrack(() => {
      target = "";
      hours = Math.min(24, maxHours);
      price = "";
      bad = "";
      if (mode !== "info") requestAnimationFrame(() => targetField?.focus());
    });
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
    if (!view) return;
    const id = int(target);
    if (!(id > 0)) return flag("target");
    if (view.mode === "give") return onsend("give", k, { target: id });
    const h = int(hours), p = int(price);
    if (!(h >= 1 && h <= maxHours)) return flag("hours");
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

<Modal open={!!ui.keyDialog} {onclose} width={view?.mode === "info" ? 440 : 352}>
  {#if view && k}
    <div class="head">
      <div class="car"><Picture srcs={list} label={k.label || k.plate} glyph="car" /></div>
      <div class="title">
        <div class="label">{k.label || k.display || k.plate}</div>
        <div class="sub">
          <span class="plate">{k.plate}</span>
          <span class="where">{stateLabel(k, t)}{k.parking ? " · " + k.parking : ""}</span>
        </div>
      </div>
      <button type="button" class="x" onclick={onclose} aria-label="Close"><Icon name="x" size={15} /></button>
    </div>

    {#if view.mode === "give" || view.mode === "rent"}
      <div class="form">
        <label class="field" class:bad={bad === "target"}>
          <span>{sc(t.player_id)}</span>
          <input bind:this={targetField} type="text" inputmode="numeric" bind:value={target} onkeydown={key} />
        </label>
        {#if view.mode === "rent"}
          <div class="group" class:bad={bad === "hours"}>
            <span class="cap">{sc(t.rent_hours)}</span>
            <Stepper bind:value={hours} min={1} max={maxHours} />
          </div>
          <label class="field" class:bad={bad === "price"}>
            <span>{sc(t.rent_price)}</span>
            <input type="text" inputmode="numeric" bind:value={price} onkeydown={key} />
          </label>
          <div class="sum">
            <div><span>{sc(t.rent_fee)}</span><b class="neg">-{money(quote.fee)}</b></div>
            <div><span>{sc(t.rent_get)}</span><b>{money(quote.gets)}</b></div>
            <div class="muted"><span>{sc(t.key_until)}</span><b>{int(hours) > 0 ? formatDate(now + int(hours) * 3600) : "-"}</b></div>
          </div>
        {:else if k.role === "renter"}
          <div class="note">{t.key_give_rented}</div>
        {:else if ui.keys?.transferFee > 0}
          <div class="note">{t.key_give_fee.replace("%s", money(ui.keys.transferFee))}</div>
        {/if}
        <button type="button" class="confirm" onclick={send}>{sc(view.mode === "give" ? t.key_give : t.rent_send)}</button>
      </div>
    {:else}
      <div class="grid">
        <div class="cell"><span>{sc(t.key_owner_name)}</span><b>{info?.owner || "-"}</b></div>
        <div class="cell"><span>{sc(t.key_status)}</span><b>{stateLabel(k, t)}</b></div>
        {#if info?.renter}
          <div class="cell"><span>{sc(t.key_renter_name)}</span><b>{info.renter}</b></div>
          <div class="cell" class:soon={info.rentUntil - now < (ui.expiry.warn || 86400)}>
            <span>{sc(t.key_until)}</span><b>{formatDate(info.rentUntil)} · {timeLeft(Math.max(0, info.rentUntil - now), t)}</b>
          </div>
        {/if}
        {#if k.expires}
          <div class="cell" class:soon={k.expires - now < (ui.expiry.warn || 86400)}>
            <span>{sc(t.key_expires)}</span><b>{formatDate(k.expires)} · {timeLeft(Math.max(0, k.expires - now), t)}</b>
          </div>
        {/if}
        {#if k.parking || info?.rentGarage}
          <div class="cell"><span>{sc(t.key_where)}</span><b>{info?.rentGarage || k.parking}</b></div>
        {/if}
      </div>
      <div class="history">
        <div class="h-title">{sc(t.key_history)}</div>
        <div class="t-skel hist" class:is-revealed={!!info}>
          <div class="t-skel-skeleton is-pulsing">
            {#each [0, 1, 2] as i (i)}
              <div class="sk-row"><span class="sk a"></span><span class="sk b"></span></div>
            {/each}
          </div>
          <div class="t-skel-content">
            {#if info?.error}
              <button type="button" class="empty retry" onclick={() => onretry(k)}>{t.key_retry}</button>
            {:else if info && !info.history?.length}
              <div class="empty">{t.key_no_history}</div>
            {:else if info}
              <div class="rows">
                {#each info.history as h, i (i)}
                  <div class="h-row" class:active={!h.ended_at}>
                    <div class="who">
                      <b>{h.renter_name || "-"}</b>
                      <span>{formatDate(h.started_at)} to {formatDate(h.ended_at || h.ends_at)}</span>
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
        </div>
      </div>
    {/if}
  {/if}
</Modal>

<style>
  .head {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .car {
    width: calc(88 * var(--u));
    height: calc(52 * var(--u));
    flex-shrink: 0;
    padding: calc(4 * var(--u)) calc(8 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--surface-2);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .title {
    flex: 1;
    min-width: 0;
  }
  .label {
    font-family: var(--font-body);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .sub {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    margin-top: calc(4 * var(--u));
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    color: var(--muted);
    min-width: 0;
  }
  .where {
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .plate {
    flex-shrink: 0;
    padding: calc(1 * var(--u)) calc(6 * var(--u));
    border-radius: calc(5 * var(--u));
    background: #e9ecf2;
    color: #11141c;
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-weight: 700;
    letter-spacing: 0.06em;
  }
  .x {
    align-self: flex-start;
    width: calc(28 * var(--u));
    height: calc(28 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border: 0;
    border-radius: 999px;
    background: transparent;
    color: var(--muted);
    cursor: pointer;
    transition:
      color var(--dur-fast) var(--ease),
      background-color var(--dur-fast) var(--ease);
  }
  .x:hover {
    color: var(--text);
    background: var(--surface-3);
  }
  .form {
    display: flex;
    flex-direction: column;
    gap: calc(10 * var(--u));
  }
  .field,
  .group {
    display: flex;
    flex-direction: column;
    gap: calc(5 * var(--u));
  }
  .field span,
  .cap {
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    color: var(--muted);
  }
  .field input {
    height: calc(38 * var(--u));
    padding: 0 calc(12 * var(--u));
    border: 0;
    border-radius: calc(8 * var(--u));
    background: var(--surface-2);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--text);
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
    outline: none;
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  .field input:focus {
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .field.bad input {
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--red);
  }
  .group.bad :global(.stepper) {
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--red);
  }
  .sum {
    display: flex;
    flex-direction: column;
    gap: calc(5 * var(--u));
    padding: calc(10 * var(--u)) calc(12 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--surface-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-variant-numeric: tabular-nums;
  }
  .sum div {
    display: flex;
    justify-content: space-between;
  }
  .sum span {
    color: var(--muted);
  }
  .sum b {
    font-weight: 600;
  }
  .sum .neg {
    color: var(--red);
  }
  .sum .muted b {
    color: var(--text-2);
  }
  .note {
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    line-height: 1.45;
    color: var(--muted);
  }
  .confirm {
    height: calc(38 * var(--u));
    border: 0;
    border-radius: calc(8 * var(--u));
    background: var(--accent);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.2), 0 calc(8 * var(--u)) calc(18 * var(--u)) calc(-10 * var(--u)) rgba(var(--accent-rgb), 0.6);
    color: #061420;
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .confirm:hover {
    background: #34bdfc;
  }
  .grid {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: calc(6 * var(--u));
  }
  .cell {
    display: flex;
    flex-direction: column;
    gap: calc(3 * var(--u));
    padding: calc(8 * var(--u)) calc(10 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--surface-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .cell span {
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-weight: 600;
    color: var(--muted);
  }
  .cell b {
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
    font-weight: 600;
  }
  .cell.soon b {
    color: var(--red);
  }
  .history {
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
  }
  .h-title {
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  .hist {
    height: calc(168 * var(--u));
  }
  .hist :global(.t-skel-skeleton),
  .hist :global(.t-skel-content) {
    display: flex;
    flex-direction: column;
    gap: calc(5 * var(--u));
  }
  .sk-row {
    height: calc(48 * var(--u));
    display: flex;
    flex-direction: column;
    justify-content: center;
    gap: calc(7 * var(--u));
    padding: 0 calc(10 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--surface-2);
  }
  .sk {
    display: block;
    height: calc(8 * var(--u));
    border-radius: 999px;
    background: var(--surface-3);
  }
  .sk.a {
    width: 42%;
  }
  .sk.b {
    width: 64%;
  }
  .empty {
    height: 100%;
    display: flex;
    align-items: center;
    justify-content: center;
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    color: var(--muted);
  }
  .retry {
    width: 100%;
    border: 0;
    background: none;
    cursor: pointer;
    color: var(--accent);
    transition: color var(--dur-fast) var(--ease);
  }
  .retry:hover {
    color: #5fcbfd;
  }
  .rows {
    height: 100%;
    display: flex;
    flex-direction: column;
    gap: calc(5 * var(--u));
    overflow-y: auto;
  }
  .h-row {
    flex-shrink: 0;
    display: flex;
    justify-content: space-between;
    align-items: center;
    gap: calc(8 * var(--u));
    min-height: calc(48 * var(--u));
    padding: calc(6 * var(--u)) calc(10 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--surface-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
  }
  .h-row.active {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .who {
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
    min-width: 0;
  }
  .who b {
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
    font-weight: 600;
  }
  .who span {
    font-family: var(--font-head);
    font-size: calc(10 * var(--u));
    color: var(--muted);
    font-variant-numeric: tabular-nums;
  }
  .meta {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
    flex-shrink: 0;
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    color: var(--muted);
    font-variant-numeric: tabular-nums;
  }
  .meta b {
    color: var(--text);
    font-weight: 600;
  }
  .tag {
    padding: calc(2 * var(--u)) calc(6 * var(--u));
    border-radius: 999px;
    background: var(--surface-3);
    font-size: calc(10 * var(--u));
    color: var(--text-2);
  }
  .active .tag {
    background: var(--accent-soft);
    color: var(--accent);
  }
</style>
