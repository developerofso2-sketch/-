# Visual techniques library (42 techniques from 19 analysed works, updated 2026-12-14)

Every entry was seen in motion (frame sequences), with its sources. Novelty = how unlike the library it was when found.

## Motion Design (7)

**T0008 Paper card scene with count-up and hand-drawn circle** — seen 1×, novelty 0.86, last 2026-12-14  
Cut to an off-white paper background: a reel thumbnail with a serif count-up number above (4 → 4,000), then a red hand-drawn ellipse draws around the views figure.  
*Recipe:* Background #F2EFEA; number text counts with gsap onUpdate 0.8 s power2.out; SVG ellipse path strokeDashoffset L→0 0.4 s power2.inOut, stroke #E0322B 4 px, slightly rotated.  
*Sources:* user reference r2

**T0011 Full-screen 3D grid insert** — seen 1×, novelty 0.86, last 2026-12-14  
A full-screen green perspective grid (tunnel floor) appears as a chapter card; a numeral pops, then a 2×2 collage of thumbnails and a mixed-type caption land on it.  
*Recipe:* Background: repeating-linear-gradient grid with perspective(600px) rotateX(55deg), slow translateZ drift; numeral back.out pop; collage cards stagger 0.1 s.  
*Sources:* user reference r2

**T0024 Data bubble with ring** — seen 1×, novelty 0.77, last 2026-12-14  
A white circle with a purple progress ring and a big view count pops over the speaker as proof, then the keyword stack lands beside it.  
*Recipe:* SVG circle r 140, ring stroke #6B3DF5 width 14 strokeDashoffset anim 0.6 s; number count-up; scale .6→1 back.out(2).  
*Sources:* user reference r6

**T0029 Pendulum drop of a cut-out object** — seen 1×, novelty 0.79, last 2026-12-14  
A paper cut-out phone handset drops from the top on its cord and swings to rest (damped pendulum) on an off-white page.  
*Recipe:* transform-origin at cord top; rotate 18→-10→5→0 with elastic.out(1, .4) 1.6 s; y -400→0 0.4 s.  
*Sources:* user reference r7

**T0031 Mind-map lines drawing to pop-in icons** — seen 1×, novelty 0.82, last 2026-12-14  
From a central word, thin curved lines draw outwards and small 3D icons pop at their ends one by one.  
*Recipe:* SVG paths strokeDashoffset L→0 0.5 s power2.out, icon scale 0→1 back.out(2.5) at the end of each line, 0.3 s stagger.  
*Sources:* user reference r7

**T0040 Icon shuffle-morph cluster** — seen 1×, novelty 0.82, last 2026-12-14  
Four flat icons in a loose cluster swap places in turn; the moving icon morphs into the next symbol mid-flight (flame→bolt→plug) with a small overshoot, so the cluster is never still but stays readable.  
*Recipe:* Absolute icons on a 2×2 grid; every 0.5 s move one to the next slot (x/y 0.35 s back.out(1.6)) while cross-morphing paths (flubber/SVG morph or scale 1→0.6→1 with swap at the midpoint). Loop.  
*Sources:* transition

**T0041 Echo-trail pulse** — seen 1×, novelty 0.83, last 2026-12-14  
A bold shape pulses outward with two pale copies trailing behind it (onion-skin echo) that collapse back into the solid shape — reads as speed/impact without blur.  
*Recipe:* Two duplicates at 35 % / 18 % opacity, each offset along the motion by 8–16 px and scaled 1.04/1.08, lagging the main shape by 2 and 4 frames; collapse to 0 offset over 0.3 s power2.out.  
*Sources:* transition

## Kinetic Typography (9)

**T0001 Typographic triad lockup (label / condensed giant / script accent)** — seen 1×, novelty 1, last 2026-12-14  
Three-level type: tiny spaced sans label on top, one giant condensed caps word, a handwritten/italic script word overlapping the lower-right of the giant word. The label appears first (~0.5 s), the giant word lands, the script writes on last.  
*Recipe:* Stack: label 40px sans tracking .06em; big 180–330px condensed (Oswald 700) with clip-path inset(100%→0) + y 40→0, expo.out 0.38 s; script (Playfair italic) x -30→0, rotate -4→0 at +0.3 s, margin-top -0.3em, offset right. Keep in sky/negative space above the subject.  
*Sources:* user reference r1

