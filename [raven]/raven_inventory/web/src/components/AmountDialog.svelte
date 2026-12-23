<script>
  import { untrack } from "svelte";
  import { ui } from "../lib/state.svelte.js";
  import { imageOf, formatAmount, sc } from "../lib/items.js";
  import { glyphOf } from "../lib/icons.js";
  import Modal from "./Modal.svelte";
  import Picture from "./Picture.svelte";
  import Stepper from "./Stepper.svelte";
  import Icon from "./Icon.svelte";
  import { fetchNui } from "../lib/nui.js";

  let { onconfirm } = $props();

  let near = $state(null);
  let asked = 0;

  async function lookAround() {
    const ticket = ++asked;
    near = null;
    const res = await fetchNui("nearby");
    if (ticket === asked) near = Array.isArray(res) ? res : [];
  }

  let snap = $state(null);
  let id = $state("");
  let amount = $state(1);
  let typed = $state("");
  let badId = $state(false);
  let badAmount = $state(false);
  let idField = $state();
  let amountField = $state();

  const t = $derived(ui.config.locale);
  const isWeapon = $derived(snap?.item.type === "weapon");
  const max = $derived(Math.max(1, Math.floor(Number(snap?.item.count) || 1)));
  const chips = $derived([1, 10].filter((v) => v < max));

  $effect(() => {
    const d = ui.dialog;
    if (!d) return;
    untrack(() => {
      snap = d;
      id = "";
      badId = false;
      badAmount = false;
      const n = Math.floor(Number(d.item.count) || 1);
      amount = Math.min(Math.max(1, Number(d.amount) || 1), Math.max(1, n));
      typed = String(amount);
      if (d.mode === "give") lookAround();
      requestAnimationFrame(() => (d.mode === "give" ? idField : amountField)?.focus());
    });
  });

  $effect(() => {
    const a = amount;
    untrack(() => {
      if (document.activeElement !== amountField) typed = String(a);
    });
  });

  function clamp(n) {
    return Math.min(max, Math.max(1, Math.floor(n)));
  }

  function setAmount(n) {
    amount = clamp(n);
    typed = String(amount);
  }

  function onTyped(e) {
    typed = e.currentTarget.value.replace(/[^\d]/g, "");
    const n = Number(typed);
    if (typed !== "" && n > 0) amount = clamp(n);
  }

  function syncTyped() {
    typed = String(amount);
  }

  function flag(setter) {
    setter(true);
    setTimeout(() => setter(false), 600);
  }

  function confirm() {
    if (!snap) return;
    const okAmount = isWeapon || (Number.isInteger(amount) && amount > 0);
    const okId = snap.mode !== "give" || String(id).trim().length > 0;
    if (!okAmount) flag((v) => (badAmount = v));
    if (!okId) flag((v) => (badId = v));
    if (!okAmount || !okId) return;
    onconfirm(snap.mode, snap.item, isWeapon ? 1 : amount, String(id).trim(), snap.from, snap.to);
  }

  function key(e) {
    if (e.key === "Enter") confirm();
  }
</script>

