<script>
  import Icon from "./Icon.svelte";

  let { icon, title, name = "", children } = $props();

  const showName = $derived(!!name && String(name).trim().toLowerCase() !== String(title || "").trim().toLowerCase());
</script>

<header class="head">
  <span class="ic"><Icon name={icon} size={17} /></span>
  <div class="names">
    <span class="title">{title}</span>
    {#if showName}<span class="name">{name}</span>{/if}
  </div>
  {#if children}<div class="end">{@render children()}</div>{/if}
</header>

<style>
  .head {
    flex-shrink: 0;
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
    flex-shrink: 0;
    font-family: var(--font-head);
    font-size: calc(15 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .name {
    min-width: 0;
    overflow: hidden;
    text-overflow: ellipsis;
    font-family: var(--font-body);
    font-size: calc(12 * var(--u));
    font-weight: 500;
    color: var(--muted);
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
  .end {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    gap: calc(6 * var(--u));
  }
</style>
