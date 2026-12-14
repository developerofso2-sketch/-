// Kazakh-safe fonts from local files (never a Google Fonts subset): Oswald, Golos Text, Playfair Display Italic.
import { continueRender, delayRender, staticFile } from "remotion";
const faces: [string, string, string, string][] = [
  ["Oswald KZ", "fonts/oswald.ttf", "normal", "200 700"],
  ["Golos KZ", "fonts/golos.ttf", "normal", "400 900"],
  ["Playfair KZ", "fonts/pfi-c.woff2", "italic", "400 900"],
];
let loaded = false;
export const ensureFonts = () => {
  if (loaded || typeof document === "undefined") return;
  loaded = true;
  const h = delayRender("kz fonts");
  Promise.all(faces.map(([fam, f, style, weight]) => {
    const ff = new FontFace(fam, `url(${staticFile(f)})`, { style, weight });
    return ff.load().then((x) => (document as any).fonts.add(x));
  })).then(() => continueRender(h)).catch((e) => { console.error(e); continueRender(h); });
};
export const F = { cond: "'Oswald KZ'", sans: "'Golos KZ'", script: "'Playfair KZ'" };
