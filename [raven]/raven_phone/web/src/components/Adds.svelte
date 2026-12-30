<script>
  import Icon from "./Icon.svelte";
  import Sheet from "./Sheet.svelte";

  // What a chat sends besides text: { label, icon, color, onclick }
  let { items, onclose } = $props();
</script>

<Sheet {onclose}>
  <div class="adds">
    {#each items as one (one.icon)}<button class="press" onclick={one.onclick}><i class="rnd" style="background:linear-gradient({one.color})"><Icon name={one.icon} size={27} /></i>{one.label}</button>{/each}
  </div>
</Sheet>

<style>
  .adds {
    display: grid;
    grid-template-columns: repeat(4, 1fr);
    gap: 18px 0;
    padding: 12px 0 10px;
  }
  button {
    display: grid;
    justify-items: center;
    align-content: start;
    gap: 9px;
    font-weight: 500;
    font-size: 14.5px;
    text-align: center;
  }
  i {
    width: 66px;
    height: 66px;
    color: #fff;
    box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35), 0 12px 20px -12px rgba(0, 0, 0, 0.7);
  }
</style>
