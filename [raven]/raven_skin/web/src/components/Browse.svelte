<script>
  import Icon from "./Icon.svelte";
  import Part from "./Part.svelte";
  import Tabs from "./Tabs.svelte";
  import { more } from "../lib/scroll.js";
  import { changes, go, partName, partNow, t, ui } from "../lib/ui.svelte.js";

  // The parts next to the page of the one that is open. A page that was open once stays, with its place and what was typed
  const GROUPS = ["body", "face", "hair", "clothes", "extras"];
  const MANY = 12;

  const groups = $derived(GROUPS.filter((name) => ui.parts.some((part) => part.group === name)));
  const grouped = $derived(ui.parts.length > MANY && groups.length > 1);
  const now = $derived(partNow());
  const shown = $derived(grouped ? ui.parts.filter((part) => part.group === now?.group) : ui.parts);
  const at = $derived(Math.max(0, shown.findIndex((part) => part.name === now?.name)));
  const dirty = $derived(changes());

  let seen = $state([]);
  let pages = $state({});
  let last = {};
  $effect(() => {
    if (!now) return;
    last[now.group] = now.name;
    if (!seen.includes(now.name)) seen.push(now.name);
  });

  const group = (name) => go(last[name] ?? ui.parts.find((part) => part.group === name).name);
  export const step = (by) => pages[now?.name]?.step(by);
</script>

<div class="browse" class:grouped>
  {#if grouped}
    <div class="groups"><Tabs items={groups.map((name) => ({ name, label: ui.locale.groups?.[name] ?? name }))} value={now.group} onchange={group} flat={ui.mode === "staff"} /></div>
  {/if}
  <nav class="fade" use:more>
    <div class="list" style="--at:{at}">
      <span class="mark"></span>
      {#each shown as part (part.name)}
        <button type="button" aria-pressed={part.name === now?.name} onclick={() => go(part.name)}>
          <Icon name={part.name} size={25} /><span class="cut">{partName(part.name)}</span>
          <i class:on={part.rows.some((row) => row.key in dirty)}></i>
        </button>
      {/each}
    </div>
  </nav>
  <div class="well pages">
    {#each ui.parts.filter((part) => seen.includes(part.name)) as part (part.name)}
      <div class="page" class:on={part.name === now?.name} inert={part.name !== now?.name}><Part {part} live={part.name === now?.name} bind:this={pages[part.name]} /></div>
    {/each}
  </div>
</div>

<style>
  .browse {
    display: grid;
    grid-template: minmax(0, 1fr) / calc(92 * var(--u)) minmax(0, 1fr);
    gap: calc(12 * var(--u));
    height: 100%;
  }
  .grouped {
    grid-template-rows: auto minmax(0, 1fr);
  }
  .groups {
    grid-column: 1 / -1;
  }
  nav {
    min-height: 0;
    overflow-y: auto;
  }
  .list {
    --one: calc(70 * var(--u));
    position: relative;
    display: grid;
    grid-auto-rows: var(--one);
  }
  .mark {
    position: absolute;
    top: 0;
    left: 0;
    right: 0;
    height: calc(var(--one) - 4 * var(--u));
    border-radius: calc(14 * var(--u));
    background: linear-gradient(180deg, rgba(var(--accent-rgb), 0.5), rgba(var(--accent-rgb), 0.2) 60%, rgba(5, 12, 20, 0.6));
    transform: translateY(calc(var(--at) * var(--one)));
    transition: transform var(--dur) var(--ease);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--accent);
  }
  nav button {
    position: relative;
    display: grid;
    align-content: center;
    justify-items: center;
    gap: calc(5 * var(--u));
    grid-template-columns: minmax(0, 1fr);
    height: calc(var(--one) - 4 * var(--u));
    padding: 0 calc(4 * var(--u));
    border: 0;
    border-radius: calc(14 * var(--u));
    background: none;
    color: var(--muted);
    font-size: calc(13.5 * var(--u));
    cursor: pointer;
    transition: color var(--dur) var(--ease);
  }
  nav button:hover,
  nav button[aria-pressed="true"] {
    color: var(--text);
  }
  nav button span {
    max-width: 100%;
    line-height: 1.4;
  }
  nav button :global(svg) {
    transition: color var(--dur) var(--ease);
  }
  nav button[aria-pressed="true"] :global(svg) {
    color: var(--lit);
  }
  i {
    position: absolute;
    top: calc(9 * var(--u));
    right: calc(20 * var(--u));
    width: calc(8 * var(--u));
    height: calc(8 * var(--u));
    border-radius: 50%;
    background: var(--accent);
    opacity: 0;
    transform: scale(0.5);
    transition:
      opacity var(--dur) var(--ease),
      transform var(--dur) var(--ease);
  }
  i.on {
    opacity: 1;
    transform: none;
  }
  .pages {
    position: relative;
    overflow: hidden;
  }
  .page {
    position: absolute;
    inset: 0;
    opacity: 0;
    visibility: hidden;
    transform: translateY(calc(6 * var(--u)));
    transition:
      opacity var(--dur-fast) var(--ease),
      transform var(--dur) var(--ease),
      visibility 0s var(--dur-fast);
  }
  .page.on {
    opacity: 1;
    visibility: visible;
    transform: none;
    transition:
      opacity var(--dur) var(--ease),
      transform var(--dur) var(--ease),
      visibility 0s;
  }
</style>
