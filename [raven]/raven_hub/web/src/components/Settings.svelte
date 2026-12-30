<script>
  import Icon from "./Icon.svelte";
  import Tabs from "./Tabs.svelte";
  import { more } from "../lib/scroll.js";
  import { ask, press, t, tell, ui } from "../lib/ui.svelte.js";

  async function set(line, value) {
    const before = line.value;
    line.value = value;
    const answer = await ask("set", { name: line.id, value });
    if (answer.ok || line.value !== value) return;
    line.value = before;
    tell(t("settings_failed"));
  }
</script>

<div class="lines fade" use:more>
  <p>{t("settings_about")}</p>
  {#each ui.parts.settings as line (line.id)}
    <div class="r-card">
      <i class="r-disc hole" style="--size:42"><Icon name={line.icon} size={21} /></i>
      <span class="words">
        <strong class="cut">{line.label}</strong>
        <span class="cut">{line.text ?? ""}</span>
      </span>
      {#if line.choices}
        <div class="choices"><Tabs items={line.choices.map((label, i) => ({ name: i + 1, label }))} value={line.value} onchange={(value) => set(line, value)} label={line.label} /></div>
      {:else}
        <button type="button" class="r-pill" onclick={() => press(line.id)}>{t("open")}<Icon name="right" size={15} /></button>
      {/if}
    </div>
  {/each}
</div>

<style>
  .lines {
    display: flex;
    flex-direction: column;
    gap: calc(10 * var(--u));
    height: 100%;
    padding: calc(18 * var(--u)) calc(16 * var(--u));
    overflow-y: auto;
  }
  p {
    padding: 0 calc(8 * var(--u)) calc(4 * var(--u));
    font-size: calc(14 * var(--u));
    color: var(--text-2);
  }
  .r-card {
    display: flex;
    flex: none;
    align-items: center;
    gap: calc(18 * var(--u));
    height: calc(76 * var(--u));
    padding: 0 calc(18 * var(--u)) 0 calc(20 * var(--u));
  }
  .words {
    display: grid;
    flex: 1;
    min-width: 0;
  }
  strong {
    font-family: var(--font-head);
    font-size: calc(16 * var(--u));
    font-weight: 600;
    line-height: 1.4;
  }
  .words span {
    font-size: calc(13.5 * var(--u));
    line-height: 1.45;
    color: var(--text-2);
  }
  .choices {
    display: flex;
    flex: none;
    max-width: 60%;
  }
  button {
    flex: none;
    height: calc(38 * var(--u));
    padding: 0 calc(14 * var(--u)) 0 calc(20 * var(--u));
    font-family: var(--font-head);
    font-size: calc(14 * var(--u));
    font-weight: 600;
  }
</style>
