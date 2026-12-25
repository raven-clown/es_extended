<script>
  import Icon from "./Icon.svelte";
  import { pictureUrl } from "../lib/phone.svelte.js";
  let { name = "", picture = null, size = 48, icon = "user" } = $props();
  let broken = $state(null);
  const letter = $derived([...name.trim()].find((c) => /[\p{L}\p{N}]/u.test(c) && !/[เแโใไ]/.test(c)) || "");
  const hue = $derived([...name].reduce((sum, c) => (sum * 31 + c.codePointAt(0)) % 360, 210));
</script>

<div class="av" style:width="{size}px" style:height="{size}px" style:font-size="{size * 0.42}px" style:--h={hue}>
  {#if picture && broken !== picture}
    <img src={pictureUrl(picture, size < 200)} alt="" loading="lazy" onerror={() => (broken = picture)} />
  {:else}
    {#if letter}{letter.toUpperCase()}{:else}<Icon name={icon} size={size * 0.5} width={1.6} />{/if}
  {/if}
</div>

<style>
  .av {
    display: grid;
    place-items: center;
    flex: none;
    overflow: hidden;
    border-radius: 50%;
    font-family: var(--head);
    font-weight: 600;
    line-height: 1;
    color: #fff;
    background: linear-gradient(170deg, hsl(var(--h), 34%, 58%), hsl(var(--h), 38%, 34%));
    box-shadow: inset 0 1px 1px rgba(255, 255, 255, 0.35);
  }
  img {
    width: 100%;
    height: 100%;
    object-fit: cover;
  }
</style>
