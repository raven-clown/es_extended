<script>
  import { onMount } from "svelte";
  import Sheet from "../Sheet.svelte";
  import { phone, t } from "../../lib/phone.svelte.js";

  let { title, value = "", onsave, onclose } = $props();
  let text = $state(value);
  let busy = $state(false);
  let box = $state();
  onMount(() => box.focus());
  async function save() {
    if (!text.trim() || busy) return;
    busy = true;
    if (await onsave(text.trim())) onclose();
    busy = false;
  }
</script>

<Sheet {title} {onclose}>
  <label class="group field"><span>{t("album_label")}</span><input bind:this={box} bind:value={text} maxlength={phone.cfg.pictures.albumName} onkeydown={(e) => e.key === "Enter" && save()} /></label>
  <button class="btn main press" onclick={save} disabled={!text.trim() || busy}>{t("save")}</button>
</Sheet>

<style>
  button {
    width: 100%;
    margin-top: 16px;
  }
</style>
