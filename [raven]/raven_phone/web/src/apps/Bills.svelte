<script>
  import Dues from "../components/due/Dues.svelte";
  import { phone, t } from "../lib/phone.svelte.js";

  // The bills of a phone without a bank app
  let { active } = $props();
  let wish = $state({ at: null, seq: 0 });
  $effect(() => {
    if (phone.go?.id !== "bills") return;
    wish = { at: phone.go.data?.id || null, seq: phone.go.seq };
    phone.go = null;
  });
</script>

<Dues at={wish.at} seq={wish.seq} here={active && phone.shown && !phone.locked} title={t("app_bills")} />
