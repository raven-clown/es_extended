<script>
  import Icon from "../Icon.svelte";
  import Skeleton from "../Skeleton.svelte";
  import { can, phone, pictureUrl, t } from "../../lib/phone.svelte.js";
  import { inside, photos, spaceText } from "../../lib/photos.svelte.js";

  let { onopen, onnew, ontrash } = $props();
  const { most, albums: room } = phone.cfg.pictures;
  const { shelf } = $derived(photos);
  const stars = $derived(shelf ? inside({ ids: shelf.stars }) : []);
</script>

{#if !shelf || !photos.list}
  <Skeleton rows={4} columns={2} height={204} />
{:else}
  {#if can("albums")}
    <button class="stars press" onclick={() => onopen(0)}>
      {#each stars.slice(0, 3) as p, i (p.id)}<img src={pictureUrl(p.name, i > 0)} alt="" class:first={i === 0} />{/each}
      <span class:none={!stars.length}><i><Icon name="heart" size={20} solid /></i><b>{t("album_stars")}</b><small>{stars.length || t("album_stars_none")}</small></span>
    </button>
    <div class="albums">
      {#each shelf.albums as album (album.id)}
        {@const list = inside(album)}
        <button class="press" onclick={() => onopen(album.id)}>
          <span class="cover" class:three={list.length > 2}>
            {#if list.length}{#each list.slice(0, list.length > 2 ? 3 : 1) as p (p.id)}<img src={pictureUrl(p.name, true)} alt="" />{/each}{:else}<Icon name="album" size={34} width={1.4} />{/if}
          </span>
          <b class="cut">{album.name}</b><small>{t("album_count", list.length)}</small>
        </button>
      {/each}
      {#if shelf.albums.length < room}<button class="press" onclick={onnew}><span class="cover new"><Icon name="plus" size={32} /></span><b>{t("album_new")}</b><small>&nbsp;</small></button>{/if}
    </div>
  {/if}
  <div class="group space">
    <p><b>{spaceText(shelf.bytes)}</b><span>{t("photos_count", photos.list.length, most)}</span></p>
    <i><u style:transform="scaleX({Math.min(1, photos.list.length / most)})"></u></i>
    {#if can("trash")}<button onclick={ontrash}><Icon name="trash" size={21} /><span>{t("trash")}</span><em>{shelf.trash || ""}</em><Icon name="next1" size={17} width={2.2} /></button>{/if}
  </div>
{/if}

<style>
  .stars {
    position: relative;
    display: grid;
    grid-template-columns: 2fr 1fr;
    grid-template-rows: 1fr 1fr;
    gap: 3px;
    width: 100%;
    height: 214px;
    border-radius: 20px;
    overflow: hidden;
    background: var(--card);
  }
  .stars img {
    width: 100%;
    height: 100%;
    min-height: 0;
    object-fit: cover;
    grid-row: span 2;
  }
  .stars img:first-child:nth-last-child(2) {
    grid-column: span 2;
  }
  .stars img:not(.first):nth-last-child(n + 3),
  .stars img:not(.first):nth-child(3) {
    grid-row: span 1;
  }
  .stars > span {
    position: absolute;
    left: 0;
    right: 0;
    bottom: 0;
    display: flex;
    align-items: center;
    gap: 9px;
    padding: 46px 17px 13px;
    color: #fff;
    background: linear-gradient(transparent, rgba(5, 8, 15, 0.78));
  }
  .stars > .none {
    top: 0;
    color: var(--tx);
    background: none;
    padding-top: 13px;
    align-items: flex-end;
  }
  .stars i {
    display: grid;
    padding-bottom: 1px;
  }
  .stars b {
    flex: 1;
    font: 600 calc(18px * var(--t)) / 1.4 var(--head);
  }
  .stars small {
    font-size: calc(14.5px * var(--t));
    opacity: 0.86;
  }
  .albums {
    display: grid;
    grid-template-columns: 1fr 1fr;
    gap: 18px 14px;
    margin-top: 18px;
  }
  .albums button {
    min-width: 0;
  }
  .cover {
    display: grid;
    place-items: center;
    height: 156px;
    margin-bottom: 8px;
    border-radius: 18px;
    overflow: hidden;
    color: var(--tx3);
    background: var(--card);
  }
  .three {
    grid-template: 1fr 1fr / 1.9fr 1fr;
    gap: 3px;
  }
  .cover img {
    width: 100%;
    height: 100%;
    min-height: 0;
    object-fit: cover;
  }
  .three img:first-child {
    grid-row: span 2;
  }
  .new {
    color: var(--link);
  }
  .albums b,
  .albums small {
    display: block;
    padding: 0 4px;
  }
  .albums b {
    font: 500 calc(16.5px * var(--t)) / 1.4 var(--head);
  }
  .albums small {
    font-size: calc(14px * var(--t));
    color: var(--tx2);
  }
  .space {
    margin-top: 24px;
    padding-top: 15px;
  }
  .space p {
    display: flex;
    align-items: baseline;
    justify-content: space-between;
    padding: 0 18px;
    font-size: calc(14.5px * var(--t));
    color: var(--tx2);
  }
  .space p b {
    font: 600 calc(21px * var(--t)) / 1.3 var(--head);
    color: var(--tx);
  }
  .space > i {
    display: block;
    height: 7px;
    margin: 9px 18px 16px;
    border-radius: 4px;
    overflow: hidden;
    background: var(--card2);
  }
  u {
    display: block;
    height: 100%;
    border-radius: 4px;
    background: linear-gradient(90deg, #0a8fe8, #36bcff);
    transform-origin: 0 0;
    transition: transform var(--dur) var(--ease);
  }
  .space button {
    display: flex;
    align-items: center;
    gap: 12px;
    width: 100%;
    height: 56px;
    padding: 0 16px 0 18px;
    border-top: 1px solid var(--line);
    color: var(--tx2);
    font-size: calc(16px * var(--t));
  }
  .space button span {
    flex: 1;
    color: var(--tx);
    font-weight: 500;
  }
  em {
    font-style: normal;
  }
</style>
