// How a picture looks and which part of it is kept, for the camera and for changing a picture. Only numbers, glass.js draws them
export const PLAIN = { light: 1, contrast: 1, colour: 1, warm: 0, fade: 0 };

const between = (value, least, most) => Math.min(most, Math.max(least, value));

// Both together: a look of the config and what the player changed by hand
export const blend = (a, b) => ({
  light: a.light * b.light,
  contrast: a.contrast * b.contrast,
  colour: a.colour * b.colour,
  warm: between(a.warm + b.warm, -1, 1),
  fade: between(a.fade + b.fade, 0, 1),
});
export const isPlain = (look) => Object.keys(PLAIN).every((k) => Math.abs(look[k] - PLAIN[k]) < 0.005);

// Width by height
export const SHAPES = { upright: 3 / 4, wide: 16 / 9, square: 1, screen: 1080 / 2340 };

// "16:9" as a number. null is no shape, "full" is the one of the screen
export function ratio(text, screen) {
  if (text === "full") return screen;
  const [, w, h] = /^(\d{1,3}):(\d{1,3})$/.exec(text) || [];
  return w > 0 && h > 0 ? w / h : null;
}

// The largest part of that shape out of the middle
export function middle(width, height, ratio) {
  const w = Math.min(width, height * ratio);
  const h = w / ratio;
  return { x: (width - w) / 2, y: (height - h) / 2, w, h };
}

// Turned a quarter to the right, a point at the left bottom comes to the left top
export const turned = ({ x, y, w, h }) => ({ x: 1 - y - h, y: x, w: h, h: w });

const LEAST = 0.12;
// A corner or a side of the frame was moved, all of it in parts of the picture. grip has the letters of the sides that move: "nw", "e" or
// "" for the whole frame. ratio is width by height in those parts, or null
export function pull(frame, grip, dx, dy, ratio = null) {
  let { x, y, w, h } = frame;
  if (!grip) return { x: between(x + dx, 0, 1 - w), y: between(y + dy, 0, 1 - h), w, h };
  const right = x + w;
  const under = y + h;
  if (grip.includes("w")) x = between(x + dx, 0, right - LEAST);
  if (grip.includes("n")) y = between(y + dy, 0, under - LEAST);
  w = grip.includes("w") ? right - x : grip.includes("e") ? between(w + dx, LEAST, 1 - x) : w;
  h = grip.includes("n") ? under - y : grip.includes("s") ? between(h + dy, LEAST, 1 - y) : h;
  if (!ratio) return { x, y, w, h };
  // The side that was pulled further decides, as far as there is room
  const roomW = grip.includes("w") ? right : 1 - x;
  const roomH = grip.includes("n") ? under : 1 - y;
  w = Math.min(grip.length === 1 && "ns".includes(grip) ? h * ratio : Math.max(w, h * ratio), roomW, roomH * ratio);
  h = w / ratio;
  return { x: grip.includes("w") ? right - w : x, y: grip.includes("n") ? under - h : y, w, h };
}

// What of the picture is seen through the frame when it is also tilted a little: smaller and moved inside, so no empty corner shows.
// width and height are the ones of the picture in pixels, frame is in parts of it, angle in degrees
export function sample(width, height, frame, angle) {
  const way = (Math.abs(angle) * Math.PI) / 180;
  const w = frame.w * width;
  const h = frame.h * height;
  const wide = w * Math.cos(way) + h * Math.sin(way);
  const high = w * Math.sin(way) + h * Math.cos(way);
  const scale = Math.min(1, width / wide, height / high);
  return {
    x: between((frame.x + frame.w / 2) * width, (wide * scale) / 2, width - (wide * scale) / 2),
    y: between((frame.y + frame.h / 2) * height, (high * scale) / 2, height - (high * scale) / 2),
    w: w * scale,
    h: h * scale,
    angle,
  };
}

export const zoomText = (zoom) => zoom.toFixed(1).replace(/\.0$/, "");

// The whole picture around that frame, so that what the frame shows is exactly the sample
export function whole(width, height, frame, angle) {
  const part = sample(width, height, frame, angle);
  const scale = part.w / (frame.w * width);
  const dx = (0.5 - frame.x - frame.w / 2) * width * scale;
  const dy = (0.5 - frame.y - frame.h / 2) * height * scale;
  const way = (angle * Math.PI) / 180;
  return { x: part.x + dx * Math.cos(way) + dy * Math.sin(way), y: part.y - dx * Math.sin(way) + dy * Math.cos(way), w: width * scale, h: height * scale, angle };
}

// Mirrored, the left side of the frame is the right side of the picture
export const mirrored = (frame, angle, mirror) => (mirror ? { frame: { ...frame, x: 1 - frame.x - frame.w }, angle: -angle } : { frame, angle });

// What a camera does that went away for a call: "open" comes back, "wait" is for later, "no" is never
export const comeBack = ({ seen, wanted, busy }) => (!seen || busy ? "no" : wanted ? "wait" : "open");
