<script>
  import Segmented from "../Segmented.svelte";
  import { app, here, shades } from "../../lib/store.svelte.js";
  import { isHead } from "../../lib/talk.js";
  import { fetchNui } from "../../lib/nui.js";
  import { rise, dissolve } from "../../lib/motion.js";
  import { fill } from "../../lib/text.js";

  // Lines come and go by themselves. The box with the input is only there while somebody writes
  let { match, covered = false, L } = $props();

  const MOST = 5;
  const chat = $derived(here.chat);
  const features = $derived(app.config.features);
  const tabs = $derived([features.chat && { name: "side", label: L.chat_side }, features.reports && { name: "council", label: L.chat_council }].filter(Boolean));
  const tab = $derived(tabs.some((one) => one.name === chat.tab) ? chat.tab : tabs[0]?.name);
  const lines = $derived(chat[tab].slice(-MOST));
  const tones = $derived(shades(match));
  const status = $derived.by(() => {
    if (tab !== "council" || !chat.council.some((line) => line.me)) return "";
    if (chat.by) return fill(L.report_taken, chat.by);
    if (chat.reached === null) return "";
    return chat.reached > 0 ? fill(L.report_sent, chat.reached) : L.report_nobody;
  });
  const head = $derived(features.agree && isHead(chat, match));
  const helps = $derived((tab === "council" || !features.reports) && (features.unstuck || head));

  let text = $state("");
  let input = $state();

  $effect(() => {
    if (chat.open) input?.focus();
  });

  function send() {
    fetchNui("say", { to: app.config.to[tab], text: text.trim() });
    text = "";
  }

  function pick(name) {
    here.chat.tab = name;
    input?.focus();
  }

  function key(event) {
    event.stopPropagation();
    if (event.key === "Enter") send();
    else if (event.key === "Escape") fetchNui("say", { shut: true });
    else if (event.key === "Tab") {
      event.preventDefault();
      const next = tabs.find((one) => one.name !== tab);
      if (next) pick(next.name);
    }
  }
</script>

{#if chat.open || (chat.shown && lines.length > 0 && !covered)}
  <section class:open={chat.open} in:rise={{ far: 8 }} out:dissolve={{ duration: 150 }}>
    {#if chat.open}<div class="head"><Segmented items={tabs} value={tab} onchange={pick} /></div>{/if}
    <div class="lines">
      {#each lines as line (line.id)}
        {#if line.note}<p class="status">{line.text}</p>
        {:else}<p><b style="color:{line.council ? 'var(--text)' : tones[match.side].high}">{line.me ? L.you : line.name}</b>{#if line.council}<small>{L.council}</small>{/if}{line.text}</p>{/if}
      {/each}
      {#if status}<p class="status">{status}</p>{/if}
    </div>
    {#if chat.open}
      <div class="helps" class:hide={!helps} inert={!helps}>
        {#if features.unstuck}<button type="button" class="act" disabled={chat.stuck} onclick={() => fetchNui("help", { what: "stuck" })}>{L.help_stuck}</button>{/if}
        {#if head}
          <button type="button" class="act" onclick={() => fetchNui("help", { what: "pause" })}>{L.help_pause}</button>
          <button type="button" class="act" onclick={() => fetchNui("help", { what: "replay" })}>{L.help_replay}</button>
        {/if}
      </div>
      <input class="field" bind:this={input} bind:value={text} maxlength={app.config.reports.length} placeholder={L.chat_type} onkeydown={key} />
    {/if}
  </section>
{/if}

<style>
  section {
    position: absolute;
    left: calc(28 * 1vh / 10.8);
    bottom: calc(392 * 1vh / 10.8);
    width: calc(440 * var(--u));
    padding: calc(12 * var(--u)) calc(18 * var(--u));
    border-radius: calc(8 * var(--u));
    background: rgba(14, 17, 26, 0.62);
  }
  .open {
    padding: calc(12 * var(--u)) calc(16 * var(--u)) calc(16 * var(--u));
    background: rgba(17, 20, 28, 0.94);
    box-shadow: inset 0 0 0 1px var(--line-strong);
  }
  .head {
    margin-bottom: calc(12 * var(--u));
  }
  .lines {
    display: grid;
    align-content: end;
    gap: calc(5 * var(--u));
  }
  .open .lines {
    height: calc(116 * var(--u));
    -webkit-mask-image: linear-gradient(transparent, #000 calc(14 * var(--u)));
    mask-image: linear-gradient(transparent, #000 calc(14 * var(--u)));
    overflow: hidden;
    padding: 0 calc(4 * var(--u));
  }
  p {
    margin: 0;
    font: 400 calc(15.5 * var(--u)) / 1.5 var(--font-body);
    overflow-wrap: anywhere;
  }
  b {
    margin-right: calc(7 * var(--u));
    font: 600 calc(15.5 * var(--u)) / 1.5 var(--font-head);
  }
  small {
    margin-right: calc(7 * var(--u));
    font-size: calc(14.5 * var(--u));
    color: var(--text-2);
  }
  .status {
    font-size: calc(14.5 * var(--u));
    color: var(--text-2);
  }
  .helps {
    display: flex;
    gap: calc(8 * var(--u));
    margin: calc(14 * var(--u)) 0 calc(10 * var(--u));
    transition: opacity 250ms var(--ease);
  }
  .hide {
    opacity: 0;
  }
  .helps .act {
    flex: 1;
    height: calc(38 * var(--u));
    padding: 0 calc(8 * var(--u));
  }
</style>
