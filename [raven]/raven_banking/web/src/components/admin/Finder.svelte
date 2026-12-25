<script>
  import { flip } from "svelte/animate";
  import Face from "../Face.svelte";
  import Icon from "../Icon.svelte";
  import Said from "../Said.svelte";
  import { admin, aim, choose, enter, type } from "../../lib/admin.svelte.js";
  import { t, tight } from "../../lib/bank.svelte.js";
  import { fill } from "../../lib/format.js";
  import { dissolve, glideTo } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";

  const ROW = 60;

  let field = $state();
  let list = $state();

  const at = $derived(admin.rows.findIndex((row) => row.number === admin.chosen));
  let last = 0;
  const spot = $derived.by(() => {
    if (at >= 0) last = at;
    return last;
  });
  const title = $derived(t(admin.shown ? "admin_found" : "admin_frozen"));
  const count = $derived(admin.more ? fill(t("admin_more"), admin.rows.length) : admin.rows.length);

  $effect(() => {
    field?.focus({ preventScroll: true });
  });

  $effect(() => {
    void admin.shown;
    if (list) list.scrollTop = 0;
  });

  function clear() {
    type("");
    field.focus();
  }

  function onkey(e) {
    if (e.key === "Enter") {
      e.preventDefault();
      if (!e.repeat) enter();
      return;
    }
    const by = { ArrowDown: 1, ArrowUp: -1 }[e.key];
    if (!by || !admin.rows.length) return;
    e.preventDefault();
    const next = at < 0 ? 0 : Math.max(0, Math.min(admin.rows.length - 1, at + by));
    aim(admin.rows[next].number);
    list.children[0].children[next + 1]?.scrollIntoView({ block: "nearest" });
  }
</script>

