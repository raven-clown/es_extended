<script>
  import Deeds from "../components/Deeds.svelte";
  import OfficeGangs from "./OfficeGangs.svelte";
  import OfficeRank from "./OfficeRank.svelte";
  import Staff from "./Staff.svelte";
  import Stay from "../components/Stay.svelte";
  import Tabs from "../components/Tabs.svelte";
  import Waits from "./Waits.svelte";
  import { app } from "../lib/store.svelte.js";
  import { officeTabs } from "../lib/logic.js";

  let { shown = true } = $props();

  const t = $derived(app.t);
  const tabs = $derived(officeTabs(app.config, app.council));
  const at = $derived(tabs.includes(app.desk) ? app.desk : tabs[0]);

  function turn(id) {
    app.sound();
    app.desk = id;
  }
</script>

<section class="main">
  {#if tabs.length > 1}
    <div class="bar"><Tabs items={tabs.map((id) => ({ id, label: t[`tab_${id}`] }))} value={at} onchange={turn} look="plain" /></div>
  {/if}
  <Stay ids={tabs} {at}>
    {#snippet page(id, open)}
      {#if id === "gangs"}
        <OfficeGangs shown={shown && open} />
      {:else if id === "waits"}
        <Waits shown={shown && open} />
      {:else if id === "rank"}
        <OfficeRank shown={shown && open} />
      {:else if id === "log"}
        <Deeds shown={shown && open} />
      {:else}
        <Staff shown={shown && open} />
      {/if}
    {/snippet}
  </Stay>
</section>
