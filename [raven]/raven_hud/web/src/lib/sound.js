// Every sound is made here, there are no files

let context;
let noise;

function hiss() {
  if (!noise) {
    noise = context.createBuffer(1, context.sampleRate * 0.1, context.sampleRate);
    const data = noise.getChannelData(0);
    for (let i = 0; i < data.length; i += 1) data[i] = Math.random() * 2 - 1;
  }
  return noise;
}

function fade(at, loud, long) {
  const gain = context.createGain();
  gain.gain.setValueAtTime(0.0001, at);
  gain.gain.exponentialRampToValueAtTime(loud, at + 0.003);
  gain.gain.exponentialRampToValueAtTime(0.0001, at + long);
  gain.connect(context.destination);
  return gain;
}

function click(at, pitch, loud) {
  const source = context.createBufferSource();
  const band = context.createBiquadFilter();
  source.buffer = hiss();
  band.type = "bandpass";
  band.frequency.value = pitch;
  band.Q.value = 2.2;
  source.connect(band).connect(fade(at, loud, 0.045));
  source.start(at);
  source.stop(at + 0.06);
}

function tone(at, from, to, loud, long) {
  const source = context.createOscillator();
  source.type = "sine";
  source.frequency.setValueAtTime(from, at);
  source.frequency.exponentialRampToValueAtTime(to, at + long);
  source.connect(fade(at, loud, long));
  source.start(at);
  source.stop(at + long + 0.02);
}

const SOUNDS = {
  // The tongue slides in and the lock catches it
  buckle(now, loud) {
    click(now, 2600, loud * 0.5);
    click(now + 0.07, 3400, loud);
    tone(now + 0.07, 190, 90, loud * 0.5, 0.07);
  },
  unbuckle(now, loud) {
    click(now, 3000, loud * 0.8);
    tone(now, 150, 80, loud * 0.35, 0.05);
    click(now + 0.09, 1700, loud * 0.35);
  },
  warning(now, loud) {
    tone(now, 988, 988, loud * 0.4, 0.22);
    tone(now + 0.24, 784, 784, loud * 0.4, 0.3);
  },
};

export function play(name, volume) {
  const sound = SOUNDS[name];
  if (!sound || !(volume > 0)) return;
  try {
    context ??= new AudioContext();
    if (context.state === "suspended") context.resume();
    sound(context.currentTime + 0.01, volume);
  } catch {
    // Without sound the HUD is still fine
  }
}
