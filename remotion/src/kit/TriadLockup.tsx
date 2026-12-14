// KB T0001 typographic triad: tiny label -> giant condensed word (mask wipe up) -> script accent writes in last.
import React from "react";
import { useCurrentFrame, useVideoConfig } from "remotion";
import { F } from "./fonts";
import { tween, ease } from "./motion";
export const TriadLockup: React.FC<{ label: string; big: string; script: string; color?: string; top?: number; at?: number }> =
  ({ label, big, script, color = "#B3122E", top = 160, at = 0 }) => {
  const f = useCurrentFrame() - at; const { fps } = useVideoConfig();
  const s = (x: number) => x * fps;
  const size = Math.min(230, Math.round(940 / (big.length * 0.56)));
  return (
    <div style={{ position: "absolute", left: 0, right: 0, top, textAlign: "center" }}>
      <div style={{ font: `700 40px ${F.sans}`, letterSpacing: ".06em", textTransform: "uppercase", color: "#fff",
        opacity: tween(f, 0, s(0.22), 0, 1), transform: `translateY(${tween(f, 0, s(0.22), 12, 0)}px)` }}>{label}</div>
      <div style={{ font: `700 ${size}px/0.92 ${F.cond}`, color, whiteSpace: "nowrap", paddingBottom: ".14em", marginTop: 6,
        clipPath: `inset(${tween(f, s(0.08), s(0.46), 100, 0)}% 0 0 0)`, transform: `translateY(${tween(f, s(0.08), s(0.46), 40, 0)}px)` }}>{big}</div>
      <div style={{ font: `italic 500 84px/1 ${F.script}`, color: "#fff", margin: "-64px 0 0 260px",
        opacity: tween(f, s(0.3), s(0.65), 0, 1), transform: `translateX(${tween(f, s(0.3), s(0.65), -30, 0)}px) rotate(${tween(f, s(0.3), s(0.65), -4, 0)}deg)` }}>{script}</div>
    </div>);
};
