<script>
  import Icon from "./Icon.svelte";
  import { untrack } from "svelte";
  import { Presence } from "../lib/presence.svelte.js";

  // long scrolls and has no second level
  let { at = null, rows = [], onselect, long = false } = $props();

  const menu = new Presence("--dropdown-close-dur", 150);
  const subMenu = new Presence("--dropdown-close-dur", 150);

  let snap = $state(null);
  let el = $state();
  let pos = $state({ left: 0, top: 0, origin: "top-left", flip: false });
  let sub = $state(null);
  let subTop = $state(0);
  let subEl = $state();

  $effect(() => {
    if (!subEl || !sub || !el) return;
    const room = innerHeight - 8 - pos.top - subEl.offsetHeight;
    untrack(() => {
      if (subTop > room) subTop = Math.max(-pos.top + 8, room);
    });
  });

  $effect(() => {
    if (at) {
      snap = { at, rows };
      untrack(() => menu.show());
    } else {
      untrack(() => {
        menu.hide();
        subMenu.hide();
      });
    }
  });

  $effect(() => {
    if (!el || !snap) return;
    const { x, y } = snap.at;
    const w = el.offsetWidth;
    const h = el.offsetHeight;
    const right = x + w > innerWidth - 8;
    const bottom = y + h > innerHeight - 8;
    pos = {
      left: right ? Math.max(8, x - w) : x,
      top: bottom ? Math.max(8, y - h) : y,
      origin: `${bottom ? "bottom" : "top"}-${right ? "right" : "left"}`,
      flip: right || x + w * 2 + 12 > innerWidth,
    };
  });

  $effect(() => {
    snap?.at;
    untrack(() => {
      sub = null;
      subMenu.hide();
    });
  });

  function openSub(row, node) {
    if (!row.children || row.disabled) {
      if (sub) subMenu.hide();
      return;
    }
    if (sub?.id === row.id && subMenu.open) return;
    subTop = node.offsetTop;
    sub = row;
    subMenu.hide();
    subMenu.show();
  }

  function pick(row, e) {
    if (row.disabled) return;
    if (row.children) return openSub(row, e.currentTarget);
    onselect(row.id);
  }
</script>

{#if menu.mounted && snap}
  <div
    class="context-menu t-dropdown"
    class:long
    class:is-open={menu.open}
    class:is-closing={menu.closing}
    data-origin={pos.origin}
    style="left:{pos.left}px;top:{pos.top}px"
    bind:this={el}
    role="menu"
  >
    {#each snap.rows as row (row.id)}
      <div
        class="row"
        class:off={row.disabled}
        class:active={sub?.id === row.id && subMenu.open}
        role="menuitem"
        tabindex="-1"
        onpointerenter={(e) => openSub(row, e.currentTarget)}
        onclick={(e) => pick(row, e)}
      >
        {#if row.icon}<span class="ic"><Icon name={row.icon} size={15} /></span>{/if}
        <span class="text">
          <span class="label">{row.label}</span>
          {#if row.disabled && row.why}<span class="why">{row.why}</span>{:else if row.note}<span class="why">{row.note}</span>{/if}
        </span>
        {#if row.hint}<span class="hint">{row.hint}</span>{/if}
        {#if row.children && !row.disabled}<span class="chev"><Icon name="chev-right" size={13} /></span>{/if}
      </div>
    {/each}

    {#if subMenu.mounted && sub}
      <div
        class="sub t-dropdown"
        class:is-open={subMenu.open}
        class:is-closing={subMenu.closing}
        class:flip={pos.flip}
        data-origin={pos.flip ? "top-right" : "top-left"}
        style="top:{subTop}px"
        bind:this={subEl}
        role="menu"
      >
        {#each sub.children as c (c.value)}
          <div class="row" role="menuitem" tabindex="-1" onclick={() => onselect(sub.id, c.value)}>
            <span class="text"><span class="label">{c.label}</span></span>
            {#if c.hint}<span class="hint">{c.hint}</span>{/if}
          </div>
        {/each}
      </div>
    {/if}
  </div>
{/if}

<style>
  .context-menu {
    position: fixed;
    z-index: 9000;
    min-width: calc(176 * var(--u));
    max-width: calc(240 * var(--u));
    padding: calc(5 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
    border-radius: calc(14 * var(--u));
    background:
      radial-gradient(circle at 0 0, var(--wash), transparent 70%),
      rgba(9, 12, 19, 0.97);
    box-shadow:
      inset 0 0 0 calc(1 * var(--u)) var(--edge),
      0 0 0 calc(3 * var(--u)) var(--frame-ring),
      0 calc(18 * var(--u)) calc(40 * var(--u)) calc(-14 * var(--u)) rgba(0, 0, 0, 0.9);
  }
  .long {
    max-height: calc(320 * var(--u));
    overflow-y: auto;
  }
  .long .row {
    flex-shrink: 0;
  }
  .long .label {
    overflow: hidden;
    text-overflow: ellipsis;
  }
  .sub {
    position: absolute;
    left: calc(100% + 6 * var(--u));
    min-width: calc(150 * var(--u));
    padding: calc(5 * var(--u));
    margin-top: calc(-5 * var(--u));
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
    border-radius: calc(14 * var(--u));
    background:
      radial-gradient(circle at 0 0, var(--wash), transparent 70%),
      rgba(9, 12, 19, 0.97);
    box-shadow:
      inset 0 0 0 calc(1 * var(--u)) var(--edge),
      0 0 0 calc(3 * var(--u)) var(--frame-ring),
      0 calc(18 * var(--u)) calc(40 * var(--u)) calc(-14 * var(--u)) rgba(0, 0, 0, 0.9);
  }
  .sub.flip {
    left: auto;
    right: calc(100% + 6 * var(--u));
  }
  .row {
    display: flex;
    align-items: center;
    gap: calc(9 * var(--u));
    min-height: calc(32 * var(--u));
    padding: calc(5 * var(--u)) calc(9 * var(--u));
    border-radius: calc(10 * var(--u));
    color: var(--text);
    cursor: pointer;
    transition:
      background-color var(--dur-fast) var(--ease),
      color var(--dur-fast) var(--ease);
  }
  .row:hover,
  .row.active {
    background: rgba(var(--accent-rgb), 0.2);
  }
  .row:hover .ic,
  .row.active .ic {
    color: var(--accent);
  }
  .row.off {
    cursor: default;
    color: var(--muted);
  }
  .row.off:hover {
    background: transparent;
  }
  .row.off:hover .ic {
    color: var(--faint);
  }
  .ic {
    display: flex;
    color: var(--muted);
    transition: color var(--dur-fast) var(--ease);
  }
  .text {
    flex: 1;
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
  }
  .label {
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    white-space: nowrap;
  }
  .why {
    font-family: var(--font-body);
    font-size: calc(10 * var(--u));
    line-height: 1.35;
    color: var(--faint);
    white-space: normal;
  }
  .chev {
    display: flex;
    color: var(--faint);
  }
  .hint {
    font-family: var(--font-head);
    font-size: calc(11 * var(--u));
    font-weight: 500;
    font-variant-numeric: tabular-nums;
    color: var(--muted);
  }
</style>
