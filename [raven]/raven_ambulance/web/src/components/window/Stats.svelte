<script>
  import { flip } from "svelte/animate";
  import Pick from "./Pick.svelte";
  import Segmented from "./Segmented.svelte";
  import Sign from "./Sign.svelte";
  import { ranked, span as long, time } from "../../lib/desk.js";
  import { page } from "../../lib/desk.svelte.js";
  import { num } from "../../lib/format.js";
  import { dissolve, glideOut, reduced } from "../../lib/motion.js";
  import { more } from "../../lib/scroll.js";

  let { shown, config } = $props();

  const L = $derived(config.locale);
  const SPANS = { week: 2, month: 3, all: undefined };
  let span = $state("week");
  let sort = $state("cases");
  let rows = $state.raw([]);
  let state = $state("new");
  let turn = 0;

  $effect(() => {
    const wanted = SPANS[span];
    if (!shown) return;
    const mine = (turn += 1);
    page("stats", { span: wanted }).then((answer) => {
      if (mine !== turn) return;
      rows = answer?.rows ?? [];
      state = answer ? "here" : "failed";
    });
  });

  const list = $derived(ranked(rows, sort));
  const most = $derived(Math.max(1, ...rows.map((row) => row.cases)));
  const glide = { duration: () => (reduced() ? 0 : 250), easing: glideOut };
</script>

<div class="table" style="--cols:calc(28 * var(--u)) 1.7fr 1.9fr .8fr .8fr .7fr .9fr .9fr">
  <div class="filters">
    <Segmented items={[{ name: "week", label: L.this_week }, { name: "month", label: L.this_month }, { name: "all", label: L.any_time }]} value={span} onchange={(name) => (span = name)} />
    <span class="grow"></span>
    <div class="wide"><Pick end value={sort} items={[{ value: "cases", label: L.most_cases }, { value: "arrive", label: L.fastest }, { value: "duty", label: L.most_duty }, { value: "fees", label: L.most_fees }]} onpick={(value) => (sort = value)} /></div>
  </div>
  <div class="names">
    <span></span><span>{L.col_medic}</span><span>{L.col_cases}</span><span class="end">{L.col_arrive}</span><span class="end">{L.col_finish}</span><span class="end">{L.col_skips}</span><span class="end">{L.col_duty}</span><span class="end">{L.col_fees}</span>
  </div>
  <div class="lines" use:more>
    {#if state === "new"}
      {#if shown}<div class="ghosts">{#each { length: 7 } as _, i (i)}<i></i>{/each}</div>{/if}
    {:else}
      {#each list as row, i (row.who)}
        <div class="line" animate:flip={glide} in:dissolve>
          <span class="dim">{i + 1}</span><b>{row.name}</b>
          <span class="cases"><i><i style="transform:scaleX({row.cases / most})"></i></i><b>{num(row.cases)}</b></span>
          <span class="end">{time(row.arrive)}</span><span class="end">{time(row.finish)}</span><span class="end dim">{num(row.skips)}</span><span class="end">{long(row.duty, L)}</span>
          <span class="end">{config.currency}{num(row.fees)}</span>
        </div>
      {:else}
        <div class="none" in:dissolve><Sign name={state === "failed" ? "x" : "check"} size={30} />{state === "failed" ? L.failed : L.no_stats}</div>
      {/each}
    {/if}
  </div>
</div>

<style>
  .wide {
    width: calc(210 * var(--u));
  }
  .cases {
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(52 * var(--u));
    align-items: center;
    gap: calc(12 * var(--u));
  }
  .cases i {
    display: block;
    height: calc(8 * var(--u));
    overflow: hidden;
    border-radius: calc(4 * var(--u));
    background: rgba(255, 255, 255, 0.07);
  }
  .cases i i {
    height: 100%;
    background: var(--accent);
    transform-origin: left;
    transition: transform 250ms var(--ease);
  }
</style>
