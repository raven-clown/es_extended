<script>
  import { flip } from "svelte/animate";
  import Sign from "./Sign.svelte";
  import { when } from "../../lib/desk.js";
  import { desk, page, read } from "../../lib/desk.svelte.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";

  let { shown, L } = $props();

  let rows = $state.raw([]);
  const may = $derived(read.board.me.may);
  let state = $state("new");
  let id = $state("");
  let reason = $state("");
  let sure = $state(null);
  let busy = $state(false);
  let turn = 0;

  // An answer that says no keeps what is there, the reason comes as a message of the game
  async function run(name, options) {
    const mine = (turn += 1);
    busy = name !== "blacklist";
    const answer = await page(name, options);
    if (mine !== turn) return false;
    busy = false;
    if (answer) {
      rows = [...answer.rows].sort((a, b) => b.at - a.at);
      state = "here";
    } else if (state === "new") state = "failed";
    return answer !== null;
  }

  $effect(() => {
    if (shown) run("blacklist");
    else sure = null;
  });

  const target = $derived(desk.target);
  const ready = $derived((target || Number(id) > 0) && reason.trim() !== "" && !busy);

  async function add(e) {
    e.preventDefault();
    if (!ready) return;
    const options = target ? { case: target.case, who: target.who, reason } : { id: Number(id), reason };
    if (!(await run("mark", options))) return;
    desk.target = null;
    id = "";
    reason = "";
  }

  function remove(row) {
    if (sure !== row.who) sure = row.who;
    else run("unmark", { who: row.who }).then(() => (sure = null));
  }

  const glide = { duration: () => (reduced() ? 0 : 250), easing: glideOut };
</script>

<div class="table" class:narrow={may} style="--cols:1.3fr 2fr 1.1fr 1fr {may ? 'calc(120 * var(--u))' : '0'}">
  <div class="names"><span>{L.col_patient}</span><span>{L.col_reason}</span><span>{L.col_by}</span><span>{L.col_time}</span><span></span></div>
  <div class="lines" use:more>
    {#if state === "new"}
      {#if shown}<div class="ghosts">{#each { length: 5 } as _, i (i)}<i></i>{/each}</div>{/if}
    {:else}
      {#each rows as row (row.who)}
        <div class="line" animate:flip={glide} in:dissolve out:dissolve={{ duration: 120 }}>
          <b>{row.name}</b><span title={row.reason}>{row.reason}</span><span class="dim">{row.by}</span><span class="dim">{when(row.at, desk.now, L)}</span>
          {#if may}<button type="button" class="act" class:bad={sure === row.who} disabled={busy} onclick={() => remove(row)}>{sure === row.who ? L.sure : L.remove}</button>{/if}
        </div>
      {:else}
        <div class="none" in:dissolve><Sign name={state === "failed" ? "x" : "check"} size={30} />{state === "failed" ? L.failed : L.no_blacklist}</div>
      {/each}
    {/if}
  </div>
</div>

{#if may}
  <form onsubmit={add} in:dissolve>
    <h3>{L.mark}</h3>
    {#if target}
      <div class="target"><b>{target.name}</b><button type="button" onclick={() => (desk.target = null)} aria-label={L.remove}><Sign name="x" size={14} /></button></div>
    {:else}
      <input class="field" inputmode="numeric" maxlength="6" placeholder={L.player_id} bind:value={id} oninput={() => (id = id.replace(/\D/g, ""))} />
    {/if}
    <textarea class="field" maxlength="60" placeholder={L.col_reason} bind:value={reason}></textarea>
    <button type="submit" class="act go" disabled={!ready}>{L.add}</button>
    <p>{L.blacklist_hint}</p>
  </form>
{/if}

<style>
  .table {
    top: calc(12 * var(--u));
  }
  .narrow {
    right: calc(390 * var(--u));
  }
  .line .act {
    height: calc(36 * var(--u));
    overflow: visible;
  }
  form {
    position: absolute;
    top: calc(24 * var(--u));
    right: calc(24 * var(--u));
    width: calc(330 * var(--u));
    display: grid;
    gap: calc(10 * var(--u));
    padding: calc(20 * var(--u));
    border-radius: calc(18 * var(--u));
    background: var(--glass-panel);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), inset 0 calc(14 * var(--u)) calc(28 * var(--u)) calc(-18 * var(--u)) rgba(0, 0, 0, 0.9);
  }
  h3 {
    margin: 0 0 calc(4 * var(--u));
    font: 600 calc(17 * var(--u)) / 1.5 var(--font-head);
  }
  textarea.field {
    height: calc(110 * var(--u));
    padding-top: calc(10 * var(--u));
    resize: none;
    border-radius: calc(18 * var(--u));
  }
  .target {
    display: flex;
    align-items: center;
    justify-content: space-between;
    height: calc(42 * var(--u));
    padding: 0 calc(6 * var(--u)) 0 calc(18 * var(--u));
    border-radius: 999px;
    background: rgba(var(--accent-rgb), 0.24);
  }
  .target b {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(15 * var(--u)) / 1.6 var(--font-head);
  }
  .target button {
    display: grid;
    place-items: center;
    width: calc(30 * var(--u));
    height: calc(30 * var(--u));
    padding: 0;
    border: 0;
    border-radius: 50%;
    background: none;
    color: var(--text-2);
    cursor: pointer;
  }
  p {
    margin: 0;
    font-size: calc(13.5 * var(--u));
    line-height: 1.6;
    color: var(--muted);
  }
</style>
