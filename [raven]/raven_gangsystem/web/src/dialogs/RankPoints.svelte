<script>
  import Tabs from "../components/Tabs.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill } from "../lib/logic.js";

  // Give or take points by hand. Without a holder it is a citizen by the id of the player
  let { dialog } = $props();

  const t = $derived(app.t);
  const { board, holder } = dialog;
  const { groups, most, reason: longest } = app.config.ranking;
  let way = $state("plus");
  let player = $state("");
  let count = $state("");
  let group = $state(groups[0].name);
  let reason = $state("");

  const whole = (text) => (/^\d{1,9}$/.test(text.trim()) ? Number(text) : 0);
  const points = $derived(whole(count));
  const ready = $derived(points > 0 && points <= most && reason.trim() !== "" && (!!holder || whole(player) > 0));

  async function run() {
    if (!ready || app.busy) return;
    const given = { points: way === "plus" ? points : -points, group, reason: reason.trim() };
    if (holder) given.id = holder.id;
    else given.player = whole(player);
    if (!(await app.act("o_points", board, given))) return;
    app.rankTurn++;
    if (app.dialog === dialog) app.dialog = null;
  }

  const enter = (event) => event.key === "Enter" && run();
</script>

<h2>{holder ? fill(t.rank_give_title, { name: holder.name }) : t.rank_give_id_title}</h2>
<div class="fields">
  <Tabs items={[{ id: "plus", label: t.rank_plus }, { id: "minus", label: t.rank_minus }]} value={way} onchange={(id) => (app.sound(), (way = id))} wide />
  <div class:two={!holder}>
    {#if !holder}
      <div>
        <div class="label">{t.rank_player}</div>
        <label class="field"><input type="text" inputmode="numeric" maxlength="5" bind:value={player} onkeydown={enter} /></label>
      </div>
    {/if}
    <div>
      <div class="label">{t.rank_count}</div>
      <label class="field"><input type="text" inputmode="numeric" maxlength="9" bind:value={count} onkeydown={enter} /></label>
    </div>
  </div>
  {#if groups.length > 1}
    <div>
      <div class="label">{t.rank_group}</div>
      <div class="picks">
        {#each groups as one (one.name)}
          <button type="button" class="pick" class:chosen={one.name === group} onclick={() => (app.sound(), (group = one.name))}>{one.label}</button>
        {/each}
      </div>
    </div>
  {/if}
  <div>
    <div class="label">{t.rank_reason}</div>
    <label class="field"><input type="text" maxlength={longest} spellcheck="false" bind:value={reason} onkeydown={enter} /></label>
  </div>
</div>
<div class="ends">
  <button type="button" class="btn" onclick={() => app.back()}>{t.cancel}</button>
  <button type="button" class="btn" class:main-one={way === "plus"} class:bad={way === "minus"} disabled={!ready || app.busy} onclick={run}>{t[`rank_${way}`]}</button>
</div>
