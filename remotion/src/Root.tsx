import React from "react";
import { AbsoluteFill, Composition, Sequence, useCurrentFrame } from "remotion";
import { ensureFonts, F } from "./kit/fonts";
import { TriadLockup } from "./kit/TriadLockup";
import { BlurWordBuild } from "./kit/BlurWordBuild";
import { MatteZoom } from "./kit/MatteZoom";
import { CirclePipMorph } from "./kit/CirclePipMorph";
import { DefocusSwap } from "./kit/DefocusSwap";

// a moving gradient stands in for footage in the demo; jobs pass <OffthreadVideo src=...> instead
const Plate: React.FC<{ hue?: number }> = ({ hue = 210 }) => {
  const f = useCurrentFrame();
  return <AbsoluteFill style={{ background: `linear-gradient(${f * 1.5}deg, hsl(${hue},70%,45%), hsl(${hue + 60},70%,20%))` }} />;
};
const Demo: React.FC = () => {
  ensureFonts();
  return (
    <AbsoluteFill style={{ background: "#000" }}>
      <Sequence durationInFrames={75}><DefocusSwap at={2.0} a={<Plate hue={200} />} b={<Plate hue={330} />} />
        <TriadLockup label="трейдингте" big="5 ЖЫЛ" script="тәжірибе" /><BlurWordBuild words={[["Қазақ", 0.3], ["әріптері:", 0.7], ["ӘҒҚҢӨҰҮҺІ", 1.1]]} accent={2} /></Sequence>
      <Sequence from={75} durationInFrames={60}><CirclePipMorph morphAt={0.6} plate={<Plate hue={20} />} /></Sequence>
      <Sequence from={135} durationInFrames={45}><MatteZoom text="000" zoomAt={0.8} plate={<Plate hue={140} />} /></Sequence>
    </AbsoluteFill>);
};
export const Root: React.FC = () => <Composition id="KitDemo" component={Demo} durationInFrames={180} fps={30} width={1080} height={1920} />;
