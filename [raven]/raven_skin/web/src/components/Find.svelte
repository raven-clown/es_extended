<script>
  import Icon from "./Icon.svelte";

  let { value = $bindable(""), label = "", onenter } = $props();
  let field;
</script>

<label class="find">
  <Icon name="find" size={17} />
  <input
    bind:this={field}
    bind:value
    placeholder={label}
    maxlength="40"
    onkeydown={(e) => {
      if (e.key === "Escape" && value) {
        e.stopPropagation();
        e.preventDefault();
        value = "";
      } else if (e.key === "Enter") onenter?.();
      if (e.key.startsWith("Arrow")) e.stopPropagation();
    }}
  />
  <button type="button" class:on={value} tabindex={value ? 0 : -1} onclick={() => ((value = ""), field.focus())} aria-label="x"><Icon name="x" size={14} /></button>
</label>

<style>
  .find {
    display: flex;
    align-items: center;
    gap: calc(8 * var(--u));
    min-width: 0;
    height: calc(38 * var(--u));
    padding: 0 calc(8 * var(--u)) 0 calc(12 * var(--u));
    border-radius: calc(8 * var(--u));
    background: var(--control);
    color: var(--muted);
    transition: background-color var(--dur-fast) var(--ease);
  }
  .find:focus-within {
    background-color: var(--control-on);
  }
  input {
    flex: 1;
    min-width: 0;
    padding: 0;
    border: 0;
    background: none;
    color: var(--text);
    font-family: var(--font-body);
    font-size: calc(14.5 * var(--u));
  }
  input::placeholder {
    color: var(--muted);
  }
  button {
    display: grid;
    padding: calc(4 * var(--u));
    border: 0;
    border-radius: 50%;
    background: none;
    color: inherit;
    opacity: 0;
    pointer-events: none;
    cursor: pointer;
    transition: opacity var(--dur-fast) var(--ease);
  }
  .on {
    opacity: 1;
    pointer-events: auto;
  }
</style>
