<script>
  import { untrack } from "svelte";
  import Confirm from "../components/Confirm.svelte";
  import Empty from "../components/Empty.svelte";
  import Icon from "../components/Icon.svelte";
  import Page from "../components/Page.svelte";
  import Sheet from "../components/Sheet.svelte";
  import Skeleton from "../components/Skeleton.svelte";
  import { ask } from "../lib/nui.js";
  import { complain, phone, say, t } from "../lib/phone.svelte.js";

  // An app that has no page of its own. Its resource answers with rows and the phone draws them
  let { app, active } = $props();
  let stack = $state([{ name: null, data: null, view: null, why: null }]);
  let busy = $state(false);
  let asking = $state(null);
  let input = $state("");
  let sure = $state(null);
  const TONE = [null, "good", "bad", "warn", "quiet"];

  async function load(at) {
    const spot = stack[at];
    const { value, why } = await ask("app", "page", app.id, spot.name, spot.data);
    if (stack[at] !== spot) return;
    spot.why = why;
    if (!why) spot.view = value;
  }
  $effect(() => {
    const at = stack.length - 1;
    if (active) untrack(() => load(at));
  });
  $effect(() => {
    const go = phone.go;
    if (go?.id !== app.id) return;
    phone.go = null;
    stack = [stack[0], { name: go.page, data: go.data, view: null, why: null }];
  });
  let seen = phone.refresh.seq;
  $effect(() => {
    const r = phone.refresh;
    if (r.seq === seen) return;
    seen = r.seq;
    untrack(() => {
      const at = stack.length - 1;
      if (active && r.id === app.id && (!r.name || r.name === stack[at].name)) load(at);
    });
  });

  function tap(row) {
    if (row.ask) {
      input = "";
      asking = row;
    } else if (row.confirm) sure = row;
    else run(row);
  }
  async function run(row, text = null) {
    if (row.page && !row.action) {
      stack = [...stack, { name: row.page, data: row.data ?? null, view: null, why: null }];
      return;
    }
    if (busy) return;
    busy = true;
    const { value, why } = await ask("app", "action", app.id, row.action, row.data, text);
    busy = false;
    if (why) return complain(why);
    if (value.say) say(value.say, value.tone === 2);
    if (value.back && stack.length > 1) {
      stack = stack.slice(0, -1);
      return;
    }
    if (value.rows?.length && !value.back) stack[stack.length - 1].view = value;
    else load(stack.length - 1);
  }
  const answer = () => {
    const row = asking;
    asking = null;
    run(row, row.ask.number ? Number(input) : input);
  };
</script>

{#each stack as spot, i (i)}
  <Page title={spot.view?.title || (i === 0 ? app.label : "")} onback={i ? () => (stack = stack.slice(0, -1)) : null}>
    {#if spot.view}
      {#if spot.view.text}<p class="text">{spot.view.text}</p>{/if}
      <div class="rows">
        {#each spot.view.rows || [] as row, r (r)}
          {#if row.head}
            <h3>{row.title}</h3>
          {:else}
            <svelte:element this={row.action || row.page ? "button" : "div"} class="row" class:act={row.action || row.page} disabled={busy && row.action ? true : undefined} onclick={row.action || row.page ? () => tap(row) : undefined}>
              {#if row.picture}<img src={row.picture} alt="" />{/if}
              <span><b>{row.title}</b>{#if row.text}<small>{row.text}</small>{/if}</span>
              {#if row.value}<em class={TONE[row.tone]}>{row.value}</em>{/if}
              {#if row.page}<Icon name="next1" size={17} width={2.2} />{/if}
            </svelte:element>
          {/if}
        {:else}{#if !spot.view.text}<Empty icon="search" title={t("nothing_found")} />{/if}{/each}
      </div>
    {:else if spot.why}
      <Empty icon="info" title={t(spot.why)}><button class="btn press" onclick={() => { spot.why = null; load(i); }}>{t("try_again")}</button></Empty>
    {:else}<Skeleton rows={6} height={64} />{/if}
  </Page>
{/each}

{#if asking}
  <Sheet title={asking.ask.label || asking.title} onclose={() => (asking = null)}>
    <!-- svelte-ignore a11y_autofocus -->
    <label class="group field"><input bind:value={input} type={asking.ask.number ? "number" : "text"} maxlength={asking.ask.most} autofocus onkeydown={(e) => e.key === "Enter" && String(input).trim() && answer()} /></label>
    <button class="btn main press" style="width:100%;margin-top:14px" onclick={answer} disabled={!String(input ?? "").trim()}>{t("done")}</button>
  </Sheet>
{/if}
{#if sure}<Confirm text={sure.confirm} yes={sure.tone === 2 ? sure.title : t("yes")} bad={sure.tone === 2} onyes={() => run(sure)} onclose={() => (sure = null)} />{/if}

<style>
  .text {
    margin: 0 6px 16px;
    white-space: pre-line;
    color: var(--tx2);
  }
  h3 {
    margin: 22px 6px 8px;
    font: 600 calc(17px * var(--t)) / 1.35 var(--head);
  }
  .row {
    display: flex;
    align-items: center;
    gap: 13px;
    width: 100%;
    min-height: 62px;
    margin-bottom: 8px;
    padding: 11px 16px;
    border-radius: 18px;
    color: var(--tx3);
    background: var(--card);
    box-shadow: var(--card-hi);
    transition: transform var(--dur-fast) var(--ease);
  }
  .row.act:active {
    transform: scale(0.98);
  }
  .row span {
    flex: 1;
    min-width: 0;
    color: var(--tx);
  }
  b {
    display: block;
    font-weight: 500;
    font-size: calc(16.5px * var(--t));
    overflow-wrap: anywhere;
  }
  small {
    display: block;
    font-size: calc(14px * var(--t));
    line-height: 1.45;
    color: var(--tx2);
    overflow-wrap: anywhere;
  }
  em {
    flex: none;
    font: 600 calc(16px * var(--t)) var(--head);
    color: var(--tx);
  }
  .good {
    color: var(--ok);
  }
  .bad {
    color: var(--red);
  }
  .warn {
    color: var(--warn);
  }
  .quiet {
    color: var(--tx2);
  }
  img {
    width: 46px;
    height: 46px;
    border-radius: 12px;
    object-fit: cover;
  }
</style>
