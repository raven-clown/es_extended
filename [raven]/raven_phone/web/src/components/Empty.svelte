<script>
  import Icon from "./Icon.svelte";
  let { icon, title, text = "", children = null } = $props();
</script>

<div class="empty">
  <Icon name={icon} size={46} width={1.3} />
  <h3>{title}</h3>
  {#if text}<p>{text}</p>{/if}
  {@render children?.()}
</div>

<style>
  .empty {
    display: grid;
    justify-items: center;
    gap: 6px;
    padding: 90px 34px 30px;
    text-align: center;
    color: var(--tx3);
  }
  h3 {
    margin-top: 10px;
    font: 600 calc(19px * var(--t)) / 1.35 var(--head);
    color: var(--tx);
  }
  p {
    margin-bottom: 14px;
    color: var(--tx2);
  }
  .empty > :global(.btn:not(.main)) {
    color: var(--tx);
  }
</style>
