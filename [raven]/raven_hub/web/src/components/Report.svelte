<script>
  import Icon from "./Icon.svelte";
  import { letters, rest } from "../lib/rules.js";
  import { ask, say, t, tell, ui } from "../lib/ui.svelte.js";

  let sending = $state(false);

  const count = $derived(letters(ui.draft));
  const wait = $derived(Math.max(0, Math.ceil((ui.again - ui.now) / 1000)));
  const missing = $derived(ui.report.least - count);
  const ready = $derived(!sending && wait === 0 && missing <= 0 && count <= ui.report.most);

  async function send() {
    if (!ready) return;
    sending = true;
    const answer = await ask("report", { text: ui.draft });
    sending = false;
    if (answer.ok) ui.draft = "";
    else tell(answer.text);
  }
</script>

<div class="report">
  <div class="about">
    <i class="r-disc" style="--size:64"><Icon name="alert" size={32} /></i>
    <h3>{t("report_hint")}</h3>
    <p>{t("report_about")}</p>
  </div>
  <div class="write">
    <textarea bind:value={ui.draft} maxlength={ui.report.most * 2} aria-label={t("report_hint")} spellcheck="false"></textarea>
    <div class="foot">
      <span class:over={count > ui.report.most}>{count > 0 && missing > 0 ? say("report_short", missing) : `${count} / ${ui.report.most}`}</span>
      <button type="button" class="r-go" disabled={!ready} onclick={send}><Icon name="send" size={17} />{wait > 0 ? say("report_again", rest(wait)) : t("report_send")}</button>
    </div>
  </div>
</div>

<style>
  .report {
    display: grid;
    grid-template-columns: calc(312 * var(--u)) minmax(0, 1fr);
    gap: calc(12 * var(--u));
    height: 100%;
    padding: calc(12 * var(--u));
  }
  .about {
    display: grid;
    align-content: center;
    justify-items: center;
    padding: calc(26 * var(--u));
    text-align: center;
  }
  h3 {
    margin-top: calc(22 * var(--u));
    font-family: var(--font-head);
    font-size: calc(19 * var(--u));
    font-weight: 600;
    line-height: 1.4;
  }
  .about p {
    margin-top: calc(6 * var(--u));
    font-size: calc(14 * var(--u));
    line-height: 1.6;
    color: var(--text-2);
  }
  .write {
    display: flex;
    flex-direction: column;
    gap: calc(12 * var(--u));
    min-width: 0;
  }
  textarea {
    flex: 1;
    min-height: 0;
    padding: calc(20 * var(--u)) calc(24 * var(--u));
    border: 0;
    border-radius: calc(16 * var(--u));
    background: rgba(3, 5, 9, 0.6);
    box-shadow:
      inset 0 0 0 calc(1 * var(--u)) rgba(255, 255, 255, 0.13),
      inset 0 calc(3 * var(--u)) calc(9 * var(--u)) rgba(0, 0, 0, 0.6);
    color: var(--text);
    font: inherit;
    font-size: calc(15.5 * var(--u));
    line-height: 1.7;
    resize: none;
    user-select: text;
    caret-color: var(--accent);
  }
  textarea:focus {
    outline: calc(1.5 * var(--u)) solid var(--accent);
    outline-offset: calc(-1.5 * var(--u));
  }
  .foot {
    display: flex;
    align-items: center;
    justify-content: space-between;
    padding-left: calc(10 * var(--u));
    font-size: calc(13.5 * var(--u));
    color: var(--text-2);
  }
  .over {
    color: var(--red);
  }
  .r-go {
    min-width: calc(190 * var(--u));
    height: calc(46 * var(--u));
  }
</style>
