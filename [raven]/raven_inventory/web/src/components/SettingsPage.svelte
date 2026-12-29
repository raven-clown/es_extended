<script>
  import { untrack } from "svelte";
  import { ui } from "../lib/state.svelte.js";
  import { fill, nameOk } from "../lib/vaults.js";
  import Icon from "./Icon.svelte";
  import SureButton from "./SureButton.svelte";

  let { box, onask } = $props();

  let name = $state("");

  const t = $derived(ui.config.locale);
  const info = $derived(box.info);
  const good = $derived(nameOk(name, info.rename));
  const changed = $derived(name.trim() !== (info.name || ""));

  // Only a new name replaces what is being typed, not every answer about the vault
  const given = $derived(info.name || "");
  $effect(() => {
    const now = given;
    untrack(() => (name = now));
  });

  function save() {
    if (good && changed) onask("rename", { name: name.trim() });
  }
</script>

<div class="page">
  {#if info.rename}
    <div class="part">
      <span class="head-line">{t.set_name}</span>
      <div class="line">
        <input type="text" class:wrong={!good} placeholder={box.label} bind:value={name} spellcheck="false" onkeydown={(e) => e.key === "Enter" && save()} />
        <button type="button" class="act go" disabled={!good || !changed} onclick={save}>{t.set_save}</button>
      </div>
      <span class="hint">{fill(t.set_name_hint, info.rename.least ?? 2, info.rename.most ?? 24)}</span>
    </div>
  {/if}
  {#if info.leave}
    <div class="part row">
      <span class="text"><b>{t.set_leave}</b><span class="hint">{t.set_leave_hint}</span></span>
      <SureButton label={t.set_leave} icon="x" onsure={() => onask("leave")} />
    </div>
  {/if}
  {#if info.delete}
    <div class="part row">
      <span class="text"><b>{t.set_delete}</b><span class="hint">{t.set_delete_hint}</span></span>
      <SureButton label={t.set_delete_do} icon="trash" disabled={box.items.length > 0} onsure={() => onask("delete")} />
    </div>
  {/if}
</div>

<style>
  .page {
    height: 100%;
    overflow-y: auto;
    display: flex;
    flex-direction: column;
    gap: calc(6 * var(--u));
  }
  .part {
    flex-shrink: 0;
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
    padding: calc(14 * var(--u));
    border-radius: calc(12 * var(--u));
    background: var(--row);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.07);
  }
  .part.row {
    flex-direction: row;
    align-items: center;
    justify-content: space-between;
    gap: calc(14 * var(--u));
  }
  .line {
    display: flex;
    gap: calc(8 * var(--u));
  }
  input {
    flex: 1;
    min-width: 0;
    height: calc(36 * var(--u));
    padding: 0 calc(12 * var(--u));
    border: 0;
    outline: none;
    border-radius: calc(12 * var(--u));
    background: var(--surface-2);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--line);
    color: var(--text);
    font-family: var(--font-head);
    font-size: calc(13 * var(--u));
    font-weight: 600;
    transition: box-shadow var(--dur-fast) var(--ease);
  }
  input:focus {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--accent-line);
  }
  input.wrong {
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--red);
  }
  input::placeholder {
    color: var(--faint);
    font-weight: 500;
  }
  .text {
    min-width: 0;
    display: flex;
    flex-direction: column;
    gap: calc(2 * var(--u));
  }
  .text b {
    font-family: var(--font-head);
    font-size: calc(12.5 * var(--u));
    font-weight: 600;
    color: var(--text);
  }
  .hint {
    font-family: var(--font-body);
    font-size: calc(11 * var(--u));
    color: var(--muted);
  }
</style>
