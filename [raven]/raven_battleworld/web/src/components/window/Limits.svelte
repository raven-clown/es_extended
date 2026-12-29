<script>
  import Arm from "../Arm.svelte";
  import Icon from "../Icon.svelte";
  import Stepper from "./Stepper.svelte";
  import Switch from "../Switch.svelte";
  import { ask, desk } from "../../lib/desk.svelte.js";
  import { app } from "../../lib/store.svelte.js";
  import { fetchNui } from "../../lib/nui.js";
  import { NO_LIMIT, locks, turn } from "../../lib/rooms.js";
  import { more } from "../../lib/scroll.js";
  import { fill } from "../../lib/text.js";

  let { L } = $props();

  // A leader who challenges stays within the limits of the config
  const most = (weapon) => (desk.challenge && weapon.most !== NO_LIMIT ? weapon.most : 30);
  const top = (weapon) => (desk.challenge ? weapon.most : NO_LIMIT);
  const draft = $derived(desk.draft);
  const sets = $derived(app.config.features.lock?.sets);
  const rows = $derived(locks(app.config.weapons, draft.weapons));
  let name = $state("");
  // What a weapon had before it was turned off
  const before = {};

  function change(code, value) {
    draft.limits[code - 1] = value;
  }

  function allow(code, on) {
    if (!on) before[code] = draft.limits[code - 1];
    change(code, on ? before[code] || top(app.config.weapons[code - 1]) : 0);
  }

  function save() {
    if (!name.trim()) return;
    fetchNui("save", { name: name.trim(), limits: $state.snapshot(draft.limits) });
    name = "";
  }

  const said = (line) => (line.count > 0 ? fill(L.lock_nth, line.label, line.count) : fill(L.lock_banned, line.label));
  const at = (seconds) => new Date(seconds * 1000).toLocaleTimeString("en-GB", { hour: "2-digit", minute: "2-digit" });
</script>

