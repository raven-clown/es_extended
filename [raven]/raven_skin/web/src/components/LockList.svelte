<script>
  import Find from "./Find.svelte";
  import Icon from "./Icon.svelte";
  import Sure from "./Sure.svelte";
  import Tabs from "./Tabs.svelte";
  import { more } from "../lib/scroll.js";
  import { findLocks, spans, windowOf } from "../lib/rules.js";
  import { go, nameOf, partName, pick, say, sexNow, t, ui, value } from "../lib/ui.svelte.js";

  let { edit, unlock, note } = $props();

  let text = $state("");
  let who = $state("all");
  let box = $state();
  let high = $state(0);
  let top = $state(0);
  let u = $state(1);

  const all = $derived([...ui.staff.locks, ...ui.staff.fixed]);
  const list = $derived(findLocks(all, { text, sex: who === "all" ? null : who === "men" ? 0 : 1, label: partName }));
  const row = $derived(66 * u);
  const seen = $derived(windowOf({ top, height: high, rowHeight: row || 1, rows: list.length }));

  let probe = $state(0);
  $effect(() => {
    if (probe) u = probe / 100;
  });
  $effect(() => {
    void text;
    void who;
    if (box) box.scrollTop = 0;
  });

  function look(lock) {
    const part = ui.parts.find((one) => one.name === lock.part);
    if (!part) return;
    go(lock.part);
    pick({ ...(lock.sex == null || sexNow() === lock.sex ? {} : { sex: lock.sex }), [part.piece]: lock.pieces[0], ...(part.colour ? { [part.colour]: lock.colours?.[0] ?? 0 } : {}) });
  }
  function on(lock) {
    const part = ui.parts.find((one) => one.name === lock.part);
    return part && (lock.sex == null || sexNow() === lock.sex) && lock.pieces.includes(value(part.piece)) && (!lock.colours || lock.colours.includes(value(part.colour)));
  }
  const day = (at) => (at ? new Date(at * 1000).toLocaleDateString("en-GB", { day: "numeric", month: "numeric", year: "2-digit" }) : "");
</script>

