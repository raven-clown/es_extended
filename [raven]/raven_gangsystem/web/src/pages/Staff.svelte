<script>
  import { onMount } from "svelte";
  import { app } from "../lib/store.svelte.js";
  import { deedText, office } from "../lib/logic.js";

  const t = $derived(app.t);
  let data = $state.raw(null);

  onMount(async () => (data = (await app.look("staff")) || { people: [], grades: [] }));

  // A right of something that is off is not in the table
  const NEEDS = { wait: "wait", protect: "protect" };
  const rights = $derived(app.config.council.rights.filter((name) => !NEEDS[name] || app.on(NEEDS[name])));

  const last = (p) => (p.last ? [deedText(app.config, p.last, t, app.dates), p.last.tag, app.dates.stamp(p.last.at)].filter(Boolean).join(", ") : t.staff_none);
</script>

<div class="scroll lines">
  {#each data?.people || [] as p, i (i)}
    <div class="row worker" class:short={app.council === 0}>
      <i class="dot" class:on={p.on}></i>
      <span class="cut">{p.name}</span>
      <span class="muted cut">{p.grade}</span>
      {#if app.council > 0}<span class="muted cut end">{last(p)}</span>{/if}
    </div>
  {:else}
    <p class="empty">{data ? t.staff_empty : t.loading}</p>
  {/each}
  {#if data?.grades.length > 0}
    <div class="group-name">{t.staff_grades}</div>
    <table class="ranks">
      <thead><tr><th></th>{#each data.grades as g (g.job + g.grade)}<th><strong>{g.label}</strong></th>{/each}</tr></thead>
      <tbody>
        {#each rights as name (name)}
          <tr>
            <td>{t[`council_${name}`]}</td>
            {#each data.grades as g (g.job + g.grade)}
              {@const can = office(app.config, g.mask, name)}
              <td class:no={!can}>{can ? t.can_yes : t.can_no}</td>
            {/each}
          </tr>
        {/each}
      </tbody>
    </table>
  {/if}
</div>

<style>
  .worker {
    grid-template-columns: 3rem minmax(0, 1fr) 24rem 50rem;
  }

  .worker.short {
    grid-template-columns: 3rem minmax(0, 1fr) 24rem;
  }

  .worker .dot {
    margin-left: 0.4rem;
  }
</style>