<Modal open={!!ui.dialog} onclose={() => (ui.dialog = null)} width={348}>
  {#if snap}
    <div class="head">
      <div class="pic"><Picture src={imageOf(ui.config, ui.images, snap.item)} label={snap.item.label || snap.item.name} glyph={glyphOf(snap.item)} /></div>
      <div class="info">
        <span class="mode">{sc(t[snap.mode] || snap.mode)}</span>
        <span class="label">{snap.item.label || snap.item.name}</span>
        {#if !isWeapon}<span class="owned">{formatAmount(snap.item, snap.item.count)} available</span>{/if}
      </div>
    </div>

    {#if snap.mode === "give"}
      <label class="field" class:bad={badId}>
        <Icon name="user" size={15} />
        <input bind:this={idField} type="text" inputmode="numeric" placeholder={sc(t.player_id)} bind:value={id} onkeydown={key} />
      </label>
      <div class="near">
        <span class="near-head">{t.nearby}</span>
        <div class="near-list">
          {#if near === null}
            <span class="person skel"></span><span class="person skel"></span>
          {:else if near.length}
            {#each near as p (p.id)}
              <button type="button" class="person" class:on={String(id).trim() === String(p.id)} onclick={() => (id = String(p.id))}>
                <b>#{p.id}</b><span>{p.dist} m</span>
              </button>
            {/each}
          {:else}
            <span class="none">{t.nearby_none}</span>
          {/if}
        </div>
      </div>
    {/if}

    {#if !isWeapon}
      <div class="amount" class:bad={badAmount}>
        <Stepper bind:value={amount} min={1} {max} format={(n) => formatAmount(snap.item, n)} />
        <div class="quick">
          {#each chips as c (c)}
            <button type="button" class="chip" class:on={amount === c} onclick={() => setAmount(c)}>{c}</button>
          {/each}
          <button type="button" class="chip" class:on={amount === max} onclick={() => setAmount(max)}>All</button>
          <input
            bind:this={amountField}
            class="direct"
            type="text"
            inputmode="numeric"
            placeholder={sc(t.amount)}
            value={typed}
            oninput={onTyped}
            onblur={syncTyped}
            onkeydown={key}
          />
        </div>
      </div>
    {/if}

    <div class="actions">
      <button type="button" class="btn ghost" onclick={() => (ui.dialog = null)}>{sc(t.cancel)}</button>
      <button type="button" class="btn primary" class:danger={snap.mode === "drop"} onclick={confirm}>{sc(t.confirm)}</button>
    </div>
  {/if}
</Modal>

<style>
  .head {
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .pic {
    width: calc(56 * var(--u));
    height: calc(56 * var(--u));
    flex-shrink: 0;
    padding: calc(6 * var(--u));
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
  .mode {
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    color: var(--accent);
  }
  .label {
    font-family: var(--font-body);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    color: var(--text);
    white-space: nowrap;
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .owned {
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    color: var(--muted);
    font-variant-numeric: tabular-nums;
  }
  .near {
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
  }
  .near-head {
    font-family: var(--font-head);
    font-size: calc(10.5 * var(--u));
    font-weight: 600;
    color: var(--muted);
  }
  .near-list {
    display: flex;
    flex-wrap: wrap;
    gap: calc(6 * var(--u));
    min-height: calc(32 * var(--u));
  }
  .person {
    height: calc(32 * var(--u));
    min-width: calc(72 * var(--u));
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: calc(6 * var(--u));
    padding: 0 calc(10 * var(--u));
    border: 0;
    border-radius: calc(8 * var(--u));
    background: var(--surface-2);
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--text-2);
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-variant-numeric: tabular-nums;
    cursor: pointer;
    animation: person-in var(--dur) var(--ease) both;
    transition:
      background-color var(--dur-fast) var(--ease),
      box-shadow var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .person b {
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .person:hover {
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--line-strong);
  }
  .person.on {
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
    color: var(--accent);
  }
  .person.on b {
    color: var(--accent);
  }
  .person.skel {
    cursor: default;
    animation: person-pulse 1.2s var(--ease) infinite alternate;
  }
  .none {
    align-self: center;
    font-family: var(--font-body);
    font-size: calc(11.5 * var(--u));
    color: var(--muted);
    animation: person-in var(--dur) var(--ease) both;
  }
  @keyframes person-in {
    from {
      opacity: 0;
      filter: blur(2px);
    }
  }
  @keyframes person-pulse {
    from {
      opacity: 0.45;
    }
    to {
      opacity: 0.9;
    }
  }
  @media (prefers-reduced-motion: reduce) {
    .person,
    .person.skel,
    .none {
      animation: none;
    }
  }
  .field {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    height: calc(40 * var(--u));
    padding: 0 calc(12 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--surface-2);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--muted);
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  .field:focus-within {
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .field.bad {
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--red);
  }
  .field input {
    flex: 1;
    min-width: 0;
  }
  input {
    border: 0;
    outline: none;
    background: transparent;
    color: var(--text);
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
  }
  input::placeholder {
    color: var(--faint);
    font-weight: 500;
  }
  .amount {
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
    border-radius: calc(12 * var(--u));
  }
  .amount.bad :global(.stepper) {
    box-shadow: var(--hi), 0 0 0 calc(1 * var(--u)) var(--red);
  }
  .quick {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
  }
  .chip {
    height: calc(30 * var(--u));
    min-width: calc(42 * var(--u));
    padding: 0 calc(12 * var(--u));
    border: 0;
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--text-2);
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease),
      box-shadow var(--dur-fast) var(--ease);
  }
  .chip:hover {
    background: var(--surface-3);
    color: var(--text);
  }
  .chip.on {
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
    color: var(--text);
  }
  .direct {
    flex: 1;
    min-width: 0;
    height: calc(30 * var(--u));
    padding: 0 calc(12 * var(--u));
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--line);
    text-align: right;
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  .direct:focus {
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .actions {
    display: flex;
    gap: calc(8 * var(--u));
    margin-top: calc(2 * var(--u));
  }
  .btn {
    flex: 1;
    height: calc(38 * var(--u));
    border: 0;
    border-radius: calc(8 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      box-shadow var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .ghost {
    background: var(--surface-2);
    box-shadow: var(--hi), inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--text-2);
  }
  .ghost:hover {
    background: var(--surface-3);
    color: var(--text);
  }
  .primary {
    background: var(--accent);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.2), 0 calc(8 * var(--u)) calc(18 * var(--u)) calc(-10 * var(--u)) rgba(var(--accent-rgb), 0.6);
    color: #061420;
  }
  .primary:hover {
    background: #34bdfc;
  }
  .primary.danger {
    background: var(--red);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.2), 0 calc(8 * var(--u)) calc(18 * var(--u)) calc(-10 * var(--u)) rgba(var(--red-rgb), 0.6);
    color: #1d0707;
  }
  .primary.danger:hover {
    background: #ff7676;
  }
</style>
