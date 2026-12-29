<script>
  import Icon from "./Icon.svelte";

  let { title, hint = "", icon = "check" } = $props();
</script>

<div class="none">
  <span class:plain={icon !== "check"}><Icon name={icon} size={26} /></span>
  <b>{title}</b>
  <p>{hint}</p>
</div>

<style>
  .none {
    height: 100%;
    display: grid;
    align-content: center;
    justify-items: center;
    padding: 0 calc(30 * var(--u));
    font-size: calc(13.5 * var(--u));
    text-align: center;
    color: var(--muted);
  }
  span {
    width: calc(64 * var(--u));
    height: calc(64 * var(--u));
    display: grid;
    place-items: center;
    margin-bottom: calc(14 * var(--u));
    border-radius: 50%;
    background: radial-gradient(circle at 50% 0, #1b202c, #05070c 75%);
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) rgba(var(--ok-rgb), 0.75), 0 0 calc(15 * var(--u)) rgba(var(--ok-rgb), 0.3);
    color: var(--ok);
  }
  .plain {
    box-shadow: inset 0 0 0 calc(1.5 * var(--u)) var(--line-strong);
    color: var(--text-2);
  }
  b {
    font-family: var(--font-head);
    font-size: calc(17 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  p {
    margin: calc(4 * var(--u)) 0 0;
    line-height: 1.6;
  }
</style>
