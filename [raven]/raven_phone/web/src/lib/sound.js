const STEPS = { C: 0, D: 2, E: 4, F: 5, G: 7, A: 9, B: 11 };
let audio = null;
let loop = null;
let live = [];

const pitch = (name) => {
  const m = /^([A-G])(#?)(\d)$/.exec(name);
  return m ? 440 * 2 ** ((STEPS[m[1]] + (m[2] ? 1 : 0) - 9) / 12 + Number(m[3]) - 4) : 0;
};

export function readTone(text) {
  return String(text)
    .split(/\s+/)
    .map((part) => /^([^:]+):(\d+)$/.exec(part))
    .filter(Boolean)
    .map(([, names, ms]) => ({ ms: Number(ms), pitches: names === "-" ? [] : names.split("+").map(pitch).filter(Boolean) }));
}

const VOICES = {
  bell: { parts: [[1, 0.6], [2.01, 0.22], [3.98, 0.08]], fall: 0.9, type: "sine" },
  soft: { parts: [[1, 0.5], [0.5, 0.16]], fall: 0.7, type: "triangle" },
  pluck: { parts: [[1, 0.5], [2, 0.14]], fall: 0.22, type: "triangle" },
};

function sound(tone, volume) {
  if (!tone || volume <= 0) return 0;
  audio ||= new AudioContext();
  audio.resume?.();
  const voice = VOICES[tone.voice] || VOICES.bell;
  const master = audio.createGain();
  master.gain.value = (volume / 100) ** 1.6 * 0.5;
  master.connect(audio.destination);
  live.push(master);
  let at = audio.currentTime + 0.02;
  for (const note of readTone(tone.notes)) {
    for (const hz of note.pitches) {
      for (const [times, loud] of voice.parts) {
        const osc = audio.createOscillator();
        const gain = audio.createGain();
        const end = at + note.ms / 1000 + voice.fall;
        osc.type = voice.type;
        osc.frequency.value = hz * times;
        gain.gain.setValueAtTime(0, at);
        gain.gain.linearRampToValueAtTime(loud, at + 0.008);
        gain.gain.exponentialRampToValueAtTime(0.0006, end);
        osc.connect(gain).connect(master);
        osc.start(at);
        osc.stop(end + 0.02);
      }
    }
    at += note.ms / 1000;
  }
  return (at - audio.currentTime) * 1000;
}

const find = (tones, name) => tones.find((tone) => tone.name === name) || tones[0];

export function hush() {
  clearTimeout(loop);
  for (const node of live) {
    node.gain.setTargetAtTime(0, audio.currentTime, 0.03);
    setTimeout(() => node.disconnect(), 200);
  }
  live = [];
}

export function play(tones, name, volume) {
  hush();
  sound(find(tones, name), volume);
}

export function ringOn(tones, name, volume) {
  hush();
  const again = () => {
    live = live.slice(-1);
    loop = setTimeout(again, Math.max(400, sound(find(tones, name), volume)));
  };
  again();
}
