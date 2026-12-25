<script>
  import Icon from "../Icon.svelte";
  import Ring from "./Ring.svelte";
  import { phone, t } from "../../lib/phone.svelte.js";
  import { sideways } from "../../lib/sideways.js";
  import { openStories, stories } from "../../lib/stories.svelte.js";

  let { onnew } = $props();
  const own = $derived(stories.bar?.find((one) => one.uid === phone.me.uid));
  const others = $derived((stories.bar || []).filter((one) => one.uid !== phone.me.uid));
</script>

<div class="bar_" use:sideways>
  <div class="one">
    <button class="press" onclick={() => (own ? openStories(phone.me.uid) : onnew())} aria-label={t(own ? "story_own" : "story_new")}><Ring name={phone.me.name} picture={phone.me.picture} look={own ? "seen" : ""} size={own ? 64 : 74} /></button>
    <button class="rnd blue plus press" onclick={onnew} aria-label={t("story_new")}><Icon name="plus" size={16} width={2.8} /></button>
    <span class="cut">{t("story_own")}</span>
  </div>
  {#each others as one (one.uid)}
    <button class="one press" onclick={() => openStories(one.uid)} aria-label={t("story_of", one.name || t("feed_nobody"))}>
      <Ring name={one.name} picture={one.picture} look={one.fresh ? (one.close ? "close" : "new") : "seen"} />
      <span class="cut" class:old={!one.fresh}>{one.name || t("feed_nobody")}</span>
    </button>
  {/each}
</div>

<style>
  .bar_ {
    display: flex;
    gap: 12px;
    margin: 0 -16px;
    padding: 2px 18px 4px;
    overflow: auto hidden;
  }
  .one {
    position: relative;
    flex: none;
    width: 78px;
    display: grid;
    justify-items: center;
    gap: 6px;
  }
  span {
    max-width: 78px;
    font-size: calc(13px * var(--t));
    font-weight: 500;
    line-height: 1.5;
  }
  .old {
    color: var(--tx2);
    font-weight: 400;
  }
  .plus {
    position: absolute;
    left: 52px;
    top: 50px;
    width: 27px;
    height: 27px;
    box-shadow: 0 0 0 3px var(--bg);
  }
</style>
