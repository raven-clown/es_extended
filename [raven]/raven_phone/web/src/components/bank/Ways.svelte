<script>
  import { onMount } from "svelte";
  import Avatar from "../Avatar.svelte";
  import Page from "../Page.svelte";
  import Row from "../Row.svelte";
  import Search from "../Search.svelte";
  import Skeleton from "../Skeleton.svelte";
  import Icon from "../Icon.svelte";
  import Scan from "../share/Scan.svelte";
  import { account, bank, canSign, money, nameOf } from "../../lib/bank.svelte.js";
  import { targetsOf } from "../../lib/money.js";
  import { faceOf, loadPeople, people } from "../../lib/people.svelte.js";
  import { canShop } from "../../lib/shops.svelte.js";
  import { can, number, phone, t } from "../../lib/phone.svelte.js";
  import { digits } from "../../lib/rules.js";

  // onpick gets { by: "account" | "phone" | "sign" | "shop", value, name, picture }
  let { onpick, onclose } = $props();
  let find = $state("");
  let scanning = $state(false);
  onMount(() => bank.phones && loadPeople());

  function toSign({ by, place, name, person, amount }) {
    scanning = false;
    onpick({ by, value: place, name, person, amount, fixed: !!amount });
  }

  const text = $derived(find.trim().toLowerCase());
  const num = $derived(digits(find));
  const hit = (name, value) => !text || (name || "").toLowerCase().includes(text) || (num && value.includes(num));
  const typed = $derived(num && !/\p{L}/u.test(find) ? targetsOf(num, phone.cfg.number, bank.typed ? bank.format : "", bank.phones) : []);
  const own = $derived(bank.accounts.filter((a) => a.number !== bank.at && hit(nameOf(a), a.number)));
  const recent = $derived(bank.recent.filter((r) => hit(r.person, r.number)));
  const list = $derived(bank.phones ? (people.list || []).filter((c) => c.number !== phone.me.number && hit(c.name, c.number)).sort((a, b) => a.name.localeCompare(b.name, t("date_locale"))) : []);
</script>

<Page title={t("bank_send")} onback={onclose}>
  {#snippet right()}{#if can("codes") || canSign() || canShop()}<button class="rnd bar press" style="width:46px;height:46px" onclick={() => (scanning = true)} aria-label={t("scan")}><Icon name="scan" size={24} /></button>{/if}{/snippet}
  <Search bind:value={find} />
  <p class="hint tight">{t(bank.phones ? "bank_find" : "bank_find_account")}</p>
  {#if typed.length}
    <div class="group first">
      {#each typed as by (by)}<Row icon={by === "phone" ? "phone" : "bank"} label={by === "phone" ? number(num) : account(num)} text={t(by === "phone" ? "bank_by_phone" : "bank_by_account")} go onclick={() => onpick({ by, value: num })} />{/each}
    </div>
  {/if}
  {#if recent.length}
    <p class="lead">{t("bank_recent")}</p>
    <div class="faces">
      {#each recent as r (r.number)}<button class="press" onclick={() => onpick({ by: "account", value: r.number, name: r.person })}><Avatar name={r.person || ""} icon="bank" size={62} /><span class="cut">{r.person || account(r.number)}</span></button>{/each}
    </div>
  {/if}
  {#if own.length}
    <p class="lead">{t("bank_own")}</p>
    <div class="group">
      {#each own as a (a.number)}<Row label={nameOf(a)} text={account(a.number)} value={phone.settings.cover || a.balance === null ? "" : money(a.balance)} onclick={() => onpick({ by: "account", value: a.number, name: nameOf(a) })}>{#snippet lead()}<i class="chip" style:--c={a.color}></i>{/snippet}</Row>{/each}
    </div>
  {/if}
  {#if bank.phones && !people.list}<Skeleton rows={5} height={63} top={57} />
  {:else if list.length}
    <p class="lead">{t("app_contacts")}</p>
    <div class="group">{#each list as c (c.number)}<Row label={c.name} text={number(c.number)} onclick={() => onpick({ by: "phone", value: c.number, name: c.name, picture: faceOf(c.number) })}>{#snippet lead()}<Avatar name={c.name} picture={faceOf(c.number)} size={42} />{/snippet}</Row>{/each}</div>
  {:else if find && !typed.length && !recent.length && !own.length}<p class="hint">{t("nothing_found")}</p>{/if}
</Page>
{#if scanning}<Scan onclose={() => (scanning = false)} onsign={canSign() || canShop() ? toSign : null} />{/if}

<style>
  .tight {
    margin: -4px 8px 0;
  }
  .first {
    margin-top: 16px;
  }
  .faces {
    display: flex;
    gap: 6px;
    margin: 0 -16px;
    padding: 0 16px;
    overflow: auto hidden;
  }
  .faces button {
    display: grid;
    justify-items: center;
    gap: 6px;
    flex: none;
    width: 82px;
    font-size: 13px;
  }
  .faces span {
    max-width: 80px;
  }
  .chip {
    width: 42px;
    height: 28px;
    border-radius: 7px;
    background: linear-gradient(160deg, rgba(255, 255, 255, 0.3), transparent 60%), linear-gradient(rgba(6, 10, 20, 0.2), rgba(6, 10, 20, 0.4)), var(--c);
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35);
  }
</style>
