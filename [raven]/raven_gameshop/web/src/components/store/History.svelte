<script>
  import Art from "../Art.svelte";
  import Segmented from "../Segmented.svelte";
  import { ask, baht, shop, w } from "../../lib/shop.svelte.js";
  import { amountText } from "../../lib/game.svelte.js";
  import { num } from "../../lib/format.js";
  import { more } from "../../lib/scroll.js";
  import { untrack } from "svelte";
  import { ui } from "../../lib/state.svelte.js";

  const TONES = { 3: "ok", 4: "wait", 5: "no" };
  let kind = $state(untrack(() => (shop.store.topup ? 1 : 2)));

  const items = $derived([...(shop.store.topup ? [{ name: 1, label: w("tops") }] : []), { name: 2, label: w("opens_tab") }]);
  const rows = $derived(shop.history[kind]);
  const stateOf = (status) => ui.locale.shop?.status?.[status - 1] ?? "";
  const when = new Intl.DateTimeFormat("en-GB", { day: "2-digit", month: "short", hour: "2-digit", minute: "2-digit" });

  $effect(() => {
    if (rows !== null) return;
    const wanted = kind;
    ask(wanted);
    const id = setInterval(() => ask(wanted), 2500);
    return () => clearInterval(id);
  });
</script>

<div class="history">
  <Segmented {items} value={kind} onchange={(next) => (kind = next)} />
  <div class="rows scroll" use:more>
    {#if rows === null}
      <p>{w("loading")}</p>
    {:else if rows.length === 0}
      <p>{kind === 1 ? w("no_tops") : w("no_opens")}</p>
    {:else if kind === 1}
      {#each rows as row (row.id)}
        <div class="row top">
          <time>{when.format(row.at * 1000)}</time>
          <span class="what"><b>{row.label ?? w("own")}</b><small>{row.channel}</small></span>
          <span class="sum">{baht(row.amount)}</span>
          <span class="got">{#if row.status === 3 && row.points > 0}+{num(row.points)}{/if}</span>
          <span class="state {TONES[row.status] ?? ''}">{stateOf(row.status)}</span>
          <small class="id">{row.id}</small>
        </div>
      {/each}
    {:else}
      {#each rows as row, i (i)}
        <div class="row open">
          <time>{when.format(row.at * 1000)}</time>
          <span class="what"><b>{row.label}{row.count > 1 ? ` x${row.count}` : ""}</b><small>{row.paid.map((thing) => amountText(thing, thing.count)).join(", ")}</small></span>
          <span class="things">
            {#each row.got.slice(0, 6) as thing, k (k)}<span><Art prize={thing} size={40} tone="var(--accent)" />{amountText(thing, thing.count)}</span>{/each}
            {#if row.got.length > 6}<span>+{row.got.length - 6}</span>{/if}
          </span>
        </div>
      {/each}
    {/if}
  </div>
</div>

<style>
  .history {
    height: 100%;
    display: flex;
    flex-direction: column;
    align-items: flex-start;
    gap: calc(18 * var(--u));
  }
  .history :global(.t-tab) {
    height: calc(38 * var(--u));
    padding: 0 calc(20 * var(--u));
    font-size: calc(16 * var(--u));
  }
  .history :global(.t-tabs-pill) {
    height: calc(38 * var(--u));
  }
  .rows {
    flex: 1;
    min-height: 0;
    width: 100%;
    padding-bottom: calc(20 * var(--u));
  }
  .row {
    display: grid;
    align-items: center;
    gap: calc(20 * var(--u));
    min-height: calc(66 * var(--u));
    padding: calc(8 * var(--u)) calc(20 * var(--u));
    font-size: calc(16 * var(--u));
  }
  .row:nth-child(odd) {
    border-radius: calc(14 * var(--u));
    background: rgba(17, 21, 32, 0.72);
  }
  .top {
    grid-template-columns: calc(150 * var(--u)) minmax(0, 1fr) calc(140 * var(--u)) calc(140 * var(--u)) calc(180 * var(--u)) calc(70 * var(--u));
  }
  .open {
    grid-template-columns: calc(150 * var(--u)) calc(280 * var(--u)) minmax(0, 1fr);
  }
  time,
  small {
    font-size: calc(14.5 * var(--u));
    color: var(--text-2);
  }
  .what {
    display: flex;
    flex-direction: column;
    line-height: 1.4;
  }
  .what b {
    font-family: var(--font-head);
    font-weight: 600;
  }
  .sum,
  .got,
  .id {
    text-align: right;
  }
  .sum {
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
  }
  .got {
    color: var(--accent);
  }
  .state {
    color: var(--text-2);
  }
  .ok {
    color: var(--ok);
  }
  .wait {
    color: var(--warn);
  }
  .no {
    color: var(--red);
  }
  .things {
    display: flex;
    flex-wrap: wrap;
    gap: calc(6 * var(--u)) calc(20 * var(--u));
  }
  .things span {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    white-space: nowrap;
  }
  p {
    margin: 0;
    font-size: calc(17 * var(--u));
    color: var(--text-2);
  }
</style>