<div class="limits">
  <div class="list" use:more>
    {#each rows as { weapon, code } (code)}
      {@const limit = draft.limits[code - 1]}
      <div class="row" class:off={limit === 0}>
        <Arm {code} width={84} height={34} />
        <b>{weapon.label}</b>
        {#if limit === 0}<em>{L.banned}</em>{:else}<Stepper width={92} text={limit === NO_LIMIT ? L.no_limit : String(limit)} label={weapon.label} less={limit !== 1} more={limit !== top(weapon)} onless={() => change(code, turn(limit, -1, most(weapon)))} onmore={() => change(code, turn(limit, 1, most(weapon)))} />{/if}
        <Switch on={limit !== 0} disabled={top(weapon) === 0} label={weapon.label} onchange={(on) => allow(code, on)} />
      </div>
    {/each}
  </div>

  <div class="side">
    <h3>{L.too_many}</h3>
    <p>{L.lock_put}</p>
    <div class="option"><span>{L.lock_tell}</span><Switch on={draft.tell} label={L.lock_tell} onchange={(on) => (draft.tell = on)} /></div>
    <div class="option"><span>{L.lock_free}</span><Switch on={draft.free} label={L.lock_free} onchange={(on) => (draft.free = on)} /></div>
    {#if sets && desk.council}
      <h3>{L.sets}</h3>
      <div class="save"><input class="field" bind:value={name} placeholder={L.set_name} maxlength="40" onkeydown={(e) => e.key === "Enter" && save()} /><button type="button" class="act" disabled={!name.trim()} onclick={save}>{L.set_save}</button></div>
      <div class="sets" use:more>
        {#each desk.sets as set (set.id)}
          <div class="set"><button type="button" onclick={() => (draft.limits = [...set.limits])}>{set.name}</button><button type="button" class="drop" aria-label="{L.set_drop} {set.name}" onclick={() => ask("dropset", set.id)}><Icon name="trash" size={17} /></button></div>
        {:else}<p>{desk.log ? L.sets_none : " "}</p>{/each}
      </div>
    {/if}
    {#if desk.council}
    <h3>{L.lock_log}</h3>
    <div class="log" use:more>
      {#each desk.log ?? [] as line, i (i)}
        <div class="line"><div><b>{line.name}</b><small>{said(line)}</small></div><small>{fill(L.lock_round, line.round, at(line.at))}</small></div>
      {:else}<p>{desk.log ? L.lock_log_none : " "}</p>{/each}
    </div>
    {/if}
  </div>
</div>

<style>
  .limits {
    position: absolute;
    inset: calc(16 * var(--u)) calc(26 * var(--u)) calc(20 * var(--u));
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(440 * var(--u));
    gap: calc(28 * var(--u));
  }
  .list,
  .sets,
  .log {
    min-height: 0;
    overflow-y: auto;
  }
  .row {
    display: grid;
    grid-template-columns: calc(96 * var(--u)) minmax(0, 1fr) auto auto;
    align-items: center;
    gap: calc(22 * var(--u));
    height: calc(66 * var(--u));
    margin-bottom: calc(6 * var(--u));
    padding: 0 calc(18 * var(--u));
    border-radius: calc(15 * var(--u));
    background: var(--glass-card);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .row b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(17 * var(--u)) / 1.5 var(--font-head);
    transition: opacity 250ms var(--ease);
  }
  .off b,
  .off :global(.arm) {
    opacity: 0.42;
  }
  em {
    width: calc(152 * var(--u));
    text-align: center;
    font: 400 calc(15.5 * var(--u)) / calc(30 * var(--u)) var(--font-body);
    color: var(--muted);
  }
  .side {
    display: flex;
    flex-direction: column;
    min-height: 0;
    padding-left: calc(28 * var(--u));
    border-left: 1px solid var(--line);
  }
  h3 {
    flex: none;
    margin: calc(20 * var(--u)) 0 calc(6 * var(--u));
    font: 600 calc(16.5 * var(--u)) / 1.5 var(--font-head);
  }
  h3:first-child {
    margin-top: calc(6 * var(--u));
  }
  p {
    margin: 0 0 calc(6 * var(--u));
    font-size: calc(15 * var(--u));
    line-height: 1.5;
    color: var(--muted);
  }
  .option {
    flex: none;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(14 * var(--u));
    height: calc(48 * var(--u));
    border-top: 1px solid var(--line);
    font-size: calc(15.5 * var(--u));
  }
  .save {
    flex: none;
    display: flex;
    gap: calc(8 * var(--u));
    margin-bottom: calc(6 * var(--u));
  }
  .sets {
    flex: none;
    height: calc(132 * var(--u));
  }
  .set {
    display: flex;
    align-items: center;
    height: calc(42 * var(--u));
  }
  .set button {
    height: calc(38 * var(--u));
    padding: 0 calc(12 * var(--u));
    border: 0;
    border-radius: 999px;
    background: transparent;
    color: var(--text);
    font: 600 calc(15.5 * var(--u)) / 1.5 var(--font-head);
    text-align: left;
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease), color var(--dur-fast) var(--ease);
  }
  .set button:first-child {
    flex: 1;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .set button:hover {
    background-color: rgba(255, 255, 255, 0.07);
  }
  .set .drop {
    color: var(--muted);
  }
  .set .drop:hover {
    color: #ff9c9c;
  }
  .log {
    flex: 1;
  }
  .line {
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(58 * var(--u));
    padding: 0;
    border-top: 1px solid var(--line);
    border-radius: 0;
    background: none;
    box-shadow: none;
  }
  .line:hover {
    background-color: transparent;
  }
  .line div {
    min-width: 0;
  }
  .line b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(15.5 * var(--u)) / 1.45 var(--font-head);
  }
  .line small {
    flex: none;
    font-size: calc(14 * var(--u));
    color: var(--muted);
  }
</style>
