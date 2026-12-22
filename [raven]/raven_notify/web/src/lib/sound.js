// The files a script plays. The same id again starts over instead of piling up

const level = (value) => {
  const number = Number(value ?? 0.5);
  return Number.isFinite(number) ? Math.min(1, Math.max(0, number)) : 0.5;
};

export function createSounds({ gone = () => {}, create = (file) => new Audio(file) } = {}) {
  const playing = new Map();

  function end(id, sound) {
    if (playing.get(id) !== sound) return;
    playing.delete(id);
    gone(id);
  }

  function silence(id) {
    const sound = playing.get(id);
    if (!sound) return;
    playing.delete(id);
    sound.pause();
  }

  return {
    play({ id, file, volume, loop }) {
      if (typeof file !== "string" || !file) return;
      silence(id);
      const sound = create(file);
      sound.volume = level(volume);
      sound.loop = !!loop;
      sound.onended = () => end(id, sound);
      sound.onerror = () => {
        console.warn(`[raven_notify] this sound can not be played: ${file}`);
        end(id, sound);
      };
      playing.set(id, sound);
      Promise.resolve(sound.play()).catch(() => end(id, sound));
    },
    stop: silence,
    volume(list) {
      for (const [id, value] of list || []) {
        const sound = playing.get(id);
        if (sound) sound.volume = level(value);
      }
    },
    count: () => playing.size,
  };
}
