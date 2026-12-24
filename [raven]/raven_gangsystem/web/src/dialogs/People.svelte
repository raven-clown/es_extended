<script>
  import { onMount } from "svelte";
  import { app } from "../lib/store.svelte.js";

  // Who joins: asked by a member, or taken in by the council right away
  let { dialog } = $props();

  const t = $derived(app.t);
  const { gang } = dialog;
  const add = dialog.kind === "add";
  const byId = add || app.config.invite?.id;
  const past = app.on("profile") && (add || (app.config.leaderPast && app.own?.me.rank === 1));

  let people = $state.raw(null);
  let done = $state.raw([]);
  let id = $state("");

  onMount(async () => (people = (await app.look("near")) || []));

  const wanted = $derived(/^\d{1,5}$/.test(id.trim()) ? Number(id) : null);

  async function run(playerId) {
    if (!(await app.act(add ? "o_add" : "invite", gang.id, playerId))) return;
    done = [...done, playerId];
    id = "";
  }
</script>

<h2>{add ? t.add_title : t.invite_title}</h2>
<div class="fields">
  {#if byId}
    <div>
      <div class="label">{t.invite_id}</div>
      <div class="with-button">
        <label class="field"><input type="text" inputmode="numeric" maxlength="5" bind:value={id} onkeydown={(e) => e.key === "Enter" && wanted && run(wanted)} /></label>
        <button type="button" class="btn main-one" disabled={!wanted || app.busy} onclick={() => run(wanted)}>{add ? t.add : t.invite}</button>
      </div>
    </div>
  {/if}
  <div>
    <div class="label">{t.invite_near}</div>
    <div class="scroll near">
      {#each people || [] as p (p.id)}
        <div class="person">
          <span class="cut">{p.name} <span class="muted">{p.id}</span></span>
          {#if past}<button type="button" class="btn slim" onclick={() => app.ask({ kind: "past", what: "player", id: p.id, name: p.name, from: dialog })}>{t.profile}</button>{:else}<i></i>{/if}
          <button type="button" class="btn slim" disabled={app.busy || done.includes(p.id)} onclick={() => run(p.id)}>{done.includes(p.id) ? (add ? t.add_done : t.invite_sent) : add ? t.add : t.invite}</button>
        </div>
      {:else}
        <p class="muted">{people ? t.invite_nobody : t.loading}</p>
      {/each}
    </div>
  </div>
</div>
<div class="ends"><button type="button" class="btn" onclick={() => app.back()}>{t.close}</button></div>

<style>
  .near {
    max-height: 36rem;
  }
</style>
