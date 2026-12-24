<script>
  import { onMount } from "svelte";
  import Row from "../Row.svelte";
  import Sheet from "../Sheet.svelte";
  import Skeleton from "../Skeleton.svelte";
  import { money } from "../../lib/bank.svelte.js";
  import { isPayable } from "../../lib/due.js";
  import { aboutText, dues, fromText, loadDues, sendDue } from "../../lib/dues.svelte.js";
  import { t } from "../../lib/phone.svelte.js";

  // Which of the own bills goes into this chat
  let { room, onclose } = $props();
  let busy = $state(false);
  const waited = !dues.list;
  onMount(loadDues);
  const list = $derived((dues.list || []).filter(isPayable));

  async function pick(bill) {
    if (busy) return;
    busy = true;
    if (await sendDue(room.id, bill)) return onclose();
    busy = false;
  }
</script>

<Sheet title={t("due_pick")} {onclose}>
  <div class="hold" class:waited>
    {#if list.length}<div class="group">{#each list as bill (bill.id)}<Row icon="due" label={fromText(bill)} text={aboutText(bill)} value={money(bill.owed)} disabled={busy} onclick={() => pick(bill)} />{/each}</div>
    {:else if dues.list || dues.failed}<p class="hint">{dues.failed || t("dues_none")}</p>
    {:else}<Skeleton rows={3} height={66} />{/if}
  </div>
  <p class="hint">{t("due_pick_text")}</p>
</Sheet>

<style>
  .hold {
    max-height: 420px;
    overflow: hidden auto;
  }
  .waited {
    min-height: 200px;
  }
</style>
