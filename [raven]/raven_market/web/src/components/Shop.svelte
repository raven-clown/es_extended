<script>
  import Close from "./Close.svelte";
  import Icon from "./Icon.svelte";
  import Tabs from "./Tabs.svelte";
  import Thing from "./Thing.svelte";
  import Till from "./Till.svelte";
  import { dissolve } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";
  import { filled, onShelf } from "../lib/rules.js";
  import { num } from "../lib/format.js";
  import { money, t, ui } from "../lib/ui.svelte.js";

  const WIDE = 6;

  let { close } = $props();

  let category = $state(null);
  let query = $state("");
  let picked = $state((ui.goods.find((good) => !good.shut) ?? ui.goods[0])?.n ?? null);
  let shelf = $state();

  const kinds = $derived(filled(ui.categories, ui.goods));
  const tabs = $derived(kinds.length > 1 ? [{ name: null, label: t("all"), icon: "all" }, ...kinds] : []);
  const shown = $derived(onShelf(ui.goods, category, query));
  const at = $derived(shown.findIndex((good) => good.n === picked));
  const good = $derived(ui.goods.find((one) => one.n === picked) ?? null);

  function look(name) {
    category = name;
    if (shelf) shelf.scrollTop = 0;
  }

  function search(e) {
    query = e.target.value;
    if (shelf) shelf.scrollTop = 0;
  }

  export function back() {
    if (!query) return false;
    query = "";
    return true;
  }
</script>

<section class="glass shop">
  <header>
    <span class="sign"><Icon name="shop" size={22} /></span>
    <h1 class="cut">{ui.title}</h1>
    {#if tabs.length}<Tabs items={tabs} value={category} onchange={look} />{/if}
    {#if ui.rules.search !== false && ui.goods.length > 0}
      <label class="search">
        <Icon name="find" size={16} />
        <input type="text" value={query} oninput={search} placeholder={t("search")} aria-label={t("search")} maxlength="40" spellcheck="false" />
      </label>
    {/if}
    <Close {close} />
  </header>

  <div class="well goods" class:alone={!good}>
    <div class="scroll fade" bind:this={shelf} use:more style="--wide:{WIDE}">
      <div class="room" style="--rows:{Math.ceil(shown.length / WIDE)}">
        {#each shown as one, i (one.n)}
          <button type="button" class="card" class:shut={one.shut} aria-pressed={picked === one.n} style="--c:{i % WIDE};--r:{Math.floor(i / WIDE)}" onclick={() => (picked = one.n)} in:dissolve={{ duration: 250 }} out:dissolve={{ duration: 150 }}>
            <span class="top">{#if one.shut}<Icon name="lock" size={15} />{/if}{#if one.count > 1}<i>x{num(one.count)}</i>{/if}</span>
            <span class="picture"><Thing thing={one} /></span>
            <span class="cut name">{one.label ?? one.name}</span>
            <span class="price">{money(one.price)}</span>
          </button>
        {/each}
        <span class="ring" class:off={at < 0} style="--c:{Math.max(0, at) % WIDE};--r:{Math.floor(Math.max(0, at) / WIDE)}"></span>
      </div>
    </div>
    {#if !shown.length}
      <p class="none" in:dissolve={{ duration: 250 }}>{t(ui.goods.length ? "nothing_found" : "nothing_here")}</p>
    {/if}
  </div>

  {#if good}<Till {good} />{/if}
</section>

<style>
  .shop {
    --card-w: calc(122 * var(--u));
    --card-h: calc(142 * var(--u));
    --gap: calc(8 * var(--u));
    display: grid;
    grid-template: calc(42 * var(--u)) calc(4 * var(--card-h) + 3 * var(--gap) + 28 * var(--u)) / calc(6 * var(--card-w) + 5 * var(--gap) + 28 * var(--u)) calc(300 * var(--u));
    gap: calc(14 * var(--u)) calc(12 * var(--u));
  }
  header {
    grid-column: 1 / -1;
    display: flex;
    align-items: center;
    gap: calc(12 * var(--u));
    min-width: 0;
  }
  .sign {
    flex-shrink: 0;
    display: grid;
    place-items: center;
    width: calc(42 * var(--u));
    height: calc(42 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.2);
    color: var(--accent);
  }
  h1 {
    flex: 1 0 calc(150 * var(--u));
    min-width: 0;
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(19 * var(--u));
    font-weight: 600;
    line-height: 1.5;
  }
  .search {
    flex: 0 0 calc(190 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    height: calc(36 * var(--u));
    padding: 0 calc(12 * var(--u));
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--muted);
    cursor: text;
    transition:
      box-shadow var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .search:focus-within {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
    color: var(--accent);
  }
  .search input {
    flex: 1 1 0;
    min-width: 0;
    border: 0;
    background: none;
    color: var(--text);
    font-family: var(--font-body);
    font-size: calc(13.5 * var(--u));
    user-select: text;
  }
  .search input::placeholder {
    color: var(--muted);
  }

  .goods {
    position: relative;
    padding: calc(14 * var(--u));
  }
  .alone {
    grid-column: 1 / -1;
  }
  .scroll {
    height: 100%;
    overflow-y: auto;
    border-radius: calc(10 * var(--u));
  }
  .room {
    position: relative;
    height: calc(var(--rows) * (var(--card-h) + var(--gap)) - var(--gap));
  }
  .card,
  .ring {
    position: absolute;
    top: 0;
    left: 0;
    width: var(--card-w);
    height: var(--card-h);
    border-radius: calc(10 * var(--u));
    transform: translate(calc(var(--c) * (100% + var(--gap))), calc(var(--r) * (100% + var(--gap))));
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur) var(--ease),
      background-color var(--dur-fast) var(--ease);
  }
  .ring {
    pointer-events: none;
    background: rgba(var(--accent-rgb), 0.1);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent-line);
  }
  .off {
    opacity: 0;
  }
  .card {
    display: grid;
    grid-template-rows: calc(16 * var(--u)) minmax(0, 1fr) auto auto;
    justify-items: center;
    padding: calc(8 * var(--u)) calc(9 * var(--u));
    border: 0;
    background: rgba(255, 255, 255, 0.035);
    color: var(--text);
    cursor: pointer;
  }
  .card:hover {
    background-color: rgba(255, 255, 255, 0.07);
  }
  .top {
    display: flex;
    justify-content: space-between;
    width: 100%;
    color: var(--muted);
  }
  i {
    margin-left: auto;
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-style: normal;
    font-weight: 600;
    line-height: calc(16 * var(--u));
    color: var(--text-2);
  }
  .picture {
    align-self: center;
    width: calc(60 * var(--u));
    height: calc(60 * var(--u));
  }
  .name {
    max-width: 100%;
    font-size: calc(13 * var(--u));
    line-height: 1.5;
    color: var(--text-2);
    transition: color var(--dur-fast) var(--ease);
  }
  .card:hover .name,
  .card[aria-pressed="true"] .name {
    color: var(--text);
  }
  .price {
    font-family: var(--font-head);
    font-size: calc(14.5 * var(--u));
    font-weight: 600;
    line-height: 1.45;
    color: var(--money);
  }
  .shut .picture,
  .shut .price {
    opacity: 0.4;
  }
  .none {
    position: absolute;
    inset: 0;
    display: grid;
    place-items: center;
    margin: 0;
    font-size: calc(14.5 * var(--u));
    color: var(--text-2);
  }
</style>
