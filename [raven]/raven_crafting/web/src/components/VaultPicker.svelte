<script>
  import { untrack } from "svelte";
  import Icon from "./Icon.svelte";
  import { cssMs } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";
  import { groupsOf } from "../lib/rules.js";
  import { t, takeFrom, ui } from "../lib/state.svelte.js";
  import { fill } from "../lib/format.js";

  let { v } = $props();

  let mounted = $state(false);
  let open = $state(false);
  let closing = $state(false);
  let query = $state("");
  let at = $state({ left: 0, top: 0, origin: "top-right" });
  let button = $state();
  let list = $state();
  let timer = 0;

  const alone = $derived(v.vaults.length === 1 ? v.vaults[0] : null);
  const groups = $derived(groupsOf(v.vaults, v.method, ui.held, query));
  const chosen = $derived(v.vault ?? alone);
  const cover = $derived(chosen ? v.cover(chosen) : null);

  function toBody(node) {
    document.body.appendChild(node);
    return { destroy: () => node.remove() };
  }

  function place() {
    const from = button.getBoundingClientRect();
    const up = from.bottom + list.offsetHeight + 8 > innerHeight && from.top > list.offsetHeight + 8;
    at = {
      left: Math.max(8, from.right - list.offsetWidth),
      top: up ? from.top - list.offsetHeight - 6 : from.bottom + 6,
      origin: up ? "bottom-right" : "top-right",
    };
  }

  function show() {
    clearTimeout(timer);
    query = "";
    closing = false;
    if (mounted) open = true;
    mounted = true;
  }

  function hide() {
    if (!open) return;
    open = false;
    closing = true;
    timer = setTimeout(() => {
      mounted = false;
      closing = false;
    }, cssMs("--dropdown-close-dur", 150));
  }

  function choose(place) {
    takeFrom(place);
    hide();
  }

  $effect(() => {
    if (!mounted || !list) return;
    untrack(place);
    void list.offsetWidth;
    open = true;
  });

  $effect(() => {
    if (open && (ui.closing || ui.aside || v.busy || v.vaults.length < 2)) hide();
  });

  function outside(e) {
    if (open && !list.contains(e.target) && !button.contains(e.target)) hide();
  }

  function onkey(e) {
    if (e.key !== "Escape" || !open) return;
    e.stopImmediatePropagation();
    if (query) query = "";
    else hide();
  }

  $effect(() => {
    window.addEventListener("keydown", onkey, true);
    return () => {
      window.removeEventListener("keydown", onkey, true);
      clearTimeout(timer);
    };
  });
</script>

<svelte:window onpointerdown={outside} onresize={hide} />

