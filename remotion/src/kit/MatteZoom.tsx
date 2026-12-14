// KB "Giant numerals as a video matte, then zoom-through": text is a window onto the plate, then we fly into one glyph.
import React from "react";
import { AbsoluteFill, useCurrentFrame, useVideoConfig } from "remotion";
import { F } from "./fonts";
import { tween, ease } from "./motion";
export const MatteZoom: React.FC<{ text: string; plate: React.ReactNode; zoomAt: number; originX?: number; originY?: number }> =
  ({ text, plate, zoomAt, originX = 39.6, originY = 52 }) => {
  const f = useCurrentFrame(); const { fps } = useVideoConfig();
  const z = tween(f, zoomAt * fps, (zoomAt + 0.6) * fps, 1, 14, ease.in);
  return (
    <AbsoluteFill style={{ background: "#F4F2EE" }}>
      <AbsoluteFill style={{ transform: `scale(${z})`, transformOrigin: `${originX}% ${originY}%` }}>
        <svg width="1080" height="1920" style={{ position: "absolute" }}>
          <defs><clipPath id="mz"><text x="540" y="1200" textAnchor="middle" style={{ font: `700 600px ${F.cond}`, letterSpacing: "-0.02em" }}>{text}</text></clipPath></defs>
          <foreignObject x="0" y="0" width="1080" height="1920" clipPath="url(#mz)"><div style={{ width: 1080, height: 1920 }}>{plate}</div></foreignObject>
        </svg>
      </AbsoluteFill>
      {/* the fly-in ends inside the stroke: hand over to the full plate so the next shot is clean footage */}
      <AbsoluteFill style={{ opacity: tween(f, (zoomAt + 0.45) * fps, (zoomAt + 0.6) * fps, 0, 1) }}>{plate}</AbsoluteFill>
    </AbsoluteFill>);
};
