<script>
  import { untrack } from "svelte";
  import Banner from "./Banner.svelte";
  import Icon from "./Icon.svelte";
  import Modal from "./Modal.svelte";
  import SubtleNumber from "./SubtleNumber.svelte";
  import Tabs from "./Tabs.svelte";
  import { designOf } from "../lib/designs.js";
  import { colorOf } from "../lib/look.js";

  // answer = { key, at } is what the server said to the last text, at changes with every answer
  let { setup, open, allowed, start = "", answer, onsend, onclose } = $props();

  const rules = $derived(setup.panels?.announce || {});
  const texts = $derived(setup.panels?.texts || {});
  const design = $derived(designOf(setup, "announce"));
  const max = $derived(Number(rules.maxLetters) || 300);
  const choices = $derived(rules.choices?.length ? rules.choices : [Number(rules.seconds) || 10]);
  const maxTimes = $derived(Math.max(1, Number(rules.maxTimes) || 1));
  const colorFor = (kind) => colorOf(setup.kinds?.[kind]?.color);
  const senders = $derived(
    allowed.filter((n) => rules.senders?.[n - 1]).map((n) => ({ id: n, ...rules.senders[n - 1], color: colorFor(rules.senders[n - 1].kind) })),
  );

  let from = $state(0);
  let text = $state("");
  let seconds = $state(0);
  let times = $state(1);
  let error = $state("");
  let busy = $state(false);
  let field = $state(null);
  let wait = 0;

  const sender = $derived(senders.find((s) => s.id === from) || senders[0]);
  const letters = $derived([...text].length);
  const preview = $derived({
    title: sender?.label,
    icon: sender?.icon,
    style: sender?.style || "card",
    text: text.trim() || texts.placeholder,
  });

  $effect(() => {
    if (!open) return;
    untrack(() => {
      if (!senders.some((s) => s.id === from)) from = senders[0]?.id || 0;
      if (!choices.includes(seconds)) seconds = choices.includes(rules.seconds) ? rules.seconds : choices[0];
      text = start || "";
      times = 1;
      error = "";
      busy = false;
    });
  });

  $effect(() => {
    if (open && field) field.focus();
  });

  $effect(() => {
    if (!answer) return;
    untrack(() => {
      clearTimeout(wait);
      busy = false;
      if (!open) return;
      if (answer.key === "sent") onclose();
      else error = texts[answer.key] || answer.key;
    });
  });

  function typed() {
    error = "";
    if (letters > max) text = [...text].slice(0, max).join("");
  }

  function send() {
    if (busy) return;
    if (!text.trim()) {
      error = texts.empty;
      field?.focus();
      return;
    }
    error = "";
    busy = true;
    clearTimeout(wait);
    wait = setTimeout(() => (busy = false), 3000);
    onsend({ sender: sender?.id, text: text.trim(), seconds, times });
  }

  function key(event) {
    if (!open) return;
    if (event.key === "Escape") {
      event.preventDefault();
      onclose();
    } else if (event.key === "Enter" && event.ctrlKey) {
      event.preventDefault();
      send();
    }
  }
</script>

<svelte:window onkeydown={key} />

<Modal {open}>
  <header class="dlg-head">
    <div class="r-disc"><Icon name="megaphone" /></div>
    <h1>{texts.title}</h1>
    <button type="button" class="r-pill icon" aria-label={texts.close} onclick={onclose}><Icon name="close" /></button>
  </header>

  <div class="field">
    <span class="label">{texts.from}</span>
    <Tabs items={senders} value={sender?.id} onchange={(id) => (from = id)} />
  </div>

  <div class="field">
    <textarea bind:this={field} bind:value={text} class="input" placeholder={texts.placeholder} spellcheck="false" oninput={typed}></textarea>
    <span class="letters" class:full={letters >= max}>{letters}/{max}</span>
  </div>

  <div class="pairs">
    <div class="field">
      <span class="label">{texts.seconds}</span>
      <Tabs items={choices.map((n) => ({ id: n, label: `${n} ${texts.second}` }))} value={seconds} onchange={(n) => (seconds = n)} />
    </div>
    {#if maxTimes > 1}
      <div class="field">
        <span class="label">{texts.times}</span>
        <div class="stepper">
          <button type="button" class="r-knob" aria-label="-" disabled={times <= 1} onclick={() => (times -= 1)}><Icon name="minus" /></button>
          <SubtleNumber value={times} />
          <button type="button" class="r-knob" aria-label="+" disabled={times >= maxTimes} onclick={() => (times += 1)}><Icon name="plus" /></button>
        </div>
      </div>
    {/if}
  </div>

  <div class="field">
    <span class="label">{texts.preview}</span>
    <div class="stand r-well" class:blank={!text.trim()} style="--kind:{sender?.color || 'var(--accent)'}">
      <div class="lane announce d-{design.name}">
        <div class="{design.panel ? 'card' : 'free'} banner" class:strip={preview.style === "line"}><Banner note={preview} {design} timeLine={false} /></div>
      </div>
    </div>
  </div>

  <footer class="dlg-foot">
    <span class="problem" role="alert">{error}</span>
    <button type="button" class="r-pill act" onclick={onclose}>{texts.close}</button>
    <button type="button" class="r-go act" disabled={busy} onclick={send}><Icon name="megaphone" />{texts.send}</button>
  </footer>
</Modal>
