<script>
  import Pad from "../components/Pad.svelte";
  import { ask } from "../lib/nui.js";
  import { complain, opened, phone, stayLocked, t, wallUrl } from "../lib/phone.svelte.js";

  let wait = $state(0);
  $effect(() => {
    if (wait <= 0) return;
    const timer = setTimeout(() => (wait -= 1), 1000);
    return () => clearTimeout(timer);
  });

  async function check(code) {
    const { value, why } = await ask("self", "unlock", code);
    if (why) {
      complain(why);
      return false;
    }
    if (value[0]) {
      opened();
      return true;
    }
    wait = value[1] || 0;
    return false;
  }
</script>

<div class="code">
  <img src={wallUrl(phone.settings?.lock)} alt="" />
  <Pad title={wait > 0 ? t("passcode_wait", wait) : t("passcode_enter")} size={phone.me.code || 4} disabled={wait > 0} {check} oncancel={stayLocked} />
</div>

<style>
  .code {
    position: absolute;
    inset: 0;
    display: grid;
    place-items: center;
    color: #fff;
    background: #0b0c10;
  }
  img {
    position: absolute;
    inset: -40px;
    width: calc(100% + 80px);
    height: calc(100% + 80px);
    object-fit: cover;
    filter: blur(30px) brightness(0.5);
  }
</style>
