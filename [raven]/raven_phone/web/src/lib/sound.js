const STEPS = { C: 0, D: 2, E: 4, F: 5, G: 7, A: 9, B: 11 };
let audio = null;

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
  // The little motor of a phone that vibrates: as loud at the end of a note as at its beginning
  motor: { parts: [[1, 0.5], [1.03, 0.34], [2, 0.2], [3.02, 0.1]], fall: 0.05, type: "triangle", holds: true },
};

const context = () => {
  audio ||= new AudioContext();
  audio.resume?.();
  return audio;
};
const find = (tones, name) => tones.find((tone) => tone.name === name) || tones[0];
export const loudness = (volume) => (volume / 100) ** 1.6 * 0.5;

// One thing that sounds. Another one can sound at the same time
function track(out) {
  let live = [];
  let loop = null;

  function sound(tone, volume) {
    if (!tone || volume <= 0) return 0;
    context();
    const voice = VOICES[tone.voice] || VOICES.bell;
    const master = audio.createGain();
    master.gain.value = loudness(volume);
    master.connect(out?.() || audio.destination);
    live.push(master);
    let at = audio.currentTime + 0.02;
    for (const note of readTone(tone.notes)) {
      const stop = at + note.ms / 1000;
      for (const hz of note.pitches) {
        for (const [times, loud] of voice.parts) {
          const osc = audio.createOscillator();
          const gain = audio.createGain();
          const end = stop + voice.fall;
          osc.type = voice.type;
          osc.frequency.value = hz * times;
          gain.gain.setValueAtTime(0, at);
          gain.gain.linearRampToValueAtTime(loud, at + (voice.holds ? 0.03 : 0.008));
          if (voice.holds) gain.gain.setValueAtTime(loud, Math.max(at + 0.03, stop));
          gain.gain.exponentialRampToValueAtTime(0.0006, end);
          osc.connect(gain).connect(master);
          osc.start(at);
          osc.stop(end + 0.02);
        }
      }
      at = stop;
    }
    return (at - audio.currentTime) * 1000;
  }

  function stop() {
    clearTimeout(loop);
    for (const node of live) {
      node.gain.setTargetAtTime(0, audio.currentTime, 0.03);
      setTimeout(() => node.disconnect(), 200);
    }
    live = [];
  }

  return {
    stop,
    once(tone, volume) {
      stop();
      return sound(tone, volume);
    },
    again(tone, volume, each) {
      stop();
      const run = () => {
        live = live.slice(-1);
        each?.();
        loop = setTimeout(run, Math.max(400, sound(tone, volume)));
      };
      run();
    },
  };
}

const main = track();
const motor = track();

// Set by the page: trembles for so many ms, once for each note of the motor
let shake = null;
export const onShake = (run) => (shake = run);
let shakes = [];
function tremble(notes) {
  let at = 0;
  for (const note of readTone(notes)) {
    if (note.pitches.length) shakes.push(setTimeout(() => shake?.(note.ms), at));
    at += note.ms;
  }
}

export function calm() {
  motor.stop();
  shakes.forEach(clearTimeout);
  shakes = [];
}

export function hush() {
  main.stop();
  calm();
}

export function play(tones, name, volume) {
  main.once(find(tones, name), volume);
}

export function ringOn(tones, name, volume) {
  main.again(find(tones, name), volume);
}

export function buzz({ ring, ping, volume }, again) {
  calm();
  const tone = { voice: "motor", notes: again ? ring : ping };
  if (!again) {
    motor.once(tone, volume);
    tremble(tone.notes);
  } else motor.again(tone, volume, () => ((shakes = []), tremble(tone.notes)));
}

// The phones of others nearby, each with its own loudness and side
const others = new Map();
export function hearNear(tones, { id, level, side, tone, volume, once }) {
  let one = others.get(id);
  if (level > 0 && !one) {
    const all = [...tones.rings, ...tones.pings].find((v) => v.name === tone);
    if (!all) return;
    const gain = context().createGain();
    const pan = audio.createStereoPanner();
    gain.gain.value = 0;
    gain.connect(pan).connect(audio.destination);
    one = { gain, pan, track: track(() => gain) };
    const long = once ? one.track.once(all, volume) : one.track.again(all, volume);
    if (once) setTimeout(() => pan.disconnect(), long + 1500);
    else others.set(id, one);
  }
  if (!one) return;
  one.gain.gain.setTargetAtTime(level, audio.currentTime, 0.08);
  one.pan.pan.setTargetAtTime(side || 0, audio.currentTime, 0.08);
  if (level > 0) return;
  others.delete(id);
  one.track.stop();
  setTimeout(() => one.pan.disconnect(), 400);
}