<div class="locks well">
  <i class="probe" bind:clientWidth={probe}></i>
  <Find bind:value={text} label={t("search_locks")} />
  <Tabs items={[{ name: "all", label: t("everything") }, { name: "men", label: t("men"), icon: "man" }, { name: "women", label: t("women"), icon: "woman" }]} value={who} onchange={(name) => (who = name)} />
  <div class="list fade" bind:this={box} bind:clientHeight={high} onscroll={() => (top = box.scrollTop)} use:more>
    {#if list.length === 0}
      <div class="empty"><Icon name="open" size={50} /><b>{all.length ? t("nothing_found") : t("no_locks")}</b><span>{all.length ? "" : t("no_locks_hint")}</span></div>
    {/if}
    <div style="height:{list.length * row}px;position:relative">
      {#each list.slice(seen.first, seen.last) as lock, i (lock.id)}
        <article class:on={on(lock)} style="transform:translateY({(seen.first + i) * row}px)">
          <button type="button" class="look" onclick={() => look(lock)} title={t("look")}>
            <span class="icon"><Icon name={lock.part} size={22} /></span>
            <span class="text">
              <b class="cut">{partName(lock.part)} {spans(lock.pieces)}{#if lock.colours}, {t("colour")} {spans(lock.colours)}{/if}{#if lock.pieces.length === 1 && lock.sex === sexNow() && nameOf(lock.part, lock.pieces[0])} {nameOf(lock.part, lock.pieces[0])}{/if}</b>
              <small class="cut" title={lock.at ? `${say("lock_by", lock.by ?? "")} ${day(lock.at)}` : lock.why}>{lock.why}</small>
            </span>
            <span class="who">{#if lock.sex !== 1}<Icon name="man" size={19} />{/if}{#if lock.sex !== 0}<Icon name="woman" size={19} />{/if}</span>
          </button>
          {#if typeof lock.id === "string"}<span class="fixed">{t("from_config")}</span>{:else}<button type="button" class="act" disabled={!ui.staff.rights.lock || ui.busy !== ""} onclick={() => edit({ sex: lock.sex, part: lock.part, piece: lock.pieces[0], colour: lock.colours?.[0] ?? null, who: lock.who ?? [], id: lock.id })} aria-label={t("who")} title={t("who")}><Icon name="pen" /></button>
          <Sure icon="open" label="" ask={t("unlock")} disabled={!ui.staff.rights.unlock || ui.busy !== ""} onclick={() => unlock(lock)} />{/if}
        </article>
      {/each}
    </div>
  </div>
  <p class="cut" class:bad={!note.ok} role="status">{note.text}</p>
</div>

<style>
  .locks {
    display: grid;
    grid-template: auto auto minmax(0, 1fr) auto / minmax(0, 1fr);
    gap: calc(10 * var(--u));
    height: 100%;
    padding: calc(16 * var(--u));
  }
  .probe {
    position: absolute;
    width: calc(100 * var(--u));
    visibility: hidden;
  }
  p {
    height: calc(20 * var(--u));
    margin: 0;
    font-size: calc(14 * var(--u));
    line-height: calc(20 * var(--u));
    color: var(--ok);
  }
  .bad {
    color: #ff9c9c;
  }
  .list {
    position: relative;
    overflow-y: auto;
  }
  article {
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(44 * var(--u)) calc(44 * var(--u));
    align-items: center;
    gap: calc(4 * var(--u));
    height: calc(60 * var(--u));
    padding-right: calc(8 * var(--u));
    border-radius: calc(16 * var(--u));
    background: var(--glass-card);
    transition: box-shadow var(--dur-fast) var(--ease);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  article:hover {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.26);
  }
  article.on {
    background: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .look {
    display: grid;
    grid-template-columns: calc(40 * var(--u)) minmax(0, 1fr) auto;
    align-items: center;
    gap: calc(12 * var(--u));
    height: 100%;
    padding: 0 calc(8 * var(--u)) 0 calc(10 * var(--u));
    border: 0;
    background: none;
    color: var(--text);
    text-align: left;
    cursor: pointer;
  }
  .icon {
    display: grid;
    place-items: center;
    height: calc(40 * var(--u));
    border-radius: 50%;
    background: radial-gradient(circle at 50% 0, #1b202c, #05070c 75%);
    color: var(--text-2);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(255, 255, 255, 0.2);
    width: calc(40 * var(--u));
  }
  .on .icon {
    color: var(--lit);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .text {
    display: grid;
    min-width: 0;
  }
  .text b {
    font-size: calc(15.5 * var(--u));
    font-weight: 500;
  }
  .text small {
    font-size: calc(14 * var(--u));
    color: #ffd694;
  }
  .who {
    display: flex;
    color: var(--muted);
  }
  .fixed {
    grid-column: 2 / -1;
    font-size: calc(14 * var(--u));
    text-align: center;
    color: var(--muted);
  }
  article :global(.act) {
    height: calc(42 * var(--u));
    padding: 0;
    background: none;
    box-shadow: none;
  }
  article :global(.act:hover:not(:disabled)) {
    background-color: var(--control-on);
  }
  article :global(.act.sure) {
    background-color: rgba(var(--red-rgb), 0.2);
  }
  .empty {
    position: absolute;
    inset: 0;
    display: grid;
    align-content: center;
    justify-items: center;
    gap: calc(6 * var(--u));
    font-size: calc(14.5 * var(--u));
    color: var(--muted);
  }
  .empty b {
    font-size: calc(16 * var(--u));
    font-weight: 600;
    color: var(--text-2);
  }
  .empty :global(svg) {
    margin-bottom: calc(8 * var(--u));
    stroke-width: 1.2;
  }
</style>
