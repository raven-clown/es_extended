<script>
  import Badge from "../Badge.svelte";
  import GangPick from "./GangPick.svelte";
  import Stepper from "./Stepper.svelte";
  import Switch from "../Switch.svelte";
  import { ask, clockNow, create, desk, to } from "../../lib/desk.svelte.js";
  import { app } from "../../lib/store.svelte.js";
  import { between, dayText, hhmm, minuteOf, over, shift, step } from "../../lib/plans.js";
  import { pair } from "../../lib/shade.js";
  import { KIT, MODE, plan, problem } from "../../lib/rooms.js";
  import { more } from "../../lib/scroll.js";
  import { fill, length } from "../../lib/text.js";

  let { L } = $props();

  const draft = $derived(desk.draft);
  const config = $derived(app.config);
  const features = $derived(config.features);
  const nobody = $derived({ id: 0, name: L.citizens, tag: "?" });
  const sides = $derived([draft.mode === MODE.open ? { name: L.side_1, tag: "1" } : draft.a, draft.mode === MODE.gangs ? draft.b : draft.mode === MODE.citizens ? nobody : { name: L.side_2, tag: "2" }]);
  const shades = $derived(pair(sides[0]?.color, sides[1]?.color, config.colors));
  const story = $derived(draft.mode === MODE.gangs && draft.a && draft.b ? desk.stories[`${draft.a.id}:${draft.b.id}`] : undefined);
  // Kept while the page fades, once it is planned there is none
  const when = $derived(desk.later ? desk.when : null);
  const clock = $derived(when ? clockNow() : null);
  const wrong = $derived(problem(draft) ?? (when && over(when, clock.today, clock.minute) ? "plan_over" : null));
  const last = $derived(when ? shift(clock.today, config.schedule.days) : 0);
  const near = (next) => between(clock.today, next.day) >= 0 && next.day <= last && !over(next, clock.today, clock.minute);
  const duel = $derived(desk.challenge);
  const may = $derived(duel ? config.challenge : { rank: config.points.on, story: config.story });
  const choices = (i) => (duel && desk.gangs ? desk.gangs.filter((gang) => (i === 0 ? desk.me.leads.includes(gang.id) : !desk.me.gangs.includes(gang.id))) : desk.gangs);
  const TEXT = { [MODE.gangs]: "mode_gangs", [MODE.citizens]: "mode_citizens", [MODE.open]: "mode_open" };
  let other = $state(false);

  $effect(() => {
    if (may.story && draft.mode === MODE.gangs && draft.a && draft.b && story === undefined) ask("story", draft.a.id, draft.b.id);
  });

  function mode(value) {
    draft.mode = value;
    const worth = config.points.modes[value - 1];
    if (worth) Object.assign(draft, worth);
  }

  // Seconds and counts go up and down in the steps of the config
  const steps = $derived(
    [
      { name: "need", label: L.need, range: config.room.need, text: String(draft.need) },
      { name: "time", label: L.time, range: config.room.time, text: length(draft.time, L) },
      { name: "field", label: L.field, range: config.breaks.limits, text: length(draft.field, L) },
      { name: "base", label: L.base, range: config.breaks.limits, text: length(draft.base, L) },
      { name: "final", label: L.final, range: config.breaks.limits, text: length(draft.final, L) },
      features.revive && { name: "revives", label: L.revives, range: config.room.revives, text: draft.revives > 0 ? fill(L.revives_value, draft.revives) : L.none },
    ].filter(Boolean),
  );
  const move = ({ name, range }, by) => (draft[name] = Math.max(range.least, Math.min(range.most, draft[name] + by * range.step)));
  const lockers = $derived(draft.mode === MODE.open ? 2 : 4);
  $effect(() => {
    if (draft.locker > lockers) draft.locker = lockers;
  });

  const kits = $derived(config.kits);
  const inside = (kit) => [...kit.weapons.map((code) => config.weapons[code - 1].label), kit.armour && fill(L.kit_armour, kit.armour)].filter(Boolean).join(", ");

  const resize = (value) => {
    const n = Math.trunc(Number(value));
    if (Number.isFinite(n)) draft.size = Math.max(config.room.size.least, Math.min(config.room.size.most, n));
  };
