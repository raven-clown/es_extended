<script>
  import Icon from "./Icon.svelte";
  import { pushLayer } from "../lib/layers.js";
  import { t } from "../lib/i18n.js";

  let { options = [], value = $bindable(), placeholder = "", searchable = false, up = false, custom = null, onchange } = $props();

  let open = $state(false);
  let query = $state("");
  let hot = $state(0);
  let root;
  let pop;

  const current = $derived(options.find((o) => o.value === value) ?? (custom && value ? { value, label: value } : undefined));
  const shown = $derived.by(() => {
    const q = query.trim().toLowerCase();
    if (!q) return options;
    const list = options.filter((o) => String(o.label).toLowerCase().includes(q) || String(o.value).toLowerCase().includes(q));
    const typed = custom ? custom(query.trim()) : null;
    if (typed && !options.some((o) => o.value === typed)) {
      list.push({ value: typed, label: typed, hint: t("notListed") });
    }
    return list;
  });

  function toggle() {
    if (open) return hide();
    open = true;
    query = "";
    hot = Math.max(0, options.findIndex((o) => o.value === value));
    pop = pushLayer(hide);
  }

  function hide() {
    open = false;
    pop?.();
    pop = null;
  }

  function choose(o) {
    if (!o) return;
    value = o.value;
    hide();
    onchange?.(o.value);
  }

  function key(e) {
    if (!open) {
      if (e.key === "ArrowDown" || e.key === "Enter" || e.key === " ") {
        e.preventDefault();
        toggle();
      }
      return;
    }
    if (e.key === "ArrowDown") {
      e.preventDefault();
      hot = Math.min(shown.length - 1, hot + 1);
    } else if (e.key === "ArrowUp") {
      e.preventDefault();
      hot = Math.max(0, hot - 1);
    } else if (e.key === "Enter") {
      e.preventDefault();
      choose(shown[hot]);
    }
  }

  function outside(e) {
    if (open && root && !root.contains(e.target)) hide();
  }

  function focusSearch(node) {
    node.focus();
  }

  function scrollHot(node, active) {
    if (active) node.scrollIntoView({ block: "nearest" });
    return {
      update(a) {
        if (a) node.scrollIntoView({ block: "nearest" });
      },
    };
  }

  $effect(() => () => pop?.());
</script>

<svelte:window onpointerdown={outside} />

<div class="picker" class:open bind:this={root}>
  <button type="button" class="face" onclick={toggle} onkeydown={key}>
    <span class:muted={!current}>{current ? current.label : placeholder}</span>
    <span class="chev"><Icon name="chev" size={14} /></span>
  </button>
  {#if open}
    <div class="menu" class:up>
      {#if searchable}
        <input class="input" bind:value={query} oninput={() => (hot = 0)} onkeydown={key} placeholder={t("filter")} spellcheck="false" use:focusSearch />
      {/if}
      <div class="scroll">
        {#each shown as o, i (o.value)}
          <button type="button" class="opt" class:hot={i === hot} class:sel={o.value === value} onpointerenter={() => (hot = i)} onclick={() => choose(o)} use:scrollHot={i === hot}>
            <span>{o.label}</span>
            {#if o.hint}<small>{o.hint}</small>{:else if o.value === value}<Icon name="check" size={13} />{/if}
          </button>
        {:else}
          <div class="opt muted">{t("noMatch")}</div>
        {/each}
      </div>
    </div>
  {/if}
</div>
