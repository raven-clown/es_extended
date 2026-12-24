<script>
  import Icon from "./Icon.svelte";
  import ItemArt from "./ItemArt.svelte";
  import { app } from "../lib/store.svelte.js";
  import { dayLeft, fullOf, joined, storedText, usedText, vaultWho } from "../lib/logic.js";
  import { fade } from "../lib/motion.js";

  // The vaults of one gang and who moved what in the chosen one. office: seen by the council, which only looks
  let { view, office = false, shown = true } = $props();

  const t = $derived(app.t);
  const gang = $derived(view.gang);
  const id = $derived(view.gang.id);
  const history = $derived(app.on("vaultHistory", gang));
  const opens = $derived(!office && !app.viewOnly && app.on("vaultAnywhere", gang));

  let data = $state.raw(null);
  let wanted = $state(null);
  // The history that is there. It changes when the next one was read, so nothing is empty in between
  let pane = $state.raw(null);
  let turn = 0;
  let page = 0;

  const rows = $derived(data?.rows || []);
  const chosen = $derived(rows.some((v) => v.key === wanted) ? wanted : rows[0]?.key);
  const left = $derived(dayLeft(data?.day, t, t.date_locale));

  $effect(() => {
    app.vaultTurn;
    if (!shown) return;
    const mine = ++turn;
    app.look("vaults", id).then((answer) => {
      if (mine === turn && (answer || !data)) data = answer || { rows: [], failed: true };
    });
  });

  async function read(key, before) {
    const mine = ++page;
    const answer = await app.look("stored", id, key, before);
    if (mine !== page || (before && !answer)) return;
    const old = pane?.key === key ? pane : { rows: [], more: false };
    const next = answer || { rows: old.rows, more: old.more };
    pane = before ? { key, rows: [...old.rows, ...next.rows], more: next.more } : { key, ...joined(old, next) };
  }

  $effect(() => {
    app.vaultTurn;
    if (shown && chosen && history) read(chosen, null);
  });

  function choose(vault) {
    if (vault.key === chosen) return;
    app.sound();
    wanted = vault.key;
  }
</script>

