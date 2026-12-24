<script>
  import Deeds from "../components/Deeds.svelte";
  import OfficeGangs from "./OfficeGangs.svelte";
  import Staff from "./Staff.svelte";
  import Tabs from "../components/Tabs.svelte";
  import Waits from "./Waits.svelte";
  import { app } from "../lib/store.svelte.js";
  import { officeTabs } from "../lib/logic.js";
  import { rise } from "../lib/motion.js";

  const t = $derived(app.t);
  const tabs = $derived(officeTabs(app.config, app.council));
  let tab = $state("gangs");
  const at = $derived(tabs.includes(tab) ? tab : tabs[0]);

  function turn(id) {
    app.sound();
    tab = id;
  }
</script>

<section class="main">
  {#if tabs.length > 1}
    <div class="bar"><Tabs items={tabs.map((id) => ({ id, label: t[`tab_${id}`] }))} value={at} onchange={turn} look="plain" /></div>
  {/if}
  {#key at}
    <div class="main scroll" in:rise>
      {#if at === "gangs"}
        <OfficeGangs />
      {:else if at === "waits"}
        <Waits />
      {:else if at === "log"}
        <Deeds />
      {:else}
        <Staff />
      {/if}
    </div>
  {/key}
</section>
