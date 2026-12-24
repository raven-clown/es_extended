<script>
  import { onMount } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Icon from "../Icon.svelte";
  import Page from "../Page.svelte";
  import Got from "./Got.svelte";
  import { fade, pop } from "../../lib/motion.js";
  import { ask } from "../../lib/nui.js";
  import { phone, request, t } from "../../lib/phone.svelte.js";
  import { readCard } from "../../lib/share.svelte.js";

  let { onclose } = $props();
  const LOOK_MS = 1400;
  let found = $state([]);
  let card = $state(null);
  let busy = false;

  async function look() {
    if (!phone.shown || card || busy) return;
    const { value, why } = await ask("share", "scan");
    if (!why) found = (Array.isArray(value) ? value : []).map(([token, what, name, picture]) => ({ token, what, name: name || null, picture: picture || null }));
  }
  onMount(() => {
    look();
    const timer = setInterval(look, LOOK_MS);
    return () => clearInterval(timer);
  });
  async function take(one) {
    if (busy) return;
    busy = true;
    const got = await request("share", "take", one.token);
    busy = false;
    if (got) card = readCard(got);
  }
</script>

<Page title={t("scan")} onback={onclose}>
  <div class="view">
    <i class="c a"></i><i class="c b"></i><i class="c d"></i><i class="c e"></i>
    {#if !found.length}<div class="sweep" transition:fade={{}}></div><span class="ghost" transition:fade={{}}><Icon name="scan" size={64} width={1.1} /></span>{/if}
    <div class="found">
      {#each found.slice(0, 4) as one (one.token)}
        <button class="press" onclick={() => take(one)} in:pop={{}}><Avatar name={one.name || ""} picture={one.picture} size={54} /><span><b class="cut">{one.name || t("share_somebody")}</b>{t(`scan_${one.what}`)}</span><Icon name="next1" size={19} width={2.2} /></button>
      {/each}
    </div>
  </div>
  <p class="says">{t(found.length ? "scan_found" : "scan_text")}</p>
</Page>
{#if card}<Got {card} title={t(`scan_${card.what}`)} no={t("cancel")} onno={() => (card = null)} onyes={() => { card = null; onclose(); }} onclose={() => (card = null)} />{/if}

<style>
  .view {
    position: relative;
    display: grid;
    place-items: center;
    height: 470px;
    margin-top: 6px;
    border-radius: 32px;
    overflow: hidden;
    color: #fff;
    background: radial-gradient(120% 90% at 50% 20%, #2b3a4d, #131a24 70%);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.16), inset 0 0 60px rgba(0, 0, 0, 0.5);
  }
  .c {
    position: absolute;
    width: 46px;
    height: 46px;
    border: 4px solid #0aaffb;
    border-radius: 18px 0 0 0;
    border-width: 4px 0 0 4px;
  }
  .a {
    left: 34px;
    top: 34px;
  }
  .b {
    right: 34px;
    top: 34px;
    transform: rotate(90deg);
  }
  .d {
    right: 34px;
    bottom: 34px;
    transform: rotate(180deg);
  }
  .e {
    left: 34px;
    bottom: 34px;
    transform: rotate(270deg);
  }
  .ghost {
    grid-area: 1 / 1;
    opacity: 0.32;
  }
  .sweep {
    position: absolute;
    left: 44px;
    right: 44px;
    top: 48px;
    height: 74px;
    background: linear-gradient(transparent, rgba(10, 175, 251, 0.3));
    border-bottom: 2px solid #4cc8ff;
    animation: sweep 2.6s var(--ease) infinite alternate;
  }
  @keyframes sweep {
    to {
      transform: translateY(300px);
    }
  }
  :global(.still) .sweep {
    animation: none;
    transform: translateY(150px);
  }
  .found {
    grid-area: 1 / 1;
    position: relative;
    display: grid;
    gap: 10px;
    width: 290px;
  }
  button {
    display: flex;
    align-items: center;
    gap: 14px;
    padding: 12px 16px 12px 12px;
    border-radius: 24px;
    text-align: left;
    color: #17202e;
    background: linear-gradient(#fff, #eaf0f7);
    box-shadow: 0 18px 30px -16px rgba(0, 0, 0, 0.8);
  }
  button span {
    flex: 1;
    min-width: 0;
    font-size: 14.5px;
    color: #4e5a6c;
  }
  b {
    display: block;
    font: 600 17.5px/1.4 var(--head);
    color: #17202e;
  }
  .says {
    margin: 18px 26px;
    text-align: center;
    color: var(--tx2);
  }
</style>
