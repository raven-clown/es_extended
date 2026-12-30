<script>
  import Face from "./Face.svelte";
  import Swap from "./Swap.svelte";

  let { person, own, talking, texts } = $props();
</script>

<div class="soul" class:heard={talking}>
  <Face picture={person.picture} name={person.name} size={26} {talking} />
  <span class="who">{person.name}</span>
  <span class="which">{own ? texts.you : person.id}</span>
  <span class="state" class:off={person.muted || person.deaf}>
    <span class="bars" class:on={talking && !person.muted}><i></i><i></i><i></i></span>
    <span class="quiet"><Swap a="mic-off" b="ear-off" on={person.deaf} size={16} /></span>
  </span>
</div>
