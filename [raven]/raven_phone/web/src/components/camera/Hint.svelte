<script>
  // A key of the camera, what it does and how that is set now
  let { keys, label, value, on = false, away = false, right = false } = $props();
</script>

<div class="hint on-game" class:on class:away class:right>
  <span class="keys">{#each keys as key (key.text)}<kbd class:down={key.on} class:long={key.text.length > 2}>{key.text}</kbd>{/each}</span>
  <p><b>{label}</b><em>{value}</em></p>
</div>

<style>
  .hint {
    display: flex;
    align-items: center;
    gap: 13px;
    width: 224px;
    height: 62px;
    padding: 0 11px;
    border-radius: 18px;
    transition: opacity var(--dur) var(--ease), transform var(--dur) var(--ease);
  }
  .right {
    flex-direction: row-reverse;
    text-align: right;
  }
  .away {
    opacity: 0;
    transform: translateX(-14px);
  }
  .keys {
    display: flex;
    gap: 5px;
  }
  kbd {
    display: grid;
    place-items: center;
    min-width: 38px;
    height: 38px;
    padding: 0 6px;
    border-radius: 12px;
    font: 600 17px var(--head);
    color: #fff;
    background: rgba(255, 255, 255, 0.1);
    box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.18);
    transition: box-shadow var(--dur) var(--ease);
  }
  kbd.long {
    padding: 0 10px;
    font-size: 15px;
  }
  .on kbd,
  kbd.down {
    background: linear-gradient(180deg, rgba(10, 175, 251, 0.16), rgba(10, 175, 251, 0.5)), #080b12;
    box-shadow: inset 0 0 0 1.5px #0aaffb, 0 0 15px rgba(10, 175, 251, 0.38);
  }
  p {
    flex: 1;
    min-width: 0;
    line-height: 1.3;
  }
  b,
  em {
    display: block;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
  b {
    font-weight: 500;
    font-size: 16.5px;
  }
  em {
    font-style: normal;
    font-size: 15px;
    color: rgba(255, 255, 255, 0.7);
  }
  .on em {
    color: #6fd0ff;
  }
</style>
