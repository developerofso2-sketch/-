// KB "Full-frame defocus transition into a new layer": A blurs out, B is placed at the peak, focus returns on B.
import React from "react";
import { AbsoluteFill, useCurrentFrame, useVideoConfig } from "remotion";
import { tween, ease } from "./motion";
export const DefocusSwap: React.FC<{ a: React.ReactNode; b: React.ReactNode; at: number }> = ({ a, b, at }) => {
  const f = useCurrentFrame(); const { fps } = useVideoConfig(); const p = at * fps;
  const blur = f < p ? tween(f, p - 0.2 * fps, p, 0, 16, ease.in) : tween(f, p, p + 0.3 * fps, 16, 0, ease.out);
  return <AbsoluteFill style={{ filter: `blur(${blur}px)` }}>{f < p ? a : b}</AbsoluteFill>;
};
