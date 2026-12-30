<script>
  import Icon from "./Icon.svelte";
  import Picture from "./Picture.svelte";
  import { more } from "../lib/scroll.js";
  import { press, t, ui } from "../lib/ui.svelte.js";

  let picked = $state("");

  const list = $derived(ui.parts.news);
  const at = $derived(Math.max(0, list.findIndex((entry) => entry.id === picked)));
</script>

{#if list.length}
  <div class="news">
    <div class="list fade" use:more>
      {#each list as entry, i (entry.id)}
        <button type="button" class="r-card" class:on={i === at} aria-pressed={i === at} onclick={() => (picked = entry.id)}>
          <strong class="two">{entry.title}</strong>
          <small class="cut">{[entry.date, entry.tag].filter(Boolean).join(", ")}</small>
        </button>
      {/each}
    </div>
    <div class="texts">
      {#each list as entry, i (entry.id)}
        <article class="fade" class:on={i === at} inert={i !== at} use:more>
          {#if entry.image}<div class="picture"><Picture image={entry.image} /></div>{/if}
          <div class="head">
            <h3>{entry.title}</h3>
            {#if entry.date}<small>{entry.date}</small>{/if}
          </div>
          {#if entry.text}<p>{entry.text}</p>{/if}
          {#if entry.button}<button type="button" class="r-go" onclick={() => press(entry.id)}>{entry.button}</button>{/if}
        </article>
      {/each}
    </div>
  </div>
{:else}
  <p class="none"><i class="r-disc off" style="--size:46"><Icon name="bell" size={24} /></i>{t("no_news")}</p>
{/if}

<style>
  .news {
    display: grid;
    grid-template-columns: calc(312 * var(--u)) minmax(0, 1fr);
    gap: calc(12 * var(--u));
    height: 100%;
    padding: calc(12 * var(--u));
  }
  .list {
    display: flex;
    flex-direction: column;
    gap: calc(8 * var(--u));
    min-height: 0;
    overflow-y: auto;
  }
  .list button {
    display: grid;
    flex: none;
    gap: calc(3 * var(--u));
    min-height: calc(66 * var(--u));
    padding: calc(12 * var(--u)) calc(16 * var(--u));
    align-content: center;
    border: 0;
    text-align: left;
    color: var(--text);
    cursor: pointer;
  }
  .list button:focus-visible {
    outline-offset: calc(-3 * var(--u));
  }
  .list strong {
    font-family: var(--font-head);
    font-size: calc(14.5 * var(--u));
    font-weight: 600;
    line-height: 1.4;
  }
  small {
    font-size: calc(12.5 * var(--u));
    line-height: 1.4;
    color: var(--text-2);
  }
  .texts {
    position: relative;
    overflow: hidden;
    border-radius: calc(16 * var(--u));
    background: rgba(3, 5, 9, 0.5);
    box-shadow: inset 0 0 0 calc(1 * var(--u)) var(--edge);
  }
  article {
    position: absolute;
    inset: 0;
    padding: calc(24 * var(--u)) calc(30 * var(--u));
    overflow-y: auto;
    opacity: 0;
    pointer-events: none;
    transition: opacity var(--dur) var(--ease);
  }
  .on {
    opacity: 1;
    pointer-events: auto;
  }
  .picture {
    position: relative;
    overflow: hidden;
    height: calc(150 * var(--u));
    margin-bottom: calc(18 * var(--u));
    border-radius: calc(12 * var(--u));
  }
  .head {
    display: grid;
    gap: calc(3 * var(--u));
    margin-bottom: calc(14 * var(--u));
  }
  h3 {
    font-family: var(--font-head);
    font-size: calc(23 * var(--u));
    font-weight: 600;
    line-height: 1.35;
  }
  article p {
    max-width: calc(600 * var(--u));
    font-size: calc(15 * var(--u));
    line-height: 1.7;
    white-space: pre-line;
    overflow-wrap: anywhere;
    color: #cdd3df;
  }
  .r-go {
    height: calc(42 * var(--u));
    margin-top: calc(20 * var(--u));
    padding: 0 calc(28 * var(--u));
  }
</style>
