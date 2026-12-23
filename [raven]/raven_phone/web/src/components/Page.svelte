<script>
  import Icon from "./Icon.svelte";
  import { page } from "../lib/motion.js";
  import { t } from "../lib/phone.svelte.js";

  // The first page of an app has a large title, a page with onback lies on top of it
  let { title = "", onback = null, right = null, children, foot = null, bare = false, tone = "" } = $props();
  let moved = $state(false);
</script>

<section class="page {tone}" class:sub={onback} in:page={{}} out:page={{}}>
  <header class:sub={onback} class:moved>
    {#if onback}
      <button class="rnd bar press" onclick={onback} aria-label={t("back")}><Icon name="back" size={26} width={2} /></button>
      <h2 class="cut">{title}</h2>
      <div class="right">{@render right?.()}</div>
    {:else if !bare}
      <h1 class="cut">{title}</h1>
      <div class="right">{@render right?.()}</div>
    {/if}
  </header>
  <div class="scroll" class:bare class:foot onscroll={(e) => (moved = e.currentTarget.scrollTop > 6)}>
    {@render children()}
  </div>
  {#if foot}<div class="under">{@render foot()}</div>{/if}
</section>

<style>
  .page {
    position: absolute;
    inset: 0;
    isolation: isolate;
    display: flex;
    flex-direction: column;
    background: var(--bg);
  }
  .page.sub {
    z-index: 2;
  }
  header {
    position: relative;
    z-index: 3;
    flex: none;
    display: flex;
    align-items: center;
    justify-content: space-between;
    gap: 12px;
    padding: 64px 20px 10px 24px;
  }
  header.sub {
    padding: 60px 16px 8px;
  }
  header:empty {
    display: none;
  }
  header::after {
    content: "";
    position: absolute;
    left: 0;
    right: 0;
    top: 100%;
    height: 22px;
    pointer-events: none;
    background: linear-gradient(var(--bg), transparent);
    opacity: 0;
    transition: opacity var(--dur) var(--ease);
  }
  header.moved::after {
    opacity: 1;
  }
  h1 {
    margin: -8px 0;
    padding: 2px 0;
    font: 600 calc(33px * var(--t)) / 1.6 var(--head);
    letter-spacing: -0.4px;
  }
  h2 {
    flex: 1;
    text-align: center;
    font: 600 calc(18px * var(--t)) / 1.6 var(--head);
  }
  header > .rnd,
  .right {
    min-width: 46px;
    height: 46px;
  }
  .right {
    display: flex;
    justify-content: flex-end;
    align-items: center;
    gap: 8px;
  }
  .right:empty {
    min-width: 46px;
  }
  .scroll {
    flex: 1;
    min-height: 0;
    overflow: hidden auto;
    padding: 6px 16px 44px;
  }
  .scroll.foot {
    padding-bottom: 112px;
  }
  .scroll.bare {
    padding: 0;
  }
  .under {
    position: absolute;
    left: 16px;
    right: 16px;
    bottom: 30px;
    z-index: 3;
  }
</style>
