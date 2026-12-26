<script>
  import { kind } from "../../lib/desk.js";
  import { desk, page } from "../../lib/desk.svelte.js";
  import { when } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";

  // filter = { kind, span, who }, who is "all", "mine" or the number of an officer
  let { shown, filter, config, onwho } = $props();

  const L = $derived(config.locale);
  let rows = $state.raw([]);
  let further = $state(false);
  let state = $state("new");
  let list;
  let turn = 0;
  let loading = false;

  const only = (row, i) => row.who?.[i] && onwho(row.who[i], row.crew[i]);

  const ask = () => ({ kind: filter.kind || undefined, span: filter.span || undefined, mine: filter.who === "mine" || undefined, who: typeof filter.who === "number" ? filter.who : undefined });

  async function load() {
    const mine = (turn += 1);
    loading = false;
    const answer = await page("history", ask());
    if (mine !== turn) return;
    rows = answer?.rows ?? [];
    further = answer?.more === true;
    state = answer ? "here" : "failed";
    list?.scrollTo(0, 0);
  }

  async function older() {
    const last = rows.at(-1);
    if (!further || loading || !last || list.scrollHeight - list.clientHeight - list.scrollTop > 400) return;
    const mine = turn;
    loading = true;
    const answer = await page("history", { ...ask(), ended: last.at, id: last.id });
    if (mine !== turn) return;
    loading = false;
    if (!answer) return;
    rows = [...rows, ...answer.rows];
    further = answer.more;
  }

  $effect(() => {
    void [filter.kind, filter.span, filter.who];
    if (shown) load();
  });
</script>

<div class="list" bind:this={list} onscroll={older} use:more>
  {#if state === "new"}
    {#if shown}<div class="ghosts">{#each { length: 12 } as _, i (i)}<i></i>{/each}</div>{/if}
  {:else}
    {#each rows as row (row.id)}
      <div class="old" in:dissolve>
        <span class="time">{when(row.at, desk.now, L)}</span><b>{kind(row, config.kinds)}</b><span>{row.street}</span>
        <span class:good={config.ends[row.result - 1] === "caught"}>{L[config.ends[row.result - 1]]}</span>
        <span class="end">{#each row.crew ?? [] as name, i (i)}{i ? ", " : ""}<span class="name" role="button" tabindex="0" onclick={() => only(row, i)} onkeydown={(e) => e.key === "Enter" && only(row, i)}>{name}</span>{/each}</span>
      </div>
    {:else}
      <div class="none" in:dissolve>
        {#if state === "failed"}<b>{L.failed}</b><button type="button" class="act" onclick={load}>{L.again}</button>{:else}<b>{L.empty}</b>{/if}
      </div>
    {/each}
  {/if}
</div>

<style>
  .list {
    position: relative;
    height: 100%;
    padding-bottom: calc(18 * var(--u));
    overflow-y: auto;
  }
  .old {
    grid-template-columns: calc(112 * var(--u)) 1fr 1.15fr 0.95fr 1.4fr;
  }
  .old:first-child {
    box-shadow: none;
  }
  .name {
    outline: none;
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  .name:hover,
  .name:focus-visible {
    color: var(--accent);
  }
  .none {
    position: absolute;
    inset: 0;
    gap: calc(14 * var(--u));
  }
  .ghosts {
    position: absolute;
    inset: 0;
    pointer-events: none;
    /* Only for a wait that is long enough to see */
    animation: ghosts 180ms var(--ease) 180ms backwards;
  }
  @keyframes ghosts {
    from {
      opacity: 0;
    }
  }
  .ghosts i {
    display: block;
    height: calc(30 * var(--u));
    margin: calc(8 * var(--u)) 0 calc(16 * var(--u));
    border-radius: calc(7 * var(--u));
    background: rgba(255, 255, 255, 0.05);
  }
</style>
