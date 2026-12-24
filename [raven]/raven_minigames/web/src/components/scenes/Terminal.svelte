<script>
  import { times } from "../../lib/draw.js";
  import Key from "../Key.svelte";
  import Line from "../Line.svelte";

  let { view, note, texts } = $props();

  // A drum of words. The last two tries stay next to the picked one, the letters they share with it are lit
  const [X, Y] = [214, 172];
  const long = $derived(note.words[0].length);
  const pitch = $derived(Math.min(52, 320 / long));
  const size = $derived(pitch * 1.4);
  const picked = $derived(view.words[view.at] ?? "");
  const tries = $derived(view.tried.length);

  const letters = (word) => [...word].map((letter, i) => (i ? letter.toLowerCase() : letter));
  // How far from the picked word, how large and how clear
  const free = $derived(tries ? [0, 134, 172] : [0, 76, 128]);
  function rowOf(word) {
    const done = view.tried.findIndex((one) => one.word === word);
    if (done >= 0) {
      const age = tries - 1 - done;
      return age === 0 ? { y: -82, k: 0.8, show: 1, clue: true } : age === 1 ? { y: 82, k: 0.8, show: 1, clue: true } : { y: -82, k: 0.5, show: 0, clue: true };
    }
    const away = view.words.indexOf(word) - view.at;
    const far = Math.min(3, Math.abs(away));
    return { y: Math.sign(away) * (free[far] ?? free[2] + 24), k: [1, tries ? 0.4 : 0.62, 0.36, 0.3][far], show: [1, tries ? 0.85 : 0.95, tries ? 0 : 0.7, 0][far], clue: false };
  }
  const clues = $derived(view.tried.slice(-2).reverse());
  const older = $derived(view.tried.slice(0, -2).reverse().slice(0, 3));
  const won = $derived(view.reason === "won" || view.mark === "hit" || view.mark === "perfect");
</script>

<svg class="art" viewBox="0 0 600 400" aria-hidden="true">
  {#each note.words as word (word)}
    {#if view.words.includes(word) || view.tried.some((one) => one.word === word)}
      {@const row = rowOf(word)}
      <g class="drum-word" class:clue={row.clue} class:picked={word === picked} class:won={won && word === picked} style="transform:translate({X}px, {Y + row.y}px) scale({row.k});opacity:{row.show}">
        <text class="t out" y={size * 0.35} font-size={size} letter-spacing={size * 0.05}>{#each letters(word) as letter, i (i)}<tspan class:same={row.clue && picked[i] === word[i]}>{letter}</tspan>{/each}</text>
      </g>
    {/if}
  {/each}
  <Line d="M{X - (long * pitch) / 2} {Y + size * 0.6}h{long * pitch}" w={3} kind="k" />
  <text class="t out left" x="462" y={Y + 5} font-size="15">{texts.tryIt ?? ""}</text>
  {#each clues as one, k (one.word)}
    {@const y = Y + (k ? 82 : -82)}
    <g class="come">
      <text class="t out sure" x="432" y={y + 13} font-size="38">{one.same}</text>
      <text class="t out left" x="456" y={y - 2} font-size="15">{texts.inPlace ?? ""}</text>
      {#each times(long) as i (i)}<rect class="tally-bit" class:on={i < one.same} x={457 + i * Math.min(17, 120 / long)} y={y + 7} width={Math.min(17, 120 / long) - 4} height="5" rx="2.500" />{/each}
    </g>
  {/each}
  {#each older as one, k (one.word)}
    <g class="come" transform="translate(456 {34 - k * 24})"><text class="t out left soft" font-size="17">{letters(one.word).join("")}</text><text class="t out sure" x="116" font-size="17">{one.same}</text></g>
  {/each}
</svg>
<Key x={18} y={Y - 20} key={note.keys[0]} down={view.held.includes(note.keys[0])} />
<Key x={18} y={Y + 20} key={note.keys[1]} down={view.held.includes(note.keys[1])} />
<Key x={434} y={Y} key={note.keys[2]} down={view.held.includes(note.keys[2])} now />