**T0004 Single-word beat captions with a script word written over the last one** — seen 1×, novelty 0.77, last 2026-12-14  
Words appear one per beat (~0.4 s each, hard swap, no transition): ЧТОБЫ / ТВОИ / ВЫГЛЯДЕЛИ, then a script word ('дорого') writes over the last caps word as the punchline.  
*Recipe:* Hard set per word on the spoken word start; punchline script word with stroke-dash write-on 0.35 s over the previous word, which stays.  
*Sources:* user reference r1

**T0007 Three-font stacked phrase (sans / serif italic / bold colour)** — seen 1×, novelty 0.78, last 2026-12-14  
A phrase is set as three stacked lines in three faces: white sans, yellow serif italic, pink bold sans, each line popping in on its spoken word, overlapping slightly.  
*Recipe:* Lines line-height .9 with negative margins; each line opacity+y 12 px, 0.18 s on its word; colours: #fff / #F3D774 serif italic / #FF4FA3 bold.  
*Sources:* user reference r2

**T0010 Write-on numeral + per-letter scramble title** — seen 1×, novelty 0.79, last 2026-12-14  
Title '5 фишек монтажа': the serif-italic numeral draws itself as a stroke, the serif word follows, and the sans word assembles letter by letter in random order.  
*Recipe:* Numeral: SVG text stroke-dash 0.5 s then fill; word 2: per-letter spans with random delays 0–0.5 s, opacity 0→1 + blur 6→0 px.  
*Sources:* user reference r2

**T0015 Bracket word cycling** — seen 1×, novelty 0.82, last 2026-12-14  
A thin stacked headline stays while a bracketed word under it swaps every ~0.6 s ([пожалуйста] → [очень] → [сильно]) following the speech.  
*Recipe:* Headline Golos 300 stacked with indent; bracket line same font smaller; on each word: tl.set(textContent) + opacity 0→1 0.12 s.  
*Sources:* user reference r4

**T0019 Blur-in word build (word 2 condenses out of blur)** — seen 1×, novelty 0.74, last 2026-12-14  
A two-word caption builds: first word appears, the second materialises below from a soft blur and low opacity in ~0.4 s.  
*Recipe:* word2: filter blur(12px)→0, opacity 0→1, y 10→0, 0.4 s power2.out.  
*Sources:* user reference r5

**T0021 Font-cycling specimen flicker** — seen 1×, novelty 0.77, last 2026-12-14  
On a white card the same word ('ШРИФТЫ') changes typeface every ~0.27 s (serif, graffiti, grotesk, condensed…), then dissolves into particles/blur.  
*Recipe:* Array of 5–6 allowed fonts; tl.set(fontFamily) every 8 frames at 30 fps; exit: blur 0→16 + opacity 0 0.2 s. Kazakh: only fonts that pass kk_font_check.  
*Sources:* user reference r5

**T0022 Small label + big glowing keyword** — seen 1×, novelty 0.81, last 2026-12-14  
A small white phrase sits above a big bold keyword in neon yellow that blooms in with scale and blur; the keyword glows softly.  
*Recipe:* label 40px white; keyword 120px #F2FF3A, scale 1.3→1, blur 10→0, 0.25 s; text-shadow 0 0 30px rgba(242,255,58,.45).  
*Sources:* user reference r5

**T0030 Random-order letter reveal** — seen 1×, novelty 0.68, last 2026-12-14  
A condensed caption assembles from letters appearing in random order across ~0.6 s until the line is complete.  
*Recipe:* Split to spans; each opacity 0→1 at a random delay within 0.6 s (seeded), no movement.  
*Sources:* user reference r7

## Transitions (5)

