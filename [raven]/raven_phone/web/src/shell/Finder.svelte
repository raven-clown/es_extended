<script>
  import AppIcon from "../components/AppIcon.svelte";
  import Icon from "../components/Icon.svelte";
  import { fade } from "../lib/motion.js";
  import { installedApps, openApp, phone, t } from "../lib/phone.svelte.js";
  let text = $state("");
  let box = $state();
  const found = $derived(installedApps().filter((app) => app.label.toLowerCase().includes(text.trim().toLowerCase())));
  $effect(() => box?.focus());
</script>

<div class="finder" transition:fade={{}}>
  <button class="out" tabindex="-1" aria-hidden="true" onclick={() => (phone.search = false)}></button>
  <label class="gd"><Icon name="search" size={20} width={2.2} /><input bind:this={box} bind:value={text} maxlength="40" placeholder={t("search")} onkeydown={(e) => e.key === "Enter" && found[0] && openApp(found[0].id)} /></label>
  <div class="grid">
    {#each found as app (app.id)}
      <button class="press" onclick={() => openApp(app.id)}><AppIcon {app} size={68} /><span class="cut">{app.label}</span></button>
    {:else}<p>{t("nothing_found")}</p>{/each}
  </div>
</div>

<style>
  .finder {
    position: absolute;
    inset: 0;
    z-index: 4;
    padding: 76px 18px 40px;
    color: #fff;
    background: rgba(8, 9, 14, 0.55);
    backdrop-filter: blur(26px);
    overflow: hidden auto;
  }
  .out {
    position: absolute;
    inset: 0;
    cursor: default;
  }
  label {
    position: relative;
    display: flex;
    align-items: center;
    gap: 11px;
    height: 52px;
    padding: 0 18px;
    border-radius: 18px;
    font-size: 17px;
  }
  .grid {
    position: relative;
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 20px 0;
    margin-top: 28px;
  }
  .grid button {
    display: grid;
    justify-items: center;
    gap: 6px;
    min-width: 0;
    font-size: 13px;
    font-weight: 500;
  }
  .grid span {
    max-width: 97px;
  }
  p {
    grid-column: 1 / -1;
    text-align: center;
  }
</style>
