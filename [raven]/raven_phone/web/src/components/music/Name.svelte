<script>
  import { onMount } from "svelte";
  import Sheet from "../Sheet.svelte";
  import { phone, t } from "../../lib/phone.svelte.js";

  let { value = "", title, onsave, onclose } = $props();
  let name = $state(value);
  let busy = $state(false);
  let box = $state();
  onMount(() => box.focus());
  async function save(e) {
    e.preventDefault();
    if (busy || !name.trim()) return;
    busy = true;
    if (await onsave(name)) onclose();
    busy = false;
  }
</script>

<Sheet {title} {onclose}>
  <form onsubmit={save}>
    <div class="group"><label class="field"><span>{t("music_list_name")}</span><input bind:this={box} bind:value={name} maxlength={phone.cfg.music.name} /></label></div>
    <button class="btn main press" disabled={busy || !name.trim()}>{t("save")}</button>
  </form>
</Sheet>

<style>
  .btn {
    width: 100%;
    margin-top: 14px;
  }
</style>