**T0009 Diagonal paper-slide wipe with black bar** — seen 1×, novelty 0.83, last 2026-12-14  
The paper card slides away diagonally while a black bar crosses the frame, revealing the next state underneath (card-swap feel).  
*Recipe:* Card rotate -6deg, x/y offset 120%, 0.35 s expo.in; a black 80 px bar skewed -10deg sweeps across 0.3 s; next card under it already set.  
*Sources:* user reference r2

**T0016 Footage shrinks into a card while a headline slides in behind** — seen 1×, novelty 0.77, last 2026-12-14  
The talking-head frame scales down into a rounded card with shadow and moves aside, revealing a white page where a big headline slides in from the left.  
*Recipe:* #cam scale 1→0.62, borderRadius 0→36, x -120, 0.45 s expo.inOut; background white; headline x -200→0 0.5 s power3.out starting 0.1 s later.  
*Sources:* user reference r4

**T0020 Full-frame defocus transition into a new layer** — seen 1×, novelty 0.77, last 2026-12-14  
The whole frame goes out of focus, and while it is soft an inset picture (movie still) appears at the top; focus returns with the new layer in place.  
*Recipe:* #cam filter blur 0→14 px over 0.2 s, add new layer at peak, blur 14→0 over 0.3 s; whoosh on the peak.  
*Sources:* user reference r5

**T0026 RGB-split glitch on a falling card stack** — seen 1×, novelty 0.77, last 2026-12-14  
Thumbnails fall and stack, then the stack breaks with an RGB-split glitch to switch scenes (used once, as an accent).  
*Recipe:* Three copies with mix-blend screen offset ±12 px in R/G/B for 4 frames; slice jitter with clip-path rows. Use at most once per video.  
*Sources:* user reference r6

**T0042 Duotone flash frames + light-leak wipe (template level)** — seen 1×, novelty 0.71, last 2026-12-14  
CapCut-template style: grainy footage, 4–5 frames of red duotone at the beat, then a white light-leak bar sweeps across into the next clip with sparkle particles. Observed in a public-domain template; generic — use only as a single accent, never as the language of an edit.  
*Recipe:* Duotone: CSS filter grayscale(1) + mix-blend multiply red layer for 0.15 s; light leak: white gradient bar 300 px blur 30 px x -100%→100% 0.25 s.  
*Sources:* Aggrasive Transition CapCut Template

## Camera Movement (2)

**T0038 Hook punch-in snap** — seen 1×, novelty 0.85, last 2026-12-14  
Talking-head hook: the frame snaps closer (short burst of scale, measured 'snap' speed curve in the first 1.5 s) as the title lands, then holds.  
*Recipe:* #cam scale 1.0→1.12 in 0.12–0.18 s (power3.out) on the title word; hold; hard reset on the next cut.  
*Sources:* user reference r5

**T0039 Literal zoom tied to an on-screen slider** — seen 1×, novelty 0.77, last 2026-12-14  
When the speaker mentions zooming in/out, the frame zooms and a vertical slider UI shows the zoom level moving in sync.  
*Recipe:* One GSAP timeline drives #cam scale 1→1.25→1 and the slider thumb y; ease sine.inOut 0.8 s each way.  
*Sources:* user reference r6

## Masking (3)

