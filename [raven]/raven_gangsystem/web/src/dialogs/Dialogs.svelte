<script>
  import Confirm from "./Confirm.svelte";
  import Form from "./Form.svelte";
  import Notice from "./Notice.svelte";
  import Past from "./Past.svelte";
  import People from "./People.svelte";
  import Protect from "./Protect.svelte";
  import { app } from "../lib/store.svelte.js";
  import { fade, rise } from "../lib/motion.js";

  const KINDS = {
    invite: People,
    add: People,
    create: Form,
    edit: Form,
    notice: Notice,
    past: Past,
    protect: Protect,
    kick: Confirm,
    lead: Confirm,
    leave: Confirm,
    disband: Confirm,
  };

  const Kind = $derived(app.dialog && KINDS[app.dialog.kind]);
  const big = $derived(Kind === Form);
</script>

{#if Kind}
  <div class="scrim" transition:fade onmousedown={(e) => e.target === e.currentTarget && app.back()}>
    {#key app.dialog}
      <div class="dialog" class:big role="dialog" in:rise>
        <Kind dialog={app.dialog} />
      </div>
    {/key}
  </div>
{/if}