</script>

<div class="create">
  <div class="left" use:more>
    {#if !duel}
    <div class="modes">
      {#each draft.modes as value (value)}
        <button type="button" class="pickable" class:on={draft.mode === value} onclick={() => mode(value)}>
          <span class="pairs">
            <Badge side={value === MODE.open ? { tag: "1" } : (draft.a ?? { tag: "A" })} size={36} tone={value === MODE.open ? "#6b7690" : shades[0].main} />
            <Badge side={value === MODE.gangs ? (draft.b ?? { tag: "B" }) : { tag: value === MODE.open ? "2" : "?" }} size={36} tone={value === MODE.gangs ? shades[1].main : "#6b7690"} />
          </span>
          <span><b>{L[TEXT[value]]}</b><small>{L[`${TEXT[value]}_hint`]}</small></span>
        </button>
      {/each}
    </div>
    {/if}

    <div class="versus" style="--a:{shades[0].raw.join(',')};--b:{shades[1].raw.join(',')}">
      {#each sides as side, i (i)}
        {@const free = draft.mode !== MODE.open && (i === 0 ? !duel || desk.me.leads.length > 1 : draft.mode === MODE.gangs)}
        <div class="team" class:right={i === 1}>
          <Badge side={side ?? { tag: i ? "B" : "A" }} size={78} tone={side ? shades[i].main : "#4a5367"} />
          <div class="who"><b class:empty={!side}>{side?.name ?? L.no_side}</b><span>{side?.online !== undefined ? fill(L.online, side.online) : " "}</span></div>
          {#if free}<GangPick gangs={choices(i)} value={side} taken={i ? draft.a : draft.b} right={i === 1} {L} onpick={(gang) => (draft[i ? "b" : "a"] = gang)} />{/if}
        </div>
        {#if i === 0}<small>{L.vs}</small>{/if}
      {/each}
    </div>

    <h3>{L.size}</h3>
    <div class="sizes">
      {#each config.room.sizes as size (size)}<button type="button" class="pickable" class:on={draft.size === size && !other} onclick={() => ((draft.size = size), (other = false))}>{size}</button>{/each}
      <label class="pickable" class:on={other || !config.room.sizes.includes(draft.size)}><span>{L.size_other}</span><input inputmode="numeric" maxlength="2" value={draft.size} onfocus={(e) => ((other = true), e.target.select())} onblur={(e) => (resize(e.target.value), (e.target.value = draft.size), (other = false))} onkeydown={(e) => e.key === "Enter" && e.target.blur()} /></label>
    </div>

    <h3>{L.arena}</h3>
    <div class="arenas">
      {#each config.arenas as arena, i (i)}
        {@const map = plan(arena)}
        <button type="button" class="pickable" class:on={draft.arena === i + 1} onclick={() => (draft.arena = i + 1)}>
          <svg viewBox="0 0 100 100" aria-hidden="true">
            <path d="M-60 20H160M-60 50H160M-60 80H160M20 -10V130M50 -10V130M80 -10V130" stroke="rgba(255,255,255,.05)" />
            <circle cx="50" cy="50" r={map.ring} fill="rgba(255,255,255,.05)" stroke="rgba(255,255,255,.42)" stroke-width="1.3" />
            {#each map.bases as base, side (side)}<circle cx={base.x} cy={base.y} r={Math.max(12, map.base)} fill={shades[side].main} fill-opacity=".62" stroke={shades[side].high} stroke-width="1.2" />{/each}
          </svg>
          <b>{arena.name}</b>
        </button>
      {/each}
    </div>

    <h3 class="split">{L.weapons}{#if features.lock}<button type="button" class="act" class:away={draft.weapons === KIT} disabled={draft.weapons === KIT} onclick={() => to("limits")}>{L.weapon_lock}</button>{/if}</h3>
    <div class="weapons">
      {#each [L.weapons_melee, L.weapons_all, ...(kits.length > 0 ? [L.weapons_kit] : [])] as text, i (i)}<button type="button" class="pickable" class:on={draft.weapons === i + 1} onclick={() => (draft.weapons = i + 1)}>{text}</button>{/each}
    </div>
    {#if kits.length > 0}
      <div class="kits" class:away={draft.weapons !== KIT} inert={draft.weapons !== KIT}>
        {#each kits as kit, i (i)}<button type="button" class="pickable" class:on={draft.kit === i + 1} onclick={() => (draft.kit = i + 1)}><b>{kit.name}</b><small>{inside(kit)}</small></button>{/each}
      </div>
    {/if}
  </div>

  <div class="rules">
    <b class="title">{L.rules}</b>
    <div class="options" use:more>
      {#if when}
        <div class="option"><span>{L.plan_day}</span><Stepper width={150} text={dayText(when.day, clock.today, L)} label={L.plan_day} less={when.day > clock.today} more={when.day < last} onless={() => (desk.when.day = shift(when.day, -1))} onmore={() => (desk.when.day = shift(when.day, 1))} /></div>
        <div class="option"><span>{L.plan_time}</span><Stepper width={74} text={hhmm(when.minute)} label={L.plan_time} less={near(step(when, -1))} more={near(step(when, 1))} onless={() => (desk.when = step(when, -1))} onmore={() => (desk.when = step(when, 1))} onedit={(text) => (desk.when.minute = minuteOf(text) ?? when.minute)} /></div>
        {#if config.schedule.note > 0}<div class="option last"><span>{L.plan_note}</span><input class="field" bind:value={desk.when.note} placeholder={L.plan_note_hint} maxlength={config.schedule.note} /></div>{/if}
      {/if}
      {#each steps as step (step.name)}
        <div class="option"><span>{step.label}</span><Stepper text={step.text} label={step.label} less={draft[step.name] > step.range.least} more={draft[step.name] < step.range.most} onless={() => move(step, -1)} onmore={() => move(step, 1)} /></div>
      {/each}
      {#if features.locker}
        <div class="option"><span>{L.locker}</span><Stepper text={L[`locker_${draft.weapons === KIT ? 1 : draft.locker}`]} label={L.locker} less={draft.weapons !== KIT && draft.locker > 1} more={draft.weapons !== KIT && draft.locker < lockers} onless={() => (draft.locker -= 1)} onmore={() => (draft.locker += 1)} /></div>
      {/if}
      {#if !desk.later && !duel}<div class="option"><span>{L.auto}</span><Switch on={draft.auto} label={L.auto} onchange={(on) => (draft.auto = on)} /></div>{/if}
      {#if features.call && draft.mode !== MODE.open}<div class="option"><span>{L.call}</span><Switch on={draft.call} label={L.call} onchange={(on) => (draft.call = on)} /></div>{/if}
      {#if features.friendly}<div class="option"><span>{L.friendly}</span><Switch on={draft.friendly} label={L.friendly} onchange={(on) => (draft.friendly = on)} /></div>{/if}
      {#if features.spectate}<div class="option"><span>{L.spectate}</span><Switch on={draft.spectate} label={L.spectate} onchange={(on) => (draft.spectate = on)} /></div>{/if}
      {#if features.password && draft.mode === MODE.open}<div class="option"><span>{L.password}</span><input class="field" bind:value={draft.password} placeholder={L.password_hint} maxlength="24" /></div>{/if}
      {#if may.story && draft.mode === MODE.gangs}
        <div class="option high"><span>{L.story}<small>{story ? `${story.name} ${story.a} : ${story.b}` : L.no_story}</small></span><Switch on={draft.story && Boolean(story)} disabled={!story} label={L.story} onchange={(on) => (draft.story = on)} /></div>
      {/if}
      {#if config.points.on && may.rank && draft.mode !== MODE.open}
        <div class="option"><span>{L.rank}</span><Switch on={draft.rank} label={L.rank} onchange={(on) => (draft.rank = on)} /></div>
        {#if config.points.change && !duel}
          <div class="worth" class:off={!draft.rank}>
            {#each [["win", L.rank_win], ["draw", L.rank_draw], ["lose", L.rank_lose]] as [name, label] (name)}
              <span><small>{label}</small><Stepper width={34} text={String(draft[name])} {label} less={draft.rank && draft[name] > 0} more={draft.rank && draft[name] < config.points.most} onless={() => (draft[name] -= 1)} onmore={() => (draft[name] += 1)} /></span>
            {/each}
          </div>
        {/if}
      {/if}
    </div>
    <button type="button" class="act go big" disabled={Boolean(wrong) || desk.busy} onclick={create}>{wrong ? L[wrong] : duel ? L.challenge_send : desk.later ? L.add_plan : L.create_now}</button>
  </div>
</div>

<style>
  .create {
    position: absolute;
    inset: calc(22 * var(--u)) calc(26 * var(--u)) calc(24 * var(--u));
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(430 * var(--u));
    gap: calc(28 * var(--u));
  }
  .left {
    min-height: 0;
    overflow-y: auto;
  }
  .pickable {
    border: 0;
    border-radius: calc(14 * var(--u));
    background: var(--glass-card);
    color: var(--text-2);
    font: 600 calc(16 * var(--u)) / 1.5 var(--font-head);
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease), box-shadow var(--dur-fast) var(--ease);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .pickable:hover {
    color: var(--text);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.24);
  }
  .on,
  .on:hover {
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.5), rgba(var(--accent-rgb), 0.2) 60%, rgba(5, 12, 20, 0.6));
    color: #ffffff;
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent), 0 0 0 calc(3 * var(--u)) rgba(150, 170, 200, 0.12);
  }
  .on small {
    color: var(--text);
  }
  .modes {
    display: flex;
    gap: calc(10 * var(--u));
  }
  .modes button {
    flex: 1;
    display: flex;
    align-items: center;
    gap: calc(14 * var(--u));
    height: calc(96 * var(--u));
    padding: 0 calc(16 * var(--u));
    text-align: left;
  }
  .modes b {
    display: block;
    color: var(--text);
  }
  .modes small {
    font: 400 calc(14 * var(--u)) / 1.45 var(--font-body);
    color: var(--text-2);
  }
  .pairs {
    display: flex;
    flex: none;
  }
  .pairs :global(.badge:last-child) {
    margin-left: calc(-10 * var(--u));
  }
  .versus {
    position: relative;
    z-index: 2;
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(50 * var(--u)) minmax(0, 1fr);
    align-items: center;
    height: calc(148 * var(--u));
    margin: calc(14 * var(--u)) 0 calc(20 * var(--u));
    padding: 0 calc(26 * var(--u));
    border-radius: calc(18 * var(--u));
    background: radial-gradient(60% 130% at 0 50%, rgba(var(--a), 0.62), transparent), radial-gradient(60% 130% at 100% 50%, rgba(var(--b), 0.56), transparent), rgba(3, 5, 9, 0.5);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .versus:first-child {
    margin-top: 0;
  }
  .versus > small {
    text-align: center;
    font: 600 calc(18 * var(--u)) / 1.5 var(--font-head);
    color: var(--text-2);
  }
  .team {
    display: flex;
    align-items: center;
    gap: calc(16 * var(--u));
    min-width: 0;
  }
  .right {
    flex-direction: row-reverse;
    text-align: right;
  }
  .who {
    min-width: 0;
  }
  .who b {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(25 * var(--u)) / 1.45 var(--font-head);
  }
  .who .empty {
    color: var(--text-2);
  }
  .who span {
    font: 400 calc(15 * var(--u)) / 1.5 var(--font-body);
    color: var(--text-2);
  }
  h3 {
    display: flex;
    align-items: center;
    justify-content: space-between;
    margin: 0 0 calc(8 * var(--u));
    font: 600 calc(15.5 * var(--u)) / 1.5 var(--font-head);
    color: var(--text-2);
  }
  .split .act {
    height: calc(34 * var(--u));
  }
  .sizes,
  .weapons {
    display: grid;
    grid-auto-flow: column;
    grid-auto-columns: 1fr;
    gap: calc(10 * var(--u));
    margin-bottom: calc(16 * var(--u));
  }
  .weapons {
    margin-bottom: 0;
  }
  .sizes > *,
  .weapons > * {
    border-radius: 999px;
    height: calc(46 * var(--u));
  }
  .split .act,
  .kits {
    transition: opacity 250ms var(--ease);
  }
  .split .away,
  .kits.away {
    opacity: 0;
    pointer-events: none;
  }
  .kits {
    display: grid;
    grid-template-columns: repeat(3, minmax(0, 1fr));
    gap: calc(10 * var(--u));
    margin-top: calc(10 * var(--u));
  }
  .kits button {
    height: calc(62 * var(--u));
    padding: 0 calc(14 * var(--u));
    text-align: left;
  }
  .kits b,
  .kits small {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  .kits b {
    font: 600 calc(16 * var(--u)) / 1.45 var(--font-head);
    color: var(--text);
  }
  .kits small {
    font: 400 calc(14 * var(--u)) / 1.45 var(--font-body);
  }
  label {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: calc(8 * var(--u));
  }
  label span {
    font: 400 calc(14 * var(--u)) / 1.5 var(--font-body);
  }
  label input {
    width: calc(30 * var(--u));
    padding: 0;
    border: 0;
    outline: none;
    background: transparent;
    color: inherit;
    font: inherit;
    text-align: center;
  }
  .arenas {
    display: grid;
    grid-template-columns: repeat(5, 1fr);
    gap: calc(10 * var(--u));
    margin-bottom: calc(14 * var(--u));
  }
  .arenas button {
    position: relative;
    height: calc(152 * var(--u));
    padding: 0;
    overflow: hidden;
  }
  .arenas svg {
    display: block;
    width: calc(92 * var(--u));
    height: calc(92 * var(--u));
    margin: 0 auto calc(34 * var(--u));
    overflow: visible;
  }
  .arenas b {
    position: absolute;
    left: 0;
    right: 0;
    bottom: calc(7 * var(--u));
    padding: 0 calc(12 * var(--u));
    text-align: left;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
    font: 600 calc(15 * var(--u)) / 1.6 var(--font-head);
  }
  .rules {
    display: flex;
    flex-direction: column;
    min-height: 0;
    padding: calc(16 * var(--u)) calc(22 * var(--u)) calc(20 * var(--u));
    border-radius: calc(18 * var(--u));
    background: var(--glass-panel);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge), inset 0 calc(14 * var(--u)) calc(28 * var(--u)) calc(-18 * var(--u)) rgba(0, 0, 0, 0.9);
  }
  .title {
    margin-bottom: calc(6 * var(--u));
    font: 600 calc(19 * var(--u)) / 1.5 var(--font-head);
  }
  .options {
    flex: 1;
    min-height: 0;
    overflow-y: auto;
  }
  .option {
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: calc(12 * var(--u));
    height: calc(42 * var(--u));
    border-top: 1px solid var(--line);
    font-size: calc(15.5 * var(--u));
  }
  .option:first-child {
    border-top: 0;
  }
  .option small {
    display: block;
    font-size: calc(14 * var(--u));
    color: var(--muted);
  }
  .last {
    height: calc(50 * var(--u));
  }
  .high {
    height: calc(56 * var(--u));
  }
  .last .field.field {
    width: calc(250 * var(--u));
  }
  .option .field {
    width: calc(180 * var(--u));
    height: calc(34 * var(--u));
  }
  .worth {
    display: flex;
    justify-content: space-between;
    padding: calc(4 * var(--u)) 0 calc(10 * var(--u));
    transition: opacity 250ms var(--ease);
  }
  .worth small {
    display: block;
    margin-bottom: calc(2 * var(--u));
    text-align: center;
    font-size: calc(14 * var(--u));
    color: var(--muted);
  }
  .off {
    opacity: 0.4;
  }
  .big {
    flex: none;
    height: calc(54 * var(--u));
    margin-top: calc(14 * var(--u));
    font-size: calc(17.5 * var(--u));
  }
</style>