**T0014 Soft-edged inset footage window** — seen 1×, novelty 0.84, last 2026-12-14  
A real clip plays in a centred window whose edges are feathered (blurred mask) into the coloured background, with one condensed caps word per beat over it.  
*Recipe:* Video in a div with mask-image: radial-gradient(ellipse 60% 60%, #000 70%, transparent 100%) or CSS filter on a duplicated blurred edge; captions Oswald 600 caps 90 px.  
*Sources:* user reference r3

**T0017 Giant numerals as a video matte, then zoom-through** — seen 1×, novelty 0.83, last 2026-12-14  
On white, huge '000' numerals are windows (track matte) showing the speaker footage; the camera then zooms into one zero until the footage fills the frame.  
*Recipe:* Remotion/HTML: video with mask-image or SVG <clipPath> of text '000' at 900px; then scale the masked group 1→12 around the centre of one 0 over 0.6 s power3.in so it becomes full-frame footage.  
*Sources:* user reference r4

**T0025 Circle PiP morphing to rounded rectangle** — seen 1×, novelty 0.79, last 2026-12-14  
On a grey cross-pattern background the speaker sits in a circle; the circle mask morphs into a rounded rectangle (and later back) as a layout transition.  
*Recipe:* clip-path: circle(38%) → inset(18% 12% round 40px) 0.5 s power3.inOut on the video wrapper; background #9C9C9C with repeated '×' pattern.  
*Sources:* user reference r6

## Compositing (4)

**T0005 Negative / difference text over footage** — seen 1×, novelty 0.84, last 2026-12-14  
Display word rendered with an invert (difference) blend so letters show the inverted plate; next lockups use text cut by the image (text partly occluded by architecture).  
*Recipe:* CSS mix-blend-mode: difference on white text over video; or Remotion <AbsoluteFill style={{mixBlendMode:'difference'}}>. For occlusion use a cutout matte (remove-background) layered above the text.  
*Sources:* user reference r1

**T0006 Floating proof cards in perspective** — seen 1×, novelty 0.88, last 2026-12-14  
Two thumbnails of the creator's own reels float at the top in slight 3D perspective with a neon glow, sliding/tilting in during the first second while the speaker talks below.  
*Recipe:* Two rounded cards (radius 18) with box-shadow, transform: perspective(900px) rotateY(±12deg); y -60→0, opacity, 0.5 s power3.out, 0.15 s stagger; tiny continuous float (y ±6 px sine 2 s).  
*Sources:* user reference r2

**T0018 Phone chat mock-up with reaction insert** — seen 1×, novelty 0.81, last 2026-12-14  
A clean 3D-lit phone mock-up on a light background shows a chat; a meme reaction photo drops into the conversation.  
*Recipe:* Phone PNG frame + HTML chat inside; slight rotateY 8deg; bubbles typewriter; reaction image scale .6→1 back.out.  
*Sources:* user reference r4

**T0027 UI metaphors over footage (cursor, zoom slider)** — seen 1×, novelty 0.75, last 2026-12-14  
A mouse cursor glides over the speaker while he says 'анимации'; a vertical blue zoom slider appears on 'приближения/отдаления' and the frame zooms with it.  
*Recipe:* SVG cursor moves along a bezier 0.8 s power2.inOut; slider thumb y tied to #cam scale timeline.  
*Sources:* user reference r6

## Color Grading (2)

**T0002 Type recoloured per shot to match the plate** — seen 1×, novelty 0.86, last 2026-12-14  
The same lockup survives a cut but its fill colour changes with the background: golden yellow over a sunset plate, deep oxblood red over blue sky; nothing else moves.  
*Recipe:* On each cut set the giant word's colour from the plate: warm plate -> #F2C230, cool sky -> #8B1A1A. GSAP tl.set(color) exactly on the cut frame, no fade.  
*Sources:* user reference r1

**T0012 Radial-vignette solid backgrounds alternating red/black** — seen 1×, novelty 0.85, last 2026-12-14  
Whole sections live on flat deep-red (#8A0000→#B00010 radial) or near-black radial backgrounds; the colour flips per section as structure.  
*Recipe:* background: radial-gradient(ellipse at 50% 45%, #B30012, #5A0000 75%); black variant radial #1A1A1A→#000. Hard switch on section change.  
*Sources:* user reference r3

## Sound Design (4)

**T0034 Heaviest sound of the film on frame 1** — seen 1×, novelty 0.81, last 2026-12-14  
The hook opens with a sub-boom (+59 dB over the bed in ref2) or a whoosh + caption pops (ref1) in the first 0.0–0.3 s.  
*Recipe:* Cue at 0.00–0.05 s: subdrop (sfx_user 05_subdrop) or the user's classic whoosh + a pop per hook word; never later than 0.3 s.  
*Sources:* user reference ref2

**T0035 One small sound per staggered element** — seen 1×, novelty 0.7, last 2026-12-14  
Lists, caption words and card stacks get one short sound each, same family with slight pitch/timbre variation, never one sound for the group (ref1 caption pops, ref7 three clicks).  
*Recipe:* For N staggered items schedule N cues at their land frames from the same folder (pops/clicks), alternate 2–3 takes or ±1 semitone.  
*Sources:* user reference ref7

**T0036 Whoosh peak on the cut, riser resolving into the reveal** — seen 1×, novelty 0.76, last 2026-12-14  
Transitions: the loudest point of the whoosh sits on the cut frame, not its start; reveals: a 0.6–1.5 s riser ends in a hit/shine on the reveal frame (ref7 6.57 s highlighter).  
*Recipe:* Real SFX anchor 'peak' for whooshes; riser end aligned to reveal frame, then hit/shine on the same frame.  
*Sources:* user reference ref7

**T0037 Small bright SFX around the voice band** — seen 1×, novelty 0.71, last 2026-12-14  
In voice reels the effects are short and bright (pops, clicks, short whooshes) so they sit around the speech; heavy hits only in pauses or on the hook. Bed ≈ −30 LUFS under a voice ≈ −21 (ref1/ref3).  
*Recipe:* Voice-safe mix (mix.py --voice-safe); hits only in ASR gaps ≥ 0.25 s; music −28…−32 under speech.  
*Sources:* user reference ref1

## Timing (2)

**T0032 Cuts follow phrases, not the music** — seen 1×, novelty 0.83, last 2026-12-14  
Measured: only 0–33 % of hard cuts land within 80 ms of an audio onset in these references; cuts and graphic beats follow the spoken phrase boundaries, music sits under.  
*Recipe:* Place cuts/graphic changes on word starts from ASR, not on beat grid; use beat sync only for montage sections without speech.  
*Sources:* user reference r5

**T0033 Fast hook cutaways (2–5 cuts per 10 s)** — seen 1×, novelty 0.83, last 2026-12-14  
Measured on talking-head references: r5 5.1 cuts/10 s (avg shot 1.9 s), r2 2.6, r1 2.6; motion-graphics pieces change scenes by animation instead of hard cuts (r3 0.6 cuts/10 s).  
*Recipe:* Talking head: change something every 1.5–3 s (cut, inset, type layout); graphics-led: animate scene changes instead of cutting.  
*Sources:* user reference r2

## Visual Hierarchy (4)

**T0003 Numbered countdown badge (#3 → #1) as listicle spine** — seen 1×, novelty 0.9, last 2026-12-14  
A white bold-italic '#N' stays fixed at the top through each section and counts DOWN, so the viewer knows how far they are; section content changes below it.  
*Recipe:* Fixed element top 70–120 px; swap text on section start with scale 0.6→1 back.out(2.2) 0.3 s; never animate it inside a section.  
*Sources:* user reference r1

**T0013 Stacked logo pills appearing one by one** — seen 1×, novelty 0.83, last 2026-12-14  
Tool/site names shown as white rounded pills with logo, stacked vertically under a one-word caption, each popping in on its mention; earlier ones dim then the list clears with blur.  
*Recipe:* Pills 260×56 radius 12, y stagger 70 px; each scale .8→1 + opacity 0.22 s on the spoken name; exit: blur 0→8 px + opacity 0, 0.3 s.  
*Sources:* user reference r3

**T0023 Thin giant word in a corner at the hook** — seen 1×, novelty 0.79, last 2026-12-14  
The hook opens with a very large, thin, slightly 3D-tilted word in the top-left corner over the speaker, half transparent, so the face stays free.  
*Recipe:* Oswald 200 at 300px, opacity .85, rotateY 18deg, top-left; enters with letter-spacing .2em→0 0.6 s.  
*Sources:* user reference r6

**T0028 Dark patterned outro with circle PiP and bracket CTA** — seen 1×, novelty 0.77, last 2026-12-14  
Final beat: speaker in a circle on a dark cross-pattern, CTA 'пиши [монтаж] в комменты' with the bracket word in yellow, then the platform icon fades in.  
*Recipe:* Background #0B0B0C with subtle pattern; circle PiP 60% width; CTA two lines, bracket word #E8FF3A; icon scale .8→1 at +0.6 s.  
*Sources:* user reference r6
