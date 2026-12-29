<script>
  import { flip } from "svelte/animate";
  import Avatar from "../components/Avatar.svelte";
  import Empty from "../components/Empty.svelte";
  import Page from "../components/Page.svelte";
  import { brief, placeName } from "../lib/chats.svelte.js";
  import { callerFace, callerLetters, callerName, openRequest, requests, serviceName, stateText } from "../lib/desk.svelte.js";
  import { eased, fold, ms } from "../lib/motion.js";
  import { t } from "../lib/phone.svelte.js";
  import { TAKEN, waits } from "../lib/request.js";

  // The open requests of one service: its place in the config
  let { service, when, onback } = $props();
  const list = $derived(requests().filter((r) => r.service === service));
  let areas = $state({});
  $effect(() => {
    for (const { x, y } of list) if (x !== null && areas[`${x} ${y}`] === undefined) {
      areas[`${x} ${y}`] = "";
      placeName(x, y).then((name) => (areas[`${x} ${y}`] = name));
    }
  });
  const under = (r) => [stateText(r), areas[`${r.x} ${r.y}`]].filter(Boolean).join(", ");
</script>

<Page title={t("desk_title", serviceName(service))} {onback}>
  {#if !list.length}<Empty icon="chat" title={t("desk_none")} text={t("desk_none_text")} />
  {:else}
    <div class="rooms">
      {#each list as r (r.id)}
        <div animate:flip={{ duration: ms("normal"), easing: eased }} transition:fold={{}}>
          <button class="room" class:new={waits(r) > 0} onclick={() => openRequest(r.id)}>
            <Avatar name={callerLetters(r)} picture={callerFace(r)} size={56} />
            <span class="mid">
              <b class="cut">{callerName(r)}</b>
              <small class="cut">{r.what === null ? t("desk_new") : brief(r.what, r.body)}</small>
              <small class="cut state" class:taken={r.state === TAKEN && !r.holder}>{under(r)}</small>
            </span>
            <span class="end"><time>{when(r)}</time>{#if r.unread && r.holder}<em>{r.unread > 99 ? "99+" : r.unread}</em>{/if}</span>
          </button>
        </div>
      {/each}
    </div>
  {/if}
</Page>

<style>
  .rooms {
    margin: 0 -16px;
  }
  .room {
    display: flex;
    align-items: center;
    gap: 14px;
    width: 100%;
    padding: 11px 18px 11px 20px;
    transition: background-color var(--dur-fast) var(--ease);
  }
  .room:hover {
    background: var(--line);
  }
  .room:focus-visible {
    outline-offset: -3px;
  }
  .mid {
    flex: 1;
    min-width: 0;
  }
  b {
    display: block;
    font: 600 calc(17px * var(--t)) / 1.4 var(--head);
  }
  small {
    display: block;
    font-size: calc(15px * var(--t));
    line-height: 1.45;
    color: var(--tx2);
  }
  .new small:not(.state) {
    color: var(--tx);
    font-weight: 500;
  }
  .state {
    font-size: calc(14px * var(--t));
    color: var(--link);
  }
  .state.taken {
    color: var(--tx2);
  }
  .end {
    align-self: start;
    display: grid;
    justify-items: end;
    gap: 5px;
    padding-top: 3px;
  }
  time {
    font-size: 13px;
    color: var(--tx2);
  }
  em {
    min-width: 23px;
    padding: 0 7px;
    border-radius: 12px;
    font: 600 13.5px/23px var(--head);
    text-align: center;
    color: #fff;
    background: linear-gradient(180deg, #2fb8ff, #0a90ec);
  }
</style>
