<script>
  import { ui } from "../lib/state.svelte.js";
  import { imageOf, formatCount, FALLBACK_IMAGE } from "../lib/items.js";

  let { onconfirm } = $props();

  let id = $state("");
  let amount = $state("");
  let badId = $state(false);
  let badAmount = $state(false);

  const d = $derived(ui.dialog);
  const isWeapon = $derived(d?.item.type === "weapon");

  $effect(() => {
    if (d) {
      id = "";
      amount = isWeapon ? "1" : "";
    }
  });

  function flag(setter) {
    setter(true);
    setTimeout(() => setter(false), 600);
  }

  function confirm() {
    const n = Number(amount);
    const okAmount = Number.isInteger(n) && n > 0;
    const okId = d.mode !== "give" || String(id).trim().length > 0;
    if (!okAmount) flag((v) => (badAmount = v));
    if (!okId) flag((v) => (badId = v));
    if (!okAmount || !okId) return;
    onconfirm(d.mode, d.item, n, String(id).trim());
  }

  function key(e) {
    if (e.key === "Enter") confirm();
  }
</script>

{#if d}
  <div id="input-menu-frame" class={d.mode}>
    <div class="input-menu">
      <div class="info-items">
        <img
          class="image"
          src={imageOf(ui.config, ui.images, d.item)}
          alt=""
          onerror={(e) => (e.currentTarget.src = FALLBACK_IMAGE)}
        />
        <div class="info-data">
          <div class="label"><span>{d.item.label || d.item.name}</span></div>
          <div class="info-amount"><div class="amount"><span>{formatCount(d.item.count)}</span></div></div>
        </div>
      </div>
      <div class="amount-input">
        {#if d.mode === "give"}
          <div class="input-id">
            <div class="icon"><iconify-icon icon="bx:user"></iconify-icon></div>
            <div class="box-id">
              <input type="number" min="1" placeholder={ui.config.locale.player_id} bind:value={id} onkeydown={key} style={badId ? "outline:2px solid #E12A29" : ""} />
            </div>
          </div>
        {/if}
        {#if !isWeapon}
          <div class="input-amout">
            <div class="box-amout">
              <input type="number" min="1" placeholder={ui.config.locale.amount} bind:value={amount} onkeydown={key} style={badAmount ? "outline:2px solid #E12A29" : ""} />
            </div>
            <div class="button-max" id="max" role="button" tabindex="-1" onclick={() => (amount = String(Math.max(0, Math.floor(d.item.count || 0))))}>
              <span class="max_span">{ui.config.locale.max}</span>
            </div>
          </div>
        {/if}
      </div>
      <div class="button-action">
        <div class="body-action">
          <img src="img/assets/right-icon.svg" class="give" alt="" />
          <img src="img/assets/right-ricon.svg" class="drop" alt="" />
          <div class="confirm" role="button" tabindex="-1" onclick={confirm}><span class="confirm_span">{ui.config.locale.confirm}</span></div>
          <img src="img/assets/left-ricon.svg" class="drop" alt="" />
          <img src="img/assets/left-icon.svg" class="give" alt="" />
        </div>
      </div>
    </div>
  </div>
{/if}
