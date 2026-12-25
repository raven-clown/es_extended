<script>
  import Icon from "./Icon.svelte";
  import ItemArt from "./ItemArt.svelte";
  import Tabs from "./Tabs.svelte";
  import { app } from "../lib/store.svelte.js";
  import { MONEY, amountOf, byText, deedText, fill, goodCount, goodName, has, joined, levelFill, levelState, thingText } from "../lib/logic.js";
  import { fade } from "../lib/motion.js";

  // Members sign, levels open, and what they bring lies in the store until somebody with the right hands it out
  let { view, shown = true } = $props();

  const t = $derived(app.t);
  const tag = $derived(t.date_locale);
  const gang = $derived(view.gang);
  const id = $derived(view.gang.id);
  const takes = $derived(!app.viewOnly && has(app.config, view.me.mask, "welfare_take"));
  const history = $derived(app.on("history", gang));

  let data = $state.raw(null);
  let log = $state.raw({ rows: [], more: false });
  let side = $state("who");
  let turn = 0;
  let page = 0;

  const lists = $derived([...(data?.levels ? [{ id: "who", label: t.welfare_who }] : []), ...(history ? [{ id: "taken", label: t.welfare_taken }] : [])]);
  const at = $derived(lists.some((l) => l.id === side) ? side : lists[0]?.id);
  const names = $derived([...(data?.names || [])].reverse());

  // A mouse wheel has only one direction
  function wheel(e) {
    const row = e.currentTarget;
    if (row.scrollWidth > row.clientWidth && !e.deltaX) row.scrollLeft += e.deltaY;
  }

  $effect(() => {
    app.welfareTurn;
    if (!shown) return;
    const mine = ++turn;
    app.look("welfare", id).then((answer) => {
      if (mine === turn && (answer || !data)) data = answer || { store: [] };
    });
  });

  async function read(before) {
    const mine = ++page;
    const answer = await app.look("taken", id, before);
    if (mine !== page || !answer) return;
    log = before ? { rows: [...log.rows, ...answer.rows], more: answer.more } : joined(log, answer);
  }

  $effect(() => {
    app.welfareTurn;
    if (shown && history) read(null);
  });
</script>

