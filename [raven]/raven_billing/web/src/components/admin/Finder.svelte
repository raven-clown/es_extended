<script>
  import { flip } from "svelte/animate";
  import Empty from "../Empty.svelte";
  import Face from "../Face.svelte";
  import Icon from "../Icon.svelte";
  import { admin, aim, choose, enter, type } from "../../lib/admin.svelte.js";
  import { fill } from "../../lib/format.js";
  import { dissolve, glideTo } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";
  import { money, t } from "../../lib/ui.svelte.js";

  const ROW = 60;

  let field = $state();
  let list = $state();

  const at = $derived(admin.rows.findIndex((row) => row.identifier === admin.chosen));
  let last = 0;
  // The mark fades out where it was
  const spot = $derived.by(() => {
    if (at >= 0) last = at;
    return last;
  });
  const none = $derived(admin.rows.length ? null : admin.ready ? "none" : "start");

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
    aim(admin.rows[next].identifier);
    list.querySelectorAll(".row")[next]?.scrollIntoView({ block: "nearest" });
  }
</script>

<aside class="pane">
  <label class="search">
    <Icon name="search" size={18} />
    <input type="text" maxlength="64" spellcheck="false" placeholder={t("staff_hint")} aria-label={t("staff_hint")} value={admin.text} oninput={(e) => type(e.currentTarget.value)} onkeydown={onkey} bind:this={field} />
    <button type="button" class:on={admin.text} tabindex={admin.text ? 0 : -1} onclick={clear} aria-label={t("clear_text")}><Icon name="x" size={14} /></button>
  </label>
  <div class="head">
    <h2>{t("staff_found")}</h2>
    <span class:on={admin.rows.length}>{admin.more ? fill(t("staff_more"), admin.rows.length) : admin.rows.length || ""}</span>
  </div>
  <div class="list fade" use:more bind:this={list}>
    <div class="rows" style="height:calc({admin.rows.length * ROW} * var(--u))">
      <span class="mark" class:on={at >= 0} style="transform:translateY(calc({spot * ROW} * var(--u)))"></span>
      {#each admin.rows as row (row.identifier)}
        <button type="button" class="row" aria-pressed={row.identifier === admin.chosen} onmousedown={(e) => e.preventDefault()} onclick={() => choose(row.identifier)} animate:flip={glideTo} in:dissolve out:dissolve={{ duration: 90 }}>
          <Face name={row.name || row.identifier} size={36} />
          <span class="what"><b class="cut">{row.name || row.identifier}</b><em class="cut">{row.bill ? fill(t("no"), row.bill) : row.id ? fill(t("staff_id"), row.id) : t("away")}</em></span>
          {#if row.count > 0}<span class="sum"><b>{money(row.owed)}</b><em>{row.count === 1 ? t("owes_one") : fill(t("owes"), row.count)}</em></span>{/if}
        </button>
      {/each}
    </div>
    {#key none}
      {#if none}
        <div class="none" in:dissolve={{ delay: 70 }} out:dissolve={{ duration: 90 }}>
          {#if none === "start"}<Empty icon="search" title={t("staff_start")} hint={t("staff_start_hint")} />{:else}<Empty icon="search" title={t("staff_none")} hint={t("staff_start_hint")} />{/if}
        </div>
      {/if}
    {/key}
  </div>
  <p class="error" class:on={admin.error} role="alert">{admin.error ?? ""}</p>
</aside>

<style>
  aside {
    position: relative;
    display: flex;
    flex-direction: column;
    padding: calc(14 * var(--u)) calc(14 * var(--u)) 0;
    overflow: hidden;
  }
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
    height: calc(46 * var(--u));
    padding: 0 calc(44 * var(--u));
    border: 0;
    border-radius: 999px;
    background: rgba(4, 6, 11, 0.6);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.14);
    color: var(--text);
    font-family: var(--font-body);
    font-size: calc(14 * var(--u));
    text-overflow: ellipsis;
    caret-color: var(--accent);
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
    right: calc(8 * var(--u));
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
    background-color: rgba(255, 255, 255, 0.08);
  }
  .head {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(46 * var(--u));
    padding: 0 calc(4 * var(--u));
  }
  h2 {
    margin: 0;
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
  }
  .head span {
    font-size: calc(13 * var(--u));
    color: var(--muted);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .head span.on {
    opacity: 1;
  }
  .list {
    position: relative;
    flex: 1 1 0;
    min-height: 0;
    margin: 0 calc(-6 * var(--u));
    padding-bottom: calc(8 * var(--u));
    overflow-y: auto;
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
    border-radius: calc(14 * var(--u));
    background: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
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
    display: flex;
    align-items: center;
    gap: calc(11 * var(--u));
    height: calc(60 * var(--u));
    padding: 0 calc(10 * var(--u));
    border: 0;
    border-radius: calc(14 * var(--u));
    background: transparent;
    color: var(--text);
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .row:hover {
    background-color: rgba(255, 255, 255, 0.045);
  }
  .what {
    flex: 1 1 0;
    min-width: 0;
  }
  b,
  em {
    display: block;
    line-height: 1.5;
  }
  b {
    font-size: calc(14 * var(--u));
    font-weight: 500;
  }
  em {
    font-style: normal;
    font-size: calc(12.5 * var(--u));
    color: var(--muted);
  }
  .sum {
    flex-shrink: 0;
    text-align: right;
  }
  .sum b {
    font-family: var(--font-head);
    font-weight: 600;
  }
  .none {
    position: absolute;
    inset: 0 0 calc(40 * var(--u));
  }
  .error {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    display: flex;
    align-items: center;
    min-height: calc(48 * var(--u));
    margin: 0;
    padding: calc(8 * var(--u)) calc(18 * var(--u));
    background: #070a10;
    pointer-events: none;
    font-size: calc(13 * var(--u));
    line-height: 1.35;
    color: #ff9c9c;
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  .error.on {
    opacity: 1;
  }
  @media (prefers-reduced-motion: reduce) {
    .mark,
    .head span,
    .error,
    .search button {
      transition: none;
    }
  }
</style>
