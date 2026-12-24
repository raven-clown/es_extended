<script>
  import Icon from "./Icon.svelte";

  let { value = $bindable(""), hint = "" } = $props();
</script>

<label class="field search">
  <Icon name="find" />
  <input type="text" maxlength="40" spellcheck="false" placeholder={hint} bind:value />
</label>
