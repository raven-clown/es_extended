<script>
  import Badge from "./Badge.svelte";
  import { app } from "../lib/store.svelte.js";
  import { amountOf, faceOf, fill, fullOf, toneOf } from "../lib/logic.js";
  import { fade, shuffle } from "../lib/motion.js";

  // One board: the first three on their steps, the others below. page is empty until the first answer
  let { page } = $props();

  const t = $derived(app.t);
  const tag = $derived(t.date_locale);
  const best = $derived(page?.rows[0]?.points || 0);
  const tone = (row) => toneOf(faceOf(app.config, row).color);
</script>

{#snippet line(row, mine)}
  <i class="fill" style="transform:translateX({(fullOf(row.points, best) - 1) * 100}%)"></i>
  <span class="place">{row.place}</span>
  <Badge gang={faceOf(app.config, row)} size={38} />
  <strong class="cut">{row.name}</strong>
  <span class="muted">{mine ? t.rank_own : row.tag || ""}</span>
  <b>{amountOf(row.points, tag)}</b>
{/snippet}

{#if !page}
  <div class="board later" aria-label={t.loading}>
    <div class="podium">{#each [2, 1, 3] as n (n)}<div class="step s{n}"></div>{/each}</div>
    <div class="rows">{#each [4, 5, 6, 7, 8, 9] as n (n)}<div class="line"></div>{/each}</div>
  </div>
{:else if page.rows.length === 0}
  <div class="board" transition:fade><p class="empty">{t.rank_empty}</p></div>
{:else}
  <div class="board" transition:fade>
    <div class="podium">
      {#each page.rows.slice(0, 3) as row (row.id)}
        <div class="step s{row.place}" class:own={row.id === page.own?.id} style="--tone:{tone(row)}" animate:shuffle>
          <span class="ribbon"><svg viewBox="0 0 30 40" aria-hidden="true"><path d="M0 0H30V40L15 31 0 40z" /></svg><em>{row.place}</em></span>
          <Badge gang={faceOf(app.config, row)} size={row.place === 1 ? 104 : 80} lift />
          <strong class="cut" title={row.name}>{row.name}</strong>
          <small>{fill(t.rank_points, { points: amountOf(row.points, tag) })}</small>
        </div>
      {/each}
    </div>
    <div class="scroll rows">
      {#each page.rows.slice(3) as row (row.id)}
        <div class="line" class:own={row.id === page.own?.id} style="--tone:{tone(row)}" animate:shuffle>{@render line(row)}</div>
      {/each}
    </div>
    {#if page.own}
      <div class="line own" style="--tone:{tone(page.own)}">{@render line(page.own, true)}</div>
    {/if}
  </div>
{/if}

<style>
  .board {
    display: flex;
    grid-area: 1 / 1;
    flex-direction: column;
    min-width: 0;
    min-height: 0;
    gap: 1.4rem;
  }

  .podium {
    display: grid;
    flex: none;
    grid-template-columns: 1fr 1.16fr 1fr;
    align-items: end;
    gap: 1.2rem;
    height: 25rem;
  }

  .step {
    position: relative;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    min-width: 0;
    height: 21.4rem;
    padding: 1.4rem 1.6rem 1.2rem;
    border-radius: 1.8rem;
    background: radial-gradient(20rem 13rem at 50% 38%, rgba(var(--tone), 0.62), transparent 74%), linear-gradient(180deg, rgba(var(--tone), 0.42), rgba(var(--tone), 0.1) 78%), rgba(3, 5, 9, 0.42);
    box-shadow: inset 0 0 0 0.1rem rgba(var(--tone), 0.5), inset 0 0.1rem 0 rgba(255, 255, 255, 0.22);
    text-align: center;
  }

  .s1 {
    grid-area: 1 / 2;
    height: 25rem;
    --metal: #d9b254;
  }

  .s2 {
    grid-area: 1 / 1;
    --metal: #b6bfcd;
  }

  .s3 {
    grid-area: 1 / 3;
    height: 19.4rem;
    --metal: #bd8358;
  }

  .ribbon {
    position: absolute;
    top: 0;
    left: 1.6rem;
    width: 3rem;
    height: 4rem;
    filter: drop-shadow(0 0.4rem 0.6rem rgba(0, 0, 0, 0.35));
  }

  .ribbon svg {
    display: block;
    width: 100%;
    height: 100%;
    fill: var(--metal);
  }

  .ribbon em {
    position: absolute;
    inset: 0 0 0.9rem;
    display: grid;
    place-items: center;
    color: rgba(12, 14, 20, 0.82);
    font: 600 1.7rem var(--font-ui);
  }

  .step strong {
    max-width: 100%;
    margin-top: 1.1rem;
    font: 600 1.75rem/1.4 var(--font-ui);
    text-shadow: 0 0 1.2rem rgba(255, 255, 255, 0.35);
  }

  .s1 strong {
    font-size: 2.05rem;
  }

  .step small {
    color: rgba(255, 255, 255, 0.74);
    font-size: 1.5rem;
  }

  .rows {
    display: flex;
    flex: 1;
    flex-direction: column;
    gap: 0.6rem;
    min-height: 0;
  }

  .line {
    position: relative;
    display: grid;
    flex: none;
    grid-template-columns: 3rem 3.8rem minmax(0, auto) minmax(0, 1fr) auto;
    align-items: center;
    gap: 1.2rem;
    height: 5.2rem;
    padding: 0 1.8rem 0 1.4rem;
    overflow: hidden;
    border-radius: 1.4rem;
    background: rgba(255, 255, 255, 0.04);
  }

  .line > :global(*) {
    position: relative;
  }

  .fill {
    position: absolute !important;
    inset: 0;
    background: rgba(var(--tone), 0.36);
    transition: transform var(--slow) var(--ease);
    border-radius: inherit;
  }

  .place {
    color: var(--text-2);
    font: 600 1.6rem var(--font-ui);
    text-align: center;
  }

  .line strong {
    font-weight: 500;
  }

  .line b {
    font: 600 1.65rem var(--font-ui);
  }

  .own {
    box-shadow: inset 0 0 0 0.15rem rgb(var(--tone));
  }

  .step.own {
    box-shadow: inset 0 0 0 0.15rem rgba(255, 255, 255, 0.7), 0 0 0 0.3rem rgba(150, 170, 200, 0.14);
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
