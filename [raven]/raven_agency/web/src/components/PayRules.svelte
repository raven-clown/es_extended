<script>
  import { ask, win } from "../lib/agency.svelte.js";
  import { fill, num } from "../lib/format.js";
  import { change, every, rules, shown as say } from "../lib/pay.js";
  import { more } from "../lib/scroll.js";

  // What counts now, what a leader set for the next run, and changing it
  let { config, page, work, rank, leads, last, some, onpay, onchanged } = $props();

  const L = $derived(config.locale);
  const all = $derived(rules(page, work, rank, L));
  const waits = $derived(all.some((rule) => rule.next !== rule.value));
  let editing = $state(false);
  // { [key] = what stands in its field }
  let typed = $state({});
  let before = $state.raw({});
  let busy = $state(false);

  const text = $derived(change(all, typed, before));
  const wrong = $derived(editing ? all.find((rule) => change([rule], typed) === null) : null);
  const note = $derived(wrong ? fill(L.most_is, { n: say(wrong, wrong.most, L) }) : editing ? L.edit_note : waits ? L.next_note : "");

  function edit() {
    before = Object.fromEntries(all.map((rule) => [rule.key, String(rule.next)]));
    typed = { ...before };
    editing = true;
  }

  async function save(e) {
    e.preventDefault();
    if (busy || text === null) return;
    busy = true;
    const done = text === "" || (await ask("rules", { change: text }));
    busy = false;
    if (!done) return;
    if (text !== "") await onchanged();
    editing = false;
  }

  $effect(() => {
    void win.turn;
    editing = false;
  });
</script>

<form onsubmit={save}>
  <h2>{L.pay_rules}</h2>
  <dl use:more>
    <div><dt>{L.rule_every}</dt><dd><b>{every(page, L)}</b></dd></div>
    {#each all as rule (rule.key)}
      <div>
        <dt>{rule.label}</dt>
        <dd>
          <span class="is" class:off={editing}>
            <b class:old={rule.next !== rule.value}>{say(rule, rule.value, L)}</b>{#if rule.next !== rule.value}<b class="next">{say(rule, rule.next, L)}</b>{/if}
          </span>
          {#if leads}
            <input class="field" class:on={editing} class:wrong={wrong?.key === rule.key} type="text" inputmode="numeric" maxlength="9" aria-label={rule.label} disabled={!editing} value={typed[rule.key] ?? ""} oninput={(e) => (typed[rule.key] = e.target.value = e.target.value.replace(/\D/g, ""))} />
          {/if}
        </dd>
      </div>
    {/each}
  </dl>
  {#if leads}<p class:wrong>{note}</p>{/if}
  {#if leads && (config.pay.now || config.pay.rules)}
    <div class="doing">
      {#if config.pay.now}
        <button type="button" class="act go" class:off={editing} disabled={editing || last || !some} onclick={onpay}><span>{page.bank ? L.pay_now : L.close_run}</span></button>
      {/if}
      {#if config.pay.rules}<button type="button" class="act" class:off={editing} disabled={editing} onclick={edit}><span>{L.edit_rules}</span></button>{/if}
      <div class="edits" class:on={editing} inert={!editing}>
        <button type="submit" class="act go" disabled={busy || text === null}><span>{L.save}</span></button>
        <button type="button" class="act" onclick={() => (editing = false)}><span>{L.back}</span></button>
      </div>
    </div>
  {/if}
</form>

<style>
  form {
    height: 100%;
    display: flex;
    flex-direction: column;
    padding: calc(18 * var(--u)) calc(22 * var(--u)) calc(20 * var(--u));
  }
  h2 {
    flex: none;
    margin: 0 0 calc(8 * var(--u));
    font: 600 calc(17 * var(--u)) / 1.6 var(--font-head);
  }
  dl {
    flex: 1;
    min-height: 0;
    margin: 0;
    overflow-y: auto;
  }
  dl div {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(14 * var(--u));
    height: calc(46 * var(--u));
    border-top: 1px solid var(--line);
    font-size: calc(15.5 * var(--u));
  }
  dt {
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    color: var(--muted);
  }
  dd {
    position: relative;
    flex: none;
    margin: 0;
  }
  b {
    font: 600 calc(16 * var(--u)) / 1.6 var(--font-head);
  }
  .is {
    display: flex;
    gap: calc(10 * var(--u));
    transition: opacity var(--dur-fast) var(--ease);
  }
  .is.off {
    opacity: 0;
  }
  .old {
    color: var(--muted);
  }
  .next {
    color: var(--accent-text);
  }
  .field {
    position: absolute;
    top: 50%;
    right: 0;
    width: calc(104 * var(--u));
    height: calc(36 * var(--u));
    margin-top: calc(-18 * var(--u));
    padding: 0 calc(12 * var(--u));
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
    text-align: right;
    opacity: 0;
    visibility: hidden;
    transition: opacity var(--dur-fast) var(--ease), box-shadow var(--dur-fast) var(--ease), visibility 0s 150ms;
  }
  .field.on {
    opacity: 1;
    visibility: visible;
    transition-delay: 0s;
  }
  .field.wrong {
    box-shadow: inset 0 0 0 1px rgba(var(--red-rgb), 0.7);
  }
  p {
    flex: none;
    height: calc(44 * var(--u));
    margin: calc(6 * var(--u)) 0 calc(4 * var(--u));
    display: flex;
    align-items: center;
    font-size: calc(14.5 * var(--u));
    line-height: 1.45;
    color: var(--text-2);
  }
  p.wrong {
    color: var(--red-text);
  }
  .doing {
    position: relative;
    flex: none;
    display: grid;
    gap: calc(8 * var(--u));
  }
  .doing .act {
    width: 100%;
    transition: background-color var(--dur-fast) var(--ease), color var(--dur-fast) var(--ease), opacity var(--dur-fast) var(--ease);
  }
  .doing > .off {
    opacity: 0;
  }
  .edits {
    position: absolute;
    inset: auto 0 0;
    display: grid;
    gap: calc(8 * var(--u));
    opacity: 0;
    visibility: hidden;
    transition: opacity var(--dur-fast) var(--ease), visibility 0s 150ms;
  }
  .edits.on {
    opacity: 1;
    visibility: visible;
    transition-delay: 0s;
  }
</style>
