<script>
  import Row from "./Row.svelte";
  import Sheet from "./Sheet.svelte";
  import { setFlags } from "../lib/chats.svelte.js";
  import { phone, t } from "../lib/phone.svelte.js";
  import { longText } from "../lib/plans.svelte.js";
  import { MUTED } from "../lib/talk.js";
  // For how long a chat makes no sound
  let { room, onclose } = $props();
  const pick = (minutes) => {
    onclose();
    setFlags(room.id, room.flags | MUTED, minutes);
  };
</script>

<Sheet title={t("chat_mute")} {onclose}>
  <div class="group">
    {#each phone.cfg.messages.mute as minutes (minutes)}<Row icon={minutes < 1440 ? "clock" : "date"} label={longText(minutes)} onclick={() => pick(minutes)} />{/each}
    <Row icon="mute" label={t("mute_ever")} onclick={() => pick(0)} />
  </div>
  <p class="hint">{t("mute_text")}</p>
</Sheet>
