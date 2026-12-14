// KB "Blur-in word build": each word condenses out of blur on its own frame (pass word start times in seconds).
import React from "react";
import { useCurrentFrame, useVideoConfig } from "remotion";
import { F } from "./fonts";
import { tween } from "./motion";
export const BlurWordBuild: React.FC<{ words: [string, number][]; top?: number; accent?: number }> = ({ words, top = 1300, accent = -1 }) => {
  const f = useCurrentFrame(); const { fps } = useVideoConfig();
  return (
    <div style={{ position: "absolute", left: 70, right: 70, top, textAlign: "center", font: `700 72px/1.1 ${F.sans}`, color: "#fff",
      textShadow: "0 4px 22px rgba(0,0,0,.5)" }}>
      {words.map(([w, t], i) => {
        const a = t * fps;
        return <span key={i} style={{ display: "inline-block", margin: "0 .14em", color: i === accent ? "#F2FF3A" : "#fff",
          opacity: tween(f, a, a + 0.4 * fps, 0, 1), filter: `blur(${tween(f, a, a + 0.4 * fps, 12, 0)}px)`,
          transform: `translateY(${tween(f, a, a + 0.4 * fps, 10, 0)}px)` }}>{w}</span>;
      })}
    </div>);
};
