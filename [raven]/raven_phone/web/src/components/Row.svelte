<script>
  import Icon from "./Icon.svelte";
  let { label, text = "", value = "", icon = null, go = false, check = false, on = undefined, bad = false, onclick = null, lead = null, disabled = false } = $props();
</script>

<svelte:element this={onclick ? "button" : "div"} class="row" class:act={onclick} class:bad role={on === undefined ? undefined : "switch"} aria-checked={on} disabled={onclick && disabled ? true : undefined} {onclick}>
  {#if lead}{@render lead()}{:else if icon}<i class="mark"><Icon name={icon} size={21} /></i>{/if}
  <span class="mid"><b>{label}</b>{#if text}<small>{text}</small>{/if}</span>
  {#if value !== ""}<em class="cut">{value}</em>{/if}
  {#if on !== undefined}<i class="sw" class:on></i>{/if}
  {#if check}<i class="ok"><Icon name="check" size={22} width={2.4} /></i>{/if}
  {#if go}<i class="go"><Icon name="next1" size={17} width={2.2} /></i>{/if}
</svelte:element>

<style>
  .row {
    display: flex;
    align-items: center;
    gap: 13px;
    width: 100%;
    min-height: 56px;
    padding: 9px 16px;
    position: relative;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .row.act:hover {
    background: var(--line);
  }
  .row:focus-visible {
    outline-offset: -3px;
    border-radius: 18px;
  }
  .row + :global(.row)::before {
    content: "";
    position: absolute;
    left: 16px;
    right: 16px;
    top: 0;
    height: 1px;
    background: var(--line);
  }
  i {
    font-style: normal;
    display: grid;
    flex: none;
  }
  .mark {
    width: 34px;
    height: 34px;
    place-items: center;
    border-radius: 10px;
    color: var(--tx2);
    background: var(--card2);
  }
  .mid {
    flex: 1;
    min-width: 0;
  }
  b {
    display: block;
    font-weight: 500;
    font-size: calc(16.5px * var(--t));
    overflow-wrap: anywhere;
  }
  small {
    display: block;
    font-size: calc(13.5px * var(--t));
    line-height: 1.45;
    color: var(--tx2);
    white-space: pre-line;
    overflow-wrap: anywhere;
  }
  em {
    font-style: normal;
    max-width: 52%;
    color: var(--tx2);
  }
  .go {
    color: var(--tx3);
    margin-left: -5px;
  }
  .ok {
    color: var(--link);
  }
  .bad b {
    color: var(--red);
  }
  .sw {
    position: relative;
    width: 54px;
    height: 32px;
    border-radius: 16px;
    background: var(--card2);
    box-shadow: inset 0 0 0 1px var(--line), inset 0 2px 4px rgba(0, 0, 0, 0.12);
    transition: background-color var(--dur) var(--ease);
  }
  .sw::after {
    content: "";
    position: absolute;
    left: 3px;
    top: 3px;
    width: 26px;
    height: 26px;
    border-radius: 50%;
    background: #fff;
    box-shadow: 0 3px 6px rgba(0, 0, 0, 0.3);
    transition: transform var(--dur) var(--ease);
  }
  .sw.on {
    background-color: #0a9cf2;
  }
  .sw.on::after {
    transform: translateX(22px);
  }
</style>
