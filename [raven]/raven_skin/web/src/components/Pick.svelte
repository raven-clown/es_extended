<script>
  import Find from "./Find.svelte";
  import Icon from "./Icon.svelte";
  import Step from "./Step.svelte";
  import Tabs from "./Tabs.svelte";
  import { fold } from "../lib/motion.js";
  import { more } from "../lib/scroll.js";
  import { t, ui } from "../lib/ui.svelte.js";

  // Who may wear a piece. One click adds somebody, how high they have to be stands in their line
  const KINDS = ["job", "gang", "rank", "item"];
  const MOST = 12;

  let { who = $bindable([]) } = $props();

  let kind = $state("job");
  let text = $state("");
  let item = $state("");

  const kinds = $derived(KINDS.filter((name) => name !== "gang" || ui.staff.gangs.length > 0).filter((name) => name !== "rank" || ui.staff.ranks.length > 0));
  const all = $derived({ job: ui.staff.jobs, gang: ui.staff.gangs, rank: ui.staff.ranks }[kind] ?? []);
  const list = $derived(all.filter((one) => `${one.label} ${one.name}`.toLowerCase().includes(text.trim().toLowerCase())));
  const place = (name) => KINDS.indexOf(name) + 1;
  const has = (name) => who.some((row) => row[0] === place(kind) && row[1] === name);
  const full = $derived(who.length >= MOST);

  function toggle(one) {
    if (has(one.name)) who = who.filter((row) => !(row[0] === place(kind) && row[1] === one.name));
    else if (!full) who = [...who, [place(kind), one.name, kind === "job" ? 0 : 1, one.label]];
  }
  function addItem(e) {
    e.preventDefault();
    const name = item.trim();
    if (!name || full) return;
    if (!who.some((row) => row[0] === 4 && row[1] === name)) who = [...who, [4, name, 1, name]];
    item = "";
  }
  const set = (row, level) => (who = who.map((one) => (one === row ? [row[0], row[1], level, row[3]] : one)));

  function gradesOf(row) {
    return ui.staff.jobs.find((job) => job.name === row[1])?.grades ?? [];
  }
  function levelsOf(row) {
    if (row[0] === 1) return { min: 0, max: Math.max(0, ...gradesOf(row).map((grade) => Number(grade.name) || 0), row[2]) };
    if (row[0] === 3) return { min: 1, max: Math.max(row[2], ui.staff.ranks.find((rank) => rank.name === row[1])?.most ?? 1) };
    return { min: 1, max: 9999 };
  }
  const gradeText = (row) => gradesOf(row).find((grade) => Number(grade.name) === row[2])?.label ?? "";
  const words = ["", "grade", "", "level", "count"];
</script>

