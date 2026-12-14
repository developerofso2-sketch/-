// KB "Circle PiP morphing to rounded rectangle" on a patterned ground (layout change without a cut).
import React from "react";
import { AbsoluteFill, useCurrentFrame, useVideoConfig } from "remotion";
import { tween, ease } from "./motion";
export const CirclePipMorph: React.FC<{ plate: React.ReactNode; morphAt: number }> = ({ plate, morphAt }) => {
  const f = useCurrentFrame(); const { fps } = useVideoConfig();
  const k = tween(f, morphAt * fps, (morphAt + 0.5) * fps, 0, 1, ease.inOut);
  // pixel geometry: a true circle (d = 640) morphs into an 820x1160 card with 44 px corners
  const w = 640 + 180 * k, h = 640 + 520 * k, rad = 320 - 276 * k;
  const top = (1920 - h) / 2 - 60, side = (1080 - w) / 2;
  return (
    <AbsoluteFill style={{ background: "#9C9C9C", backgroundImage: "radial-gradient(rgba(255,255,255,.25) 2px, transparent 2.5px)", backgroundSize: "44px 44px" }}>
      <AbsoluteFill style={{ clipPath: `inset(${top}px ${side}px ${1920 - top - h}px ${side}px round ${rad}px)` }}>{plate}</AbsoluteFill>
    </AbsoluteFill>);
};