{#if !data}
  <div class="bar"></div>
  <div class="levels later" aria-label={t.loading}>{#each [0, 1, 2] as i (i)}<div class="level"></div>{/each}</div>
{:else}
  {#if data.levels}
    <div class="bar" in:fade>
      <span class="about cut">
        <strong>{data.how === "once" ? t.welfare_once : fill(t.welfare_till, { date: app.dates.stamp(data.till) })}</strong>
        {#if data.days}<small>{fill(t.welfare_wait_days, { days: data.days })}</small>{/if}
      </span>
      {#if data.mine}
        <span class="right done"><Icon name="done" />{t.welfare_signed}</span>
      {:else if !app.viewOnly}
        <div class="right">
          {#if data.why}<span class="soft">{t[data.why]}</span>{/if}
          <button type="button" class="btn main-one" disabled={app.busy || !!data.why} onclick={() => app.act("welfare_sign", id)}><Icon name="pen" />{t.welfare_sign}</button>
        </div>
      {/if}
    </div>
    <div class="levels" in:fade onwheel={wheel}>
      {#each data.levels as level, i (i)}
        <div class="level" class:open={level.open} class:low={level.low}>
          <div class="way">
            <i><b style="transform:scaleX({levelFill(data.levels, i, data.signs)})"></b></i>
            <span class="knot"><Icon name={level.open ? "done" : level.low ? "lock" : "pen"} /></span>
          </div>
          <div class="head"><strong>{fill(t.welfare_level, { level: i + 1 })}</strong><span class="state cut">{levelState(level, data.signs, t)}</span></div>
          <div class="gifts">
            {#each level.goods as good (good.kind + good.name)}
              <span class="gift cut"><ItemArt item={good.name} kind={good.kind} /><span class="cut">{thingText(good, tag)}</span></span>
            {/each}
          </div>
        </div>
      {/each}
    </div>
  {/if}
  <div class="split" class:first={!data.levels}>
    <div class="scroll" in:fade>
      <div class="label">{t.welfare_store}</div>
      <div class="store">
        {#each data.store as row (row.kind + row.name)}
          <div class="row-of">
            <ItemArt item={row.name} kind={row.kind} />
            <span class="cut"><strong class="cut">{goodName(row)}</strong><small class="cut">{row.kind === MONEY ? goodCount(row.kind, row.count, tag) : amountOf(row.count, tag)}</small></span>
            {#if takes}<button type="button" class="btn slim" onclick={() => app.ask({ kind: "welfare_take", gang, good: row })}>{t.welfare_out}</button>{/if}
          </div>
        {:else}
          <p class="empty">{t.welfare_store_empty}</p>
        {/each}
      </div>
    </div>
    {#if at}
      <aside class="pane">
        {#if lists.length > 1}<Tabs items={lists} value={at} onchange={(id) => (side = id)} wide />{:else}<div class="label">{lists[0].label}</div>{/if}
        <div class="stack">
          {#key at}
            <div class="leaf scroll" in:fade out:fade>
              {#if at === "who"}
                {#each names as entry (entry.name + entry.at)}
                  <div class="line" in:fade><span class="cut">{entry.name}</span><span class="muted">{app.dates.stamp(entry.at)}</span></div>
                {:else}
                  <p class="empty">{t.welfare_who_none}</p>
                {/each}
              {:else}
                {#each log.rows as row (row.id)}
                  <div class="line" in:fade>
                    <span class="cut"><span class="cut what">{row.thing ? thingText(row.thing, tag) : deedText(app.config, row, t, app.dates)}</span><small class="cut">{byText(row, t)}</small></span>
                    <span class="muted">{app.dates.stamp(row.at)}</span>
                  </div>
                {:else}
                  <p class="empty">{t.welfare_taken_none}</p>
                {/each}
                {#if log.more}<button type="button" class="btn slim again" onclick={() => read(log.more)}>{t.more}</button>{/if}
              {/if}
            </div>
          {/key}
        </div>
      </aside>
    {/if}
  </div>
{/if}

<style>
  .soft {
    color: var(--text-2);
  }

  .about {
    padding-left: 0.6rem;
    line-height: 1.4;
  }

  .about strong,
  .about small {
    display: block;
  }

  .right {
    align-items: center;
  }

  .done {
    display: flex;
    gap: 0.8rem;
    height: 4.8rem;
    padding-right: 0.8rem;
    color: rgb(var(--ok-rgb));
    font: 600 1.6rem var(--font-ui);
  }

  .levels {
    display: flex;
    flex: none;
    gap: 1.2rem;
    padding: 0 2.4rem 2.4rem 1.8rem;
    overflow-x: auto;
  }

  .level {
    display: flex;
    flex: 1 0 25.6rem;
    flex-direction: column;
    min-width: 0;
    height: 25rem;
    padding: 1.6rem 1.8rem 1.4rem;
    border-radius: 0.9rem;
    background: linear-gradient(180deg, rgba(255, 255, 255, 0.07), rgba(255, 255, 255, 0.028));
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.07);
    transition: background-color var(--slow) var(--ease);
  }

  .level.open {
    background-color: rgba(var(--tone), 0.16);
  }

  .way {
    display: flex;
    align-items: center;
    gap: 1.2rem;
  }

  .way i {
    flex: 1;
    height: 0.6rem;
    overflow: hidden;
    border-radius: 0.3rem;
    background: rgba(0, 0, 0, 0.36);
  }

  .way b {
    display: block;
    width: 100%;
    height: 100%;
    border-radius: 0.3rem;
    background: rgb(var(--tone));
    transform-origin: left;
    transition: transform var(--slow) var(--ease);
  }

  .knot {
    display: grid;
    flex: none;
    place-items: center;
    width: 3.4rem;
    height: 3.4rem;
    border-radius: 50%;
    background: rgba(0, 0, 0, 0.36);
    color: var(--muted);
    transition: background-color var(--slow) var(--ease), color var(--slow) var(--ease);
  }

  .open .knot {
    background-color: rgb(var(--tone));
    color: #fff;
  }

  .knot :global(.icon) {
    width: 1.8rem;
    height: 1.8rem;
  }

  .head {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    gap: 1rem;
    margin: 0.8rem 0 1rem;
  }

  .head strong {
    flex: none;
  }

  .state {
    color: var(--text-2);
    font-size: 1.45rem;
  }

  .low .gifts,
  .low strong {
    opacity: 0.45;
  }

  .gifts {
    display: flex;
    flex: 1;
    flex-direction: column;
    gap: 0.7rem;
    min-height: 0;
    overflow-y: auto;
  }

  .gift {
    display: grid;
    flex: none;
    grid-template-columns: 4rem minmax(0, 1fr);
    align-items: center;
    gap: 1.2rem;
    font-size: 1.55rem;
  }

  strong {
    font: 600 1.7rem var(--font-ui);
  }

  small {
    color: var(--muted);
    font-size: 1.4rem;
  }

  .first {
    padding-top: 2.2rem;
  }

  .label {
    padding-left: 0.4rem;
  }

  .store {
    display: grid;
    grid-template-columns: repeat(2, minmax(0, 1fr));
    gap: 0 2.4rem;
  }

  .store .empty {
    grid-column: 1 / -1;
  }

  .row-of {
    display: grid;
    grid-template-columns: 4rem minmax(0, 1fr) auto;
    align-items: center;
    gap: 1.4rem;
    min-height: 7rem;
    padding: 0 0.4rem;
    border-bottom: 1px solid var(--line);
  }

  .row-of strong,
  .row-of small,
  .line small,
  .what {
    display: block;
  }

  .pane {
    width: 40rem;
    padding: 1.4rem 1.6rem 0;
  }

  .pane .stack {
    position: relative;
    flex: 1;
    margin-top: 0.6rem;
  }

  .leaf {
    position: absolute;
    inset: 0;
    padding-bottom: 1.4rem;
  }

  .line {
    display: grid;
    grid-template-columns: minmax(0, 1fr) auto;
    align-items: center;
    gap: 1.2rem;
    min-height: 5.2rem;
    padding: 0.4rem 0.6rem;
    font-size: 1.55rem;
  }

  .line + .line {
    border-top: 1px solid var(--line);
  }

  .again {
    display: flex;
    margin: 1.2rem auto 0;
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
