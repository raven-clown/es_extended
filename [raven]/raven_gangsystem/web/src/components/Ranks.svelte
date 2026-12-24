<script>
  import Switch from "./Switch.svelte";
  import { app } from "../lib/store.svelte.js";
  import { draftOf, rankDraft, rankRows, rightLabel, sameDraft, withRight } from "../lib/logic.js";

  let { gang } = $props();

  const t = $derived(app.t);
  const rows = $derived(rankRows(app.config, gang));
  const saved = $derived(JSON.stringify(rankDraft(app.config, gang)));

  let draft = $state([]);
  let from = "";

  // Somebody else can change them meanwhile. What is not saved here gives way
  $effect(() => {
    if (saved !== from) {
      from = saved;
      draft = JSON.parse(saved);
    }
  });

  const shown = $derived(rows.flatMap((group) => group.rights.map((right) => right.name)));
  const changed = $derived(draft.length > 0 && !sameDraft(draft, JSON.parse(saved), shown));

  function turn(rank, right, on) {
    app.sound();
    rank.rights = withRight(rank.rights, right, on);
  }
</script>

<div class="scroll lines">
  <table class="ranks stays">
    <thead>
      <tr>
        <th></th>
        {#each draft as rank (rank.name)}
          <th>
            {#if rank.label === null}
              <strong>{t.reserve}</strong>
            {:else if app.viewOnly}
              <strong>{rank.label}</strong>
            {:else}
              <label class="field"><input type="text" maxlength="20" aria-label={t.ranks_name} bind:value={rank.label} /></label>
            {/if}
          </th>
        {/each}
      </tr>
    </thead>
    <tbody>
      {#each rows as group (group.name)}
        <tr class="kind"><td colspan={draft.length + 1}>{t[`group_${group.name}`] || group.name}</td></tr>
        {#each group.rights as right (right.name)}
          <tr>
            <td>{rightLabel(right, t)}</td>
            {#each draft as rank, i (rank.name)}
              <td><Switch on={rank.rights.includes(right.name)} locked={i === 0 || app.viewOnly} label={rightLabel(right, t)} onchange={(on) => turn(rank, right.name, on)} /></td>
            {/each}
          </tr>
        {/each}
      {/each}
    </tbody>
  </table>
</div>
<div class="foot">
  <span class="muted">{t.ranks_hint}</span>
  {#if changed && !app.viewOnly}
    <div class="right">
      <button type="button" class="btn" onclick={() => (draft = JSON.parse(saved))}>{t.cancel}</button>
      <button type="button" class="btn main-one" disabled={app.busy} onclick={() => app.act("ranks", gang.id, draftOf(draft))}>{t.save}</button>
    </div>
  {/if}
</div>
