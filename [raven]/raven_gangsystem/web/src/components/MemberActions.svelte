<script>
  import Icon from "./Icon.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fill, rankLabel } from "../lib/logic.js";

  // What can be done with one member. prefix is "o_" for the council
  let { gang, member, actions, prefix = "" } = $props();

  const t = $derived(app.t);

  function label(a) {
    if (a.id === "rank") return fill(a.up ? t.promote_to : t.demote_to, { rank: rankLabel(app.config, gang, a.to) });
    if (a.id === "reserve") return a.to ? t.to_reserve : t.to_member;
    return a.id === "lead" ? t.give_lead : t.kick;
  }

  const icon = (a) => (a.id === "rank" ? (a.up ? "up" : "down") : a.id === "reserve" ? "swap" : a.id === "lead" ? "crown" : null);

  function run(a) {
    if (a.id === "kick" || a.id === "lead") return app.ask({ kind: a.id, gang, member, prefix });
    app.act(prefix + a.id, gang.id, member.n, a.to);
  }
</script>

{#each actions as a (a.id + a.to)}
  <button type="button" class="btn" class:bad={a.id === "kick"} disabled={app.busy || a.full} onclick={() => run(a)}>
    {#if icon(a)}<Icon name={icon(a)} />{/if}
    <span class="cut">{label(a)}</span>
  </button>
{/each}
