import { readPictures } from "./post.js";
import { timeOf } from "./talk.js";

// Stories without the page
export const readSong = (row) => row && { id: row[0], title: row[1], artist: row[2] || "", seconds: row[3] || 0 };

export const readStory = ([id, audience, picture, text, paper, place, song, seen, liked, count, hearts]) => ({
  id, audience, picture: readPictures(picture)[0] || null, text: text || "", paper, place, seen: seen === true, liked: liked === true, count, hearts, at: timeOf(id),
  song: song ? { ...readSong(song), start: song[3], clip: song[4] } : null,
});

export const readBar = (rows) => (Array.isArray(rows) ? rows : []).map(([uid, name, picture, fresh, close]) => ({ uid, name: name || "", picture: picture || null, fresh, close }));

// Behind a story without a picture. The number of one is what the server keeps
export const PAPERS = [
  ["#1b6f8f", "#0c2a45"],
  ["#d9643f", "#6e1f3a"],
  ["#5b48b8", "#231a52"],
  ["#2f8f6b", "#0f3a3c"],
  ["#c58a2c", "#6a3418"],
  ["#b8447a", "#4a1746"],
  ["#4b5568", "#171b26"],
  ["#e8e1d3", "#bfb29a"],
];
export const paperOf = (number) => {
  const [top, bottom] = PAPERS[(number - 1) % PAPERS.length] || PAPERS[0];
  return `linear-gradient(165deg, ${top}, ${bottom})`;
};
// Dark words on the light one
export const inkOf = (number) => (number === 8 ? "#2a2520" : "#fff");

export const lasts = (story, seconds) => (story.song ? story.song.clip : seconds) * 1000;

// The first one that was not seen, or the first one of all
export const startAt = (list) => Math.max(0, list.findIndex((story) => !story.seen));

// Where a tap leads: { at } in the same list, { person: 1 or -1 }, or neither at the beginning
export function turn(at, count, by) {
  const next = at + by;
  if (next >= count) return { person: 1 };
  if (next < 0) return { person: -1 };
  return { at: next };
}
