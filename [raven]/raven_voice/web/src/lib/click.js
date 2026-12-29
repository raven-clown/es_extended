// The click of the radio, made here. A short burst of noise through a narrow filter with a tone below it

const between = (value, low, high, usual) => (Number.isFinite(value) ? Math.min(high, Math.max(low, value)) : usual);

/** The numbers of config.radio.lua within what the browser can play */
export function shape(given = {}) {
  return {
    hz: between(given.hz, 80, 8000, 1000),
    seconds: between(given.ms, 10, 600, 60) / 1000,
    noise: between(given.noise, 0, 1, 0.5),
  };
}

let context;
let rush;

function noiseOf() {
  if (!rush) {
    rush = context.createBuffer(1, Math.ceil(context.sampleRate * 0.6), context.sampleRate);
    const data = rush.getChannelData(0);
    for (let i = 0; i < data.length; i += 1) data[i] = Math.random() * 2 - 1;
  }
  const source = context.createBufferSource();
  source.buffer = rush;
  return source;
}

function fade(at, loud, seconds) {
  const gain = context.createGain();
  gain.gain.setValueAtTime(0.0001, at);
  gain.gain.exponentialRampToValueAtTime(Math.max(0.0002, loud), at + 0.004);
  gain.gain.exponentialRampToValueAtTime(0.0001, at + seconds);
  gain.connect(context.destination);
  return gain;
}

export function click(given, volume) {
  if (!(volume > 0)) return;
  const { hz, seconds, noise } = shape(given);
  const loud = Math.min(1, volume);
  try {
    context ??= new AudioContext();
    if (context.state === "suspended") context.resume();
    const at = context.currentTime + 0.005;
    if (noise > 0) {
      const band = context.createBiquadFilter();
      band.type = "bandpass";
      band.frequency.value = hz * 1.6;
      band.Q.value = 0.9;
      const source = noiseOf();
      source.connect(band).connect(fade(at, loud * noise, seconds));
      source.start(at);
      // Only after start, the browser throws otherwise
      source.stop(at + seconds + 0.05);
    }
    if (noise < 1) {
      const tone = context.createOscillator();
      tone.type = "triangle";
      tone.frequency.setValueAtTime(hz, at);
      tone.frequency.exponentialRampToValueAtTime(hz * 0.7, at + seconds);
      tone.connect(fade(at, loud * (1 - noise) * 0.6, seconds * 0.7));
      tone.start(at);
      tone.stop(at + seconds);
    }
  } catch {
    // Without a sound the radio still works
  }
}
