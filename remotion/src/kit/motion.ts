import { Easing, interpolate } from "remotion";
// shared easing vocabulary (measured in research/kb: snap, ease-out settle, ease-in-out)
export const ease = { out: Easing.bezier(0.16, 1, 0.3, 1), inOut: Easing.bezier(0.65, 0, 0.35, 1), in: Easing.bezier(0.7, 0, 0.84, 0) };
export const tween = (f: number, a: number, b: number, from: number, to: number, e = ease.out) =>
  interpolate(f, [a, b], [from, to], { extrapolateLeft: "clamp", extrapolateRight: "clamp", easing: e });
