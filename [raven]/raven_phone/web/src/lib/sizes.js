// Width and height of a picture that fits where it is shown, for the player who makes one
const SCREEN = [1080, 2340];
const SQUARE = [1080, 1080];
const UPRIGHT = [1080, 1320];

export const sizeText = (width, height) => `${width}\u00a0×\u00a0${height}`;
const of = (size) => sizeText(...size);

// The key of a text and what goes into it
export const FITS = {
  screen: ["photo_fit_screen", of(SCREEN)],
  post: ["photo_fit_post", of(SQUARE), of(UPRIGHT)],
  face: ["photo_fit_face", of(SQUARE)],
};
