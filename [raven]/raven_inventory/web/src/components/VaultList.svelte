<script>
  import { ui } from "../lib/state.svelte.js";
  import { formatCount, formatWeight, sc } from "../lib/items.js";
  import { iconName } from "../lib/icons.js";
  import { canPay, fill, nameOk } from "../lib/vaults.js";
  import { fadeBlur, shuffle, tileIn } from "../lib/motion.js";
  import Icon from "./Icon.svelte";
  import PriceList from "./PriceList.svelte";

  let { picker, slot, onask } = $props();

  let opened = $state(null);
  let name = $state("");
  let busy = $state(false);

  const t = $derived(ui.config.locale);
  const rows = $derived((picker.rows || []).map((r, i) => ({ ...r, i: i + 1, open: ui.boxes.some((b) => b.id === r.id) })));
  const kinds = $derived(picker.new || []);

  $effect(() => {
    picker.rows;
    picker.new;
    busy = false;
  });

  function hold() {
    busy = true;
    setTimeout(() => (busy = false), 1500);
  }

  function open(r) {
    if (busy || r.open) return;
    hold();
    onask("pick", { index: r.i, slot });
  }

  const why = (k) => (k.locked ? t.pick_locked : k.most && k.count >= k.most ? t.pick_most : null);

  function unfold(k) {
    if (why(k)) return;
    name = "";
    opened = opened === k.key ? null : k.key;
  }

  function create(k) {
    if (busy || !nameOk(name, picker.names)) return;
    hold();
    onask("create", { key: k.key, name: name.trim(), slot });
  }
</script>

