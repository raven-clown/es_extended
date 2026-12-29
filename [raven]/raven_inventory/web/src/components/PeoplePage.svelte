<script>
  import { onMount } from "svelte";
  import { ui } from "../lib/state.svelte.js";
  import { fetchNui } from "../lib/nui.js";
  import { RIGHTS, mayChange, mayRemove } from "../lib/vaults.js";
  import { fadeBlur, shuffle, tileIn } from "../lib/motion.js";
  import { tooltip } from "../lib/tip.svelte.js";
  import Icon from "./Icon.svelte";
  import SureButton from "./SureButton.svelte";

  let { box, onask } = $props();

  let adding = $state(false);
  let near = $state(null);
  let asked = 0;

  const t = $derived(ui.config.locale);
  const info = $derived(box.info);
  const people = $derived(box.people);
  const rows = $derived(people?.rows || []);
  const manages = $derived(!!info.rights?.manage);
  const full = $derived(!!info.share?.most && rows.length >= info.share.most);
  const shown = $derived(RIGHTS.filter((r) => info.share?.offer & r.bit));

  async function look() {
    const ticket = ++asked;
    near = null;
    const res = await fetchNui("nearby", { range: info.share.range });
    if (ticket === asked) near = Array.isArray(res) ? res : [];
  }

  function toggleAdding() {
    adding = !adding;
    if (adding) look();
  }

  function letIn(p) {
    onask("share", { target: p.id });
    adding = false;
  }

  function flip(member, bit) {
    onask("rights", { member: member.n, right: bit, on: !(member.rights & bit) });
  }

  onMount(() => onask("people"));
</script>

<div class="page">
  <div class="scroll">
    {#if !people}
      <div class="bones">{#each [1, 2, 3, 4] as i (i)}<div class="bone" style="animation-delay:{i * 80}ms"></div>{/each}</div>
    {:else}
      <div class="person">
        <span class="face own"><Icon name="key" size={15} /></span>
        <span class="name"><b>{people.owner || t.someone}</b><span>{info.mine ? t.you : t.people_owner}</span></span>
        <span class="side">{t.people_owner}</span>
      </div>
      {#each rows as m (m.n)}
        <div class="person" animate:shuffle in:tileIn>
          <span class="face"><Icon name="user" size={15} /></span>
          <span class="name"><b>{m.name}</b>{#if m.me}<span>{t.you}</span>{/if}</span>
          <span class="rights">
            {#each shown as r (r.bit)}
              <button
                type="button"
                class="right"
                class:on={m.rights & r.bit}
                disabled={!mayChange(info, m, r.bit)}
                aria-pressed={!!(m.rights & r.bit)}
                aria-label={t[`right_${r.name}`]}
                use:tooltip={{ title: t[`right_${r.name}`] }}
                onclick={() => flip(m, r.bit)}
              ><Icon name={r.icon} size={14} /></button>
            {/each}
          </span>
          {#if mayRemove(info, m)}
            <span class="out"><SureButton label={t.people_remove} onsure={() => onask("remove", { member: m.n })} /></span>
          {/if}
        </div>
      {/each}
      {#if !rows.length}
        <div class="none" in:fadeBlur>{t.people_none}</div>
      {/if}
    {/if}
  </div>

  {#if manages}
    <div class="add t-acc" data-open={adding ? "true" : "false"}>
      <div class="t-acc-panel">
        <div class="t-acc-panel-inner">
          <div class="near">
            {#if near === null}
              <span class="chip wait"></span><span class="chip wait"></span>
            {:else}
              {#each near as p (p.id)}
                <button type="button" class="chip" in:fadeBlur onclick={() => letIn(p)}><b>#{p.id}</b>{p.dist} m</button>
              {:else}
                <span class="nobody">{t.nearby_none}</span>
              {/each}
            {/if}
          </div>
        </div>
      </div>
      <div class="foot">
        <button type="button" class="act" class:go={!adding} disabled={full} onclick={toggleAdding}>
          <Icon name={adding ? "x" : "plus"} size={14} />{adding ? t.cancel : t.people_add}
        </button>
        {#if info.share.most}<span class="count" class:full>{rows.length} / {info.share.most}</span>{/if}
      </div>
    </div>
  {/if}
</div>

<style>
  .page {
    height: 100%;
    display: flex;
    flex-direction: column;
    gap: calc(10 * var(--u));
  }
  .scroll {
    flex: 1;
    min-height: 0;
    overflow-y: auto;
  }
  .person {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    min-height: calc(52 * var(--u));
    margin-bottom: calc(4 * var(--u));
    padding: calc(8 * var(--u)) calc(10 * var(--u));
    border-radius: calc(12 * var(--u));
    background: var(--row);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07);
  }
  .face {
    width: calc(32 * var(--u));
    height: calc(32 * var(--u));
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: 50%;
    background: var(--surface-3);
    color: var(--text-2);
  }
  .face.own {
    background: var(--accent-soft);
    color: var(--accent);
  }
  .name {
    flex: 1;
    min-width: 0;
    display: flex;
    flex-direction: column;
    font-family: var(--font-body);
    font-size: calc(10.5 * var(--u));
    color: var(--muted);
  }
  .name b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .side {
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    color: var(--accent);
  }
  .rights {
    display: flex;
    gap: calc(4 * var(--u));
  }
  .right {
    width: calc(30 * var(--u));
    height: calc(30 * var(--u));
    display: flex;
    align-items: center;
    justify-content: center;
    border: 0;
    border-radius: 999px;
    background: var(--surface-2);
    color: var(--faint);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .right:hover:not(:disabled) {
    background: var(--surface-3);
    color: var(--text);
  }
  .right.on,
  .right.on:hover:not(:disabled) {
    background: var(--accent-soft);
    color: var(--accent);
  }
  .right:disabled {
    cursor: default;
  }
  .out :global(.act) {
    height: calc(30 * var(--u));
    padding: 0 calc(9 * var(--u));
    font-size: calc(11 * var(--u));
  }
  .none {
    padding: calc(24 * var(--u)) 0;
    text-align: center;
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
    color: var(--muted);
  }
  .near {
    display: flex;
    flex-wrap: wrap;
    align-items: center;
    gap: calc(6 * var(--u));
    min-height: calc(34 * var(--u));
    padding-bottom: calc(10 * var(--u));
  }
  .chip {
    min-width: calc(78 * var(--u));
    height: calc(34 * var(--u));
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: calc(7 * var(--u));
    border: 0;
    border-radius: calc(12 * var(--u));
    background: var(--surface-2);
    color: var(--muted);
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .chip b {
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .chip:hover {
    background: var(--accent-soft);
  }
  .chip.wait {
    animation: t-skel-pulse 1200ms ease-in-out infinite;
  }
  .nobody {
    font-family: var(--font-body);
    font-size: calc(11.5 * var(--u));
    color: var(--muted);
  }
  .foot {
    display: flex;
    align-items: center;
    justify-content: space-between;
  }
  .count {
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 600;
    color: var(--muted);
  }
  .count.full {
    color: var(--warn);
  }
  @media (prefers-reduced-motion: reduce) {
    .chip.wait {
      animation: none;
    }
  }
</style>