<div class="pick">
  <h4>{t("who")}<span>{who.length > 1 ? t("who_one") : ""}</span></h4>
  <div class="chosen fade" use:more>
    {#if who.length === 0}<p>{t("who_none")}</p>{/if}
    {#each who as row (`${row[0]} ${row[1]}`)}
      {@const ends = levelsOf(row)}
      <div class="row" transition:fold>
        <div>
          <Icon name={KINDS[row[0] - 1]} size={19} />
          <span class="name"><b class="cut">{row[3] || row[1]}</b>{#if row[0] !== 2}<small class="cut">{t(words[row[0]])}{#if row[0] === 1 && gradeText(row)}: {gradeText(row)}{/if}</small>{/if}</span>
          {#if row[0] !== 2}<Step value={row[2]} min={ends.min} max={ends.max} onstep={(by) => set(row, Math.min(ends.max, Math.max(ends.min, row[2] + by)))} onset={(n) => set(row, n)} label={t(words[row[0]])} />{:else}<span></span>{/if}
          <button type="button" onclick={() => (who = who.filter((one) => one !== row))} aria-label={t("remove")}><Icon name="x" size={16} /></button>
        </div>
      </div>
    {/each}
  </div>

  <Tabs items={kinds.map((name) => ({ name, label: t(`add_${name}`), icon: name }))} value={kind} onchange={(name) => ((kind = name), (text = ""))} />
  {#if kind === "item"}
    <form onsubmit={addItem}>
      <input bind:value={item} maxlength="60" placeholder={t("item_name")} onkeydown={(e) => e.key.startsWith("Arrow") && e.stopPropagation()} />
      <button type="submit" class="act" disabled={!item.trim() || full}><Icon name="plus" />{t("add")}</button>
    </form>
    <div class="list"></div>
  {:else}
    <Find bind:value={text} label={t("pick")} onenter={() => list.length && !has(list[0].name) && toggle(list[0])} />
    <div class="list fade" use:more>
      {#each list as one (one.name)}
        <button type="button" class:on={has(one.name)} onclick={() => toggle(one)}><span class="cut">{one.label}</span><small class="cut">{one.name === one.label ? "" : one.name}</small><Icon name={has(one.name) ? "check" : "plus"} size={17} /></button>
      {:else}
        <p>{t("nothing_to_pick")}</p>
      {/each}
    </div>
  {/if}
</div>

<style>
  .pick {
    display: grid;
    grid-template-columns: minmax(0, 1fr);
    grid-template-rows: auto minmax(0, 1fr) auto auto minmax(0, 1.1fr);
    gap: calc(12 * var(--u));
    height: 100%;
  }
  h4 {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    margin: 0;
    font-size: calc(15 * var(--u));
    font-weight: 600;
  }
  h4 span {
    font-size: calc(14 * var(--u));
    font-weight: 400;
    color: var(--muted);
  }
  .chosen,
  .list {
    min-height: 0;
    overflow-y: auto;
  }
  .row {
    padding-bottom: calc(6 * var(--u));
  }
  .row > div {
    display: grid;
    grid-template-columns: auto minmax(0, 1fr) auto auto;
    align-items: center;
    gap: calc(12 * var(--u));
    height: calc(54 * var(--u));
    padding: 0 calc(8 * var(--u)) 0 calc(14 * var(--u));
    border-radius: calc(16 * var(--u));
    background: rgba(var(--accent-rgb), 0.2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.5);
  }
  .row > div > :global(svg) {
    color: var(--accent);
  }
  .name {
    display: grid;
    min-width: 0;
  }
  b {
    font-size: calc(15.5 * var(--u));
    font-weight: 500;
  }
  small {
    font-size: calc(13.5 * var(--u));
    color: var(--text-2);
  }
  .row button {
    display: grid;
    place-items: center;
    width: calc(32 * var(--u));
    height: calc(32 * var(--u));
    padding: 0;
    border: 0;
    border-radius: 50%;
    background: none;
    color: var(--muted);
    cursor: pointer;
    transition: color var(--dur-fast) var(--ease);
  }
  .row button:hover {
    color: var(--text);
  }
  p {
    margin: calc(20 * var(--u)) 0;
    font-size: calc(14.5 * var(--u));
    text-align: center;
    color: var(--muted);
  }
  form {
    display: grid;
    grid-template-columns: minmax(0, 1fr) auto;
    gap: calc(8 * var(--u));
  }
  input {
    min-width: 0;
    height: calc(38 * var(--u));
    padding: 0 calc(17 * var(--u));
    border: 0;
    border-radius: 999px;
    background: rgba(3, 5, 9, 0.6);
    color: var(--text);
    font-family: var(--font-body);
    font-size: calc(14.5 * var(--u));
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line-strong);
  }
  input::placeholder {
    color: var(--muted);
  }
  form .act {
    height: calc(38 * var(--u));
  }
  .list {
    display: grid;
    align-content: start;
    gap: calc(4 * var(--u));
  }
  .list button {
    display: grid;
    grid-template-columns: minmax(0, 1fr) minmax(0, auto) auto;
    align-items: center;
    gap: calc(12 * var(--u));
    height: calc(42 * var(--u));
    padding: 0 calc(17 * var(--u));
    border: 0;
    border-radius: 999px;
    background: var(--glass-card);
    color: var(--text);
    font-size: calc(15 * var(--u));
    text-align: left;
    cursor: pointer;
    transition: box-shadow var(--dur-fast) var(--ease);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07), inset 0 calc(1 * var(--u)) 0 rgba(255, 255, 255, 0.1);
  }
  .list button:hover {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.26);
  }
  .list small {
    color: var(--muted);
  }
  .list button :global(svg) {
    color: var(--muted);
  }
  .list .on {
    background: rgba(var(--accent-rgb), 0.24);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  .list .on :global(svg) {
    color: var(--accent);
  }
</style>