<div class="scroll">
  {#if picker.loading}
    <div class="bones">{#each [1, 2, 3, 4] as i (i)}<div class="bone tall" style="animation-delay:{i * 80}ms"></div>{/each}</div>
  {:else}
    {#each rows as r (r.id)}
      <button type="button" class="card" class:open={r.open} disabled={r.open} animate:shuffle in:tileIn onclick={() => open(r)}>
        <span class="ic"><Icon name={iconName(r.icon, "vault")} size={18} /></span>
        <span class="text">
          <b>{r.name || sc(r.label)}</b>
          <span class="sub">
            {#if r.owner}{fill(t.pick_shared, r.owner)}{:else if r.name}{sc(r.label)}{/if}
            {#if r.level}<i>{fill(t.up_level, r.level)}</i>{/if}
            {#if r.full && !r.open}<em><Icon name="users" size={11} />{t.pick_in_use}</em>{/if}
          </span>
        </span>
        <span class="room">
          {#if r.used != null}
            <span class="num"><b>{formatWeight(r.used)}</b>{r.capacity ? ` / ${formatCount(r.capacity)}` : ""}{r.unit ? ` ${r.unit}` : ""}</span>
            <span class="num"><Icon name="grid" size={10} /> {r.slotsUsed ?? 0}{r.slots ? ` / ${r.slots}` : ""}</span>
          {/if}
        </span>
        <span class="go">{#if r.open}<Icon name="check" size={15} />{:else}<Icon name="chev-right" size={15} />{/if}</span>
      </button>
    {/each}

    {#if !rows.length}
      <div class="none" in:fadeBlur><Icon name="vault" size={22} /><b>{t.pick_none}</b></div>
    {/if}

    {#if kinds.length}
      <div class="head-line new">{t.pick_new}</div>
      {#each kinds as k (k.key)}
        {@const no = why(k)}
        <div class="kind t-acc" class:off={no} data-open={opened === k.key ? "true" : "false"}>
          <button type="button" class="card flat" disabled={!!no} aria-expanded={opened === k.key} onclick={() => unfold(k)}>
            <span class="ic plus"><Icon name={iconName(k.icon, "vault")} size={18} /></span>
            <span class="text">
              <b>{sc(k.label)}</b>
              <span class="sub">
                {#if no}{no}{:else}<Icon name="box" size={10} /> {k.capacity ? formatCount(k.capacity) : t.no_limit}{k.capacity && k.unit ? ` ${k.unit}` : ""} <Icon name="grid" size={10} /> {k.slots || t.no_limit}{/if}
              </span>
            </span>
            {#if k.most}<span class="num">{k.count} / {k.most}</span>{/if}
            <span class="go"><Icon name="plus" size={15} /></span>
          </button>
          <div class="t-acc-panel">
            <div class="t-acc-panel-inner">
              <div class="make">
                <PriceList price={k.price} />
                <div class="line">
                  {#if !k.unnamed}<input type="text" class:wrong={!nameOk(name, picker.names)} placeholder={t.pick_name} bind:value={name} spellcheck="false" tabindex={opened === k.key ? 0 : -1} />{/if}
                  <button type="button" class="act go" tabindex={opened === k.key ? 0 : -1} disabled={busy || !canPay(ui.items, k.price) || !nameOk(name, picker.names)} onclick={() => create(k)}>{t.pick_create}</button>
                </div>
              </div>
            </div>
          </div>
        </div>
      {/each}
    {/if}
  {/if}
</div>

<style>
  .scroll {
    position: relative;
    height: 100%;
    overflow-y: auto;
  }
  .bone.tall {
    height: calc(60 * var(--u));
  }
  .card {
    width: 100%;
    height: calc(60 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    margin-bottom: calc(6 * var(--u));
    padding: 0 calc(14 * var(--u)) 0 calc(11 * var(--u));
    border: 0;
    border-radius: calc(12 * var(--u));
    background: var(--row);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07);
    color: var(--text);
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .card:hover:not(:disabled) {
    background: rgba(255, 255, 255, 0.08);
  }
  .card:disabled {
    cursor: default;
  }
  .card.flat {
    margin: 0;
    background: transparent;
    box-shadow: none;
  }
  .kind {
    margin-bottom: calc(6 * var(--u));
    border-radius: calc(12 * var(--u));
    background: var(--row);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07);
    overflow: hidden;
  }
  .kind.off {
    opacity: 0.5;
  }
  .ic {
    width: calc(38 * var(--u));
    height: calc(38 * var(--u));
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: calc(9 * var(--u));
    background: var(--accent-soft);
    color: var(--accent);
  }
  .ic.plus {
    background: var(--surface-3);
    color: var(--text-2);
  }
  .text {
    flex: 1;
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
  }
  .text b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-family: var(--font-head);
    font-size: calc(13.5 * var(--u));
    font-weight: 600;
  }
  .sub {
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    color: var(--muted);
    white-space: nowrap;
  }
  .sub:empty {
    display: none;
  }
  .sub i {
    font-style: normal;
    color: var(--accent);
  }
  .sub em {
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
    font-style: normal;
    color: var(--text-2);
  }
  .room {
    display: flex;
    flex-direction: column;
    align-items: flex-end;
    gap: calc(2 * var(--u));
  }
  .num {
    display: inline-flex;
    align-items: center;
    gap: calc(4 * var(--u));
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 500;
    font-variant-numeric: tabular-nums;
    color: var(--muted);
    white-space: nowrap;
  }
  .num b {
    font-weight: 600;
    color: var(--text);
  }
  .card > .go {
    display: flex;
    color: var(--faint);
    transition:
      color var(--dur-fast) var(--ease),
      transform var(--dur) var(--ease);
  }
  .card:hover:not(:disabled) > .go,
  .card.open > .go {
    color: var(--accent);
  }
  .kind[data-open="true"] .card > .go {
    transform: rotate(45deg);
  }
  .new {
    padding: calc(8 * var(--u)) 0;
  }
  .make {
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
    padding: calc(2 * var(--u)) calc(14 * var(--u)) calc(14 * var(--u)) calc(61 * var(--u));
  }
  .line {
    display: flex;
    justify-content: flex-end;
    gap: calc(8 * var(--u));
  }
  input {
    flex: 1;
    min-width: 0;
    height: calc(36 * var(--u));
    padding: 0 calc(12 * var(--u));
    border: 0;
    outline: none;
    border-radius: calc(12 * var(--u));
    background: var(--surface-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--text);
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  input:focus {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  input.wrong {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--red);
  }
  input::placeholder {
    color: var(--faint);
  }
  .none {
    height: calc(150 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    gap: calc(10 * var(--u));
    color: var(--faint);
  }
  .none b {
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
</style>
