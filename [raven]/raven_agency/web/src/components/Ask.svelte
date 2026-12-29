<script>
  import { ask, read, win } from "../lib/agency.svelte.js";
  import { list } from "../lib/board.js";
  import { dissolve, glide } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";

  // Asking somebody to join. The panel grows out of its button
  let { config } = $props();

  const L = $derived(config.locale);
  let open = $state(false);
  let closing = $state(false);
  let rows = $state.raw(null);
  let id = $state("");
  // { [id] = true } who was asked since the panel was opened
  let asked = $state({});
  let busy = $state(false);
  let root;
  let timer = 0;

  const all = $derived((rows ?? []).filter((row) => !read.board.rows.size || ![...read.board.rows.values()].some((member) => member.id === row[0])));

  function hide() {
    if (!open) return;
    open = false;
    closing = true;
    clearTimeout(timer);
    timer = setTimeout(() => (closing = false), 150);
  }

  function show() {
    asked = {};
    id = "";
    open = true;
  }

  // People walk around
  $effect(() => {
    if (!open || !config.invite.near) return undefined;
    let over = false;
    const look = async () => {
      const answer = await ask("near");
      if (!over && answer) rows = list(answer.rows);
    };
    look();
    const again = setInterval(look, 4000);
    return () => {
      over = true;
      clearInterval(again);
    };
  });

  $effect(() => {
    if (!win.open) hide();
  });

  async function invite(target) {
    if (busy || !target) return;
    busy = true;
    if (await ask("invite", { id: target })) asked = { ...asked, [target]: true };
    busy = false;
  }

  function key(e) {
    if (e.key !== "Escape" || !open) return;
    e.stopImmediatePropagation();
    hide();
  }

  $effect(() => {
    window.addEventListener("keydown", key, true);
    return () => {
      window.removeEventListener("keydown", key, true);
      clearTimeout(timer);
    };
  });

  const number = $derived(Number(id));
</script>

<svelte:window onpointerdown={(e) => open && !root.contains(e.target) && hide()} />

<div class="ask" bind:this={root}>
  <button type="button" class="act" aria-expanded={open} onclick={() => (open ? hide() : show())}><span>{L.invite}</span></button>
  <div class="t-dropdown panel" class:is-open={open} class:is-closing={closing} data-origin="top-right" inert={!open}>
    {#if config.invite.near}
      <h3>{L.near}</h3>
      <div class="rows" use:more>
        {#each all as row (row[0])}
          <div class="row" in:dissolve animate:glide>
            <span>{row[1]}</span>
            <button type="button" class="act small" disabled={busy || asked[row[0]]} onclick={() => invite(row[0])}><span>{asked[row[0]] ? L.asked : L.ask}</span></button>
          </div>
        {:else}
          <p>{rows ? L.nobody_near : ""}</p>
        {/each}
      </div>
    {/if}
    {#if config.invite.id}
      <form class:cut={config.invite.near} onsubmit={(e) => (e.preventDefault(), invite(number))}>
        <input class="field" type="text" inputmode="numeric" maxlength="6" placeholder={L.player_id} bind:value={id} oninput={() => (id = id.replace(/\D/g, ""))} />
        <button type="submit" class="act go" disabled={busy || !number || asked[number]}><span>{number && asked[number] ? L.asked : L.ask}</span></button>
      </form>
    {/if}
  </div>
</div>

<style>
  .ask {
    position: relative;
    flex: none;
  }
  .panel {
    position: absolute;
    z-index: 5;
    top: calc(100% + 8 * var(--u));
    right: 0;
    width: calc(380 * var(--u));
    padding: calc(16 * var(--u));
    border-radius: calc(18 * var(--u));
    background: radial-gradient(calc(220 * var(--u)) calc(140 * var(--u)) at 6% 0, var(--wash), transparent 72%), var(--surface-1);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), 0 0 0 calc(3 * var(--u)) var(--frame-ring), 0 calc(16 * var(--u)) calc(40 * var(--u)) calc(-12 * var(--u)) rgba(0, 0, 0, 0.75);
  }
  h3 {
    margin: 0 0 calc(6 * var(--u));
    font: 400 calc(15 * var(--u)) / 1.6 var(--font-body);
    color: var(--muted);
  }
  .rows {
    height: calc(232 * var(--u));
    overflow-y: auto;
  }
  .row {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    height: calc(52 * var(--u));
    margin-bottom: calc(6 * var(--u));
    padding: 0 calc(7 * var(--u)) 0 calc(14 * var(--u));
    border-radius: calc(26 * var(--u));
    background: var(--glass-card);
    font: 600 calc(16 * var(--u)) / 1.6 var(--font-head);
  }
  .row > span {
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .row .act {
    flex: none;
  }
  p {
    margin: 0;
    padding-top: calc(12 * var(--u));
    font-size: calc(16 * var(--u));
    color: var(--muted);
  }
  form {
    display: flex;
    gap: calc(8 * var(--u));
  }
  form.cut {
    margin-top: calc(12 * var(--u));
    padding-top: calc(14 * var(--u));
    border-top: 1px solid var(--line-strong);
  }
  form .act {
    flex: none;
  }
</style>
