<script>
  import { onMount } from "svelte";
  import Avatar from "./Avatar.svelte";
  import Icon from "./Icon.svelte";
  import Page from "./Page.svelte";
  import Row from "./Row.svelte";
  import Search from "./Search.svelte";
  import Skeleton from "./Skeleton.svelte";
  import { faceOf, loadPeople, nameOf, people } from "../lib/people.svelte.js";
  import { number, phone, t } from "../lib/phone.svelte.js";
  import { digits } from "../lib/rules.js";

  // onpick gets { number, name, picture }, a list of them with many, or what one of the rows of extra is
  let { title, many = 0, yes = "", without = [], extra = [], extraTitle = "", contacts = true, free = contacts, onpick, onclose, top = null } = $props();
  let find = $state("");
  let taken = $state([]);
  onMount(loadPeople);

  const list = $derived.by(() => {
    const text = find.trim().toLowerCase();
    const num = digits(text);
    return (contacts ? people.list || [] : [])
      .filter((c) => c.number !== phone.me.number && !without.includes(c.number) && (!text || c.name.toLowerCase().includes(text) || (num && c.number.includes(num))))
      .sort((a, b) => a.name.localeCompare(b.name, t("date_locale")));
  });
  const more = $derived(extra.filter((r) => !find || r.name.toLowerCase().includes(find.trim().toLowerCase())));
  const typed = $derived(free && digits(find).length >= 3 && !/\p{L}/u.test(find) && digits(find) !== phone.me.number && !people.list?.some((c) => c.number === digits(find)) ? digits(find) : null);
  const has = (num) => taken.some((c) => c.number === num);

  function pick(c) {
    const one = { number: c.number, name: c.shown || null, picture: c.face || null };
    if (!many) return onpick(one);
    if (has(c.number)) taken = taken.filter((v) => v.number !== c.number);
    else if (taken.length < many) {
      taken = [...taken, one];
      if (typed === c.number) find = "";
    }
  }
</script>

<Page {title} onback={onclose}>
  {#snippet foot()}{#if many}<button class="btn main press" style="width:100%" disabled={!taken.length} onclick={() => onpick(taken)}>{yes}{#if taken.length}&nbsp;{taken.length}{/if}</button>{/if}{/snippet}
  <Search bind:value={find} />
  {#if taken.length}
    <div class="taken">
      {#each taken as c (c.number)}<button class="press" onclick={() => pick(c)} aria-label="{t('remove')} {nameOf(c.number, c.name)}"><Avatar name={nameOf(c.number, c.name)} picture={faceOf(c.number, c.picture)} size={56} /><i><Icon name="x" size={12} width={3} /></i><span class="cut">{nameOf(c.number, c.name)}</span></button>{/each}
    </div>
  {/if}
  {@render top?.()}
  {#if typed}
    <div class="group first"><Row icon="phone" label={number(typed)} text={t("pick_number")} check={has(typed)} onclick={() => pick({ number: typed })} /></div>
  {/if}
  {#if more.length}
    <p class="lead">{extraTitle}</p>
    <div class="group">{#each more as r (r.id)}<Row label={r.name} onclick={() => onpick(r)}>{#snippet lead()}<Avatar name={r.name} picture={r.picture} size={42} />{/snippet}</Row>{/each}</div>
  {/if}
  {#if !people.list}<Skeleton rows={6} height={62} />
  {:else if list.length}
    {#if more.length}<p class="lead">{t("app_contacts")}</p>{/if}
    <div class="group">{#each list as c (c.number)}<Row label={c.name} text={number(c.number)} check={has(c.number)} onclick={() => pick(c)}>{#snippet lead()}<Avatar name={c.name} picture={faceOf(c.number)} size={42} />{/snippet}</Row>{/each}</div>
  {:else if !typed && !more.length}<p class="hint">{t(find || !contacts ? "nothing_found" : "pick_none")}</p>{/if}
</Page>

<style>
  .first {
    margin-bottom: 14px;
  }
  .taken {
    display: flex;
    gap: 4px;
    margin: 0 -16px 14px;
    padding: 0 16px;
    overflow: auto hidden;
  }
  .taken button {
    position: relative;
    display: grid;
    justify-items: center;
    gap: 4px;
    flex: none;
    width: 74px;
    font-size: 12.5px;
  }
  .taken span {
    max-width: 72px;
  }
  .taken i {
    position: absolute;
    right: 6px;
    top: 0;
    display: grid;
    place-items: center;
    width: 20px;
    height: 20px;
    border-radius: 50%;
    color: var(--tx);
    background: var(--card2);
    box-shadow: 0 0 0 2px var(--bg);
  }
</style>
