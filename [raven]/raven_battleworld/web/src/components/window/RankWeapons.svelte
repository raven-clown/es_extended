<script>
  import { flip } from "svelte/animate";
  import Arm from "../Arm.svelte";
  import Badge from "../Badge.svelte";
  import Empty from "./Empty.svelte";
  import Icon from "../Icon.svelte";
  import Segmented from "../Segmented.svelte";
  import { book, nameOf, pickUsers, pickWeapon, rank } from "../../lib/books.svelte.js";
  import { app } from "../../lib/store.svelte.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";
  import { SCOPE, nobody, part, per } from "../../lib/stats.js";
  import { num } from "../../lib/text.js";

  let { L, onperson } = $props();

  const rows = $derived((book.weapons?.rows ?? []).map(([code, kills, people], i) => ({ code, kills, people, place: i + 1 })));
  const list = $derived(book.least ? [...rows].reverse() : rows);
  const users = $derived((book.weaponOf?.rows ?? []).map((row, i) => ({ ...row, place: i + 1, side: book.weaponOf.gangs[row.gang] ?? nobody(L) })));
  const most = $derived(Math.max(1, ...users.map((row) => row.kills)));
  // The name changes together with its people
  const shown = $derived(book.weaponOf?.weapon ?? book.weapon ?? 0);
  const opens = $derived(Boolean(app.config.features.stats));
  const moves = { duration: reduced() ? 0 : 250, easing: glideOut };
</script>