{#if alone}
  <button type="button" class="from" class:on={v.vault} aria-pressed={!!v.vault} disabled={v.busy} onclick={() => takeFrom(v.vault ? 0 : alone.place)}>
    <span class="tick"><Icon name="check" size={10} /></span>
    <span class="name">{alone.label}</span>
    <span class="cover">{fill(t("vault_has"), cover.have, cover.of)}</span>
  </button>
{:else}
  <button type="button" class="from" class:on={v.vault} aria-haspopup="listbox" aria-expanded={open} disabled={v.busy} bind:this={button} onclick={() => (open ? hide() : show())}>
    <Icon name={v.vault ? "vault" : "bag"} size={13} />
    <span class="name">{v.vault?.label ?? t("inventory")}</span>
    {#if v.vault}<span class="cover">{fill(t("vault_has"), cover.have, cover.of)}</span>{/if}
    <span class="chev" class:open><Icon name="chev-down" size={12} /></span>
  </button>
{/if}

{#if mounted}
  <div
    class="list t-dropdown {ui.table?.theme ? `theme-${ui.table.theme}` : ''}"
    class:is-open={open}
    class:is-closing={closing}
    data-origin={at.origin}
    style="left:{at.left}px;top:{at.top}px"
    role="listbox"
    aria-label={t("source")}
    bind:this={list}
    use:toBody
  >
    {#if v.vaults.length > 6}
      <label class="find">
        <Icon name="search" size={13} />
        <input type="text" placeholder={t("vault_search")} bind:value={query} spellcheck="false" />
      </label>
    {/if}
    <div class="rows" use:more>
      {#if !query}
        <button type="button" role="option" class="row" aria-selected={!v.vault} onclick={() => choose(0)}>
          <span class="picked"><Icon name="check" size={12} /></span>
          <span class="name">{t("inventory")}</span>
        </button>
      {/if}
      {#each groups as group (group.name)}
        {#if group.name}<h4>{group.name}</h4>{/if}
        {#each group.rows as row (row.vault.place)}
          <button type="button" role="option" class="row" class:nothing={row.empty} aria-selected={row.vault.place === v.vault?.place} onclick={() => choose(row.vault.place)}>
            <span class="picked"><Icon name="check" size={12} /></span>
            <span class="name">{row.vault.label}</span>
            {#if !row.empty}<span class="cover" class:all={row.cover.have === row.cover.of}>{fill(t("vault_has"), row.cover.have, row.cover.of)}</span>{/if}
          </button>
        {/each}
      {:else}
        <p>{t("no_match")}</p>
      {/each}
    </div>
  </div>
{/if}

<style>
  button {
    border: 0;
    color: inherit;
    font-family: var(--font-body);
    cursor: pointer;
  }
  .from {
    min-width: 0;
    height: calc(28 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(7 * var(--u));
    padding: 0 calc(10 * var(--u)) 0 calc(8 * var(--u));
    border-radius: 999px;
    background: var(--surface-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
    font-size: calc(11.5 * var(--u));
    color: var(--text-2);
    transition:
      color var(--dur-fast) var(--ease),
      background-color var(--dur-fast) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .from:hover {
    color: var(--text);
  }
  .from:disabled {
    opacity: 0.5;
    cursor: default;
  }
  .from.on {
    color: var(--text);
  }
  .from.on > :global(.icon) {
    color: var(--accent);
  }
  .name {
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .cover {
    flex-shrink: 0;
    margin-left: auto;
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 500;
    color: var(--muted);
    white-space: nowrap;
  }
  .cover.all {
    color: var(--ok);
  }
  .chev {
    display: flex;
    color: var(--muted);
    transition: transform var(--dur) var(--ease);
  }
  .chev.open {
    transform: rotate(180deg);
  }
  .tick {
    width: calc(16 * var(--u));
    height: calc(16 * var(--u));
    flex-shrink: 0;
    display: grid;
    place-items: center;
    border-radius: 50%;
    background: var(--surface-1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
    color: transparent;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .on .tick {
    background: var(--accent);
    color: #ffffff;
  }
  .list {
    position: fixed;
    z-index: 40;
    width: calc(268 * var(--u));
    padding: calc(6 * var(--u));
    border-radius: calc(16 * var(--u));
    background: radial-gradient(calc(220 * var(--u)) calc(140 * var(--u)) at 6% 0, rgba(var(--accent-rgb), 0.18), transparent 72%), var(--surface-1);
    box-shadow:
      inset 0 0 0 calc(1 * var(--u)) var(--edge),
      0 0 0 calc(3 * var(--u)) var(--frame-ring),
      0 calc(16 * var(--u)) calc(40 * var(--u)) calc(-12 * var(--u)) rgba(0, 0, 0, 0.75);
    color: var(--text);
  }
  .find {
    height: calc(32 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    margin-bottom: calc(5 * var(--u));
    padding: 0 calc(9 * var(--u));
    border-radius: 999px;
    background: var(--surface-1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--muted);
  }
  input {
    flex: 1;
    min-width: 0;
    border: 0;
    outline: none;
    background: none;
    color: var(--text);
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
  }
  input::placeholder {
    color: var(--faint);
  }
  .rows {
    max-height: calc(330 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
    overflow-y: auto;
  }
  h4 {
    flex-shrink: 0;
    margin: 0;
    padding: calc(8 * var(--u)) calc(9 * var(--u)) calc(3 * var(--u));
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    color: var(--muted);
  }
  .row {
    flex-shrink: 0;
    width: 100%;
    height: calc(32 * var(--u));
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    padding: 0 calc(9 * var(--u));
    border-radius: calc(10 * var(--u));
    background: transparent;
    font-size: calc(12 * var(--u));
    text-align: left;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .row:hover {
    background: var(--surface-3);
  }
  .row.nothing .name {
    color: var(--faint);
  }
  .picked {
    display: flex;
    color: transparent;
  }
  .row[aria-selected="true"] .picked {
    color: var(--accent);
  }
  p {
    margin: 0;
    padding: calc(14 * var(--u));
    font-size: calc(12 * var(--u));
    text-align: center;
    color: var(--muted);
  }
  @media (prefers-reduced-motion: reduce) {
    .from,
    .chev,
    .tick,
    .row {
      transition: none;
    }
  }
</style>
