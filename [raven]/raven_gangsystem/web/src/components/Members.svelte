<script>
  import MemberActions from "./MemberActions.svelte";
  import Tabs from "./Tabs.svelte";
  import { app } from "../lib/store.svelte.js";
  import { awaySteps, fill, groupsOf, isAway, rightsOf, seenText, standing } from "../lib/logic.js";
  import { rise } from "../lib/motion.js";

  // The list of one gang and the chosen member next to it. office: seen by the council, which sees more
  let { view, actions, office = false } = $props();

  const t = $derived(app.t);
  const columns = $derived(app.config.columns);
  const seen = $derived(columns.seen && app.on("seen", view.gang) && view.members.some((m) => m.seen != null || m.on));
  const steps = $derived(seen ? awaySteps(view.members, app.now) : []);

  let away = $state(0);
  let chosen = $state(null);

  const days = $derived(steps.includes(away) ? away : 0);
  const rows = $derived(view.members.filter((m) => !days || isAway(m, days, app.now)));
  const groups = $derived(groupsOf(app.config, view.gang, rows, t));
  const member = $derived(view.members.find((m) => m.n === chosen) || view.members.find((m) => m.n === view.me?.n) || view.members[0]);
  const can = $derived(member ? rightsOf(app.config, view.gang, member, t) : []);
  const list = $derived(member && !app.viewOnly ? actions(member) : []);
  const past = $derived(member && app.on("profile") && (office || member.n === view.me?.n));

  function choose(m) {
    if (m.n === member?.n) return;
    app.sound();
    chosen = m.n;
  }

  const openPast = () => app.ask({ kind: "past", what: office ? "member" : "me", id: office ? member.n : null, name: member.name });
</script>

{#if steps.length > 0}
  <div class="bar">
    <Tabs items={[{ id: 0, label: t.away_all }, ...steps.map((d) => ({ id: d, label: fill(t.away_days, { days: d }) }))]} value={days} onchange={(d) => (away = d)} />
  </div>
{/if}
<div class="split">
  <div class="scroll">
    {#each groups as group (group.key)}
      <div class="group-name">
        {group.label}
        {#if group.most}<span>{fill(t.count_of, { count: view.gang.spare, most: group.most })}</span>{:else if group.rows.length > 1}<span>{group.rows.length}</span>{/if}
      </div>
      {#each group.rows as m (m.n)}
        <button type="button" class="member" class:chosen={m.n === member?.n} onclick={() => choose(m)}>
          <i class="dot" class:on={m.on}></i>
          <strong class="cut">{m.name}</strong>
          {#if columns.sex}<span class="muted cut">{m.sex === "f" ? t.female : m.sex === "m" ? t.male : ""}</span>{/if}
          {#if columns.joined}<span class="muted cut">{fill(t.joined_on, { date: app.dates.day(m.joined) })}</span>{/if}
          {#if seen}<span class="cut end" class:muted={!m.on}>{seenText(m, app.now, t)}</span>{/if}
        </button>
      {/each}
    {:else}
      <p class="empty">{t.nobody_away}</p>
    {/each}
  </div>
  {#if member}
    {#key member.n}
      <aside class="pane" in:rise={{ y: 0 }}>
        <h2>{member.name}</h2>
        <div class="muted">{standing(app.config, view.gang, member, t)}{member.n === view.me?.n ? `, ${t.member_you.toLowerCase()}` : ""}</div>
        <div class="facts">
          <div><span>{t.member_joined}</span><span class="cut">{app.dates.full(member.joined)}</span></div>
          {#if member.by}<div><span>{t.member_by}</span><span class="cut">{member.by}</span></div>{/if}
          {#if seen}<div><span>{t.member_seen}</span><span class="cut">{member.on ? t.online_now : seenText(member, app.now, t)}</span></div>{/if}
          {#if columns.sex && member.sex}<div><span>{t.member_sex}</span><span>{member.sex === "f" ? t.female : t.male}</span></div>{/if}
        </div>
        <div class="label">{t.member_can}</div>
        <div class="scroll can">
          {#each can as right (right)}<div>{right}</div>{:else}<div class="muted">{t.member_can_nothing}</div>{/each}
        </div>
        {#if past || list.length > 0}
          <div class="stack bottom">
            {#if past}<button type="button" class="btn" onclick={openPast}>{t.profile}</button>{/if}
            <MemberActions gang={view.gang} {member} actions={list} prefix={office ? "o_" : ""} />
          </div>
        {/if}
      </aside>
    {/key}
  {/if}
</div>