{#snippet full(label, used, most)}
  <span class="fill">
    <span>{label}</span>
    <i class:open={!most}><b style="transform:scaleX({fullOf(used, most)})"></b></i>
    <span class="end">{usedText(used, most, t, t.date_locale)}</span>
  </span>
{/snippet}

<div class="split" class:lone={!history}>
  {#if !data}
    <div class="left later" aria-label={t.loading}><div class="scroll vaults">{#each [0, 1] as i (i)}<div class="vault"></div>{/each}</div></div>
    {#if history}<aside class="pane moved later"></aside>{/if}
  {:else}
    <div class="left" in:fade>
      <div class="scroll vaults">
        {#each rows as v, i (v.key)}
          <button type="button" class="vault" class:chosen={(history || opens) && v.key === chosen} disabled={!history && !opens} onclick={() => choose(v)}>
            <svg viewBox="0 0 64 64" aria-hidden="true">
              <rect class="case" x="4" y="6" width="56" height="50" rx="7" />
              <path class="feet" d="M12 56v4h8v-4M44 56v4h8v-4" />
              <rect class="door" x="10" y="12" width="44" height="38" rx="4" />
              <path class="hinge" d="M10 20h-2.5v6H10M10 36h-2.5v6H10" />
              {#if i % 2 === 0}
                <circle class="ring" cx="33" cy="31" r="10.5" />
                <path class="wheel" d="M33 22.5v17M24.5 31h17M27 25l12 12M39 25 27 37" />
                <circle class="hub" cx="33" cy="31" r="3.4" />
              {:else}
                <rect class="ring" x="16" y="19" width="16" height="24" rx="2.5" />
                <path class="keys" d="M20 23h8M20.5 28h.01M24 28h.01M27.5 28h.01M20.5 33h.01M24 33h.01M27.5 33h.01M20.5 38h.01M24 38h.01M27.5 38h.01" />
                <path class="bolt" d="M43 22v18" />
                <circle class="hub" cx="43" cy="31" r="3.4" />
              {/if}
            </svg>
            <span class="cut"><strong class="cut">{v.label}</strong><small class="cut">{vaultWho(app.config, gang, v, t)}</small></span>
            {@render full(t.vault_weight, v.used, v.capacity)}
            {@render full(t.vault_slots, v.slotsUsed, v.slots)}
          </button>
        {:else}
          <p class="empty">{t.vault_empty}</p>
        {/each}
      </div>
      {#if left.length > 0}
        <div class="day">
          <div class="label">{t.day_left}</div>
          <div class="facts">{#each left as row (row.what)}<div><span>{row.label}</span><span class:none={row.none}>{row.text}</span></div>{/each}</div>
        </div>
      {/if}
      {#if opens && rows.length > 0}
        <button type="button" class="btn" disabled={app.busy} onclick={() => app.act("vault_open", id, chosen)}><Icon name="safe" />{t.vault_open}</button>
      {/if}
    </div>
    {#if history && rows.length > 0}
      <aside class="pane moved">
        {#if pane}
          {#key pane.key}
            <div class="leaf scroll" in:fade out:fade>
              {#each pane.rows as row (row.id)}
                {@const line = storedText(row, t, t.date_locale)}
                <div class="line" in:fade>
                  <ItemArt item={row.item} kind={row.kind} />
                  <span class="cut"><span class="cut what">{row.label || row.item}</span><small class="cut">{line.by}</small></span>
                  <span class="cut end"><span class="cut count" class:add={line.add}>{line.count}</span><small class="cut">{line.text}</small></span>
                  <span class="muted end">{app.dates.stamp(row.at)}</span>
                </div>
              {:else}
                <p class="empty">{t.history_empty}</p>
              {/each}
              {#if pane.more}<button type="button" class="btn slim again" onclick={() => read(pane.key, pane.more)}>{t.more}</button>{/if}
            </div>
          {/key}
        {/if}
      </aside>
    {/if}
  {/if}
</div>

<style>
  .left {
    display: flex;
    flex: none;
    flex-direction: column;
    gap: 1.4rem;
    width: 42rem;
  }

  .vaults {
    display: flex;
    flex-direction: column;
    gap: 1.2rem;
  }

  .lone .left {
    flex: 1;
    width: auto;
  }

  .lone .vaults {
    flex-flow: row wrap;
    align-content: flex-start;
  }

  .day {
    padding: 1.4rem 2rem;
    border-radius: 0.9rem;
    background: rgba(0, 0, 0, 0.24);
  }

  .day,
  .left > .btn {
    flex: none;
  }

  .lone .day,
  .lone .left > .btn {
    width: 42rem;
  }

  .day .facts {
    margin: 0;
  }

  .none {
    color: var(--red-text);
  }

  .vault {
    display: grid;
    flex: none;
    grid-template-columns: 6.4rem minmax(0, 1fr);
    align-items: center;
    gap: 0.9rem 1.6rem;
    width: 42rem;
    min-height: 17rem;
    padding: 1.8rem 2rem;
    border-radius: 0.9rem;
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.07), rgba(255, 255, 255, 0.03));
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.07);
    text-align: left;
    transition: background-color var(--fast) var(--ease), box-shadow var(--slow) var(--ease);
  }

  .vault:hover:not(:disabled) {
    background-color: rgba(255, 255, 255, 0.03);
  }

  .vault.chosen {
    background-color: rgba(var(--tone), 0.18);
    box-shadow: inset 0 0 0 1px rgba(var(--tone), 0.62);
  }

  .vault svg {
    width: 6.4rem;
    height: 6.4rem;
    fill: none;
    stroke-linecap: round;
    stroke-linejoin: round;
    stroke-width: 2;
  }

  .case {
    fill: rgba(var(--tone), 0.5);
  }

  .door {
    fill: rgba(14, 17, 27, 0.55);
    stroke: rgba(255, 255, 255, 0.16);
  }

  .feet,
  .hinge {
    stroke: rgba(var(--tone), 0.9);
    stroke-width: 3;
  }

  .ring {
    fill: rgba(var(--tone), 0.28);
    stroke: rgba(255, 255, 255, 0.5);
  }

  .wheel {
    stroke: rgba(255, 255, 255, 0.5);
    transform-origin: 33px 31px;
    transition: transform var(--slow) var(--ease);
  }

  .chosen .wheel {
    transform: rotate(90deg);
  }

  .keys,
  .bolt {
    stroke: rgba(255, 255, 255, 0.6);
  }

  .bolt {
    stroke-width: 3;
    transform-origin: 43px 31px;
    transition: transform var(--slow) var(--ease);
  }

  .chosen .bolt {
    transform: rotate(90deg);
  }

  .hub {
    fill: #dfe3ec;
  }

  strong {
    display: block;
    font: 600 1.8rem var(--font-ui);
  }

  small {
    display: block;
    color: var(--muted);
    font-size: 1.4rem;
  }

  .fill {
    display: grid;
    grid-column: 1 / -1;
    grid-template-columns: 6.4rem minmax(0, 1fr) 13rem;
    align-items: center;
    gap: 1.6rem;
    color: var(--text-2);
    font-size: 1.45rem;
  }

  .fill i {
    height: 0.6rem;
    overflow: hidden;
    border-radius: 0.3rem;
    background: rgba(0, 0, 0, 0.36);
  }

  .fill .open {
    visibility: hidden;
  }

  .fill b {
    display: block;
    width: 100%;
    height: 100%;
    border-radius: 0.3rem;
    background: rgb(var(--tone));
    transform-origin: left;
    transition: transform var(--slow) var(--ease);
  }

  .moved {
    position: relative;
    flex: 1;
    width: auto;
    min-width: 0;
    padding: 0;
  }

  .leaf {
    position: absolute;
    inset: 0;
    padding: 0.8rem 2rem 1.6rem;
  }

  .line {
    display: grid;
    grid-template-columns: 4rem minmax(0, 1fr) minmax(0, 15rem) 13rem;
    align-items: center;
    gap: 1.6rem;
    min-height: 6.6rem;
  }

  .line + .line {
    border-top: 1px solid var(--line);
  }

  .what {
    display: block;
    font-weight: 500;
  }

  .count {
    display: block;
    color: var(--text-2);
  }

  .count.add {
    color: rgb(var(--ok-rgb));
  }

  .again {
    display: flex;
    margin: 1.4rem auto 0;
  }

  /* Only when the answer takes long enough to see it */
  .later {
    animation: later 0.15s 0.2s both;
  }

  @keyframes later {
    from {
      opacity: 0;
    }
  }

  @media (prefers-reduced-motion: reduce) {
    .later {
      animation-duration: 0s;
    }
  }
</style>
