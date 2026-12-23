<script>
  import Icon from "./Icon.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import { iconName } from "../lib/icons.js";
  import { tooltip } from "../lib/tip.svelte.js";

  // tight leaves the room to the title, the rest of the name is in its tooltip
  let { icon, title, name = "", tag = "", cap = null, stat = null, slots = null, tools = null, tight = false } = $props();

  const ratio = $derived(cap && cap.max > 0 ? Math.min(1, Math.max(0, cap.used / cap.max)) : 0);
  const fmt = (d) => (n) => Number(n).toLocaleString("en-US", { minimumFractionDigits: d, maximumFractionDigits: d });
  const showName = $derived(!!name && String(name).trim().toLowerCase() !== String(title || "").trim().toLowerCase());
</script>

<header class="head">
  <span class="ic"><Icon name={iconName(icon, "bag")} size={17} /></span>
  <div class="names">
    <span class="title" use:tooltip={tight ? { title, lines: showName ? [name] : [] } : null}>{title}</span>
    {#if tag}<span class="tag">{tag}</span>{/if}
    {#if showName && !tight}<span class="name" class:tagged={!!tag}>{name}</span>{/if}
  </div>
  {#if tools}<div class="tools">{@render tools()}</div>{/if}
  {#if cap}
    <div class="cap" class:wide={!!slots} class:tight class:high={ratio >= 0.85} class:full={ratio >= 1}>
      <div class="nums">
        {#if slots}
          <span class="slots" class:none={slots.used >= slots.max}>
            <Icon name="grid" size={11} />
            <SubtleNumber value={slots.used} />
            <span class="of">/ {slots.max}</span>
          </span>
        {/if}
        <span class="used"><SubtleNumber value={cap.used} format={fmt(cap.decimals)} /></span>
        <span class="of">/</span>
        <span class="max"><SubtleNumber value={cap.max} format={fmt(cap.decimals)} /></span>
        {#if cap.unit}<span class="of">{cap.unit}</span>{/if}
      </div>
      <div class="bar"><span class="fill" style="transform:scaleX({ratio})"></span></div>
    </div>
  {:else if stat}
    <div class="stat">
      <SubtleNumber value={stat.value} />
      <span class="unit">{stat.unit}</span>
    </div>
  {/if}
</header>

<style>
  .head {
    display: flex;
    align-items: center;
    gap: calc(10 * var(--u));
    height: calc(40 * var(--u));
    min-width: 0;
  }
  .ic {
    width: calc(34 * var(--u));
    height: calc(34 * var(--u));
    flex-shrink: 0;
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: calc(9 * var(--u));
    background: var(--accent-soft);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(var(--accent-rgb), 0.2);
    color: var(--accent);
  }
  .names {
    flex: 1;
    min-width: 0;
    display: flex;
    align-items: baseline;
    gap: calc(8 * var(--u));
    white-space: nowrap;
    overflow: hidden;
  }
  .title {
    flex: 0 1 auto;
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .name {
    flex: 0 100 auto;
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    font-family: var(--font-head);
    font-size: calc(12 * var(--u));
    font-weight: 500;
    color: var(--muted);
  }
  .tag {
    flex-shrink: 0;
    align-self: center;
    height: calc(18 * var(--u));
    display: inline-flex;
    align-items: center;
    padding: 0 calc(6 * var(--u));
    border-radius: calc(5 * var(--u));
    background: var(--accent-soft);
    color: var(--accent);
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 600;
    font-variant-numeric: tabular-nums;
  }
  .name.tagged::before {
    display: none;
  }
  .name::before {
    content: "";
    display: inline-block;
    width: calc(4 * var(--u));
    height: calc(4 * var(--u));
    margin: 0 calc(8 * var(--u)) calc(2 * var(--u)) 0;
    border-radius: 50%;
    background: var(--faint);
    vertical-align: middle;
  }
  .cap {
    flex-shrink: 0;
    width: calc(132 * var(--u));
    display: flex;
    flex-direction: column;
    align-items: flex-end;
    gap: calc(5 * var(--u));
  }
  .cap.wide {
    width: calc(156 * var(--u));
  }
  .cap.tight {
    width: auto;
    min-width: calc(96 * var(--u));
  }
  .cap.tight .slots {
    margin-right: calc(10 * var(--u));
  }
  .tools {
    flex-shrink: 0;
    display: flex;
    gap: calc(4 * var(--u));
  }
  .slots {
    display: inline-flex;
    align-items: center;
    align-self: center;
    gap: calc(4 * var(--u));
    margin-right: auto;
    font-size: calc(11.5 * var(--u));
    font-weight: 600;
    color: var(--text-2);
    transition: color var(--dur) var(--ease);
  }
  .slots :global(.icon) {
    color: var(--muted);
  }
  .slots.none,
  .slots.none .of {
    color: var(--red);
  }
  .wide .nums {
    width: 100%;
    justify-content: flex-end;
  }
  .nums {
    display: flex;
    align-items: baseline;
    gap: calc(4 * var(--u));
    font-family: var(--font-head);
    font-variant-numeric: tabular-nums;
    white-space: nowrap;
  }
  .used {
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .of,
  .max {
    font-size: calc(11 * var(--u));
    font-weight: 500;
    color: var(--muted);
  }
  .bar {
    width: 100%;
    height: calc(4 * var(--u));
    border-radius: 999px;
    background: var(--surface-3);
    overflow: hidden;
  }
  .fill {
    display: block;
    width: 100%;
    height: 100%;
    border-radius: inherit;
    background: var(--accent);
    transform-origin: left center;
    transition:
      transform var(--subtle-dur) var(--ease),
      background-color var(--dur) var(--ease);
  }
  .high .fill {
    background: var(--warn);
  }
  .full .fill {
    background: var(--red);
  }
  .full .used {
    color: var(--red);
  }
  .stat {
    flex-shrink: 0;
    display: flex;
    align-items: baseline;
    gap: calc(5 * var(--u));
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    color: var(--text);
    white-space: nowrap;
  }
  .unit {
    font-size: calc(11 * var(--u));
    font-weight: 500;
    color: var(--muted);
  }
  /* Three panes on a narrow screen: the room goes to the title */
  @media (max-aspect-ratio: 7/5) {
    :global(.frame.triple) .ic,
    :global(.frame.triple) .name {
      display: none;
    }
  }
  @media (prefers-reduced-motion: reduce) {
    .fill {
      transition: none;
    }
  }
</style>
