<script>
  import Face from "../Face.svelte";
  import Icon from "../Icon.svelte";
  import Segmented from "../Segmented.svelte";
  import SubtleNumber from "../SubtleNumber.svelte";
  import Desk from "./Desk.svelte";
  import Rows from "./Rows.svelte";
  import { admin, leave } from "../../lib/admin.svelte.js";
  import { fill } from "../../lib/format.js";
  import { dissolve } from "../../lib/motion.js";
  import { debt } from "../../lib/rules.js";
  import { money, t } from "../../lib/ui.svelte.js";

  let { record } = $props();

  const VIEWS = ["open", "over"];
  const tabs = [{ name: "open", label: t("tab_open") }, { name: "over", label: t("over") }];
  const person = $derived(record.person);
  const at = $derived(VIEWS.indexOf(admin.view));
  const slow = $derived(admin.looking && admin.chosen !== person.identifier);
</script>

<div class="record" class:slow>
  <section class="pane top">
    {#key person.identifier}
      <div class="who" in:dissolve out:dissolve>
        <Face name={person.name || person.identifier} size={48} />
        <span class="names"><b class="cut">{person.name || person.identifier}</b><em class="cut">{person.id ? fill(t("staff_id"), person.id) : t("away")}, {person.identifier}</em></span>
        <span class="owes"><em>{t("owes_now")}</em><strong><SubtleNumber value={debt(record.open)} format={money} /></strong></span>
      </div>
    {/key}
    <button type="button" class="shut" onclick={leave} aria-label={t("back")}><Icon name="x" size={16} /></button>
  </section>
  <section class="pane list">
    <div class="tabs"><Segmented items={tabs} value={admin.view} onchange={(name) => (admin.view = name)} /></div>
    <div class="stack">
      {#key person.identifier}
        <div class="layer t-page-slide" in:dissolve out:dissolve>
          {#each VIEWS as name, i (name)}
            <div class="t-page" class:is-on={i === at} style="--t-page-from-x:calc(var(--page-slide-distance) * {i < at ? -1 : 1})" inert={i !== at}>
              <Rows bills={record[name]} over={name === "over"} more={name === "over" && record.more} />
            </div>
          {/each}
        </div>
      {/key}
    </div>
  </section>
  <section class="pane desk"><Desk {record} /></section>
</div>

<style>
  .record {
    height: 100%;
    display: grid;
    grid-template-columns: minmax(0, 1fr) calc(336 * var(--u));
    grid-template-rows: calc(88 * var(--u)) minmax(0, 1fr);
    gap: calc(12 * var(--u));
  }
  .top {
    position: relative;
    grid-column: 1 / -1;
  }
  .who {
    position: absolute;
    inset: 0 calc(62 * var(--u)) 0 0;
    display: flex;
    align-items: center;
    gap: calc(14 * var(--u));
    padding: 0 calc(6 * var(--u)) 0 calc(20 * var(--u));
  }
  .names {
    flex: 1 1 0;
    min-width: 0;
  }
  b,
  em {
    display: block;
    line-height: 1.5;
  }
  b {
    font-family: var(--font-head);
    font-size: calc(18 * var(--u));
    font-weight: 600;
  }
  em {
    font-style: normal;
    font-size: calc(12.5 * var(--u));
    color: var(--muted);
  }
  .owes {
    flex-shrink: 0;
    text-align: right;
  }
  strong {
    display: block;
    font-family: var(--font-head);
    font-size: calc(23 * var(--u));
    font-weight: 600;
    line-height: 1.3;
  }
  .shut {
    position: absolute;
    right: calc(16 * var(--u));
    top: 50%;
    width: calc(34 * var(--u));
    height: calc(34 * var(--u));
    margin-top: calc(-17 * var(--u));
    display: grid;
    place-items: center;
    padding: 0;
    border: 0;
    border-radius: 50%;
    background: rgba(255, 255, 255, 0.06);
    color: var(--text-2);
    cursor: pointer;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .shut:hover {
    background-color: rgba(255, 255, 255, 0.13);
    color: var(--text);
  }
  .list,
  .desk {
    display: flex;
    flex-direction: column;
    overflow: hidden;
  }
  .tabs {
    flex-shrink: 0;
    display: flex;
    align-items: center;
    height: calc(64 * var(--u));
    padding: 0 calc(14 * var(--u));
  }
  .tabs :global(.t-tabs) {
    width: calc(230 * var(--u));
  }
  .stack {
    position: relative;
    flex: 1 1 0;
    min-height: 0;
  }
  .layer {
    position: absolute;
    inset: 0;
  }
  .who,
  .stack {
    transition: opacity var(--dur) var(--ease);
  }
  .slow .who,
  .slow .stack {
    opacity: 0.55;
    transition-delay: 350ms;
  }
  @media (prefers-reduced-motion: reduce) {
    .who,
    .stack {
      transition: none;
    }
  }
</style>
