<script>
  // Rank points of the own person, not for whoever watches, and where the story of both gangs stands
  let { match, L } = $props();

  const final = $derived(match.final);
  const own = $derived(final.people.find((row) => row.place === match.place)?.points ?? 0);
  const story = $derived(final.story && (match.side === 2 ? { score: `${final.story.b} : ${final.story.a}`, plus: final.story.plusB } : { score: `${final.story.a} : ${final.story.b}`, plus: final.story.plusA }));
</script>

<span class="points">
  {#if match.place === 0}{""}{:else if final.ranked}<span>{L.points_rank} <b class:good={own > 0}>{own > 0 ? `+${own}` : own}</b></span>{:else}<span>{L.points_none}</span>{/if}
  {#if story}<span>{final.story.name} <b class:good={story.plus > 0 && match.place > 0}>{story.score}</b></span>{/if}
</span>

<style>
  .points {
    display: flex;
    align-items: baseline;
    gap: calc(30 * var(--u));
    font: 400 calc(18 * var(--u)) / 1.5 var(--font-body);
    color: #cfd6e2;
  }
  b {
    font: 600 calc(20 * var(--u)) / 1.5 var(--font-head);
    color: #fff;
  }
  .good {
    color: #6fe3a8;
  }
</style>