{#if rows.length > 0}
  <div class="weapons" in:dissolve={{ duration: 200 }}>
    <div class="side">
      <div class="arm heads"><span></span><span></span><span class="left">{L.col_weapon}</span><button type="button" aria-label={book.least ? L.least_first : L.most_first} title={book.least ? L.least_first : L.most_first} onclick={() => (book.least = !book.least)}>{L.table_kills}<span class:turned={book.least}><Icon name="more" size={13} width={2.2} /></span></button><span>{L.col_share}</span><span>{L.col_users}</span></div>
      <div class="scroll" use:more>
        {#each list as row (row.code)}
          <button type="button" class="arm" class:on={row.code === book.weapon} animate:flip={moves} in:dissolve={{ duration: 200 }} onclick={() => pickWeapon(row.code)}>
            <i>{row.place}</i><Arm code={row.code} width={64} height={28} /><b class="left">{nameOf(row.code)}</b><strong>{num(row.kills)}</strong><span>{part(row.kills, book.weapons.kills)}%</span><span class="quiet">{num(row.people)}</span>
          </button>
        {/each}
      </div>
    </div>
    <div class="detail">
      {#key shown}
        <div class="title" in:dissolve={{ duration: 250 }}><Arm code={shown} width={118} height={52} /><div><h3>{nameOf(shown)}</h3><p>{L.most_with}</p></div></div>
      {/key}
      {#if book.mine.length > 0}<div class="tabs"><Segmented items={[{ name: SCOPE.all, label: L.scope_everybody }, { name: SCOPE.gang, label: L.scope_gang }]} value={book.users} onchange={pickUsers} /></div>{/if}
      <div class="user heads"><span></span><span></span><span class="left">{L.table_name}</span><span></span><span>{L.table_kills}</span><span>{L.col_own}</span><span>{L.col_per}</span><span>{L.col_by}</span></div>
      <div class="people">
        {#if users.length > 0}
          <div class="scroll" use:more in:dissolve={{ duration: 200 }}>
            {#each users as row (row.number)}
              <button type="button" class="user" class:me={row.number === book.me} disabled={!opens || (!book.others && row.number !== book.me)} animate:flip={moves} in:dissolve={{ duration: 200 }} onclick={() => onperson({ number: row.number, name: row.name, gang: book.weaponOf.gangs[row.gang] })}>
                <i>{row.place}</i><Badge side={row.side} size={40} /><span class="left name"><b>{row.name}</b><small>{row.side.name}</small></span><span class="line"><u style="transform:translateX({(row.kills / most - 1) * 100}%)"></u></span><strong>{num(row.kills)}</strong><span>{part(row.kills, row.all)}%</span><span>{per(row.kills, row.rounds)}</span><span class="quiet">{num(row.deaths)}</span>
              </button>
            {/each}
          </div>
        {:else}
          <Empty waits={!book.weaponOf && !book.failed.weapon} failed={book.failed.weapon} height={72} rows={7} text={L.no_users} {L} onagain={() => pickWeapon(book.weapon)} />
        {/if}
      </div>
    </div>
  </div>
{:else}
  <Empty waits={!book.weapons && !book.failed.weapons} failed={book.failed.weapons} height={72} text={L.no_ranking} hint={L.no_ranking_hint} {L} onagain={() => rank()} />
{/if}

<style>
  .weapons {
    display: grid;
    grid-template-columns: calc(600 * var(--u)) minmax(0, 1fr);
    gap: calc(28 * var(--u));
    height: 100%;
  }
  .side,
  .detail {
    display: flex;
    flex-direction: column;
    min-width: 0;
    min-height: 0;
  }
  .detail {
    position: relative;
    padding-left: calc(28 * var(--u));
    border-left: 1px solid var(--line-strong);
  }
  .scroll {
    flex: 1;
    min-height: 0;
    height: 100%;
    overflow-y: auto;
  }
  .people {
    position: relative;
    flex: 1;
    min-height: 0;
  }
  .arm,
  .user {
    display: grid;
    align-items: center;
    width: 100%;
    height: calc(66 * var(--u));
    border: 0;
    background: rgba(255, 255, 255, 0.03);
    color: var(--text);
    font: 400 calc(16.5 * var(--u)) / 1.5 var(--font-body);
    text-align: right;
    transition: background-color var(--dur-fast) var(--ease);
    border-radius: calc(14 * var(--u));
    margin-bottom: calc(6 * var(--u));
  }
  .arm {
    grid-template-columns: calc(28 * var(--u)) calc(64 * var(--u)) minmax(0, 1fr) calc(84 * var(--u)) calc(74 * var(--u)) calc(80 * var(--u));
    gap: calc(12 * var(--u));
    padding: 0 calc(18 * var(--u));
  }
  .user {
    grid-template-columns: calc(22 * var(--u)) calc(40 * var(--u)) minmax(0, 1fr) calc(130 * var(--u)) calc(60 * var(--u)) calc(82 * var(--u)) calc(82 * var(--u)) calc(82 * var(--u));
    gap: calc(12 * var(--u));
    padding: 0 calc(14 * var(--u));
  }
  button.arm,
  button.user:not(:disabled) {
    cursor: pointer;
  }
  button.arm:hover,
  button.user:hover:not(:disabled) {
    background-color: rgba(255, 255, 255, 0.07);
  }
  .arm.on {
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.5), rgba(var(--accent-rgb), 0.2) 60%, rgba(5, 12, 20, 0.6));
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .user.me {
    background: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .heads {
    flex: none;
    height: calc(38 * var(--u));
    border: 0;
    font-size: calc(14.5 * var(--u));
    color: var(--text-2);
    background: none;
  }
  .heads span {
    white-space: nowrap;
  }
  .heads button {
    display: flex;
    align-items: center;
    justify-content: flex-end;
    gap: calc(5 * var(--u));
    height: 100%;
    padding: 0;
    border: 0;
    border-radius: calc(5 * var(--u));
    background: transparent;
    color: var(--text);
    font: inherit;
    cursor: pointer;
  }
  .heads button span {
    transition: transform 250ms var(--ease);
  }
  .turned {
    transform: rotate(180deg);
  }
  .left {
    text-align: left;
  }
  i {
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
    text-align: left;
    color: var(--muted);
  }
  b,
  small {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  b {
    font: 600 calc(17.5 * var(--u)) / 1.45 var(--font-head);
  }
  small {
    font: 400 calc(14.5 * var(--u)) / 1.45 var(--font-body);
    color: var(--muted);
  }
  .name {
    min-width: 0;
  }
  strong {
    font: 600 calc(20.5 * var(--u)) / 1.4 var(--font-head);
  }
  .quiet {
    color: var(--text-2);
  }
  .line {
    height: calc(8 * var(--u));
    overflow: hidden;
    border-radius: 999px;
  }
  u {
    display: block;
    height: 100%;
    border-radius: inherit;
    background: var(--accent);
    transition: transform 250ms var(--ease);
  }
  .title {
    flex: none;
    display: flex;
    align-items: center;
    gap: calc(20 * var(--u));
    height: calc(62 * var(--u));
    padding-right: calc(260 * var(--u));
  }
  .title div {
    min-width: 0;
  }
  h3 {
    margin: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(25 * var(--u)) / 1.35 var(--font-head);
  }
  p {
    margin: 0;
    font: 400 calc(15.5 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  .tabs {
    position: absolute;
    top: calc(10 * var(--u));
    right: 0;
  }
</style>