<aside class="pane">
  <label class="search">
    <Icon name="search" size={18} />
    <input type="text" maxlength="60" spellcheck="false" placeholder={t("admin_hint")} aria-label={t("admin_hint")} value={admin.text} oninput={(e) => type(e.currentTarget.value)} onkeydown={onkey} bind:this={field} />
    <button type="button" class:on={admin.text} tabindex={admin.text ? 0 : -1} onclick={clear} aria-label={t("pin_clear")}><Icon name="x" size={14} /></button>
  </label>
  <div class="head">
    <h2>{title}</h2>
    <span class="count" class:on={admin.ready && admin.rows.length}>{count}</span>
  </div>
  <div class="list" use:more bind:this={list}>
    <div class="rows" style="height:calc({admin.rows.length * ROW} * var(--u))">
      <span class="mark" class:on={at >= 0} style="transform:translateY(calc({spot * ROW} * var(--u)))"></span>
      {#each admin.rows as row (row.number)}
        <button type="button" class="row" class:closed={row.closed} aria-pressed={row.number === admin.chosen} onmousedown={(e) => e.preventDefault()} onclick={() => choose(row.number)} animate:flip={glideTo} in:dissolve out:dissolve>
          {#if row.job || row.gang}<span class="ic"><Icon name={row.gang ? "people" : "badge"} size={18} /></span>{:else}<Face name={row.person ?? row.owner} size={36} />{/if}
          <span class="what"><b>{row.person ?? row.owner}</b><em>{row.name ?? row.label}, {row.text}</em></span>
          <span class="sum">
            <b>{row.balance == null ? "-" : tight(row.balance, 1e6)}</b>
            {#if row.frozen != null}<em class="bad">{t("frozen")}</em>{:else if row.closed}<em>{t("admin_closed")}</em>{:else if row.id}<em>{fill(t("admin_id"), row.id)}</em>{/if}
          </span>
        </button>
      {/each}
    </div>
    {#if admin.ready && !admin.rows.length && !admin.error}
      <div class="none" in:dissolve out:dissolve><Icon name={admin.shown ? "search" : "check"} size={24} /><p>{t(admin.shown ? "admin_none" : "admin_frozen_none")}</p></div>
    {/if}
  </div>
  <div class="said"><Said line={admin.error ? { bad: true, text: admin.error } : admin.line} /></div>
</aside>

<style>
  .search {
    position: relative;
    flex-shrink: 0;
    display: flex;
    align-items: center;
    color: var(--muted);
  }
  .search > :global(svg) {
    position: absolute;
    left: calc(14 * var(--u));
    pointer-events: none;
  }
  input {
    width: 100%;
    height: calc(48 * var(--u));
    padding: 0 calc(42 * var(--u));
    border: 0;
    border-radius: calc(10 * var(--u));
    background: rgba(4, 6, 11, 0.5);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--text);
    font-family: var(--font-body);
    font-size: calc(14.5 * var(--u));
    text-overflow: ellipsis;
    user-select: text;
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  input::placeholder {
    color: var(--muted);
  }
  input:focus {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  .search button {
    position: absolute;
    right: calc(9 * var(--u));
    width: calc(30 * var(--u));
    height: calc(30 * var(--u));
    display: grid;
    place-items: center;
    padding: 0;
    border: 0;
    border-radius: 50%;
    background: transparent;
    color: var(--text-2);
    opacity: 0;
    pointer-events: none;
    cursor: pointer;
    transition:
      opacity var(--dur-fast) var(--ease),
      background-color var(--dur-fast) var(--ease);
  }
  .search button.on {
    opacity: 1;
    pointer-events: auto;
  }
  .search button:hover {
    background: rgba(255, 255, 255, 0.08);
  }
  .count {
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--muted);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .count.on {
    opacity: 1;
  }
  .list {
    position: relative;
    flex: 1 1 0;
    min-height: 0;
    margin: 0 calc(-6 * var(--u));
    overflow-y: auto;
  }
  .list:global([data-more="true"]) {
    -webkit-mask-image: linear-gradient(#000 calc(100% - 44 * var(--u)), transparent);
    mask-image: linear-gradient(#000 calc(100% - 44 * var(--u)), transparent);
  }
  .rows {
    position: relative;
  }
  .mark {
    position: absolute;
    left: 0;
    right: 0;
    top: 0;
    height: calc(60 * var(--u));
    border-radius: calc(10 * var(--u));
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
    opacity: 0;
    transition:
      transform var(--dur) var(--ease),
      opacity var(--dur-fast) var(--ease);
  }
  .mark.on {
    opacity: 1;
  }
  .row {
    position: relative;
    width: 100%;
    display: grid;
    grid-template-columns: calc(36 * var(--u)) minmax(0, 1fr) auto;
    align-items: center;
    gap: calc(11 * var(--u));
    height: calc(60 * var(--u));
    padding: 0 calc(10 * var(--u));
    border: 0;
    border-radius: calc(10 * var(--u));
    background: transparent;
    color: var(--text);
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .row:hover {
    background-color: rgba(255, 255, 255, 0.045);
  }
  .closed .what,
  .closed .sum b {
    opacity: 0.55;
  }
  .ic {
    width: calc(36 * var(--u));
    height: calc(36 * var(--u));
    display: grid;
    place-items: center;
    border-radius: calc(9 * var(--u));
    background: rgba(255, 255, 255, 0.08);
    color: var(--text-2);
  }
  .what {
    min-width: 0;
  }
  b,
  em {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    line-height: 1.5;
  }
  b {
    font-size: calc(14 * var(--u));
    font-weight: 500;
  }
  em {
    font-style: normal;
    font-size: calc(12 * var(--u));
    color: var(--muted);
  }
  .sum {
    text-align: right;
  }
  .sum b {
    font-family: var(--font-head);
    font-weight: 600;
  }
  .bad {
    color: #ff9c9c;
  }
  .none {
    position: absolute;
    inset: 0;
    display: grid;
    align-content: center;
    justify-items: center;
    gap: calc(10 * var(--u));
    color: var(--muted);
  }
  p {
    margin: 0;
    font-size: calc(13.5 * var(--u));
  }
  .said {
    flex-shrink: 0;
    height: calc(39 * var(--u));
    overflow: hidden;
  }
  @media (prefers-reduced-motion: reduce) {
    .mark,
    .count,
    .search button {
      transition: none;
    }
  }
</style>
