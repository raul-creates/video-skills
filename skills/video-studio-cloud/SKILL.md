---
name: "video-studio-cloud"
description: "Video production in a cloud sandbox, when the session is not running on Raul's Windows laptop. Use to direct, build, edit, and render explainers, Shorts, motion graphics, and 3D with CinemaOS and the tools available in the session. On the laptop use video-studio instead."
---

# Video Studio (cloud)

Raul describes a video; you pick the tools, build it, and send the MP4. This is the cloud-only version for when he's away from his laptop. Everything here runs on CPU in the cloud workspace. Also follow the `video-making` skill for render discipline (one file per scene, concat with `-c copy`, check frames before the full render).

**Check first:** if `uname` reports Windows/MINGW or `nvidia-smi` works, you're on his laptop; use the `video-studio` skill instead, since it has the GPU routes.

## 1. What this environment can and can't do

Cloud workspace: CPU only, no GPU. Its size changes over time (it was 2 CPUs and ~7 GB RAM in October 2026), so measure it at the start of each session with `nproc; free -g; df -h .` and size renders to what you find, instead of assuming. Network allows npm, PyPI, GitHub. Hugging Face, ModelScope, openaipublic.azureedge.net and dl.fbaipublicfiles.com (Demucs weights) are blocked, so no Whisper transcription and no image or video diffusion. **Voice does work**: Kokoro TTS downloads from GitHub (3d). Do not route around a block. If Raul wants Whisper in the cloud, he can add `huggingface.co` to the allowed domains in claude.ai Settings > Capabilities; until he says he did, assume it's blocked.

Tested working (2026-10-31 to 11-03): FFmpeg, Remotion (incl. Three.js via @remotion/three on software GL), Manim with LaTeX, librosa, NumPy/Numba frame generation, Taichi (CPU), Pedalboard, pyloudnorm, OpenCV, Pillow, Kokoro TTS, Essentia, auto-editor, video-shotcraft cards, video-agent (EDL editing), cinecode (Quick mode, and its 3D scene with local libraries), Anatomy (build and capture), HyperFrames (example render, with local GSAP), motionforge (two styles), sweety-handdraw-video (Spanish test clip), line-art-animation (both examples), vibe-knowledge-film and huashu-art-motion (frames), pixelfx, the Vox-style collage page, the Animate toolkit (demo rendered) and Lemo-Opuscar (setup only). A 26 s 1080p narrated explainer renders in ~1.5 min.

When a request needs something missing here, say so in one line and offer the fallback:
- Captions: use an SRT Raul supplies (e.g. exported from CapCut), or, when you wrote the script, time the script lines against speech segments found with `ffmpeg -af silencedetect=n=-35dB:d=0.3`. Otherwise it waits for the laptop.
- Voiceover: Kokoro (3d) for narration; Raul's own voice memo when it should be him (clean it with 3b); voice cloning waits for the laptop.
- Noisy voice recordings: real noise removal (Inworld Voice Isolator, `video-studio` 4j2) needs its weights from Hugging Face. If Raul attaches `denoiser.safetensors`, `pip install inworld-voice-isolation` and run `voice-isolate in.wav out.wav --model <path> --device cpu` here; otherwise only the 3b chain (high-pass, compressor) until the laptop.
- AI imagery/clips: photoreal stills and clips come from Google Flow on Raul's AI Plus credits, through flow-mcp on the laptop only (`video-studio` 4t; it drives a signed-in Chrome window there). Here, write the shot list and the English Flow prompts (one shot and one camera move per scene; NNHC look block: "Cinematic noir, cold desaturated steel-blue palette, deep crushed shadows, high contrast chiaroscuro, photorealistic, 35mm film grain, anamorphic look. No text.") so the laptop session can run them, or the brief with the `ai-video`, `flux`, `kling` or `veo-3` skills for another service.
- Photoreal pathtracing, Blender scenes: wait for the laptop; offer a Three.js approximation now.

## 1a. CinemaOS · Choose visual support from the script

When a script or idea needs a visual treatment, load the installed `cinemaos-produccion` skill and read its current instructions after the cloud capability check. Send it the script, constraints and the pertinent candidates from this router. Follow the CinemaOS handoff (the section "CinemaOS handoff" at the end of this file) to get a visual brief. Then use the current routing table to confirm the builder and fallback. For planning, report pending capabilities. For production, use the brief to drive the test render and final QA.

Keep any given visual treatment or channel brief. For a trim, conversion or other specified technical edit, go directly to that route. If CinemaOS already supplied a brief, use it and reconcile any tooling differences with this session.

## 1b. When Raul wants to choose a style

CinemaOS recommends the visual support in section 1a. Use these two short rounds when Raul wants to explore a look or when an unresolved style choice would materially change the piece and he has kept that decision. Use one AskUserQuestion per round (or a plain question when that tool is missing). With a fixed look, a reference or "elegí vos", continue with the viable recommendation. When unattended, state the chosen treatment and assumption in one line. Offer options supported by this session or label their dependencies.

**Round 1, the family.** Show the families in one line each, then ask with the three that fit the topic best as options (he can type any other):

1. **Dibujado a mano.** Ink, pencil, engraving, cut paper, riso, sketchbook, whiteboard with a hand drawing, characters in ink line.
2. **Papel, collage y archivo de época.** Vox-style collage, public-domain engravings and paintings set in motion, period styles (ukiyo-e, watercolour, old newsreel).
3. **Motion graphics y tipografía.** Kinetic type, clean vector, line-art isometric figures, icons, titles and transitions.
4. **Explicativo y diagramas.** Narrated essay, math and physics, self-drawing diagrams, data and maps, machines that come apart.
5. **3D y cine en código.** Lit 3D worlds, miniatures, machines at work, cinematic hero shots of fire, glass and light, camera journeys.
6. **Generativo y abstracto.** Sacred geometry, fractals, particles and sand, shaders, music-driven visuals.
7. **Retro y pantalla.** Pixel art, CRT phosphor vector, synthwave, HUD.

**Round 2, the style inside the family.** Offer 3 or 4 concrete styles from that family, each with its tool and one line of what it looks like, best fit for the topic first:

| Family | Styles to offer (tool) |
|---|---|
| Dibujado a mano | grabado, tinta, lápiz o acuarela que se dibuja sola (anidoodle); papel recortado, trama, riso, cuaderno (Animate); pizarra con una mano que dibuja al ritmo de la voz (sweety); personajes de tinta que caminan (line-art-animation); 2D detallado con biblia de estilo (claude-animation); boceto a lápiz sobre formas (Rough.js); títulos manuscritos (Tegaki) |
| Papel, collage y archivo | diórama pop-up de cartulina en 3D con lente tilt-shift (papercraft); collage Vox (Vox-style collage); grabados, pinturas y mapas de dominio público animados con la voz (Papermorph); 99 estilos con nombre: ukiyo-e, acuarela, noticiero antiguo, plano técnico (Lemo-Opuscar); papel y collage de mg-styles-15 |
| Motion graphics y tipografía | tipografía cinética (Remotion + GSAP); 15 estilos: vector plano, line art, Bauhaus, papel, aurora (mg-styles-15); figuras isométricas de línea (hairline); film corregible tocando el cuadro (huashu-motion); un movimiento por toma (video-shotcraft) |
| Explicativo y diagramas | ensayo narrado NNHC (narrated-explainer); matemática y física (Manim); diagramas que se dibujan solos (animated-diagrams); datos y mapas (D3); máquinas en corte (Anatomy, anatomy-reveal); explicador dibujado en código (Every Frame is Code); fábula sin narrador (vibe-knowledge-film); documental investigado (cinematic-video-skill) |
| 3D y cine en código | escena 3D iluminada (Three.js); toma héroe de luz y materia (webgl-film); mundos en miniatura (diorama); máquinas funcionando (teardown); estudios 3D de anatomía y cosmos (3dviz-pro-max); cine en código con cámara y sonido (cinecode); fotorrealismo en Blender (laptop) |
| Generativo y abstracto | geometría sagrada y fractales (NumPy + Numba); arena y partículas (Taichi); shaders a medida; visualizador al beat (librosa) |
| Retro y pantalla | vector en pantalla CRT de fósforo (crt-vector-video); pixel art y efectos (pixelfx, sprite-stacking); synthwave y HUD (mg-styles-15) |

When useful, point him to the "Mapa de Video Studio" artifact (https://claude.ai/artifact/71pKodJ1s26MFuGZEdCwvC), which shows these with examples. If two styles are still close after round 2 and the piece is longer than a minute, render 3 stills of each (start, middle, end) before building the whole thing. Mark anything that runs only on the laptop as such.

## 1c. How to work on any film made in code

Adapted from make-the-film by James Dimachkie (github.com/JamesDimachkie/make-the-film, Apache-2.0). Applies whatever tool builds it.

1. **Say what happens.** Before building, put the piece in two sentences: "this happens, so that happens", where each moment causes the next. A thing that only turns under nice light isn't a film. Open a first picture from the real tool within minutes.
2. **Test the biggest doubt first.** The riskiest part (often where one thing becomes or meets another: a transition, a contact, the logo landing) gets the smallest test that can settle it, before the rest.
3. **Workprint early.** The whole piece end to end, with its sound on the same clock, at whatever quality gets there soonest (stills on a timeline count). Keep it as the baseline to judge later passes.
4. **Look where films break.** First frame, last frame, both sides of every join, the fastest motion at full size, anything small that must be read. Name what a viewer would miss there, fix the cause, look again.
5. **Check the delivered file, not the source.** It decodes cleanly (`ffmpeg -v error -xerror -i out.mp4 -f null -`), the length is right, sound lines up with picture, and loudness and true peak are measured on the MP4 (AAC can peak higher than the WAV). Decode frames from the MP4 at the places of step 4. Say what was checked and that the sound was measured, not heard.

**Brief for handing a large code-made piece to another agent or a crew** (reference, our own words; the idea came from reading the PROMPT.md files in github.com/nanolize/code2video-nano, no licence, so copy nothing from it). Write one file with:

- **The piece:** one sentence on what it is and its single location or world, plus total length, resolution, frame rate and frame count.
- **Shot by shot:** start and end time, what is in frame, how the camera moves, what changes in the light, and how it ends (cut, fade).
- **Sound:** what is heard, how it follows the picture, sample rate and how it is muxed.
- **Tools and limits:** engine and versions, what it may use, what it may not (downloads, generated media, outside assets), one command that rebuilds everything.
- **Checks before delivery:** run that command clean, read the file with ffprobe, and confirm every shot renders, is not blank and differs from the others.
- **Cheap preview:** the renderer accepts a list of timestamps and writes those frames at half size, so shots are judged before the full render.

**When a crew of agents builds it** (our own words; method seen in github.com/RezAIT00/agent-demos `prompts/backyard-pov`, no licence found, so copy nothing from it). Only for a large piece Raul has approved with its cost: that example reports 20 agents, over 7 hours and about US$332 in tokens at API prices.

- **One shared contract plus one brief per agent.** Each agent owns one area and its files and never edits another's.
- **One critic who builds nothing:** compares each frame with a real reference photo, scores it harshly and sends ranked notes to the owner.
- **Name the three things that most give it away as computer graphics,** fix them, render again.
- **Check motion in flat grey** before spending on the final render.
- **Write hard rules so they can be measured** (for "never show the hands": project them through the camera in every frame and require zero pixels).
- Agents cannot listen: Raul judges the sound.

**Motion, camera, light and sound starting values** (ideas from @kabNFA's Motion Design Factory, motion-factory-drop.deed.page, our own words, 2026-12-27; untested, judge by eye; no licence shown, so never copy its prompts):

- **First-person walk:** about 2.7 cm of vertical bob twice per stride, 1.8 cm of side sway once per stride, about 3.6 degrees of nod in total, nose down at the top of the bounce. Below about 1.2 m/s keep the nod near zero; look down on purpose, not by rhythm.
- **Looking:** on a big turn the eyes lead and the head follows 25 to 40 ms later; on a glance under 20 degrees the camera barely moves. On rough ground aim 2 to 3 steps ahead. Do not change camera direction in the first seconds.
- **Body:** opposite hand and foot move together. A planted foot does not slide, and a hand holding something stays locked to it.
- **Sun and exposure:** sun angular size 0.53 degrees for believable contact shadows. Auto-exposure moves at most 3 stops per second down and 1 up; precompute the whole curve from frame 0 so any frame renders alone.
- **Air and distance:** sun shafts only where something blocks the sun (mask the sun with the foreground in black, smear away from the sun in linear light, add before tone mapping). Haze grows with distance, more in blue than red, towards the sky colour in that direction. Move distant things in metres per second, never pixels; one tiny far figure sets the scale.
- **Single take:** plan something new every 6 to 8 seconds, with movement from frame 0.
- **Sound:** build whole scenes of 5 to 12 s with timed actions, not isolated dry effects. Each hit has three layers: contact, body, and what stays in the room. Far sounds are quieter, darker and slightly later. Drop almost everything about one second before the biggest moment.

## 1d. Ask before rendering: intro, outro and CTAs

For every video that will be published, ask these together with the brief, **before the first render**, in one message with a concrete proposal. Do not assume an answer. If the answer is already in the brief or was given for this video, do not ask again.

1. **Intro and outro:** does it want an intro, an outro, both or neither?
2. **CTAs:** does it want reminders to like, subscribe and turn on the bell, plus join as a member where it applies? Propose how many and where.

**Finding intro and outro.** With the Google Drive connector, look in the channel's `3 Marca` folder, including all its subfolders (they may sit in `Intros y outros`, `Animaciones` or `Kit de marca`). Channel folders: `01 Archivo Gerardo`, `02 ABRAZO`, `03 Letra chica`, `04 Frecuencia 2`. A program has its own folder inside its channel (NNHC: `02 ABRAZO\7 Podcast NNHC\3 Marca`): look there first, and if it has none, offer the channel's and say so. List what you found with name and length. If there are several versions, let the user pick (a file marked `USAR_ESTE` is the one to propose). If there is none or Drive is not connected, say so and ask; never borrow another channel's and never build a new one without a yes.

**How many CTAs** (starting values, adjust to the piece):

| Video length | Mid-video | End |
|---|---|---|
| Short (vertical, up to 3 min) | none | one short on-screen line, or none |
| Under 4 min | none | 1 |
| 4 to 10 min | 1 | 1 |
| 10 to 20 min | 2 | 1 |
| Over 20 min | one every 8 to 10 min, 4 at most | 1 |

- Nothing in the first 30 seconds or before the video has delivered something.
- Place each one at a natural break (end of a block or chapter), never mid-sentence or over an emotional or reflective moment.
- One ask per CTA: like, or subscribe with the bell, or membership. Rotate them.
- A small overlay of 4 to 6 seconds by default; spoken only if the script already has the line or the user asks.
- **Membership only if the channel is monetized and has memberships turned on.** If you do not know, ask. At most one mid-video and one at the end.
- If the outro already asks for something, it counts as the end CTA: do not stack another. Keep the last 20 seconds clear for YouTube's end screen elements.

Write the chosen intro, outro and CTA times into the brief, and include them in the QA pass before the final render.

**Outro fit for YouTube end screens.** YouTube does not let end screen elements overlap. They go in the last 5 to 20 s, the video must be at least 25 s long, 16:9 takes up to 4, and made-for-kids videos get none. Approximate sizes at 1920x1080 (third-party figures, not from YouTube's help page): video or playlist 615x345, subscribe 294x294 circle.

- Before using an outro, existing or new, draw those boxes on its final frame and look at it: every slot holds its element with no overlap, nothing leaves the frame and no text ends up underneath. Say how many videos it takes.
- Default layout for a new one (2 videos + subscribe): 640x360 slots at x=110 and x=1170, y=380; a 300 px subscribe circle centred at (960, 560). Other layouts are fine with at least 50 px between elements.
- Draw a place for every element the outro asks for, the subscribe circle included.
- Hold the slots still for the whole end screen (up to 20 s).
- If it only takes one video, tell the user before rendering.

## 2. Routing table

| He asks for | Tool | Add-ons |
|---|---|---|
| Narrated explainer or video essay (voice, subtitles, chapters) | `narrated-explainer` skill | |
| A short film in a named look (ukiyo-e, watercolour, blueprint, newsreel, chalkboard, 99 styles) | Lemo-Opuscar (see "Outside toolkits") | |
| An illustration that draws itself on screen, or a hand-drawn film, loop or explainer in one of 32 drawn styles (engraving, woodcut, sumi-e, blueprint, chalkboard, watercolour, scratchboard, embroidery, cut paper...) | anidoodle (see "Outside toolkits") | Animate |
| A hand-drawn 2D film with detailed living creatures, cross-sections of whole worlds (a nest, a city underground, a body) and sound synthesised from the same timeline, with no browser | claude-animation (see "Outside toolkits") | anidoodle |
| A short motion piece Raul wants to fix by pointing at the frame (whiteboard reasoning, kinetic type, data chart, 3D object, talking-head packaging), with a composed score, word-timed Kokoro voice and its own QA | huashu-motion (see "Outside toolkits") | HyperFrames, OpenFilm |
| A cinematic 3D shot or short film with a strong look (rain on a street at night, a loaf in a bakery, a dog through paintings, a lamp-lit room), rendered with no GPU | C++ 3D Styles (see 3f21): 630 looks, each with a 6 s film, a recipe and its C++ | `webgl-film` (three.js), Shader Skills |
| A stylized VFX moment (slash, beam, aura, explosion, water wave) or a quick modelled prop rendered headless | FormFrame (experimental; AGPL, local CLI use only, outputs ours; notes in `video-studio`, "Outside toolkits"). Builds here with `cargo build --release --offline --locked` in about 6 min; the CPU renderer did an 8 s 960x540 mograph in 12 s (2026-12-15). Its photoreal OptiX path is laptop or Colab only | `webgl-film` |
| A procedural B-roll shot or symbolic still-life in code (a flower opening, light through trees, water, a butterfly, a material close up, clouds, terrain, an abstract motif) | Shader Skills + GLSL Studies, 1,000 MIT shaders with a tested library, bundler and checker (`webgl-film`, "Shader Skills and GLSL Studies"); render 1080p on the Colab GPU (3f18b) | `webgl-film` three.js scenes |
| Motion graphics, titles, kinetic type, animated charts, diagrams, UI demos, logo stings, vertical shorts with word-timed captions, or a transparent overlay (lower third, captions) to lay over footage, when render speed or many revisions matter | givemotion (see "Outside toolkits"): renders 1080p here at about 28 fps, roughly ten times Remotion in this sandbox | Remotion, HyperFrames |
| A long history sweep in one continuous camera move (from a cave wall to the whole Earth, monuments landing on a globe at night, an orchestral score in code) | study civilization-film (see "Outside toolkits") and build our own | 3dviz-pro-max, cinecode |
| A subscriber or milestone reveal, an animated chart loop, a 3D title sequence, or a fixed motion brief for the channel | motion-graphics-skills (see "Outside toolkits") | |
| Hand-drawn procedural story or explainer (cut paper, ink crosshatch, riso, sketchbook, math, pixel, isometric) | Animate (see "Outside toolkits") | |
| Whiteboard or doodle video: a hand draws each illustration stroke by stroke, colours it with a marker and handwrites the key words while the narration plays (fable, concept explainer, "why we do X") | sweety-handdraw-video (see "Outside toolkits") | |
| A living line-art scene: thin ink figures on paper that walk, ride and react, a street, shop or park with wind, lit windows and a day-to-night cycle (loops, intros, ambient backgrounds under narration) | line-art-animation (see "Outside toolkits") | |
| A move for one shot (title or word entrance, transition, data reveal, camera move, opening, outro) | Adapt a card from video-shotcraft or an element from motion-prompt (see "Outside toolkits") | |
| Product promo or app demo from a website or app screens | video-shotcraft (see "Outside toolkits") | |
| Make his video like a reference ("edit mine like this", clone an editing style) or learn his house style from his finished videos | `style-clone` skill, then the builder it picks | |
| How a video was made, shot by shot (filmed, AI-generated, 3D or code), with its subtitles, music BPM, SFX hits and stems: to learn from a reference or check one of his own | rea-video (see "Outside toolkits"), together with `style-clone` | |
| Rebuild a motion-graphics video (intro, sting, promo, UI walkthrough) as editable Remotion code | remotion-clone-video (see "Outside toolkits") | |
| A documentary or video essay cut from real archival footage (Archive.org, Wikimedia, NASA), or "something like this reference video" with a costed plan first | OpenMontage pipelines (see "Outside toolkits"); archive downloads likely need the laptop | narrated-explainer for a narration-led essay |
| A history, philosophy or biography documentary built from public-domain engravings, paintings and maps moved in step with the voice, recut as upright Shorts; also a paper-puppet story or an explorable map | Papermorph (see "Outside toolkits") | narrated-explainer when the visuals are drawn in code |
| Final polish on a motion-graphics piece that looks like a moving slide deck | motionmaxxing (see "Outside toolkits") | |
| A cinematic short, an ad or product film, a music video on his own song, or a long documentary built entirely in code with real camera language, 3D light and designed sound | cinecode (see "Outside toolkits") | |
| A hero 3D moment in true film light built from hand-written shaders with an HDR bloom and grade chain (fire, molten metal, glass, plasma, a zoom from a beach to an atom, a glowing circuit city), or a short interactive 3D film to publish as an artifact | `webgl-film` skill (1-3 scenes by default; cost estimate to Raul before more); capture is slow here on SwiftShader, give a time estimate. For a landscape or hero structure from a reference image (sky, clouds, golden hour, filmed camera), its threejs-cinematic-scenes section | narrated-explainer around it |
| A short (6 s to 3 min) he wants to direct step by step: picking between 2-3 still options at each decision, a storyboard page he can pin notes on, then the animated film (launch, explainer, brand, demo, social, event or data video) | video-director (see "Outside toolkits") | |
| Isometric cut-away figure of a machine, instrument or mechanism that comes apart (an engine, a clock, a concept shown as a physical device) | Anatomy (see "Outside toolkits") | anatomy-reveal when it has to be a finished film of one object |
| Quiet isometric line figure as B-roll or a section card (a field of pillars, layered window, conveyor, turntable, an idea as a minimal object) | hairline (see "Outside toolkits") | |
| A real machine running in 3D with live gauges and charts driven by its real numbers, cutaways and an auto tour, filmed frame-exact at 60 fps with a synced score ("how does X work": an engine, landing gear, gearbox, pump, linkage) | teardown (see "Outside toolkits") | |
| An original score written to a finished cut: music that changes on the cuts, hits timed to key actions, dialogue kept and ducked, from real CC0 orchestral and band samples plus synthesis | ReelCue (3f16) | Suno or ACE-Step for a song-like bed; the cinematic-video-skill synth score |
| An exact hard-surface prop to drop into a Three.js or Blender scene (astrolabe, gear, flange, bolt, vessel, plaque with text, instrument part) or a part for the 3D printer | Sculta, formerly Forma (3f14) to a GLB, then light and film it in Three.js | Blender on the laptop for organic shapes |
| A vertical reel or Short assembled from a storyboard of ready themed pieces (title cards, maps, timelines, 3D props, charts, captions, transitions, synthesized SFX), approved on a storyboard page and fixed scene by scene on a review page; themes that fit NNHC: historical, chalkboard, horror, collage, lines-of-light, grunge | ContentSkills (3f15) | Lemo-Opuscar or mg-styles-15 for other looks |
| A wordless knowledge short: no narrator, one subtitle line, the picture acts out each sentence (psychology, behaviour, an abstract idea as a fable) | vibe-knowledge-film (see "Outside toolkits") | |
| A segment in the style of an art period or painter, a painting that moves, or an explainer in a named grammar (whiteboard, chalk maths, flat-vector science, kinetic type) | huashu-art-motion (see "Outside toolkits") | |
| Pixel-art effects (fire, magic, lightning, explosions, weather) or a game-style Short | pixelfx (see "Outside toolkits") | |
| A looping perspective-illusion clip: an illustrated line-drawing scene along a long axis (street, crossing, station, aisle, rooftop) that looks flat under a telephoto lens, then dolly-zooms and opens into 3D while objects swap depth | perspective-illusion from simcraft (see "Outside toolkits"); slow here, give Raul a time estimate first | |
| A Short or reel in one of 100 ready styles (archival newsreel, history map campaign, cosmos scale, true-crime board, data, 3D globe, product turntable), or a faceless video fronted by a code-built 3D presenter or a talking photo avatar | motionforge (see "Outside toolkits") | |
| A film Raul wants to open and change by hand afterwards (move text, recolour, trim and re-cut on a timeline, export to Premiere or Resolve), or commercial-safe CC0 music, sound effects, transitions and effects | OpenFilm (see "Outside toolkits"); here it renders, Studio is for the laptop | |
| A whole long-form YouTube episode from a topic (history, culture), with drawn characters, maps with that year's borders and a publishing package | laptop only (AI Video Factory needs paid voice and many agent calls); here only its free demo render (see "Outside toolkits") | |
| Edit Raul's own footage (interview, documentary, trailer, montage, tutorial, vlog) into a finished cut | video-agent (see "Outside toolkits"). Before cutting a podcast, talking head or video essay, read the matching editing checklist from Scarlet's `skills/` (MIT; github.com/Forward-Future/scarlet: `podcast`, `dialogue-pass`, `talking-head`, `video-essay`, `split-edits`, `music-under-speech`). Scarlet itself is a desktop app, driven on the laptop through its MCP server; its headless Linux engine can't be built here (it downloads Go 1.27.4 from go.dev, blocked), but it can run on Colab, which has open internet: there, `SCARLET_GO` unset, `pnpm install`, `pnpm --filter '@scarlet/server...' build`, then `serve --headless` and `cli` as in its `docs/headless.md` (`video-studio`) | |
| Cut one of his long videos (NNHC episode, Carina session, livestream) into stand-alone vertical Shorts | `clips` from Melvynx (see "Outside toolkits", Vox-style collage section) | |
| Paper-collage segment (halftone cut-out, torn paper, stop-motion) for history or philosophy | Vox-style collage (see "Outside toolkits") | |
| A specific vertical reel format around Raul speaking (trial reels A/B, graphics behind him, tier list, orbiting photos) | Talking-head reel styles (see "Outside toolkits") | |
| One calm effect on a talking-head or podcast clip (cutting-mat card, clip on cream, stacked title, slide-up with pictures, title behind the head) | Naomi's editing cookbook (`video-studio`, "Outside toolkits"; own licence, never copied into the shared repo). Tested here 2026-12-08: `gridmat`, `titlestack`, `clipsonwhite`, `slideup` run fast; cut-out recipes run but slowly on CPU (about 3 s per frame); caption recipes need faster-whisper models from Hugging Face, which this sandbox blocks: do those on the laptop | |
| Kinetic text, titles, lower thirds, social promos, data/charts animating, templated series | Remotion | Anime.js, Motion or GSAP for easing, Lottie for prebuilt animations |
| Math, science, physics, philosophy diagrams, equations building up | Manim | Remotion or FFmpeg to add titles/music |
| 3D objects, product spins, abstract 3D, particles, space scenes | Three.js inside Remotion | postprocessing (bloom, DOF), three.quarks (particles) |
| Data-driven charts, maps, networks | D3 for scales/shapes/layouts, drawn as SVG in Remotion | |
| Bursts, confetti, shape explosions, vector scenes | mo.js or Two.js in Remotion, seeked to the frame | |
| Custom shader looks on lit 3D (iridescent, dissolve, noise) | three-custom-shader-material + drei helpers in Remotion | |
| Abstract/generative visuals: flow fields, fractals, sacred geometry, interference patterns | NumPy + Numba, frames piped to FFmpeg (3a) | Remotion for text on top |
| Particle/physics simulations (sand, fluids-lite, cloth, n-body) | Taichi (CPU here; run scripts from a file, not stdin) | |
| Gaussian-splat scenes (photogrammetry captures) | Spark in Three.js; untested on software GL, expect slow renders | Training a splat from our own footage: Brush on the laptop (Apache-2.0); never the original graphdeco-inria code (research-only licence) |
| Music visualizer, beat-synced cuts | Essentia for tempo, beats and key (3e); librosa for onsets and RMS envelopes; both feeding Remotion, Manim or NumPy frames | FFmpeg for final mux |
| Captions from a supplied SRT | Remotion captions (animated) or FFmpeg `subtitles=` burn-in (plain) | |
| Trim, cut, join, convert, resize, reframe 9:16 | FFmpeg | |
| Cut silences out of footage | auto-editor (`auto-editor in.mp4 --margin 0.1s --no-open -o out.mp4`) | |
| Upscale old footage or stills, cut a person out without a green screen, mask and track an object | laptop only (`video-studio` 4q Real-ESRGAN, 4r RobustVideoMatting and SAM 2) | |
| Inside a HyperFrames, OpenFilm or Remotion page: hand-drawn sketchy shapes, a smooth morph between two shapes, small flat illustrated 3D, or flowing ink and smoke | Rough.js, Flubber, Zdog, WebGL Fluid (3g) | |
| A pixel-art object that turns in fake 3D (an idol, obelisk, temple, ship, lamp) for a retro segment | sprite-stacking (3g) | Three.js or Blender for real 3D |
| A crafted 3D science or nature study (orrery with Kepler orbits, double pendulum, optics, Fourier, magnetic field, gears, anatomy) or a lit miniature (cottage, tower, village at blue hour) | 3dviz-pro-max (see "Outside toolkits") | cinecode |
| A tiny staged world on a slab (a market, a temple, a battle, a workshop) in pixel or stroked-toon look, with toy-scale people that move | diorama (see "Outside toolkits") | line-art-animation |
| Smooth slow motion | FFmpeg `minterpolate=fps=60:mi_mode=mci` (passable); RIFE on the laptop is much better | |
| Talking-head take into a vertical reel | laptop only (video-editor-architect and Scarlet need Whisper; CLIdeo's repo is gone since 2026-12-13); here only the render of an edit already made (see "Outside toolkits") | |
| Music bed | `suno` / `suno-v6` skills, or Raul's own tracks; free local generation (ACE-Step 1.5) only on the laptop | Google Flow Music drafts and temp beds only on the laptop (`video-studio` 4t2; no clear commercial licence, so not for monetized uploads) |
| A song Raul already has (Flow Music, Suno, his own) cut to the video's cuts from its stems | music-fit (3f17) | |
| A history or geography story that moves across one engraved paper map: flying camera, halftone cut-outs, marker ink, ransom-note numbers, all drawn in code | the `map-story-collage` skill. Tested here 2026-12-07: fonts from Google Fonts and Natural Earth data from GitHub download fine, 5 QC stills in 16 s; its look and story rules are in its own SKILL.md (one yellow accent on paper, period borders and names, no likenesses, every date and number checked) | Remotion with D3 maps; the Vox-style collage route |
| An analogue look on footage or a finished clip: worn VHS tape, colour lag, tracking bands, a picture tube or monochrome monitor, halftone, film grain and print wear, tape and glitch transitions | VHS Productions (3f18) | crt-vector-video for our own phosphor-CRT engine |
| Find every cut in a finished video or in footage (for music-fit cues, style-clone, picking Shorts) | PySceneDetect (BSD-3, `pip install --break-system-packages scenedetect opencv-python-headless`; `scenedetect -i in.mp4 detect-adaptive list-scenes -n`). Tested here 2026-12-05: both cuts of an 11.5 s test found to the frame in 2 s | FFmpeg scene detection |
| A music track that should sound like a reference (his earlier tracks, a genre benchmark) | Matchering (3f), then master to target (3b) | |
| A real recorded sound, ambience or music track under a free licence | Openverse on the laptop (`video-studio` 4p; its API is blocked here): ask Raul to attach CC0 or CC BY files, or use Suno | |
| Any voice or final mix | Pedalboard chain + pyloudnorm (3b) | |
| Realistic three.js rain, wet streets, snow, lava or glass | Threejs-Awesome-Graphics-Agent-Skills (see "Outside toolkits"; untested) | |
| Physically based sky and volumetric clouds, aerial or Earth-from-space views | three-geospatial (see "Outside toolkits"; untested) | |
| Every delivery | QA pass with OpenCV + Pillow (3c) | |

Fish Speech Drama 3 (fishaudio/fish-speech): Fish Audio Community License, free commercial use under USD 500,000 yearly revenue, no consent-less voice cloning; S2-Pro weights are research-only, never use them. Untested; details in `video-studio`.

GPT-SoVITS (RVC-Boss, also mirrored as bilibili/GPT-SoVITS; MIT, checked 2026-12-21): few-shot voice cloning and TTS, but only English, Japanese, Korean, Cantonese and Chinese, so no Spanish narration. Not used; Qwen3-TTS covers cloning Raul's own voice in Spanish.

Audio models not to use on the monetized channel: MusicGen/AudioGen (AudioCraft code is MIT but the weights are CC-BY-NC 4.0), XTTS-v2 from Coqui (weights under a non-commercial licence nobody can sell anymore), so-vits-svc (AGPL, archived since 2023). Bark is MIT but unmaintained since 2024 and weaker than Kokoro or Qwen3-TTS. Demucs, Whisper, RVC and Stable Audio need model downloads, so they live on the laptop. Not used: Theatre.js and cables.gl (visual editors for humans), Babylon.js (Three.js covers it), OpenToonz, Audacity and Subtitle Edit (desktop apps for Raul, not for agents), SPlisHSPlasH (C++ fluid solver, laptop-only and rarely worth it), OBS (Raul records, not you), LosslessCut (FFmpeg does it), Tweakpane (only for interactive previews he tweaks himself), Jolt Physics (only if a scene genuinely needs rigid-body physics; prefer Rapier then: `@dimforge/rapier3d-compat` or `@react-three/rapier`, MIT, deterministic with a fixed step. Simulate offline in Node at one step per frame, save positions per frame to JSON, and have Remotion read them; never let it run on its own loop inside the render. Untested here), Puppeteer (Remotion already drives Chrome; Playwright is preinstalled for anything else). GSAP is a valid alternative to Anime.js/Motion, same frame-seeking rule. Tone.js only for a one-off synthetic sound effect; music comes from Suno.

When a request mixes several, build each part in its best tool, render each to MP4 at the same size/fps, and join with FFmpeg. Rendering is CPU-bound: budget ~18 s per 2 s of 1080p Remotion, and keep cloud videos short (under ~90 s) unless Raul accepts a long wait.

## 3. Setup (run only what the route needs)

**Remotion** (≈1 min):
```bash
mkdir -p ~/vid/src && cd ~/vid && npm init -y >/dev/null
npm i remotion @remotion/cli react react-dom          # core
npm i three @react-three/fiber @remotion/three         # 3D
npm i animejs @remotion/lottie lottie-web              # as needed
npm i postprocessing three.quarks --legacy-peer-deps   # their peer ranges lag the latest three
```
Render with system Chrome, and add software GL for 3D:
```bash
npx remotion render src/index.ts <CompId> out.mp4 --browser-executable=/usr/bin/google-chrome --gl=swangle
```
Preview a still first with `npx remotion still ... --frame=N`.

Official Remotion skills (best practices, captions, 3D, audio viz, maps, render). Clone and read the relevant SKILL.md before writing Remotion code:
```bash
git clone -q --depth 1 https://github.com/remotion-dev/skills ~/remotion-skills
# router: ~/remotion-skills/skills/remotion-best-practices/SKILL.md
# effects/3D/audio: ~/remotion-skills/skills/remotion-markup/
# captions: ~/remotion-skills/skills/remotion-captions/
```
Anime.js, Motion and GSAP must be driven by `useCurrentFrame()` (seek to frame time), never by wall-clock timers, or renders flicker.

**Manim** (≈1-2 min):
```bash
apt-get install -y -q libpango1.0-dev libcairo2-dev pkg-config dvisvgm
pip install -q --break-system-packages manim
manim -qh --disable_caching scene.py SceneName   # -ql for drafts; -r 1080,1920 for vertical
```
Output lands in `media/videos/<file>/<quality>/`.

**Python extras** (≈1 min): `pip install -q --break-system-packages librosa pedalboard pyloudnorm opencv-python-headless numba scipy auto-editor taichi essentia`

**More JS libraries** (tested): `npm i d3 @react-three/drei three-custom-shader-material @mojs/core two.js --legacy-peer-deps`. Animate them from `useCurrentFrame()` only (mo.js: build the timeline paused and call `setProgress(frame / total)`).

**FFmpeg 7** (needed by Lemo-Opuscar and video-agent; the system one is 6.1): `pip install -q --break-system-packages imageio-ffmpeg && mkdir -p ~/bin && ln -sf $(ls $(python3 -c "import imageio_ffmpeg,os;print(os.path.dirname(imageio_ffmpeg.__file__))")/binaries/ffmpeg-*) ~/bin/ffmpeg && export PATH=~/bin:$PATH`. It ships no ffprobe; the system ffprobe is fine.

**FFmpeg**: preinstalled (6.1). Defaults: H.264 `-crf 18 -preset veryfast -pix_fmt yuv420p`, AAC 192k, `-movflags +faststart`. `loudnorm=I=-14:TP=-1:LRA=11` is only a quick fallback to 3b.

### 3a. Generative visuals (NumPy + Numba)

Compute each frame as an RGB array and stream it to FFmpeg; no PNGs on disk. Tested: 90 frames at 1080×1920 in ~10 s.
```python
import numpy as np, subprocess, numba
W,H,FPS,SECS=1080,1920,30,3
@numba.njit(parallel=True, fastmath=True)
def frame(t, out):
    for j in numba.prange(H):
        for i in range(W):
            x=(i-W/2)/300; y=(j-H/2)/300; r=np.sqrt(x*x+y*y)
            v=0.5+0.5*np.sin(10*r-t*3+np.sin(6*np.arctan2(y,x)))
            out[j,i,0]=int(255*v*0.3); out[j,i,1]=int(255*v*0.6); out[j,i,2]=int(255*v)
p=subprocess.Popen(['ffmpeg','-v','error','-y','-f','rawvideo','-pix_fmt','rgb24','-s',f'{W}x{H}','-r',str(FPS),'-i','-',
  '-c:v','libx264','-preset','veryfast','-crf','18','-pix_fmt','yuv420p','gen.tmp.mp4'],stdin=subprocess.PIPE)
buf=np.zeros((H,W,3),np.uint8)
for k in range(FPS*SECS): frame(k/FPS,buf); p.stdin.write(buf.tobytes())
p.stdin.close(); assert p.wait()==0   # then rename gen.tmp.mp4 -> gen.mp4
```
Swap the body of `frame` for the pattern. Drive motion from librosa features for music-reactive visuals. Prefer smooth fields and slow motion; high-frequency detail turns to mush after YouTube compression.

### 3b. Audio mastering (Pedalboard + pyloudnorm)

Run on every voice track and on the final mix before muxing. Tested chain:
```python
import numpy as np, numba, soundfile as sf, pyloudnorm as pyln
from scipy.ndimage import minimum_filter1d
from pedalboard import Pedalboard, HighpassFilter, LowShelfFilter, Compressor
@numba.njit(cache=True)
def _release(g, a):
    out = np.empty_like(g); s = g[0]
    for i in range(g.size):
        s = g[i] if g[i] < s else s + (1 - a) * (g[i] - s)
        out[i] = s
    return out
def limit(x, sr, ceiling_db=-1.0, look_ms=5, release_ms=80):      # look-ahead peak limiter, x: (n, ch)
    g = np.minimum(1.0, 10 ** (ceiling_db / 20) / np.maximum(np.abs(x).max(1), 1e-9))
    g = minimum_filter1d(g, size=int(sr * look_ms / 1000) * 2 + 1)
    return x * _release(g, np.exp(-1 / (sr * release_ms / 1000)))[:, None]
def master(x, sr, target=-14.0, ceiling_db=-1.0):                 # 3 passes so limiting doesn't pull it off target
    m = pyln.Meter(sr)
    for _ in range(3): x = limit(x * 10 ** ((target - m.integrated_loudness(x)) / 20), sr, ceiling_db)
    return x.astype(np.float32), round(m.integrated_loudness(x), 1)
x, sr = sf.read('in.wav', always_2d=True, dtype='float32')
voice = Pedalboard([HighpassFilter(80), LowShelfFilter(cutoff_frequency_hz=200, gain_db=-2),
                    Compressor(threshold_db=-18, ratio=3, attack_ms=5, release_ms=120)])(x.T, sr).T
if voice.shape[1] == 1: voice = np.repeat(voice, 2, 1)            # measure loudness in stereo, as delivered
y, lufs = master(voice, sr, -14.0); print(lufs); sf.write('out.wav', y, sr)
```
**Sound pass for films built from generated or animated shots** (plan it from the shot list, before mixing). Give each location one continuous ambience bed that runs unbroken through the scene, so the sound does not jump between clips; replace a video model's own audio when its voice or room changes from one clip to the next. Build upward: bed, then foley only for actions the viewer sees or needs, then voice, then music only where the picture cannot carry the moment. Keep a cue list (time, shot, layer, sound, level, reason) and drop rows with no reason. Choose one moment where nearly everything stops. Reuse one approved voice sample per character. Before delivery: follow the story with eyes closed, check every word on a phone speaker, and listen at each cut for a change in the room sound.

TARGET -14 LUFS for YouTube/Shorts/Reels/TikTok, -16 for long narration. Music under voice: duck the bed ~12 dB under speech (the `mix.py` in `narrated-explainer` does it automatically), then master the sum. Add `Reverb(room_size=0.15, wet_level=0.05)` only if Raul wants a "space" feel; phone voice memos get `NoiseGate(threshold_db=-45)` before the compressor. Report the measured LUFS.
Two traps found in testing: Pedalboard's `Limiter` adds make-up gain (it raised a test signal by about 5 dB), so don't use it as the final stage; and Pedalboard's `Resample` is a lo-fi effect, not a sample-rate converter (a 24 kHz voice written as 48 kHz played at double speed). Convert rates with `scipy.signal.resample_poly`, and assert the duration didn't change.

### 3b2. Colour grade with a LUT (colour-science)
github.com/colour-science/colour (BSD-3-Clause; `pip install --break-system-packages colour-science`). Build a grade once as a 33-point `.cube` LUT in Python (sRGB decode, per-channel balance, a soft filmic shoulder, a small black lift, encode), then apply it to every shot with FFmpeg `-vf lut3d=look.cube`, so a whole video shares one look. Index the table `[r][g][b]`: `r,g,b = np.meshgrid(x,x,x, indexing='ij')`; the other order swaps red and blue. Keep the black lift around 0.01: more washes the frame out. Tested 2026-11-27. Use it for footage and for mixed sources that must match; code-drawn films set their colours in code.

### 3c. QA before delivery (OpenCV + Pillow)

Run on every final MP4. Flags black or frozen stretches of 1 s or more and unreadable frames, and writes a 12-frame contact sheet next to the video. View the sheet with Read before sending. A flagged frozen run may be an intentional hold; judge it.
```python
import cv2, sys, numpy as np
from PIL import Image
path=sys.argv[1]; cap=cv2.VideoCapture(path); n=int(cap.get(7)); fps=cap.get(5) or 30
idx=set(np.linspace(0,n-1,12).astype(int)); thumbs=[]; flags=[]; prev=None; read=0
for k in range(n):
    ok,f=cap.read()
    if not ok: break
    read+=1; g=cv2.cvtColor(f,cv2.COLOR_BGR2GRAY)
    flags.append('black' if np.percentile(g,99.5)<16 else 'frozen' if prev is not None and cv2.absdiff(g,prev).mean()<0.05 else '')
    prev=g
    if k in idx: thumbs.append(Image.fromarray(cv2.cvtColor(f,cv2.COLOR_BGR2RGB)).resize((216,round(216*f.shape[0]/f.shape[1]))))
runs=[]; s=0
for k in range(1,len(flags)+1):
    if k==len(flags) or flags[k]!=flags[s]:
        if flags[s] and (k-s)>=fps: runs.append(f"{flags[s]} {s/fps:.1f}s-{k/fps:.1f}s")
        s=k
w,h=thumbs[0].size; sheet=Image.new('RGB',(w*6,h*2))
for i,t in enumerate(thumbs): sheet.paste(t,((i%6)*w,(i//6)*h))
sheet.save(path.rsplit('.',1)[0]+'_sheet.jpg',quality=90)
print(f"{read}/{n} frames read @ {fps:g}fps", "| runs >=1s:", runs or "none", "| UNREADABLE" if read<n else "")
```
Also confirm with `ffprobe` that size, fps, duration and audio stream match the plan, that the audio lasts as long as the video, and measure the final file's loudness. For dark videos the black check uses near-max brightness, so a dark frame with real content isn't flagged.

**Colour when encoding frames made in code** (tested 2026-12-24): FFmpeg turns RGB into YUV with the BT.601 matrix unless told otherwise, while players read HD as BT.709, so colours shift. Convert and tag together: `-vf scale=out_color_matrix=bt709:out_range=tv,format=yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709`. Tags alone, without the conversion, are wrong. In unattended runs add `-nostdin`.

**Loops:** the change from the last frame to the first should be no bigger than the change between most neighbouring frames (at or below the 90th percentile). For looped sound made in code, render three passes in a row and keep the middle one: the tails from the previous pass are already there at the start, so the join is not heard.

**Current three.js:** for API details of recent releases, read the matching skill in github.com/CloudAI-X/threejs-skills (MIT, targets r188; reviewed 2026-12-27, not tested).

**Polish rounds:** list the three worst tells, fix only the first, compare old and new without saying which is which, and keep the new one only if it clearly wins.

**Determinism check** for films drawn from code: pick three times, draw each one in a fresh page by jumping straight to it, then again in a page that has already drawn other frames, and compare the pixels. A difference means the picture depends on something besides time (unseeded random, wall clock, state left over from the previous frame), and the render can flicker.

**Graphics over a talking head:** give each sentence one of three treatments before building: the speaker alone, a transparent layer beside the face, or a full-frame graphic over the continuing voice. Open and close on the speaker, and keep a full-frame stretch to a few seconds. Structure (axes, cards) may arrive about 6 frames before the words; a key figure lands on its word; a punchline or answer never appears before it is said. (Method from github.com/iart-ai/motion-skills, MIT.)

**Cutting speech,** starting values: shorten silences over 0.45 s to about 0.12 s, keep 0.08 s before the first word and 0.15 s after the last, and put a 10 ms audio fade on each cut so none clicks.

**Checks around a long render** (untested; they add to the workprint, join and delivered-file checks above):

- **Jumps, before rendering:** export per-frame positions of hands, limbs, camera and hero objects, compare neighbours and fix outliers. A contact sheet does not show jumps.
- **Cost:** time one heavy frame at final quality, multiply, tell Raul the hours and wait for his ok.
- **Resumable order:** render every second frame first (a 60 fps film gives a complete 30 fps version early), then fill the rest, each frame saved to disk.
- **Flicker, after rendering:** align neighbouring frames with optical flow, measure how much fine texture changes and compare with a reference clip. If ours is worse, average each frame with its 4 aligned neighbours. OpenCV DIS or Farneback first; RAFT only if that falls short.
- **Full-size look:** every tenth final frame, all four corners and the far background, not only the hero.
- **Stranger test:** give only the frames to a fresh agent with no context and ask what happens. A wrong story means fixing the film.
- **Sound against events:** print loudness over time next to the event list; a big event with no change in loudness is missing from the mix.

### 3d. Voice (Kokoro, works in the cloud)

Kokoro's model comes from GitHub, not Hugging Face, so it downloads here. Tested 2026-11-02 in Spanish and English on CPU (~10 s per sentence including load).
```bash
pip install -q --break-system-packages kokoro-onnx soundfile
mkdir -p ~/kokoro && cd ~/kokoro && for f in kokoro-v1.0.int8.onnx voices-v1.0.bin; do [ -f $f ] || curl -sSLO https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/$f; done
```
```python
from kokoro_onnx import Kokoro; import soundfile as sf
k = Kokoro('/root/kokoro/kokoro-v1.0.int8.onnx', '/root/kokoro/voices-v1.0.bin')
a, sr = k.create("Texto de la narración.", voice='em_alex', speed=1.0, lang='es')   # 24 kHz
sf.write('line.wav', a, sr)
```
Voices: Spanish `em_alex`, `ef_dora`, `em_santa`; English `am_michael`, `am_liam`, `af_heart` and more (`k.get_voices()`). Generate one sentence at a time: the lengths give exact subtitle and beat timing with no transcription. Always master the result (3b). Narrated videos: use the `narrated-explainer` skill, which wraps all of this.

### 3d2. Word timestamps from audio (tinyasr, tested here 2026-12-29)

github.com/dkaraush/tinyasr (GPL-3.0-or-later, models included). On-device speech recognition in Rust, CPU only, models in the git repo, so it works where Whisper can't be downloaded. Use it to time subtitles on a recording or a finished mix. Use it as a tool; do not bundle the library or models into an app we distribute without meeting the GPL.

```bash
git clone --depth 1 --filter=blob:none --sparse https://github.com/dkaraush/tinyasr && cd tinyasr
git sparse-checkout set --no-cone '/*' '!/models/*' '!/web/*' '/models/en-es-it-pt.tzf.gz' '/models/silero_vad.onnx.gz'   # 68 MB instead of 2.6 GB
cargo build --release --features c-api          # about 25 s
gzip -dkc models/en-es-it-pt.tzf.gz > m.tzf; gzip -dkc models/silero_vad.onnx.gz > vad.onnx
ffmpeg -v error -i IN.wav -ar 16000 -ac 1 -f f32le in.f32
```

There is no CLI. Save as `asr.c`, then `gcc -O2 asr.c -Iinclude target/release/libtinyasr.a -lpthread -lm -ldl -o asr && ./asr m.tzf vad.onnx < in.f32` prints JSON arrays of `{text, start, end}` in seconds:

```c
#include <stdio.h>
#include "tinyasr.h"
int main(int c,char**v){char e[256]="";
 tinyasr_models*m=tinyasr_load_file(v[1],v[2],e,sizeof e);if(!m){puts(e);return 1;}
 tinyasr_set_threads(m,2);
 tinyasr_file*f=tinyasr_file_new(m,"es",4,e,sizeof e);if(!f){puts(e);return 1;}
 static float b[16000];size_t n;const char*j;
 while((n=fread(b,4,16000,stdin))>0){tinyasr_file_push(f,b,n);while((j=tinyasr_file_next(f)))puts(j);}
 tinyasr_file_finish(f);while((j=tinyasr_file_next(f)))puts(j);return 0;}
```

Measured on 28 s of Spanish Kokoro narration (synthetic voice only, not yet a real recording): decoded in under 0.4 s on 2 CPUs; sentence starts within 0.2 s; fine with light pink noise (18 dB SNR).

- **Take the text from the script and only the timing from tinyasr.** It wrote "1990, I2" for "mil novecientos noventa y dos", misspelled Schmedling (context biasing did not fix it) and turned some voseo into other forms ("deja", "activa").
- Word `end` values are often only 40 ms after `start`: end each word at the next word's start.
- Other languages have their own model bundles in `models/`.

### 3d3. Cuts, captions and Shorts from a talk (ffmpeg-skill, tested here 2026-12-30)

github.com/kajisho5/ffmpeg-skill (MIT; takes and grading presets adapted from browser-use/video-use, MIT). One command cuts pauses and ums, reframes to 9:16, burns word-by-word captions, sets loudness and checks the file it wrote. Use it to turn a long talk into Shorts or for plain edits; designed pieces stay with our other routes.

Build from source, do not use the packaged binary from `npx`:

```bash
git clone https://github.com/kajisho5/ffmpeg-skill && cd ffmpeg-skill
FFMPEG_SKILL_IN_PAGE=none cargo build --release --locked     # about 45 s
F=$PWD/target/release/ffmpeg-skill; $F doctor
```

Read `skills/ffmpeg-skill/SKILL.md` for the wishes. Its own speech model was not tried here; plug in tinyasr (3d2) through `FFMPEG_SKILL_LISTENER="python3 -I /path/listen.py {wav} /path/asr_folder"`, where `asr_folder` holds `asr`, `m.tzf`, `vad.onnx`:

```python
import json,subprocess,sys
A=sys.argv[2]
pcm=subprocess.run(['ffmpeg','-v','error','-i',sys.argv[1],'-ar','16000','-ac','1','-f','f32le','-'],capture_output=True,check=True).stdout
out=subprocess.run([A+'/asr',A+'/m.tzf',A+'/vad.onnx'],input=pcm,capture_output=True,check=True).stdout.decode()
w=[x for l in out.splitlines() if l.strip() for x in json.loads(l)]
r=[]
for i,x in enumerate(w):
    nxt=w[i+1]['start'] if i+1<len(w) else x['start']+0.4
    end=min(nxt,max(x['end'],x['start']+min(0.6,0.09*len(x['text']))))
    r.append({'word':x['text'],'start':x['start'],'end':end})
print(json.dumps({'language':'es','words':r}))
```

```bash
$F make short talk.mp4 --for shorts --title "..." --fix HEARD=RIGHT
```

Test (28 s synthetic Spanish narration on a flat background): Short made in 9 s, 1.3 s of pauses removed, 14 captions, -14.0 LUFS, its 6 checks passed.

- Fix names and voseo with `--fix`, or pass a corrected SRT to `edit --captions`.
- Its title and caption style is generic: it does not follow the brand kit, and the cover frame rule still applies. Check frame 0.
- Face following was not tested (no face in the test clip).

### 3d4. Procedural human motion (Ajian Motion, tested here 2027-01-01)

github.com/Ajian-Motion/ajian-motion (MIT: engine, presets and the motion data it generates). Makes walks, runs, turns, waves, stairs and 200 presets as JSON or BVH, for our own characters or stick figures. No video capture, lip sync or face. **Never use its Ajian character or the Full Kit: the character is non-commercial.** The source clone has no character in it.

```bash
git clone https://github.com/Ajian-Motion/ajian-motion && cd ajian-motion      # about 460 MB
python3 -m venv /tmp/aj && /tmp/aj/bin/pip install -q -r requirements.txt
/tmp/aj/bin/python motion.py --list
/tmp/aj/bin/python motion.py --example 06-wave --out /tmp/wave.bvh
/tmp/aj/bin/python motion.py --example run --seconds 4 --speed 3.42 --turn 60 --out /tmp/run.json
/tmp/aj/bin/python motion.py --check /tmp/run.json                              # JSON only
```

Tested on Python 3.13 (upstream names 3.10/3.11): wave, run and stair clips generated in seconds; wave and run passed `--check`, the stairs preset flagged a foot sliding 23 cm at 3.77 s. BVH units are centimetres, 64 nodes. Run `--check` on every clip. Importing into Blender and retargeting onto a character were not tested.

### 3e. Music analysis (Essentia)

Tempo, beats, key and loudness of a track (a Suno song, Raul's own music) to cut and animate on the beat. Tested 2026-11-03 on a 120 BPM demo: Essentia said 118.4 BPM and the key; librosa locked onto double tempo (235). Use Essentia first and sanity-check the tempo against the song.
```python
import sys, essentia.standard as es
a = es.MonoLoader(filename=sys.argv[1], sampleRate=44100)()
bpm, beats, conf, _, _ = es.RhythmExtractor2013(method="multifeature")(a)   # beats = times in seconds
key, scale, strength = es.KeyExtractor()(a)
loud = es.LoudnessEBUR128()(es.StereoMuxer()(a, a))[2]
print(f"BPM {bpm:.1f} (conf {conf:.2f}), {len(beats)} beats | key {key} {scale} ({strength:.2f}) | {loud:.1f} LUFS")
```
Essentia is AGPL: fine for analysing files here; never ship its code inside something distributed.

### 3f. Match a reference master (Matchering)
github.com/sergree/matchering (GPL-3.0; using it as a tool puts no terms on the output). `pip install --break-system-packages matchering` works here. Matches loudness, frequency response, peak amplitude and stereo width of a track to a reference:
```python
import matchering as mg
mg.process(target="mine.wav", reference="ref.wav", results=[mg.pcm24("matched.wav")])
```
The reference is only analysed, never copied into the output. The result lands at the reference's loudness (often -8 to -11 LUFS), so run 3b afterwards to bring it to -14. For music tracks only; voice keeps its own chain (3b). Tested 2026-11-14: a quiet track at -25.6 LUFS came out at -10.5 against a -10.3 reference, same peak.

### 3f2. Sound effects and ambiences (Lumina SFX)
github.com/LuminaBench/lumina-sfx (code MIT; sound library under the Lumina Open Game Audio License 1.0: render, edit, layer and sync in commercial videos, monetized included, no credit required; never redistribute the bank or a collection of its renders as a pack, library, dataset or skill; all 443 source recordings are CC0). 2,882 editable effects that render offline to WAV, with a chooser that turns a phrase into one cue, layering, room and distance, retiming to a shot, and a picture-synced scorer for edits. Strong on weather, nature, foley, transitions and UI; thin on clocks and bells.

1. **Get it.** `git clone --depth 1 https://github.com/LuminaBench/lumina-sfx ~/lumina-sfx && cd ~/lumina-sfx && npm install` (204 MB, Node 22.12+).
2. **Pick and render.** `node scripts/choose.mjs "distant thunder" --clean` returns an id; `node scripts/install-sfx.mjs <id> --engine wav --dest <abs dir>` writes three takes. `scripts/search.mjs "<words>" --json` lists more ids. For a retimed or treated version follow SKILL.md (`remix.mjs` with `--id`, `--fit-seconds`, `--space`). Tested 2026-11-27: thunder, rain loop and a low whoosh rendered in seconds, clean.
3. **Use** for NNHC ambiences (rain, wind, fire, thunder), transitions and foley under narration; mix under the voice and keep the -14 LUFS master.

### 3f2b. Sound effects in words, and ears to check them (Earshot)
github.com/Leonxlnx/earshot (code MIT; everything it renders is ours for any use, commercial too, without credit; its learned sounds come from CC0 and public-domain recordings, credited in its CREDITS files). 922 sound designs rendered by code on CPU (interface, foley, ambience beds, film and motion effects), `earshot build` for missing sounds from recorded parts, a 252-effect film bank and film kits, and a listening side (CLAP, Apache-2.0; AST, BSD-3) that describes a file, scores how well it fits a description and accounts for a soundtrack second by second. Also an MCP server (20 tools) and a Claude Code plugin.

1. **Get it.** `pip install --break-system-packages "earshot @ git+https://github.com/Leonxlnx/earshot"` (not the PyPI `earshot`, another project). `make` needs no model.
2. **Make.** `earshot make "a heavy old book closing" -o book.wav` prints what it picked, length, peak time and LUFS, plus alternatives and words it didn't understand. Name the thing, not the mood ("wind", not "a vast empty hall"). Tested 2026-11-29: book shut, page turn and a 20 s seamless wind loop, clean.
3. **Listen.** The listening commands download CLAP and AST from Hugging Face, blocked here: use them on the laptop. `earshot measure FILE` needs no model and works here (LUFS, true peak, tempo, key).
4. **Order of tools for effects:** Earshot or Lumina SFX first (both offline, commercial, no credit), then real-sfx inside video-director, then Openverse on the laptop, then Stable Audio there.

### 3f3. Versions and timed review (v2)
github.com/agentnativeinc/v2 (MIT): versions a video project (git for code, its own store for media, prompts and timed change notes per version) and `v2 diff` serves a review page with side-by-side compare and timed comments. Its installer host and the Go module proxy are blocked here; it builds with the local Go 1.24 if you do this in the clone: `go mod edit -replace golang.org/x/sys=github.com/golang/sys@v0.33.0 -replace go.yaml.in/yaml/v3=github.com/yaml/go-yaml/v3@v3.0.4`, strip `toolchain` and set `go 1.24` in go.mod, `(cd web && npm ci && npm run build)`, then `GOPROXY=direct GOSUMDB=off GOTOOLCHAIN=local GOFLAGS=-mod=mod go build -o ~/bin/v2 ./cmd/v2`. Tested 2026-11-27: init, save, log and restore worked. Useful here only for multi-session work; Raul can't open its local review page from the cloud. Never `v2 push` unless he asks.

### 3f4. Handwritten titles (Tegaki)
github.com/gkurt/tegaki (MIT; bundled fonts are OFL). Turns text in a real font into handwriting that draws itself stroke by stroke, with plugins (taper, glow, boil, gradients). Accents and ñ work with Latin fonts (Parisienne, Caveat, Italianno, Tangerine...; `--list-fonts`).

- **Quick title:** `npx -y tegaki "No nos hacemos cargo" -f parisienne -m once --size 160 --speed 1.5 --color "#f2d9a8" --plugins "taper glow" -o title.svg`, put it in a page with `<object data=title.svg>`, and film it with the Playwright fake clock one frame at a time (see Anatomy, step 4). Tested 2026-11-27: clean, 6 s at 30 fps.
- **Inside Remotion:** `npm i tegaki`, `<TegakiRenderer font={...} text="..." time={{ mode: 'controlled', value: progress, unit: 'progress' }} />` with `progress` from `useCurrentFrame()`; see `examples/remotion` in the repo. Never let it run on its own clock in a render.
- **Fit:** NNHC titles, quotes, a signature line, chapter names.

### 3f5. Self-drawing technical diagrams (animated-diagrams-skill)
github.com/omkamal/animated-diagrams-skill (Apache-2.0). Diagrams that build themselves on HyperFrames (flowcharts, sequence, architecture, concept illustrations), 12 style presets (`sketch`, `blueprint`, `editorial`, `dark`...), a five-act choreography, six camera moves for big diagrams, and beats fired from an SRT narration with the audio muxed in. Deterministic, MP4 or alpha WebM. Icons come from Iconify sets: check each set's licence (most are MIT, Apache or CC BY; credit CC BY ones). Use it for concept and process diagrams in explainers. Untested here.

### 3f6. Papermorph (documentaries from public-domain pictures, Shorts, paper-puppet films, lessons)
github.com/DozenTwelve/Papermorph (code MIT; MathJax Apache-2.0; everything under `site/` keeps its own licence: their books are examples, never ours to reuse). Plans a book as chapters, script and storyboard; voices the narration (Kokoro local, or Edge TTS online) with a time for every word; animates public-domain engravings, paintings, maps and charts to those times with captions, effects and music; watches its own output (contact sheets, overlap and blank checks); and renders any chapter to a 1080p or upright MP4 plus `.srt`, frame by frame from the page clock, at -16 LUFS. Also makes paper-puppet picture books, explorable maps and scroll stories. Every picture carries a source tag ("AI illustration" when generated).

1. **Get it.** `git clone --depth 1 https://github.com/DozenTwelve/Papermorph ~/papermorph` (1.6 GB with the example books; delete `site/<book>` folders you don't need). Needs uv, ffmpeg and Playwright Chromium; the pre-installed one works.
2. **Export.** Serve the book (`cd site && python3 -m http.server 8765 &`), then from `.claude/skills/papermorph`: `uv run scripts/export.py ch01 --url http://localhost:8765/<book>/ --out <dir> --jobs 2` (`--to <beat>` for a first part, `--captions` to burn them in, `--stems` for separate voice, effects and music). Tested 2026-11-28: a 1.6 min upright Short from its Madness example rendered in about 7 minutes here, clean, with SRT.
3. **Make our own.** Run its SKILL.md (`/papermorph` flow) with our NNHC rules on top: Spanish narration with Kokoro (no Edge TTS, no paid steps without a costed yes from Raul: ElevenLabs acted voices and OpenAI painting are optional), pictures only from public domain or free licences via its `commons.py`, credited, each tagged as it does. This is the natural route for a documentary on a person or a period (for example the Conny Méndez idea), with cinematic-video-skill's research rules for facts.
4. **Watch the licence of every picture**, not the repo's: CC BY-SA pictures stay CC BY-SA after toning, so credit them in the description.

### 3f7. 3D worlds with taste (world-taste)
github.com/StarKnightt/world-taste (MIT; Markdown plus two small scripts, no keys). A process for three.js worlds that read as a real place at a real time of day: declare the world and its one hero shot, pick one of 20 art directions (sun angle and colour, sky, fog, exposure and palette as numbers, from photographic to handmade), gather reference photos per camera, then build one system at a time (terrain, sky and light, water, grass, trees, props, characters, audio) and after each one screenshot fixed cameras, measure and compare to the references. Includes a slop list (flat light, one green, plastic water, a camera floating in the sky) and a 0.25x slow-motion test for anything that moves.

1. **Get it.** `git clone --depth 1 https://github.com/StarKnightt/world-taste ~/world-taste`; read `skills/world-taste/SKILL.md`, then only the references the job needs (`art-directions.md`, `systems.md`, `motion.md`, `check.md`).
2. **Check.** `NODE_PATH=$(npm root -g) node ~/world-taste/skills/world-taste/scripts/world-check.mjs --url http://localhost:<port>/<page> --out <dir> --wait 5000` writes a contact sheet and a report with must-fix flags. Add its `window.__worldTaste` hook for fixed cameras. Tested 2026-11-29 on our Babel labyrinth page: runs here on SwiftShader (ignore its FPS).
3. **Use** for every Three.js or webgl-film world (cities, libraries, landscapes, rides) before capture. Reference photos stay in `refs/` for comparison only, never in the video.

### 3f8. Pop-up papercraft worlds (papercraft)
github.com/xikhar/papercraft (MIT). A skill and three.js kit for games, scenes, pages, animations and videos in one handcrafted pop-up papercraft style: printed cardstock pieces with thin cut edges that fold up on hinges from a printed ground, layered prints, soft shadows tinted by the world, a tilt-shift macro lens, calm hinge motion and paper sounds. Every frame size (16:9, 9:16, 4:5, 4K) from the same world.

1. **Get it.** `git clone --depth 1 https://github.com/xikhar/papercraft ~/papercraft`; read `skills/papercraft/SKILL.md` and only the references the job needs. Its gallery and the countryside example are a quality bar and plumbing: design our own subject, never reuse its worlds.
2. **Cloud setup.** The template loads three.js 0.187 from jsDelivr (blocked): `npm i three@0.187.0`, copy `three.module.js` and `three.core.js` into the project, map `"three": "./three.module.js"` and `"papercraft/": "./pk/"` (a copy of `assets/lib`, `assets/examples`, `lights.json`). Its `capture.py` launches Chrome with GPU flags and the build never finishes here; capture with our own Playwright loop on SwiftShader instead: open `index.html?res=0.75`, wait for `window.__papercraft.ready`, `restart()`, then `step(1/24)` and screenshot the canvas per frame. Tested 2026-11-30: build in 12 s, a 6 s 720p clip in about 4 minutes, clean. On the laptop its own `capture.py` (GPU, WebCodecs, `--audio`) is the way.
3. **Fit.** A gentle, storybook register: myths and parables as paper dioramas, a city or a temple folding up from a page, intros and Shorts. For NNHC, set the palette from the brand kit (ink, ivory, paper grey, a little yellow) instead of its warm defaults.
4. **With real illustrations: papercraft-scrollytelling** (github.com/Raymondbuilt/papercraft-scrollytelling, code MIT). Turns transparent PNG cutouts into thick cardstock pieces (face, pale cut rim, kraft core, back, shadow) and adds pop-up mechanisms (a spring hinge wave, gate folds, a sky wheel, a pull-tab rail, a hopping walker), tilt-shift, a scroll or auto-play camera through acts, and paper foley. Its `scripts/process_cutouts.py` keys out a `#FF00FF` background and slices sprite sheets. Its example is fan art of a licensed film: never show or reuse it. Our cutouts come from public-domain engravings and paintings (cut out by hand or with openvector), our own drawings, or images Raul generates and approves; its asset guide is written for Nano Banana (paid: ask first). **Capture:** it uses `Math.random` and real-time springs, so seed `Math.random` in `page.addInitScript`, install the Playwright fake clock, press `h` (hide HUD) and `Space` (auto-play), then advance the clock one frame at a time; three.js 0.160 from unpkg must be swapped for a local copy. Tested 2026-12-01: runs here on SwiftShader, slow (several seconds per frame); full renders on the laptop.

### 3f9. A still photo with a camera move in depth (foto-3d)
For when there is no footage, only an image (a public-domain painting, an archive photo, a free-licence photo, our own render): estimate its depth, displace it on a mesh and move a camera through it, so it reads as 2.5D instead of a flat Ken Burns. The kit lives in the repo raul-creates/video-skills under `tools/foto-3d/` (`depth.py`, `par.html`, `rec.cjs`, README).

1. **Depth.** The model is Depth Anything V2 Small (Apache-2.0; only Small is free, Base and Large are CC-BY-NC), shipped inside the npm package img-auto-parallax (antfu, MIT): `npm i img-auto-parallax three@0.170.0`, `pip install --break-system-packages onnxruntime`, then `python depth.py photo.jpg node_modules/img-auto-parallax/models/depth-anything-v2-small-q4f16.onnx photo.depth.png`. Runs on CPU here in seconds.
2. **Move.** Serve the folder and `node rec.cjs "img=photo.jpg&depth=photo.depth.png&dur=8&amt=0.55" frames 8 30` (default 1080x1920; `w`, `h` for 16:9; `amt` sets the relief). A slow push-in with a small lateral drift; keep `amt` low (0.3 to 0.6) or edges stretch. Tested 2026-12-01: 8 s at 1080x1920 in about 2 minutes, clean.
3. **Watch for** stretched edges at strong depth jumps (a figure against sky): lower `amt` or shorten the move. Credit the photo as its licence requires.
4. **The img-auto-parallax web component itself** (WebGPU, pointer or gyro driven) is for pages and artifacts, not for capture: in headless SwiftShader its canvas reads back black and its default model is fetched from Hugging Face. On a page, pass `src-depth` with a precomputed map.

### 3f10. Raster to vector (openvector)
github.com/Microck/openvector (AGPL-3.0: running it to convert our own images is fine and the SVGs are ours; never host it for others or ship a modified copy without its source). One Rust engine as CLI and Node library: PNG, JPEG, BMP, GIF or TIFF to layered vector shapes (SVG, PDF, EPS, AI, DXF, EMF), with palettes, background removal and batch mode. Tracing runs locally.

1. **Get it.** `npm install openvector` (ships the native binary), then `npx openvector vectorize in.png -o out.svg -f`. Add `--shrink-source` above 1.6 megapixels; `--flatten` only for non-PNG bitmap output.
2. **Speed here.** A 1280x720 thumbnail with text took about 95 s; a 1600x2400 photo with `--shrink-source` about 5 s. Tested 2026-12-01: text and logos come out clean; photos become a posterized, illustrated look.
3. **Use it to make pictures animatable:** a public-domain engraving, map or drawing, our logo, or a free-licence photo turned into separate shapes that then draw on, morph or move by layer in Remotion, HyperFrames, crt-vector-video or a papercraft piece. A photo posterized this way is also a look of its own for a segment. Credit the source image as its licence requires.

### 3f11. One object from a reference image, as code-only Three.js (img2threejs)
github.com/img2threejs/img2threejs (Apache-2.0; skill plus Python stdlib scripts; Node 18+, Python 3.10+). From one reference image it rebuilds the object as a `THREE.Group` factory in TypeScript made of primitives, procedural shaders and generated geometry, with pivots and named parts ready to animate. Staged passes (blockout, structure, form, material, surface, light), each rendered and reviewed by the agent against the reference, with gates that stop a shallow spec before code.

1. **Get it.** `npx --yes img2threejs@latest install`, then `doctor`. Skip the plugin harness and its paid sponsor services unless Raul approves a cost.
2. **Cost.** Many rendered review passes per object: plan it for one hero object, not a whole scene. Untested here yet.
3. **References allowed:** a public-domain object (an astrolabe in a museum photo, a period lamp, an old book), our own photo or render. **Never** a licensed character, a branded product or game asset, or a real person: its showcase rebuilds film and game characters and weapon skins, and it has an opt-in likeness path; we use neither.
4. **Fit:** a hero object for a Three.js, webgl-film or papercraft scene, or to animate in Remotion (parts open, rotate, glow). For a mechanism that comes apart, Anatomy or anatomy-reveal are cheaper.

### 3f12. A free After Effects for agents (EffectCraft)
github.com/storytold/effectcraft (MIT or Apache-2.0). A native compositor: compositions, layers, keyframes, 308 effects, layer styles, expressions, 3D cameras and lights, text with real shaping, a render queue, Lottie export, roto (optional MobileSAM). Agents drive it headless through `effectcraft-cli` (commands, property tree, keyframes, render-frame, render) or its MCP server (`effectcraft-cli mcp`).

1. **Get it here.** `curl -sSL -o ec.deb https://github.com/storytold/effectcraft/releases/download/v0.26.0/effectcraft-0.26.0-linux-x86_64.deb && dpkg-deb -x ec.deb ec` (check the latest version in its Releases), then `ec/usr/bin/effectcraft-cli`.
2. **Render.** `effectcraft-cli render --comp Main --out out.mp4 project.ecproj` (`--quality draft`, `--resolution half` for previews; `render-frame --time S --out f.png` for stills). Tested 2026-12-01: its 10 s demo rendered headless in 6 s on CPU, clean.
3. **Use** for classic motion design done layer by layer (titles, lower thirds, glows, masks, 3D layers, roto over footage) when a Remotion or HyperFrames page would be awkward, and to export Lottie. Build by `run --commands` JSON steps so a project is reproducible; check with `render-frame` before the full render. Young project: read `docs/agents.md` first.

### 3f13. 792 Remotion components (remocn)
github.com/Remocn/remocn (MIT, components MIT). A Claude Code plugin, skill and MCP server with a storyboard-first flow (`/remocn:video`: brief, storyboard, install, compose, visual check) and 792 Remotion components (text reveals, charts, counters, transitions, ASCII, flares, UI scenes). Its registry and MCP live at remocn.dev, unreachable here: copy components straight from the repo's `registry/remocn/<name>/` into our Remotion project instead. Use it to speed up narrated-explainer and Remotion pieces; pick components that fit the NNHC brief and restyle them to the brand kit. Untested here.

### 3f14. Exact hard-surface props in a pipe language (Sculta, formerly Forma)
github.com/wrong-nebula/sculta (renamed from Forma by 2026-12-13; the old URL redirects; GPL-3.0-or-later since v0.4.2 on 2026-12-03, MIT before; using it to make models and renders is unaffected, but never copy its code into our repos; pure Rust plus WASM; npm `forma-3d`). A few lines of `Forma-Pipe` (`box | bevel | shell | cut`, `revolve`, `loft`, `thread`, `pipe`, `torus`, `text3d`, `radial`, semantic edge selectors) give a watertight mesh in milliseconds, with a measured report (volume, bounding box, manifold check), a 4-view preview PNG and a dimensioned SVG blueprint. Exports GLB with PBR material, STL, 3MF, OBJ and faceted STEP.

1. **Get it.** `git clone --depth 1 https://github.com/wrong-nebula/sculta ~/sculta` and run `node ~/sculta/bin/sculta.mjs eval --strict --out part.glb --render part.png part.sculta` (no build, no network); npm `sculta-3d` (0.4.6 on 2026-12-13) is current again. `node ~/sculta/bin/sculta.mjs spec` prints the language; read the repo's `SKILL.md` before the first part. The language is now `Sculta-Pipe` (same operators as Forma-Pipe). `blender-forge` holds the full modelling loop (`--critique`, `lint`, `units("mm")`, analytic STEP).
2. **Rules that matter.** Always `--strict` (it rolls back any non-manifold result); cutters taller than what they cut; overlap joined parts by about 0.02; `bevel(vertical, ...)` before `shell`; place a `radial(n, r=...)` pattern from a primitive at the origin, or the radius is applied twice.
3. **To video.** Load the GLB in a Three.js page (`GLTFLoader`, a `RoomEnvironment` for reflections, a warm spot light with shadows, a dark floor) with a `renderAt(t)` and the usual frame-exact capture. Tested 2026-12-02: a brass astrolabe (plate, limb, 36 ticks, rete, pointer, ring) took 0.24 s to model and 0.17 s per 720p frame to film on SwiftShader.
4. **Fit.** Precise man-made objects for explainers: instruments, mechanisms, coins and seals, vessels, architecture pieces, lettered plaques; and parts for the 3D printer. Curves come out faceted, so raise `segs` (64-128) on anything round that fills the frame. Its own PNG is a technical preview, not a shot. Not for characters or organic forms.

### 3f15. Themed reels from a storyboard (ContentSkills)
github.com/blotato/contentskills (MIT code; fonts, models and vendored libraries keep their own licences, listed in `THIRD_PARTY_NOTICES.md`). A local pipeline plus 13 skills: a `storyboard.json` of shots, each drawn by a themed piece (`text/*`, `overlays/*`, `d3/*`, `three/*`, effects, captions, transitions), rendered frame-exact in headless Chrome, mixed with its own synthesized SFX, then checked by `npm run qa` (safe zones, captions off the face, text size). Also a storyboard page for approval and a review page where Raul pauses the video and leaves notes per moment; the agent reads them with `npm run review <name>` and remakes only that section. 15 themes; `historical` fits NNHC best (title cards, date stamps, film frame, maps, timelines, family trees, era bands, then-and-now, globe, pocket watch, open book, monument, dust light).

**Never use** (likeness, trade dress, paid or someone's mascot): the `gta6` theme and effects, the look-alike app kits in `library/ui/` (Claude, ChatGPT, Instagram, reel kit) and every effect built on them (`composer`, `chat`, `terminal`, `agent-rain`, `stamp`, `comment-dm`, `feed-scroll`...), the `mushroom` presenter, the gallery and example videos (they show the author), `skills/generate` (kie.ai, paid) and `skills/post-scheduler` (Blotato, paid).

1. **Install (cloud, tested 2026-12-03).** `git clone --depth 1 https://github.com/blotato/contentskills` then `npm run setup:lite`. It stops on a `config.json` from Hugging Face (blocked); the rest installs. Point it at the preinstalled browser through a wrapper, because it runs as root: a two-line script that runs `/opt/pw-browsers/chromium_headless_shell-*/chrome-headless-shell-linux64/chrome-headless-shell --no-sandbox "$@"`, set as `CHROME_PATH`.
2. **Voice.** Its Kokoro model is the v1.1-zh one (English and Chinese only) and its Whisper default is `small.en`. For Spanish, narrate with our Kokoro (3d) and feed one take with `npm run voice <name> -- --from <recording>` (needs the full setup's transcriber, so the laptop), or time shots by `duration` and lay the voice in at the mix. On the laptop, use `--model small` (multilingual) for transcription.
3. **Make.** Write `projects/<name>/storyboard.json` (theme, `format` 1080x1920 or 1920x1080, `captions` from the theme's list, shots with `duration` and `candidates`), `npm run check`, `npm run approve` once Raul says yes, `npm run make`. A make with no audio at all fails in `pipeline/sounds.py` ("has no audio to mix the sound effects under"): give it a voice or a music bed, or patch that line to add `anullsrc`. Pieces have English placeholder text ("THE TURNING POINT", "Chapter"): set every prop in Spanish.
4. **Speed.** 345 frames of 1080x1920 drew in 39 s on SwiftShader (about 0.11 s per frame), with frame caching between makes.
5. **Read before the first video:** `docs/REFERENCE.md` (storyboard format, sections, review page) and the theme's `catalog.json` files for each piece's props.

### 3f16. Score a finished cut (ReelCue)
github.com/bmz404/ReelCue (MIT code; its example films and the sample libraries keep their own terms). A skill plus small Python tools (numpy, scipy, librosa, soundfile, soxr; FFmpeg) that write an original score for an edit: `video_analyzer.py` finds cuts and motion events, a `plan.md` and cue sheet set what changes at each moment, a `score.py` written per edit places notes, loops and one-shots at sample-exact times, and `cue.py finish` mixes music, effects and kept dialogue (ducked), masters to about -14 LUFS and -1 dBTP and muxes `full.mp4` and `music.mp4` without touching the picture.

1. **Install.** `git clone --depth 1 https://github.com/bmz404/ReelCue`, `pip install --break-system-packages -r requirements.txt`. Read its `SKILL.md`, `references/tools.md` and `references/production.md` before the first score.
2. **Samples.** CC0 libraries on GitHub work here: VSCO 2 CE (orchestra: cello and viola sections, harp, timpani, piano, brass), VCSL (percussion), Osiris Piano, the Karoryfer bass, cello and guitar. Clone them with `git clone --filter=blob:none --no-checkout --depth 1` and a sparse checkout of only the files the score needs. Its SampleRadar packs come from musicradar.com (royalty-free inside productions, not redistributable): check the terms of each pack and whether the host is reachable before planning on them. Freesound only for CC0, checked per sound.
3. **Pitch guard.** `arrange.shift_to_note` refuses shifts over 4 semitones or notes outside the scale. Measured 2026-12-05: VSCO 2 CE Cello Section files sound an octave above their names (`susvib_D2` is D3), so pass the octave offset or pick samples by measured pitch (`librosa.pyin`); fetch samples every few semitones so no note needs a big shift.
4. **Make.** Write `stems/music.wav` and `stems/fx.wav` (48 kHz stereo float, exact frame count of the video), `stems/mix.json` with the speech intervals, then `python cue.py finish target.mp4 stems preview1`. It refuses to drop the target's own audio unless `"discard_target_audio": true` is set, and only set it when Raul says the old sound can go.
5. **Tested 2026-12-05** on the 11.5 s ContentSkills test: cello section chords per section, a timpani roll into the first cut and hits on both cuts, a harp motif on the three timeline dates; peaks landed on the cuts, -14.4 LUFS and -1.35 dBTP before encode. The mix still needs Raul's ears: say "pending listening review" until he hears it.
6. **Reference rule.** Its "score my video in the style of this reference" takes only Raul's own tracks or a mood or genre in words, never another creator's music to imitate. Never sample the reference. Keep `plan.md`, `score.py` and the sample list with the project for revisions, and put the credits it records in the video description when a pack asks for it.

### 3f17. Fit a song's stems to the cut (music-fit)
Code and README in this repo, raul-creates/video-skills `tools/music-fit/`: clone the repo and follow that README (same steps as `video-studio` 4w). In the cloud:
- Raul attaches the stems (Flow Music gives 4 m4a stems: vocals, drums, bass, other); downloads from Flow Music or Suno don't work from here.
- `pip install -r tools/music-fit/requirements.txt`. Check `ffmpeg -filters | grep rubberband` first: without rubberband, use only `"fit": "cut"` segments (no stretching) and plan the cuts on whole beats.
- `finish.py` runs with its own engine (`--engine own`) when ReelCue isn't cloned; that is fine. Our Remotion projects' `public/timeline.json` gives exact cuts and speech lines.
- Same rules as on the laptop: music 20 dB under the voice while it speaks (about 11-13 dB in the gaps), -14 LUFS, true peak at or below -1 dBTP measured on the final MP4 (`--ceiling -2.0`), and it stays a preview until Raul listens.
ReelCue (original scores): its SampleRadar and Freesound downloads are usually blocked in the cloud; with the CC0 libraries cloned from GitHub it does run here (3f16).

### 3f18. Analogue looks on any footage (VHS Productions)
github.com/dmitrykurash/vhs-productions (MIT; its sample footage is AI-generated and only for trying looks, never for our videos; the Remotion it uses is free for an individual). 69 filters, each a model of the machine it imitates: A signal and tape faults (bandwidth smear A01, colour lag A02, VHS tape A13, static, roll, degauss), B footage treatments (halftone, thermal, scan processor, colourizer), C lens and print (bloom C05, grain and dust C07/C08, light leak, aberration), D transitions (tape cut, static cut, roll, whip), E tubes and screens (slot mask, aperture grille, portable set E03, monochrome monitor E05), F one-offs. Catalogue with every setting and range: `docs/filters.md`. A whole stack is one address: `#A01+A02+A13+C05?A13.tape=0.6&A13.track=0.25&C05.radius=30`.

1. **Run.** `git clone --depth 1 https://github.com/dmitrykurash/vhs-productions`, `npm install`, `npm start` (Node 22+). The first start transcodes its sample clips, about 10 minutes on the cloud's CPUs; then it serves `http://127.0.0.1:5174`. Start it with `setsid nohup npm start > vhs.log 2>&1 &` so it survives between commands. Read its `AGENTS.md` first.
2. **Look first.** Open `http://127.0.0.1:5174/#<stack>` in Playwright with `/usr/bin/google-chrome` and the SwiftShader flags, wait a few seconds, screenshot: about 0.85 s per preview frame here. Offer Raul two or three stacks as addresses; he can paste them after vhs.productions to try them himself.
3. **Export (tested 2026-12-07).** Upload with `page.setInputFiles('input[type=file]', clip)`, press EXPORT, then RENDER, wait until `section.export` has `data-export="done"`, and read the file from `a[data-export-download]` with a `fetch` of its blob URL inside the page (base64 back to Node); the download event never fired. A 4 s vertical clip (720x1280, with sound) rendered in 99 s with A01+A02+A13+C05. Output is 30 fps, at most 1920 px on the long side and 120 s per file; export needs Chrome (WebCodecs), not Playwright's own Chromium.
4. **Use.** Archive and flashback moments, a period feel for a historical segment, transitions between chapters, a screen-in-the-room look. Apply it to our own or licensed footage; keep text and captions outside the stack or check they stay legible. For frame-exact use inside a Remotion film, `AGENTS.md` describes the engine route (`buildStack`, `pagePlan`, `engine.render`), not tested here.

### 3f18b. Colab through Google's official MCP (preferred, tested 2026-12-13)

Google hosts an MCP server for Colab at `https://colaboratory.googleapis.com/mcp` (11 tools: `get_subscription`, `list_runtime_specs`, `list_runtimes`, `create_runtime`, `get_runtime`, `delete_runtime`, `create_session`, `list_sessions`, `delete_session`, `execute_code`). It beats the CLI below: a T4 was ready in 4 s, code runs without dropped connections, and files move over plain HTTP in under a second. The account (Somos Ryzen) is on Colab Pro; eligible on 2026-12-13: T4, L4, A100 (standard and high-RAM), G4 and TPU v5e/v6e; not H100. L4 answered "Precondition check failed" (no capacity) while T4 worked: fall back to another eligible spec.

- **Auth from here:** reuse the Colab CLI's OAuth token (its scopes include `colaboratory` and `cloud-platform`), refresh it with google-auth, and send `Authorization: Bearer ...` plus **`x-goog-user-project: colab-video-100168`** (Raul's Google Cloud project with the Colaboratory API on; without that header every call fails with "requires a quota project"). Never print or store the access token. Calls are JSON-RPC `tools/call`; replies may come as `text/event-stream`, so read the `data:` lines.
- **Create:** `create_runtime` with `{"requestId": <new uuid4>, "runtime": {"runtimeSpec": {"variant": "VARIANT_GPU", "accelerator": "T4", "shape": "SHAPE_STANDARD"}}}` (the spec fields sit directly in `runtimeSpec`, no `key`). Check `list_runtimes` first and reuse one if it exists.
- **Run:** `execute_code` with `runtime`, `code` and always an `executionId` (uuid). It cuts at 600 s but the code keeps running: repeat the identical call to reattach. Without `session` each call gets a fresh kernel; pass the returned `session` to keep variables.
- **Files:** the runtime's `connectionInfo` gives a `url` and a one-hour `token`. Upload: `PUT {url}/api/contents/content/NAME` with header `X-Colab-Runtime-Proxy-Token` and JSON `{"type":"file","format":"base64","content":...}` (lands in `/content/NAME`). Download: `GET {url}/files/content/NAME`. Refresh the token with `get_runtime` when it nears expiry.
- **Tested:** `nvidia-smi` (Tesla T4, 15 GB), a 3 s clip uploaded, flipped and encoded with `h264_nvenc` on the GPU, downloaded back, then `delete_runtime`. The whole test took under a minute.
- **Spend:** say the expected time and units first; delete the runtime when the job ends (or ask Raul if he wants it kept for a next step).
- Blender on Colab: Cycles with CUDA and the OpenImageDenoise denoiser (OptiX denoise fails there).
- **Measured 2026-12-13 (ABRAZO outro):** a three.js scene with physical materials, bloom, grade and 900 dust motes rendered 270 frames of 1080p on a T4 in 23 s (0.087 s a frame, JPEG through `toDataURL`, page served by a local `http.server` because ES modules don't load from `file://`). The 270 JPEGs came back as one tar in 38 s. Run long jobs with `subprocess.Popen(..., start_new_session=True)` and poll a log with short `execute_code` calls. The whole session (3D render plus the Scarlet build and test) used well under one compute unit; balance afterwards 206.4.
- **Scarlet's headless engine runs here** (tested 2026-12-13 on the same T4 runtime, Node 22.23 preinstalled): `git clone --depth 1` the repo, `corepack enable && corepack prepare pnpm@12.16.1 --activate`, `pnpm install --frozen-lockfile`, `pnpm --filter '@scarlet/server...' build` (Go downloads fine on Colab), then `node apps/server/scripts/smoke-headless.mjs` passed (import, transcription fixture, edit, export). On a real 12.5 s file: `serve --headless`, then `cli create`, `import`, `tool media_wait`, `tool timeline_propose` (returns a readable diff), `tool edit_manage approve_change`, `export`: a 12 s 1080p H.264 + AAC export took 12 s. Install `jq` first (`apt-get install -y jq`). Its tool list includes `dialogue_scan`, `dialogue_apply_cuts`, `transcript_search`, `music_beats`, `faces`, `lip_sync` and contact sheets, so a whole podcast edit can run on Colab from a script; the transcription model itself is still untested here.

### 3f19. Colab GPU from this session (Colab CLI)

Raul's Somos Ryzen account has premium Colab through AI Plus (about 75 compute units on 2026-12-08). The official CLI (google-colab-cli, Apache-2.0) runs here once Raul has allowed its hosts (colab.research.google.com, colab.pa.googleapis.com, colaboratory.googleapis.com, oauth2.googleapis.com, accounts.google.com, www.googleapis.com, *.colab.dev, *.googleusercontent.com). Each GPU session spends his units: say the expected time and units first, and always `colab stop` at the end.

- **Setup:** `pip install --break-system-packages google-colab-cli keyrings.alt`; `export PYTHON_KEYRING_BACKEND=keyrings.alt.file.PlaintextKeyring` before every command, and give every command `< /dev/null`. Sign-in is a copy-paste OAuth code from Raul.
- **Commands:** `colab new --gpu L4 -s NAME`, `colab upload -s NAME local /content/remote` (always an absolute `/content/...` path; a relative one lands in `/`), `colab exec -s NAME --timeout N` with Python on stdin and `!shell` lines, `colab download`, `colab stop -s NAME`, `colab usage`.
- **Long jobs:** start them with `!cd /content && nohup ... > log 2>&1 &` and poll the log in short execs. A long exec drops the connection, and the job dies with it.
- **Measured:** SDXL inpainting 1344x768, 30 steps: about 13 s per image on an L4 (2026-12-07).

**Heavy three.js and webgl-film capture on the Colab GPU (tested 2026-12-08).** Colab has the NVIDIA driver in `/usr/lib64-nvidia` but no EGL or Vulkan vendor files, so Chrome falls back to software until you add them:

```bash
mkdir -p /usr/share/glvnd/egl_vendor.d /usr/share/vulkan/icd.d
echo '{"file_format_version":"1.0.0","ICD":{"library_path":"libEGL_nvidia.so.0"}}' > /usr/share/glvnd/egl_vendor.d/10_nvidia.json
echo '{"file_format_version":"1.0.0","ICD":{"library_path":"libGLX_nvidia.so.0","api_version":"1.3"}}' > /usr/share/vulkan/icd.d/nvidia_icd.json
export LD_LIBRARY_PATH=/usr/lib64-nvidia:$LD_LIBRARY_PATH
pip -q install playwright && python -m playwright install --with-deps chromium
```

Then launch Playwright's Chromium with `--no-sandbox --ignore-gpu-blocklist --use-gl=angle --use-angle=gl-egl` (or `--use-angle=vulkan`; same speed), and check the WebGL renderer string says NVIDIA L4. On the *Last Autumn on Earth* trailer at 1920x822: 2.35 s per frame here on SwiftShader, 0.53 s per frame on the L4 with PNG screenshots, and 0.10 s per frame with JPEG q92 screenshots, so about 23 times faster than this sandbox. 30 s of 30 fps video is about 1.5 minutes. The whole test (setup, boot and 3 runs) spent 0.37 compute units. **Full render, 2026-12-08:** the whole 64 s trailer at 30 fps took 3.2 minutes of capture plus the ffmpeg encode on the L4, and came out clean only after two fixes that SwiftShader never showed. (1) Lock the page's adaptive resolution in capture mode (here `?scale=1`): wall time between captured frames is long, so the page thinks it is slow, shrinks its internal size mid-render and leaves black blocks. (2) The NVIDIA GPU produced NaNs that the blur and bloom passes spread into big black blotches, on both the GL and the Vulkan backends; a guard at the end of every fullscreen pass (`if (any(isnan(o)) || any(isinf(o))) o = vec4(0,0,0,1);`) and in the scene materials fixed it. Per frame, `__seek(t - dt); __step(0); __step(dt)` then a JPEG screenshot of the frame element was reliable. Check a contact sheet for black regions before calling it done. Colab can refuse an L4 with HTTP 503 when there is no capacity; retry a few minutes later or use a T4. The first `colab exec` on a fresh session sometimes drops: start jobs with `subprocess.Popen(..., start_new_session=True)` from Python, not with `!nohup`. Upload the page, three.js and the capture script as one tar; download the frames (or an MP4 encoded there with ffmpeg).

### 3f20. Keeping the outside repos current

Check every repo the skills cite now and then (last full check 2026-12-13: 104 repos). The GitHub API refuses repos not attached to the session, so use git itself: `git clone --depth 1 --filter=blob:none --no-checkout` per repo, then `git log -1 --format=%cs` and check out only the LICENSE file; a clone that asks for a username means the repo was removed or made private. Compare each licence with what the skills say and update the skill text, the shared repo and the Mapa when it changed. Findings on 2026-12-13: Forma moved to GPL-3.0; simcraft gained MIT; effectcraft is MIT or Apache-2.0 at our choice; Kubai Icons' skill is source-available (icons MIT); CLIdeo's repo is gone; OpenFilm's repo is private but its npm package is alive.

### 3f21. C++ 3D Styles (MIT): 630 looks with their code, rendered on the CPU

github.com/petergpt/cpp-3d-styles (Peter Gostev; MIT covers the code, viewer, skill, recipes, examples, and his original films, frames and soundtracks, so reuse is allowed with credit: "Peter Gostev, C++ 3D Styles, MIT" in the description, plus the licence notice when we pass on his code. Apple's WWDC footage used in his Parkour study is excluded). Live catalogue with a copy-recipe button: cpp-3d-styles.petergostev.chatgpt.site. Each of the 630 styles is a six-second film, a short recipe and the C++20 that drew it; also 15 longer films (the 13-film anthology *Night Shift*, including "Bread" and "Fetch", and *Twelve Steps from the Sea*), downloadable from the repo's Releases.

- **Skill:** `skills/code-to-video-cpp` (or the 33 MB zip in Releases). From the repo root: `python3 styles.py find "<material, light or movement>"` (up to three matches; `--simple` for restraint), `show N` (one recipe), `code N` (entry points and what to keep), `extract N ./study` (an editable build), `sample N ./ref.mp4`. Its `references/filmmaking.md` sets the order: prove the hardest beat in motion first, keep approved work intact, verify the final encode, then an independent picture and sound review.
- **Render:** `cd study && bash run.sh --preview 76` renders one frame (`src/<id>/scratch/c-076.png`); `bash run.sh` renders the whole clip to `clips/<id>.mp4`. Needs Bash, a C++20 compiler (clang++ or g++) and FFmpeg with libx264. No GPU.
- **Tested here 2026-12-15:** style #503 "wet streets at night" (a tram passing through rain, neon reflections rippling on the road): compile plus one preview frame in 12 s; the full 6 s clip, 144 frames at 1024x576, in 1 min 51 s on this sandbox's 2 cores (0.77 s a frame). Looks like a finished film. For longer pieces, run it on a Colab CPU high-RAM runtime (more cores) through 3f18b.
- **Longer films (rechecked 2026-12-21):** `films/` now holds 16 longer pieces with their C++ picture, shot lists and scores: Night Shift (13 shorts, 23 min 44 s), Twelve Steps from the Sea (20 shots and a score) and others. Study them for how a multi-shot film is structured, cut and scored in this engine. Two of them rebuild other companies' launch films (Parkour from Apple WWDC24, and Sora in C++, nine scenes from OpenAI's Sora launch): technique only, never their scenes or framing.
- **How we use it:** pick a look with `find` (or let CinemaOS name one), adapt the technique to our own subject and story, never re-cut his films as ours. Fits Archivo Gerardo and ABRAZO: a lamp-lit room for a reflection, rain at night, bread and hands for a story about work, painted worlds. On the laptop, run it in WSL or Git Bash with clang++.

### 3f22. Open video models on Colab (checked 2026-12-16)

Free to run, never free of compute: on Raul's Colab (3f18b) these are the open text-to-video and image-to-video models worth knowing. Check the **weights** licence, not just the code licence, every time; they often differ.

| Model | Code / weights licence | Note |
|---|---|---|
| Wan 2.2 (Wan-Video/Wan2.2) | Apache-2.0 / Apache-2.0 | Our default. TI2V-5B on an L4 took about 21 min per 5 s at 720p (2026-12-05); 14B models need an A100. |
| LTX-2.5 / 2.3 (Lightricks/LTX-2) | Apache-2.0 / LTX-2.x Community License | Free for anyone under USD 10 M annual revenue (Raul is). Fast; recommended for drafts. Gemma 3 text encoder under Google's terms. |
| HunyuanVideo 1.5 (Tencent-Hunyuan) | Tencent Hunyuan Community License | Free under 100 M monthly users, **but not valid in the EU, the UK or South Korea**: fine in Argentina; anyone working from those regions must not use it. |
| FramePack (lllyasviel) | Apache-2.0 / HunyuanVideo weights | Long image-to-video with little VRAM (6 GB minimum); same territory rule. |
| Open-Sora 2.0 (hpcaitech) | Apache-2.0 / Apache-2.0 | Needs big GPUs. |
| Open-Sora-Plan, Helios (PKU-YuanGroup) | MIT; Apache-2.0 | Research-grade. |
| CogVideoX (zai-org/CogVideo) | Apache-2.0 / 2B Apache-2.0, 5B its own licence | Prefer 2B unless the 5B licence is read first. |
| AnimateDiff (guoyww) | Apache-2.0 | Old SD 1.5 base (OpenRAIL-M); stylised loops only. |
| Stable Video Diffusion (Stability-AI/generative-models) | MIT code / Stability Community License | Free under USD 1 M revenue; SV3D and SV4D are research-only. |
| Wan2GP (deepbeepmeep) | WanGP Community License 2.0 | Low-VRAM app (some models from 4 GB). Free to use, outputs ours to sell, credit WanGP only if an output is sold directly; never resell or host it. Laptop route, see `video-studio`. |
| ComfyUI-WanVideoWrapper (kijai) | Apache-2.0 | ComfyUI nodes for the Wan family; laptop or Colab ComfyUI. |

For a shot that needs no real-looking people, prefer our code routes (C++ 3D Styles, `webgl-film`, Shader Skills): they cost seconds or minutes and are fully ours. Generated clips of people: never a real person's likeness; YouTube's synthetic-content disclosure applies.

### 3f23. Cartoon animation tools (checked 2026-12-19)

From a 16-repo anime pipeline list. Already covered: AnimateDiff, Anime.js, Motion, Lottie, Real-ESRGAN, RIFE.

- **Rhubarb Lip Sync** (MIT): mouth shapes from a voice track, phonetic mode for Spanish; used in `ink-cel-cartoon`, and for any drawn character that talks.
- **ToonCrafter** (Doubiiu, Apache-2.0 code and weights; research-grade, results vary): generates the in-between frames from two cartoon keyframes. Needs about 10 to 12 GB with the fp16 checkpoint, so Colab L4 or A100 only, never the laptop. Worth one try when hand-drawn keys exist; our code-drawn cartoons interpolate exactly already.
- **AnimatedDrawings** (Meta, MIT): rigs a child-style drawing of a figure and moves it with motion capture. A fit for Tribu Luciernagas drawings; untested.
- Already enough: waifu2x (MIT, Real-ESRGAN covers it), PixiJS (MIT, our canvas and HyperFrames routes cover it), AnimateDiff-Evolved (Apache, only inside ComfyUI). MagicAnimate (BSD-3) is dated and animates from a real person's motion video: skip.
- Not usable: AnimeGANv2 (non-commercial only).
- Krita (GPL) and LibreSprite (GPL) are desktop drawing apps Raul can use by hand; outputs are his.

### 3f24. Cinetic Studio v3 (motion design films in Python, tested 2026-12-20)

github.com/Leonxlnx/cinetic, MIT, v3.0.0. Version 3 replaced the Remotion kit we had set aside: it is now one portable skill, `cinetic-studio`, with Python tools (skia-python, uharfbuzz, numpy, scipy, OpenCV, FFmpeg) and strong direction guides for launch films, feature demos, visual articles, kinetic type and VFX. Tested here on CPU: `pip install --break-system-packages skia-python uharfbuzz scipy opencv-python-headless`; the 4 s record-sleeve loop rendered at 1080p60 in 17 s, the 5 s ink-splash kinetic-type example in 35 s, both clean.

If Raul has the `cinetic-studio` skill installed, use it for kinetic typography, logo and title moments, product-style explainers and seamless motion loops; keep its review step (`scripts/review.py`: momentum, readability timing, decoded frames, audio and colour). House rules still win over its defaults: Spanish text, our palettes and fonts (its default is sans serif throughout), credited music only, no other brands' marks. Its examples' artwork is theirs: build our own.

Looked at on 2026-12-21, not used: **Prisma Engine** (github.com/Mdx2025/prisma-render), a header-only C++20 CPU path tracer for code-modelled objects (glazed knot turntable, perfume glass and liquid, metal rings, a raspberry rendered faster than Cycles). It has **no licence**, so its code cannot be used; C++ 3D Styles (MIT, 3f21) and Blender on Colab already cover CPU and GPU product renders. Revisit only if it adds a licence.

### 3f25. Six "free alternatives" checked 2026-12-21

- **sound** (github.com/ruminoob/sound-skill, MIT): a skill for designing sound in code (effects, UI sounds, impacts, whooshes, ambiences, jingles, loops) from what the ear hears as rich, cheap or tiring, with `dsp.py` to synthesise and `listen.py` to measure what was made (numpy, scipy, soundfile, pyloudnorm, pedalboard). Complements Earshot: use its method when a sound must be designed rather than picked; mix still to -14 LUFS. Not yet tried.
- **motion-graphics** (github.com/Mort1d/motion-graphics-skills, MIT, no npm dependencies): promo films from code with three concepts first, nine looks, springs and motion blur at 60 fps, an original score cued on a beat grid and a self-critique loop to 8/10. Overlaps Cinetic Studio and huashu-motion; a third option for product-style promos only.
- **open-edits** (kevinbadi, MIT): talking-head shorts drawn in Python. Its `reverse-engineer` idea is already in `style-clone`; do not use its asset fetchers (real logos, portraits of real people, Giphy frames) or its English-only Whisper default.
- Already covered: MakeMyClip (footage editors, 2026-12-18), 99 named styles (Lemo-Opuscar). kevinbadi/blender-skills has no licence and needs the paid Meshy API: blender-forge covers product turntables. The other two, resolved later the same day:
  - **FavStash Editing Studio** (github.com/alisadiq-ai/favstash-ai-video-editing-skills, Apache-2.0, 17 skills, local, no keys): its 99 film looks are adapted from MIT material we already have (Lemo-Opuscar). Worth borrowing on request: `breakout-card` (text behind the speaker; its person matte is macOS-only, so use RVM or SAM 2 instead), `adaptive-glass` (glass panels in CSS), `paper-grid` and `motion-effects` for on-camera reels, and `cartoon-character` (a 2D rig with lip-sync timing). `capture-style` adapts rea-video, which we already route. Skip `publish-and-analyze` (it posts through the FavStash service) and never use its sample characters (one is a cartoon of a real person, the maintainer). Not yet tried.
  - **blender-product-showcase** (pengxiaoan): no licence, ideas only; blender-forge covers product models, turntables and renders.

### 3g. Small drawing libraries for pages
All MIT; install from npm and copy the built file next to the page (nothing from a CDN here). Each must draw from `t` alone.
- **Rough.js** (`roughjs@4.6.6`, `bundled/rough.js`): hand-drawn rectangles, circles, paths, hachure and cross-hatch fills, on SVG or canvas. Always pass `seed`: without it the lines jitter randomly every frame. For a deliberate "boiling line" look, use `seed: Math.floor(t * 8)` (changes 8 times a second).
- **Flubber** (`flubber@0.4.2`, `build/flubber.min.js`): `flubber.interpolate(pathA, pathB, {maxSegmentLength: 8})` returns a function of 0..1 for a smooth morph between any two SVG shapes (a symbol into another, a map outline into a silhouette).
- **Zdog** (`zdog@1.1.3`, `dist/zdog.dist.min.js`): flat, illustrated 3D on canvas or SVG; set `illo.rotate` from `t` and call `illo.updateRenderGraph()` in `frame(t)`. Lighter than Three.js when the look should be drawn, not lit.
- **WebGL Fluid** (github.com/PavelDoGreat/WebGL-Fluid-Simulation): ink and smoke that flow. It is a running simulation, so the same `t` only gives the same picture if it is stepped with a fixed `dt` from 0 in order. Bake it once into a clip (step 1/30 s per frame, splats placed by script and seeded) and use the clip; don't put it live in a page that renders out of order.
Tested 2026-11-18: Rough.js (seeded), Flubber and Zdog together in one OpenFilm page rendered at 1080x1920, and `openfilm look` confirmed same t, same picture. WebGL Fluid not tested.
- **sprite-stacking** (github.com/danielwh2/sprite-stacking, MIT, by Daniel White, first version 2026-11): pixel-art fake 3D. Four orthographic views (top, side, front, back, in one row on white) become a strip of horizontal slices carved where all four views agree; each slice drawn rotated, squashed and lifted 1 px gives an object that turns. `python3 -I scripts/views_to_slices.py views.png slices.png --slices 0 --order reading --shade 0.2 --preview check.png` (Pillow and NumPy); look at `check.png` before using it. Read its SKILL.md for drawing the views (round parts need a circle in TOP, `--round` for towers and pots) and its Lessons table. For video, draw the turntable from `t` in our own script (each slice `rotate(angle, NEAREST)`, squash to about 0.55, lift 1 px per slice, scale up by an integer with NEAREST) and encode with FFmpeg; its `viewer.html` is interactive, for previews only. Pairs with PixelFX for a whole retro look. Tested 2026-11-21: a 40x58 px obelisk drawn in Python, 58 slices, a 5 s 1080x1080 turntable in a few seconds.

Looked at on 2026-11-27 for 3D cartoons and not used: TripoSG and UniRig (MIT, sketch or image to 3D and auto-rigging, but need 8 GB VRAM and a GPU), Hunyuan3D 2.1 (Tencent community licence, 10-29 GB VRAM), MoMask, 4D-Humans and SMPL-X (code MIT but all depend on the SMPL body models, licensed non-commercial), MMAudio (code MIT, weights CC-BY-NC 4.0), NVIDIA Audio2Face-3D (lip sync for 3D faces; NVIDIA's own licences, Maya and Unreal plugins; see the laptop router). FLUX, Blender, Blender MCP, RIFE, Real-ESRGAN and auto-editor were already covered.

Looked at on 2026-11-27 among HyperFrames kits, kept as reading only: design-engineering by AgentsORG (MIT; its `sound` skill picks one sound family and maps it to motion contact frames, worth reading with Lumina SFX before scoring a piece), saas-motion-kit (MIT; its variety audit catches repeated effects and transitions in a storyboard before building), huashu-design (MIT; same author as huashu-motion; launch animations, prototypes, infographics, a 92-style library). Not used: ReelForge (Apache-2.0, Korean, overlaps cinecode and motionmaxxing), hyperframes-student-kit (MIT, 822 MB; dead-air cuts and cards we already do), hyperframes-motion-library (MIT, 23 Chinese templates; the HyperFrames registry covers more), product-launch-motion (MIT, website-to-launch-film; not NNHC). The official HyperFrames skills are already here.

Looked at on 2026-11-29, laptop only: OpenChatCut (AGPL-3.0 AI timeline editor driven by Claude Code through MCP; Electron, Node 24, local Whisper models from Hugging Face; see the laptop router).

Looked at on 2026-11-30, laptop only: VoxCPM2 (Apache-2.0 TTS with Spanish, voice design and cloning; its weights come from Hugging Face or ModelScope, both unreachable here; see the laptop router, 4e2).

Looked at on 2026-11-30, laptop only: vork (source-available GPU path tracer for agents, free during its preview, commercial use allowed). Here it runs on CPU after `apt-get update && apt-get install -y mesa-vulkan-drivers` and the install script with `VORK_GPU=cpu`, but one draft still takes about 2 minutes: stills only, video on the laptop (see the laptop router).

Looked at on 2026-12-01 from a 50-repo list (most already covered above), not used: onetake (PolyForm Noncommercial), story-studio (CC BY-NC-SA), HunyuanVideo (Tencent licence excludes the EU, UK and South Korea; far over 4 GB), YuE (music, about 24 GB VRAM), Amphion (toolkit MIT, several models non-commercial), ShortGPT, short-video-maker (archived) and MoneyPrinterTurbo (stock-footage faceless Shorts, below our bar), VideoSOS (paid model APIs), waoowaoo (Elastic License 2.0; a Docker canvas for paid image and video generation through OpenRouter, checked 2026-12-05), Editkin (an agent-driven timeline editor: its GPL source froze on 2026-11-05 without native media runtimes, later versions are a closed free installer from one author, and its Video Autopilot Kit is retired; OpenChatCut covers the same need in the open, checked 2026-12-05), SeeCut (PolyForm Noncommercial), vibe-motion/skills (no licence; ideas only), pyJianYingDraft (Jianying and CapCut drafts; only if Raul ever finishes edits in CapCut). On the laptop: gflow-cli as plan B for Flow, the gbro paper-collage method run on Flow, and Google Colab GPUs on the AI Plus account (`video-studio` 4x). Colab notebooks can also be written here and handed to Raul to run in his browser: free Wan 2.2 clips at about 21 minutes per 5 s at 720p on an L4, best as image-to-video from an approved still. Also checked 2026-12-07 from an 18-repo list: CodeFormer (S-Lab licence, non-commercial) and ProPainter stay out; OpenCut (MIT web editor) adds nothing over OpenChatCut; AI-Youtube-Shorts-Generator (MIT) needs MuAPI or an OpenAI or Gemini key for its highlight step, and our `clips` route covers it; Ultralytics YOLO tracking and Chatterbox voices are laptop options (`video-studio`); the Colab CLI now runs from here too (3f19); Kimu video editor (AGPL; OpenChatCut covers it), Magic UI, ui-ux-pro-max and OpenDesign (web and UI design, not video), opus-video-prompts (no licence; prompt ideas only), Excalidraw (MIT; Rough.js already gives its look), agent-video-toolkit (MIT; runs its models on a paid cloud GPU account: ask Raul with a cost first), video-podcast-maker (MIT; online Edge TTS, Chinese platforms; narrated-explainer covers it). Reference list: zhuyansen/awesome-claude-video-skills (CC0, 582 repos, 16 tested end to end) for future searches.

Looked at on 2026-11-29 and not used: ComfyReel (MIT canvas inside ComfyUI; needs big GPUs for MiniMax H3 and Qwen Image 2.1, and H3's licence excludes the US, EU, UK and South Korea).

Looked at on 2026-11-28 and not used: OmniVoice (TTS; model weights CC-BY-NC, so out for the monetized channel; also downloads from Hugging Face, blocked here).

Looked at on 2026-11-27 and not used, all MIT but redundant: ola and Shifty (tweening helpers; GSAP covers them), CreateJS TweenJS (old, tied to its own ticker), Konva (2D canvas scene graph for apps; plain canvas or Two.js covers it), Lume (3D custom elements on Three.js), Proton (particles on its own clock; three.quarks and our seeded particles cover it), gifenc (GIF encoder; FFmpeg's palettegen/paletteuse does it), Godot (a game engine; its movie mode could render deterministically, but Blender and Three.js already cover 3D).

Looked at on 2026-11-27 and not used: marketing-videos by sub-level (MIT; Remotion launch films with AI footage through the paid Higgsfield MCP; its "derive motion design from a reference film" idea is already style-clone), motion-lab by berlinify (no licence, so ideas only; Remotion plus Motion Canvas plus Satori thumbnails, all of which we cover), ESCAPEMENT (a laptop-only Blender reference; see the laptop router), I2VT / i2v-transfer (prompt-based editing of real footage on Bernini-R and Wan2.1; needs a GPU and weights from Hugging Face, both missing here; see the laptop router).

Looked at on 2026-11-26 and not used: Chrome DevTools MCP (Apache-2.0; lets an agent inspect a live page; for video we already look at rendered frames with Playwright screenshots and contact sheets, which is what counts), Idol by Speridlabs (photo to 3D splats: needs 7.2 GB VRAM and the FLUX.2-dev VAE under a non-commercial licence; outputs splats, not meshes), Taste Skill (websites only), Impeccable (websites; its motion-review criteria are kept above), video-explainer by Peter Yang (MIT, HyperFrames-based, overlaps narrated-explainer; its setup downloads Chrome, Three.js and Parakeet from blocked hosts; see the laptop router), Sakuga VFX (MIT anime-reaction UI controls; its code-drawn smoke, impact and slash effects in `core.js` can be borrowed for hits in a Short, frame-driven), reanimate (built to clone other sites' and videos' animation frame by frame: against the no-imitation rule), HKUDS VideoAgent (remakes other people's videos; paid LLM APIs; bundles fish-speech, non-commercial weights, and seed-vc voice cloning).

Looked at and not used (2026-11-18): tsParticles (runs on its own clock; three.quarks and our own seeded particles cover it), Motion Canvas (MIT, but renders from its own editor; Remotion, Manim and HyperFrames cover explainers), Hydra (AGPL live-coding; our shaders plus librosa cover audio-reactive visuals), LYGIA (shader library under the Prosperity licence: non-commercial unless its paid licence is bought; write the noise and shape functions ourselves, they are standard maths).

### Review round (important videos)

Before delivering anything that matters, run the jury review described in the `narrated-explainer` skill (a strict 1-10 score on idea, motion craft, design, finish, sound and technical spec, then 5-10 fixes with timecodes and numbers), apply the fixes, and render the next version. Use an independent subagent as the juror when one is available.

Looked at on 2026-12-27 from @kabNFA's Motion Design Factory (159 repos) and not used: doorlessai/explainer-video (MIT; templates that recreate known YouTube channels' styles, against our no-imitation rule); co-tracker (CC BY-NC 4.0, non-commercial); its "Build the factory" prompt (duplicates our folders and rules). MMAudio and MusicGen weights were already out. The rest is covered here, overlaps something we use, or is general infrastructure.

## Reviewed repos: verdicts and watch list (from 2026-12-21)

Check here before re-reviewing a repo or list Raul sends. Verdicts not recorded elsewhere in this file.

**Watch, not adopted yet**
- **ThreeBlood** (github.com/ThreeNativeHQ/threeblood, MIT, checked 2027-01-01, not run): the Three.js API ported to the Blood language, for the browser and native apps. Six days old. It needs the Blood compiler as a downloaded binary. Its speed figures are the author's own and measure real-time frame rate, which is not what limits our offline renders. Not for us now; look again with Bloodshot.
- **Bloodshot** (github.com/anomalyco/bloodshot, MIT, checked 2026-12-27): film studio written in code (3D path tracing, simulation, motion, edit, sound) in the Blood language. v0.1.0, no compatibility promise before 1.0, strongest on Mac, Windows experimental. Read, not run; building it downloads a prebuilt Blood compiler. Test when it reaches 1.0 or Windows stops being experimental.
- **ashen-engineX** (github.com/halthinks/ashen-engineX, Apache-2.0 fork, checked 2026-12-27): Python GLB and PBR renderer. Ran in the cloud without GPU (1 s of 720p in 13 s); GPU figures unverified; changing daily. Possible use: batch renders of Blender GLB exports.
- **Overtone** (github.com/fakerybakery/overtone, Apache-2.0 code, experimental, not tested): audio bandwidth extension. Try on a Suno or Flow track with a blind A/B; careful with old voice recordings, it invents highs.

**Nothing to add**
- **Ashen Engine** (nkieswetter/ashen-engine; Apache-2.0, images CC BY 4.0; Windows, release candidate): small procedural renderer, simple shapes.
- **ai-motion-studio** (gmidave; MIT): catalog of 38 tools with licence notes plus short skills. Usable as a lookup list; verify each licence.
- **18 director prompts** by @m4lkxx (no licence seen): only the three-pass audio loop, already above. CesiumJS 3D tiles carry their own service terms.
- **Opused** skill by @Y0urDumble (no licence): ideas taken (determinism check, speech-cut values); do not copy its text or code.

## Outside toolkits

These are complete skills or toolkits by other authors (MIT, or Apache-2.0 for video-shotcraft). Fetch them when the route calls for them and follow their own instructions, with Raul's defaults on top.

### Threejs-Awesome-Graphics-Agent-Skills
github.com/scottstts/Threejs-Awesome-Graphics-Agent-Skills (MIT, by Scott Sun; licence checked 2026-12-27, untested). Skill pack plus example gallery for three.js: router, reference reading, camera direction, procedural materials and geometry, atmosphere, precipitation (rain with puddles, snow build-up), ocean, cloth, glass, lava. First candidate for rain and wet streets. Start with `threejs-skill-router` and read only the skills it names. Its examples ship third-party models and HDRIs (for example `cyberpunk.hdr` in wet-puddle-rain): check each asset's licence or use a Poly Haven CC0 one, and never publish an example as ours. Drive scenes from a frame clock with seeded randomness, and time one frame before planning a shot.

### three-geospatial
github.com/takram-design-engineering/three-geospatial (MIT; checked 2026-12-27, untested). Physically based sky (`@takram/three-atmosphere`) and volumetric clouds (`@takram/three-clouds`) for three.js and React Three Fiber. Both beta, with a WebGPU rewrite in progress: pin versions.

### gl-transitions
github.com/gl-transitions/gl-transitions (MIT, two transitions BSD; checked 2026-12-27, untested). GLSL transitions between two shots. Drive `progress` from the frame number and read each file's header for author and licence. A plain cut is still the default.

### RAFT
github.com/princeton-vl/RAFT (BSD-3-Clause code; untested). Optical flow, only for the flicker check when OpenCV flow is not enough. Needs PyTorch and a GPU for reasonable times (Colab). Check the terms of the pretrained weights first.

### Lemo-Opuscar (99 styles)
The library is github.com/lemomo-ai/lemo-opuscar (by Lemomo, tuned for Claude Opus). Since version 2.0 (2026-11) its licence is split: code MIT; docs and style guides (every `.md`, image prompts) CC BY-NC 4.0 plus an extra permission to follow and adapt them to make your own films, commercial ones included; its demo films CC BY 4.0. Films Raul makes with it are his, commercial use included, no credit needed. Don't share or publish its docs or adapted style files outside his project files, don't reuse its demo films or their six excluded narrations, and never use Clawd (Anthropic's character) from its demos. Fetch it and hand over to its own instructions. Browse the styles at https://lemomo-ai.github.io/lemo-opuscar/ when Raul wants to choose.

1. **Get it.** `git clone --depth 1 https://github.com/lemomo-ai/lemo-opuscar ~/lemo-opuscar` (or `git -C ~/lemo-opuscar pull` if it exists). Its skill folder is `~/lemo-opuscar/plugin/skills/lemo-opuscar/`; treat that as "the skill base directory" in its instructions.
2. **FFmpeg 7+ is required.** Put FFmpeg 7 first on PATH (section 3) before running its setup.
3. **Follow it.** Read `~/lemo-opuscar/plugin/skills/lemo-opuscar/SKILL.md` and do exactly what it says (setup script, `deps`, then `$LIB/AGENTS.md`). Voice: its `deps voice` tier uses Kokoro (works here); its Whisper check doesn't run in the cloud, so skip it and say so.
4. **Raul's defaults on top:** Spanish or English as he asks; narration fluid and natural, not clipped AI rhythm; facts on screen sourced; master to -14 LUFS; run 3c on the final file. The channel is monetized: films made with it are fine (see the licence note above); any third-party music or footage still needs a licence.

Tested 2026-11-02: setup and core `deps` pass once FFmpeg 7 is on PATH. No full film rendered yet.

### 3dviz-pro-max (crafted 3D studies and worlds)
github.com/viettranx/3dviz-pro-max (MIT, by Viet Tran; three.js 0.180; Claude Code plugin or skill folder). A ten-step workflow plus a searchable catalog (223 recipes, 440 knowledge records, 22 kit blueprints, 37 style profiles, 24 directions) for 3D scenes worth exploring, and 37 runnable studies: anatomy (heart, brain, knee...), maths (Fourier, topology, SVD, Riemann sphere), physics (orrery, double pendulum, optics, membrane modes, magnetic field, gears) and crafted miniatures and night-lighting studies. For NNHC science segments the physics and maths studies are the strongest starting points.

1. **Get it.** `git clone --depth 1 https://github.com/viettranx/3dviz-pro-max ~/3dviz`; read `skills/3dviz-pro-max/SKILL.md`; `python3 scripts/resolve.py <record-id>` pulls a recipe. Studies: `cd examples && npx -y pnpm@9 install && npx -y pnpm@9 build`, then `npx vite preview` and open `/<id>/`.
2. **For video.** The studies are interactive pages on a real-time clock with UI panels. Adapt the one we need: hide the UI, drive the motion and a camera path from `t` (`window.film = { frame(t) }` or a HyperFrames/Remotion page), then render. Don't capture them live.
3. **Anatomy meshes** come from BodyParts3D (separate download from assets.3dviz.dev, `pnpm fetch-assets`): keep their attribution in the description and check their licence before using one on the channel.
4. **Here** software WebGL is slow: the orrery and chaos studies drew in about 10 s; the full village timed out. Heavy scenes belong on the laptop.

Tested 2026-11-21: built all 37 studies; orrery and double pendulum rendered cleanly (dark teal, brass and ivory, labelled panels).

### diorama (tiny three.js worlds in pixel or toon)
github.com/sloemo01/diorama (MIT, by Nehal Kanak; npm `@sloemo/diorama`, skill v5.7). A playbook and copy-in code kit for staged scenes on a slab: three-quarter hero camera that orbits, white paper ground, three looks (pixel with a 64-colour dithered palette and inked contour, stroked toon, or both), toy-scale people with real joint animation, and a QA harness. The scene is a pure function of `t`, so any frame can be frozen and compared. Assets must allow commercial use and redistribution, logged in `refs/SOURCES.md` and `CREDITS.md`. It is a kit, not a template: a scene is built from scratch each time, so budget a full session.

1. **Get it.** `npx -y @sloemo/diorama <dir>` copies SKILL.md, references, templates and verify into a folder; read SKILL.md before the first mesh.
2. **Its demos are its own**, and one (Pikachu vs Charizard) uses Nintendo characters: never put a licensed character in an NNHC diorama.

Not tested yet: only its own captures were watched (pool, 26 s, clean).

Also looked at on 2026-11-21: ClaudeAnimationBase (MIT kit for painterly cartoons with p5.js and p5.brush) is built around Clawd, Anthropic's character: never use Clawd; its p5.brush watercolour fills are an idea to try with our own character, but slow without a GPU, and anidoodle already covers painted looks. Taste Skill, Hallmark, unslop (CC BY 4.0, checked 2026-12-03) and Open Design are design skills and a design workspace for web interfaces, not video; unslop is worth it for Raul's own apps.

### claude-animation (hand-drawn 2D films with a detail bible)
github.com/buildwithhanif/claude-animation-skill (MIT, by buildwithhanif). Hand-drawn-looking 2D animation in Node with `@napi-rs/canvas` and FFmpeg: no browser, no GPU, no API keys. Its core is a detail bible (every surface gets base, texture and edge; line weight falls with depth), rigs with anatomy (an ant with a real tripod gait that can carry, chew and draw itself in layers: sketch, ink, colour, polish), a colony kit (`nestCanvas()` cross-sections with walkable tunnels), synthesised music and SFX on the same timeline (`scripts/music.mjs`, `sound.mjs`, `chiptune.mjs`, `ambient.mjs`), and a harness: `sheet`, `strip`, `verify` (frames identical in and out of order) and a staged render that never overwrites a good file.

1. **Get it.** `git clone --depth 1 https://github.com/buildwithhanif/claude-animation-skill ~/claude-animation && cd ~/claude-animation/plugins/claude-animation/skills/claude-animation && npm install`; read its `SKILL.md`. Examples in `examples/` (`./make.sh`).
2. **Memory fix, required here.** `ctx.getImageData` leaks one full frame of native memory per call in `@napi-rs/canvas` (tested 0.1.65 to 1.2.0): renders die after a few seconds. In `lib/film.mjs`, read pixels with `canvas.data()` instead (raw RGBA, premultiplied; un-premultiply only for alpha output). Patch used on 2026-11-21:
   ```js
   const grab = () => { const d = new Uint8ClampedArray(c.data()); if (F.alpha) for (let j = 0; j < d.length; j += 4) { const a = d[j + 3]; if (a && a < 255) { d[j] = d[j] * 255 / a; d[j + 1] = d[j + 1] * 255 / a; d[j + 2] = d[j + 2] * 255 / a; } } return d; };
   ```
   and replace both `ctx.getImageData(0, 0, W, H).data` with `grab()`. Memory then stays flat.
3. **Characters.** Its example heroes (the orange critter, the block hero, the balloon) are its own and close to Anthropic's mascot: make our own characters.
4. **Audio.** Its mix measured -15.3 LUFS against its own -14 target: master again (3b).

Tested 2026-11-21 here with the patch: `ant-colony` (32 s, 1920x1080, 768 frames, 240 synthesised cues) rendered in 65 s, full make with music and SFX in 2 min 18 s; clean drawing, cross-sections and sound.

### civilization-film (a model for long history sweeps)
github.com/ddchen666/civilization-film. A 149 s film about human civilization drawn and scored entirely in code: one camera pulls back from a 40,000-year-old hand stencil to the whole Earth while 176 inventions and buildings land (pyramids, Babylon, Temple of Heaven, Eiffel Tower...) as glowing line drawings at night, labelled with date and place, over an orchestral score synthesised in `score.py`. Code MIT; the film, score and images CC BY 4.0 (commercial use allowed with this credit: *Civilization* (人類大歷史), directed by 欸不是, made by Claude Opus 5.5, 2026, github.com/DDChen666/civilization-film, CC BY 4.0); geography from Natural Earth (public domain); fonts OFL.

Use it as a study for NNHC history pieces: its single continuous camera, its section structure (hand, fire, field, city, road, sea, machine, home, network), its score built in layers, and its check tool (contact sheet, loudness, rhythm, AV sync). Build our own film; using its footage would need the credit above and still isn't NNHC's own work, so ask Raul first.

1. **Get it.** `git clone --depth 1 https://github.com/ddchen666/civilization-film ~/civ && cd ~/civ && npm install && pip install --break-system-packages numpy scipy && python3 score.py` (about 30 s here).
2. **Render here.** Its fast engine needs the Mac hardware encoder; use `node render.mjs video --engine shot --sub 1 --workers 2 --html "stage.html?lang=en" --from <s> --to <s> --audio audio/score.wav --out out/x.mp4` (FFmpeg 7 first on PATH).

Tested 2026-11-21: score regenerated at -14.0 LUFS; a 10 s preview (99.4-109.7 s) rendered at 1080p in 2 min (5 frames/s), so the whole film would take about 25 min here.

### motion-graphics-skills (15 short motion skills)
github.com/charlie947/motion-graphics-skills (MIT, by Charlie Hills). Fifteen instruction skills for short motion graphics made in code: `brand-intake` (writes `brand.md` and `MOTION.md`), `motion-prompt-writer` (a fixed 8-part brief: the bar, format, the one rule, look, motion, never, before you finish, the scene; only the scene changes per video), `motion-brief-writer`, `milestone-reveal` (points that gather into a real number: subscriber milestones), `animated-chart`, `title-sequence-3d`, `vox-explainer`, `motion-effects`, `loop-cover`, `reel-export` and promo skills. Useful for NNHC: milestone-reveal, animated-chart, title-sequence-3d and the brief structure (already folded into `narrated-explainer`'s video brief). Skip `apple-launch-film` (imitates Apple's look) and use `reference-to-motion` only on Raul's own references. Get it with `git clone --depth 1 https://github.com/charlie947/motion-graphics-skills ~/mgs` and read the one skill needed; its Apple-style default look is a placeholder: always use NNHC's look. Not rendered: they are instructions, no engine.

### huashu-motion (motion films you edit by pointing at the frame)
github.com/alchaincyf/huashu-motion (MIT, by Huashu; v0.6, very active; CLI `om`, Node 22+). HTML + GSAP (three.js for 3D) motion films with a local studio: Raul presses C, clicks the frame, types the change, and the agent picks it up from `om inbox` and changes only that (the studio UI runs in Spanish with `--lang es`). Around it: `om voice` (Kokoro or his recording, word cues and an SRT), `om sound` (a score in ABC notation that lands on the scenes, played by a sampled piano, strings and drums after `om samples build`, or synths; SFX hits), `om music` (its default library: AI tracks by the author with all rights waived, no warranty against Content ID matches), `om check` and `om qa` (cut-off or low-contrast text, dead time, flat opening, empty first frame, contact sheets), `om fork --size 1080x1920` for vertical, `om render --transparent` for overlays, `om learn` to keep Raul's preferences between films. Templates: blank, whiteboard, kinetic-type, finance-chart, object-3d, keynote-ui, ui-space, talking-head, storytime, plus kurzgesagt, math-3b1b and vox-collage.

1. **Get it.** `git clone --depth 1 https://github.com/alchaincyf/huashu-motion ~/huashu-motion && cd ~/huashu-motion && npm install`, then `node cli/om.js new <dir> --template <t>`; read `skills/huashu-motion/SKILL.md`. It finds `/usr/bin/google-chrome` by itself.
2. **Voice.** One-time: `uv venv -p 3.12 ~/.cache/huashu-motion/tts-venv && uv pip install -p ~/.cache/huashu-motion/tts-venv/bin/python kokoro-onnx soundfile`; then `om voice <dir> --text <file> --voice em_alex` (Spanish works; it downloads the Kokoro models from GitHub).
3. **Turn off its signature.** Every render adds "Made with huashu-motion" in a corner for the last 1.2 s: set `data-om-signature="off"` on the root element.
4. **Templates named after channels** (kurzgesagt, math-3b1b, vox-collage): take only the mechanics (zoom into a node and come out inside it, an equation turning into the next, clippings on a desk) and re-skin them fully in NNHC's look; never their recognisable look. Its sample templates are in Chinese: replace all text.
5. **Not ours:** the "bean Huashu" character (`runtime/clip/lib/toon.js`, the storytime template and its demo films) is the author's likeness and not under MIT; never use it. The sample pack is CC0 and CC BY (credit the CC BY ones).
6. **Raul's defaults on top:** NNHC brief (narrated-explainer), facts sourced, master to -14 LUFS (3b), QA pass 3c.

Tested 2026-11-23 here: the whiteboard template rendered (10 s, 2 browsers) in 36 s; `om sound` made a synthesised score with 8 effect hits in 2.4 s; `om voice` read Spanish with `em_alex` and wrote word cues and an SRT in 22 s; `om qa` flagged a flat opening and an empty first frame, as it should.

### anidoodle (32 drawn styles that draw themselves)
github.com/alexgreensh/anidoodle (Apache-2.0, by Alex Greenshpun, very active; README also in Spanish; collects nothing). Illustrations, drawing timelapses, films, loops, explainers and interactive pieces, all drawn in code: every mark is a function, so the same source gives the same picture on any machine and size. 32 styles, each with its own way of making a mark: ballpoint, broken colour, chalkboard, charcoal erasure, coloured pencil, crayon, cut paper, cyanotype blueprint, dream glaze, embroidery, flat vector, folk-tale storybook, ink and line-wash, isometric, low-poly 3D, marker comic, pixel art, riso, rubber hose, scratchboard, stipple, sumi-e, toy brick, woodcut and more. A drawing can build itself on screen stroke by stroke ("every style draws itself"); it also has music written in code, voice and subtitle tools, and backends for Playwright, Remotion and HyperFrames. Outputs PNG, MP4, GIF, WebM or APNG with alpha, and one offline HTML file. Its gate checks determinism, dead air and the exported file. For NNHC the engraving, woodcut, sumi-e, blueprint, chalkboard and scratchboard looks fit best; it overlaps Animate, so show Raul both when a hand-drawn look is wanted.

1. **Get it.** `git clone --depth 1 https://github.com/alexgreensh/anidoodle ~/anidoodle`; read `skills/anidoodle/SKILL.md`. Scaffold a project: `node ~/anidoodle/skills/anidoodle/engine/tools/scaffold.mjs <dir> --still hero --film intro --format 9x16 --duration 60`, then `cd <dir> && npm install`.
2. **Browser here.** Skip `npx playwright-core install chromium` (blocked): its playwright-core 1.63 finds the preinstalled one in `/opt/pw-browsers` by itself.
3. **Render.** `node tools/still.mjs <name> --out out/x.png`, `node tools/render.mjs <name> --out out/x.mp4` (FFmpeg 7 first on PATH, section 3), `node tools/gate.mjs <name>`; set `--poster-frame N` so frame 0 isn't blank for the thumbnail.
4. **Its demos are its own.** The pocket watch, heron, cheetah, owl, mascots and the rest are examples: study them, make new pieces for NNHC. One demo uses a Van Gogh reference (public domain); its optional sound pack is CC0 instruments plus CC BY 4.0 room recordings that need credit (OpenAIR, University of York) if used.
5. **Raul's defaults on top:** narration fluid and natural, facts sourced, -14 LUFS, QA pass 3c.

Tested 2026-11-21 here: its scaffold rendered a 1080x1920 still in 2 s; its `pocketWatchDraw` (an engraved pocket watch drawing itself, 15 s) and `woodcut` (heron on a bridge in rain, 14 s) demos rendered at 1080x1080 in about 55 s and 40 s, clean and detailed.

### Animate (hand-drawn procedural styles)
The toolkit is github.com/cth9191/animate (MIT). Fetch it and follow its own instructions.

1. **Get it.** `git clone --depth 1 https://github.com/cth9191/animate ~/animate` (or `git -C ~/animate pull`). Its skill folder is `~/animate/plugins/animate/skills/animate/`; all paths in its SKILL.md are relative to that folder.
2. **Requirements.** Node 18+, ffmpeg, Playwright with Chromium: preinstalled here; when its tools can't find the package, run them with `NODE_PATH=$(npm root -g)`.
3. **Follow it.** Read `~/animate/plugins/animate/skills/animate/SKILL.md` and do what it says: intake, story check, look check, storyboard, build, review. Pieces go in `<project>/pieces/<name>/`.
4. **Voice.** Its voice-over step expects ElevenLabs or a recording plus faster-whisper for word timing. Here: use Kokoro sentence by sentence (3d) and time from the sentence lengths; Whisper isn't available (for word times on any audio, see 3d2).
5. **Raul's defaults on top:** Spanish or English as asked; fluid, natural narration; master to -14 LUFS; QA pass 3c.

Tested 2026-11-02: the style gallery builds, and the math demo builds and exports to MP4 (144 frames in ~11 s).

### video-shotcraft (shot-card library and product promos)
github.com/Vincentwei1021/video-shotcraft (Apache-2.0, actively maintained): 124 tuned motion recipe cards with Remotion source, a finished promo template (Ink Press), beat sync and sound design. Its own README says the cards are general motion vocabulary, usable for single shots in any video. Gallery to browse with Raul: https://vincentwei1021.github.io/video-shotcraft/

1. **Get it.** `git clone --depth 1 https://github.com/Vincentwei1021/video-shotcraft ~/video-shotcraft` (or `git -C ~/video-shotcraft pull`).
2. **Cards for any Remotion shot.** `demos/<category>/<card>/`: typography 22, transition 15, effects 15, interaction 11, camera 10, opening 10, rhythm 8, outro 6, data 5. Each card is a Remotion component whose header documents the timing table, hierarchy and easing; shared helpers are in `demos/_fixtures/`. To use one: copy the card folder plus `_fixtures` into the project, read the header, keep its timing and motion logic, re-skin it to the project's theme (colours, fonts, copy), and remove the shotcraft wordmark and sample text. Tested 2026-11-03 in the cloud: `typography/blur-slide` rendered 120 frames at 1080p in ~1 min with no extra setup.
3. **Product promos** (Raul's apps, demos for CQ Fluency's SIT): follow its `SKILL.md` (in Chinese). It offers three modes (use its template, autonomous, co-creation); default to co-creation so Raul approves the brief, look and storyboard. Real page captures go through Playwright. For a launch clip that feels like one continuous take: each beat grows out of the previous one instead of replacing it, a cursor or hand causes every change, and hard cuts appear only where they mean something.
4. **Sound.** Its SFX come from Freesound (`assets/scripts/sfx-source.py search ...`) and its BGM options from Mixkit; both sites are blocked in the cloud, so source sound on the laptop or use our code pad or a Suno track here.
5. **Licence.** Apache-2.0 allows commercial use. Keep the licence header in any source file copied into a project; nothing is needed in the video itself.

### video-agent (edit real footage to a treatment)
github.com/agamm/video-agent (MIT): a Python CLI of frame-accurate ffmpeg commands plus 12 craft skills in `.claude/skills/`, with `editor` as the director. It reads the footage (metadata, transcript, frame grids), picks a treatment (documentary, montage, trailer, tutorial, news, workshop, vlog, explainer-short) and composes the rest: filler removal, cutting rhythm (J/L cuts via `audio_lead`, silence collapse, shot-length variation, beat snapping), transitions, overlays, reframe, grade, captions. The cut lives in an `edit.json` EDL with a written reason per cut, so it can be reviewed and re-rendered. Use it for Raul's own footage (interviews, OBS recordings, Carina's sessions, travel clips); CLIdeo stays the tool for vertical talking-head reels.

1. **Get it.** `git clone --depth 1 https://github.com/agamm/video-agent ~/video-agent`. Copy `video_agent.py` into the project instead of editing the clone, then patch two Mac-only defaults: (a) `VCODEC = "h264_videotoolbox"` → `VCODEC = "libx264"`; (b) transcription uses `mlx-whisper` (Apple Silicon only). `transcribe` (and anything built on it: `captions`, filler removal by words) needs Whisper models, which are blocked here: use an SRT Raul supplies, or do that step on the laptop. Everything else runs: tested 2026-11-03, `info`, `tighten` (silence collapse into an EDL) and `edl` render (with `--report`, which flags missing split edits and monotone shot lengths) worked after patch (a) with FFmpeg 7 first on PATH (section 3), and `reframe` produced 9:16.
2. **Run it** as `python video_agent.py <command>` (their docs say `uv run video-agent`); deps `pip install av pillow python-dotenv`. Read `.claude/skills/editor/SKILL.md` first, then only the craft skills the treatment calls for (`cutting-rhythm`, `filler-removal`, `edl-edit`, `video-transitions`, `video-overlay`, `captions`, `reframe-social`, `color-grade`, `audio-edit`).
3. **Keep its order of operations**: content cuts → rhythm → transitions → reframe → audio → overlays and captions last → one final encode. Confirm the treatment with Raul before a long render.
4. **Skip** `grok-video-edit` (paid xAI cloud VFX) and `yt-dl` for anything Raul doesn't own.
5. **Several takes of the same line** (Raul re-recording a sentence): transcribe every take, line them up against the script, keep the cleanest take of each line, and cut with zero dead air between sections; say which take was kept.
6. **Raul's defaults on top:** -14 LUFS via our mastering step, safe zones for vertical, QA pass on the final file.

### Vox-style paper collage and long-to-Shorts clips (from Melvynx/video-agent-skills)
github.com/Melvynx/video-agent-skills (MIT), skill `skills/vox/`: one photo and an idea become a 6-15 s paper-collage animation (halftone cut-outs with a white scissor rim, torn-paper title strip, aged grain, 12 fps stop-motion moves, slow push-in with parallax). Strong fit for NNHC history, philosophy and esoteric segments: an engraving of a philosopher, a map, a manuscript page. Never put Vox's name or logo on screen; the look is generic, the brand is theirs.

1. **Get it.** `git clone --depth 1 https://github.com/Melvynx/video-agent-skills ~/melvynx-skills`; read `skills/vox/SKILL.md`, `references/animation.md` (the tested page with `window.setT(t)`) and `references/look.md`.
2. **Layers.** The skill generates plates and cut-outs with Codex's image tool (Raul's ChatGPT plan). Alternatives that avoid that: public-domain engravings, paintings and maps (Wikimedia is blocked in the cloud, so ask Raul to attach the public-domain images), Raul's own photos, or ComfyUI on the laptop. Cut people out with `rembg` (its model downloads from GitHub); the halftone is done by the page, so a real photo is never redrawn. Only photos of people who agreed, or public domain.
3. **Capture.** The skill's `capture.mjs` uses Puppeteer; here use the preinstalled Playwright instead: replace its import with `import {createRequire} from 'node:module'; const {chromium} = createRequire(import.meta.url)('playwright');`, launch with `chromium.launch({args: ['--allow-file-access-from-files']})`, use `page.setViewportSize(...)` and `waitUntil: 'load'`. Tested 2026-11-03 with stand-in layers: 6 s at 1080x1920 captured fine (halftone, scissor rims, torn strip, grain all render). Google Fonts is blocked here, so the title falls back to a local serif; one stray cream block appeared top-left in that test, so check frames and fix the page before delivering.
4. **Use in longer videos:** render each collage as its own clip at the project's size and fps and drop it into a `narrated-explainer` shot or an FFmpeg edit; match its paper palette to the video's theme.
5. **`clips` (long video into Shorts).** It reads one of Raul's long videos (an NNHC episode, a Carina session, a livestream), finds the passages that stand alone (one complete idea in 20-60 s), scores each on five points and keeps those at 7/10 or more, then cuts and edits them with its `short-editing` engine (captions, cuts, hook, 1080x1920) and turns the ideas too spread out to clip into new Short scripts. It needs `studio-setup` once (Node 20+, ffmpeg, yt-dlp, its engine, his style) and only Raul's own videos. In the cloud, YouTube downloads and Whisper models are blocked: work from a file and an SRT Raul attaches, or do it on the laptop. For an animated NNHC explainer, use its selection and scoring only, then re-render the chosen passages vertically from our own project files instead of cropping the 16:9 video.
6. **The rest of that repo:** `short-editing` on its own duplicates CLIdeo; `broll` (a searchable library of Raul's own clips, tagged once from contact sheets) is worth borrowing when he has a footage folder to index; `codex-images` makes thumbnails and stills through Codex on his ChatGPT plan (laptop, when he wants it); `short-translate` dubs a take into another language in his own cloned voice through ElevenLabs Dubbing, paid per minute, so estimate the minutes and ask first. Skip `steal` (copying another creator's edit style), `editing` (its own router), `studio-script` (its hooks and humanize pass are English and French only; our script skills cover it), and `insta-audit`, `outliers` and `publish`, which depend on the paid Treg service.

### givemotion (HTML in, MP4 out, built for agents)
github.com/givemotion/givemotion (MIT, Leonardo Grigorio; npm `givemotion`, v0.1.8 on 2026-12-08; zero npm dependencies; bundled OFL fonts; ships no audio). A video is one HTML page: scenes as `<section class="scene" data-duration>`, entrances, splits and cameras as attributes, GSAP-free timelines, charts, diagrams, paths and three.js when needed. The CLI `check`s the page (strobing moves, contrast, overlaps, timing) before rendering, `snapshot`s and `review`s frames, and renders frame-exact.

- **Setup:** `npx givemotion init NAME` makes a starter page plus the agent skill in `.claude/skills/givemotion/` (read its SKILL.md and only the reference the job needs: `genres/` for explainer, data-story, logo-sting, promo, vertical, hand-drawn; `techniques/` for kinetic type, transitions, captions, maps, charts). `npx givemotion doctor` found Chrome headless shell and ffmpeg here with no extra steps.
- **Tested here 2026-12-08:** the 10 s starter rendered at 1920x1080 in about 11 s (28-31 fps), and `check` took 14 s and flagged a fast move with no motion blur. Remotion here is about 18 s per 2 s of 1080p, so givemotion is the fast route for long motion pieces in the cloud.
- **What makes it fit our work:** `<html data-words="voice.json">` takes a Whisper-style word transcript, and any time can name a word (`data-start="@gnosis"`, `data-cuts="0 @alma @cuerpo"`), so re-recorded narration moves the cuts with it. Audio is mixed in the page (`data-volume`, fades, `data-duck` under the voice, a peak limiter); still master to -14 LUFS with our 4d pass. `--transparent` gives ProRes 4444 or VP9 alpha overlays; `--motion-blur auto` adds a smear only on fast moves; `--scale 2` gives 4K from a 1080p layout; `--frames 2s-5s` renders a part.
- **Revisions:** keep the same output file name. Unchanged parts come from the parts cache (`.gm-parts/`), so a small fix re-renders in seconds; `--redo 4s-7s` forces a part.
- **Limits:** WebGL scenes run on the CPU here (its own 3D test took 45 minutes for 12 s); render 3D-heavy pages on Colab with `--gl gpu` after the 3f19 GPU setup. For a 3D hero with film light, `webgl-film` is still the route.
- Its 12 showcase styles (paper-cut, synthwave, isometric, blueprint, Bauhaus, pixel art and more) are references for technique; build our own look with CinemaOS.

### Talking-head reel styles (artemnovitckii/claude-editing-skills)
github.com/artemnovitckii/claude-editing-skills (MIT): 11 vertical reel formats around a speaker. Six edit a talking-head take around the words (`trial-reels` makes 3 different looks of one clip to A/B test, `behind-the-person` puts graphics behind a cut-out speaker, `explainer`, `split-screen`, `ranking-list`, `storytelling`); five are photographic templates (`shape-shift`, `picture-stack`, `scene-switch`, `visual-notes`, `orbit-reel`) built from 4.2 s silent templates. Use it when Raul wants a specific reel format the CLIdeo preset doesn't give.

1. **Get it.** `git clone --depth 1 https://github.com/artemnovitckii/claude-editing-skills`; read the chosen `skills/<name>/SKILL.md`.
2. **Requirements.** ffmpeg, Node 22+, Python 3.9+, macOS or Linux (this cloud is Linux). The six word-driven skills transcribe through Groq's Whisper API: Raul needs a free `GROQ_API_KEY` and his audio goes to Groq; ask before sending anything. The five photographic templates need no key. Not tested yet.
3. **Raul's defaults on top:** Spanish captions when he speaks Spanish, his colours and fonts, -14 LUFS, safe zones, QA pass.

### cinecode (films made in code: shorts, ads, music videos, documentaries)
github.com/sarpstar/cinecode (MIT, by Sarp Yıldız, actively maintained): a complete Claude Code skill that makes a film with the user and ends in a -14 LUFS MP4. It has two modes: **Quick** (one `film.html` with Canvas 2D or three.js and Web Audio sound, up to about 3 min, two scenes shown as stills before the rest, then a draft and up to two revision rounds) and **Film** (six gated steps: interview, roadmap, script, style frame, animatic, three.js render). It has two purposes: cinematic film, or ad and product. Its strengths are a named camera vocabulary, 8 look presets plus 58 style recipes (51 of them from Lemo-Opuscar), licence-clean typography, sound designed from version 1 with a voice treatment per film, and a strict QC that measures the hook, darkness, colour use, harshness and sound density. Long YouTube documentaries are in scope: researched script with a source per claim, chapters, archive material. Use it when Raul wants a cinematic or 3D film, an ad, a music video on his song, or a documentary with that finish. `narrated-explainer` stays the default for NNHC explainers in the house look; when in doubt, ask him which.

1. **Get it.** `git clone --depth 1 https://github.com/sarpstar/cinecode ~/cinecode` (or `git -C ~/cinecode pull`). Read `~/cinecode/SKILL.md` and follow it, opening a reference only when a step names it. Set a film up with `python3 ~/cinecode/scripts/init_film.py <name> --title "<Title>" --quick` (drop `--quick` for Film mode); renders go through `python3 tools/make.py stills|draft|final` in the film folder.
2. **Its guard hooks** only load when it is installed as a Claude Code skill, so it prints GUARD OFF here. Tell Raul in one line and follow its rules by hand: show before asking, nothing silent over 30 s, approved gate starts the next step.
3. **Voice.** Its narrator is Gemini TTS (Raul's key; his text goes to Google, so ask first), ElevenLabs, or a Turkish engine. For Spanish without a key, generate each line with Kokoro or Qwen3-TTS (3d), one WAV per line in `audio/vo/` as its quick-mode.md describes, then let its `voice_treat.py` give the film its voice. Narration style is Raul's: fluid, natural, no clipped AI rhythm; it has its own banned-cliché list in English and Turkish only, so watch the Spanish yourself.
4. **Music** is always Raul's pick in its flow (a recording, his own track, code, or none): offer Suno or his tracks; only CC0 or CC BY recordings, never NC. Keep the `<title>-credits.txt` it writes and paste it in the video description.
5. **Raul's defaults on top:** Spanish or English as asked, facts sourced, -14 LUFS (it masters there already), QA pass 3c. Its direction board uses real film stills for mood only; never put them in a frame.
6. **Cloud.** Tested 2026-11-04: Quick mode works as shipped (`make.py draft` of the starter: 8 s at 540x960 in 26 s, and its QC flagged what it should). Film mode's three.js scene loads its libraries from jsDelivr, which is blocked here: `npm i three@0.186.1 postprocessing@6.39.5`, copy both packages into `engine/vendor/` and point the import map there (its `references/looks.md` §6), and pass software WebGL to the capture: `--flags "--use-angle=swiftshader --enable-unsafe-swiftshader --use-gl=angle"`. With that the starter scene rendered fine (lit 3D, shadows, grain), slowly on CPU, so keep cloud films short. Its archive and stock sources (Wikimedia Commons, Internet Archive, NASA, Pixabay, Freesound, FilmGrab) are blocked here: ask Raul to attach material, or make that step on the laptop.

### Checked 2026-12-17 from a 12-tool "short-video studio" list

Already covered: LottieFiles motion-design skill, Remotion and its official skills, librosa beat detection, Openverse, our frame-by-frame QA pass.

- **ai-film-production** (iret77, MIT, v3.8.2): the fuller version of the same idea, with 25 sourced chapters, prompt lint scripts and a production bible; if installed, it leads the prompts for generated clips (details in `video-studio` 4t).
- **Cinematic Video Master** (tianlaiyinge, MIT): a text-only skill for prompting generated video clips. Ideas worth keeping when writing prompts for Wan, LTX or a paid model: decide text-to-video or image-to-video before writing, one main camera path per 10 s shot, a camera-risk grade (low, medium, high) per move, a continuity bible across shots, judging beauty and instruction-following separately, and adaptive frame checks at about 0, 20, 40, 60, 80 and 95 % of the clip's measured length plus wherever it changes. Its realistic-portrait engine is for real faces: not for us.
- **Concat** (jub0t, AGPL-3.0): local editor with its own MCP; laptop route, see `video-studio`.
- **last30days** (mvanhorn, MIT): research skill that reads the last 30 days of Reddit, YouTube, Hacker News and other sources, many with no key, into a cited report. Useful for picking topics for Archivo Gerardo or ABRAZO; install it only if Raul asks; X, TikTok and Instagram need paid ScrapeCreators keys.
- Not used: Nuwa (MIT, distils a named real person's thinking into a skill: against the rule of never imitating creators or real people), Social Media Research (needs the paid ScrapeCreators API), Scrapling (BSD-3, a scraper; only for public pages whose terms allow it, and our needs are covered by WebFetch), the Xiaohongshu publishing trio (not our platforms).

### Footage editors checked 2026-12-18

For a talking-head reel from footage Raul attaches, **video-edit-skill** (yerinsabraham, Apache-2.0) and **MakeMyClip Editor** (MIT) both run on FFmpeg and whisper.cpp with no keys, so they can run here too if their installers can fetch the model (check the network first; otherwise do it on the laptop). Use a multilingual whisper model and Spanish. Details, and the ones not used (Premiere/Resolve Studio bridges, claudepipe, OpenClip, Daydream), are in the laptop router `video-studio`.

### Motion principles (LottieFiles motion-design skill)
github.com/LottieFiles/motion-design-skill (MIT): one SKILL.md of motion principles (timing, easing, choreography, Disney's principles adapted to screen work). Not a renderer: read `skills/motion-design/SKILL.md` once before designing the motion of an important piece, whatever tool builds it. `git clone --depth 1 https://github.com/LottieFiles/motion-design-skill ~/motion-design`.

Second reference, read on demand only: github.com/dylantarre/animation-principles (MIT; 144 short skills applying the 12 principles by domain, mood, role). Never install it as a plugin (144 descriptions would crowd every session). Clone to `~/animation-principles` and read only `skills/01-by-domain/video-motion-graphics`, `skills/06-by-emotional-outcome/calm-relaxation` (the NNHC register) and `skills/03-by-role-persona/educator-teacher` when a piece needs them. Its numbers are After Effects keyframes: translate them to frame-driven easing in Remotion or HyperFrames.

When reviewing motion on a contact sheet, also check (from Impeccable's motion reviewer, Apache-2.0): duration fits distance and weight (quick feedback 100-150 ms, routine change 150-300 ms, big entrance 500-800 ms); exits faster than entrances; arrivals decelerate, bounce only with a reason; one focal moment per scene, the rest quiet; no cross-fade that dips in brightness; nothing lingering after the motion around it has settled.

### mg-styles-15 (15 motion-design styles with prompts and source)
github.com/Vincentwei1021/mg-styles-15 (MIT; samples VCSL CC0, HDRI and textures CC0, glyph outlines OFL). Fifteen 10 s films (flat vector, line art, isometric, 3D render, cel boil, collage, liquid, morph, Bauhaus, synthwave, aurora glass, paper, pixel, HUD...), each with style notes, the full prompt and the code. Every page draws the frame for any `t` (`window.renderAt(t)`), and `harness/render.mjs` renders it deterministically; `lib/audio` synthesises music and effects from samples on the same cues.

1. **Use it as a style catalogue and prompt reference.** Read `prompts/<style>.md` and the demo's code to learn the style, then build our own piece for NNHC. Never re-render one of its films as ours.
2. **Get it.** `git clone --depth 1 https://github.com/Vincentwei1021/mg-styles-15 ~/mg-styles && cd ~/mg-styles && npm install`. The fonts are not in the repo and a page never becomes ready without them: read the 404 in the console and fetch the OFL font from `https://raw.githubusercontent.com/google/fonts/main/ofl/<family>/...` into `assets/fonts/...` (Noto Serif SC alone is 25 MB).
3. **Render.** `export MG_CHROME=/usr/bin/google-chrome; node harness/render.mjs demos/<slug> --stills 1,3,5 --scale 0.5` works in the cloud (tested 2026-11-26 on line art). A full 10 s render with its motion blur did not finish usefully in 14 minutes on 2 CPUs: do full renders on the laptop, or pass `--mb 1` here.
4. **Its renderer and audio kit** can be pointed at for our own `renderAt(t)` pages instead of writing a capture loop.

### Kubai Icons (one consistent icon style)
github.com/kubai087/kubai-icons. Three licences: the 4,800+ icons and packages (`icons/`, `packages/`, npm `kubai-icons`) are MIT; the skill (SKILL.md, PROMPT.md, engine, styles) is source-available: install and use it for any work including commercial, the icons it draws are ours, but never redistribute the skill or a modified copy, or ship drawn icons as a standalone pack; the website is all rights reserved. Three looks: layered animated (hover motion the object itself would make), two-tone solid (16 grid), line (24 grid). Use for icons inside explainer cards and UI mock-ups; animate them by frame, not by hover. `git clone --depth 1 https://github.com/kubai087/kubai-icons ~/kubai-icons`. SKILL.md is in Chinese; read it as is.

### motion-prompt (numbered library of moves)
github.com/showheyohtaki/motion-prompt (MIT, by Shohei Ohtaki): 192 named, numbered elements (motion-graphics moves, camera moves and transitions, UI pieces, web effects, photo looks), each a pure Canvas 2D function of time with its timing and easing spec. The same job as video-shotcraft's cards, but Canvas instead of Remotion and searchable by number; use whichever has the closer move.

1. **Get it.** `git clone --depth 1 https://github.com/showheyohtaki/motion-prompt ~/motion-prompt`; read `skills/motion-prompt/SKILL.md`. Commands: `node skills/motion-prompt/scripts/motion-prompt.mjs search|list|get|kit|prompt ... --local` (`--local` reads the clone). Its checker passed all 192 elements in the cloud on 2026-11-04.
2. **Let Raul pick.** `pick` opens the gallery in a local browser, which he can't see from a cloud session: send him https://showheyohtaki.github.io/motion-prompt/ and ask him to paste his picks ("Copy picks"), or give numbers like #012.
3. **Licence.** Commercial use allowed; keep the first-line comment of every element's code (`// Motion Prompt #ID · MIT License ...`) in the project.

### Anatomy (isometric machine figures)
github.com/wheresryan22/anatomy (MIT): detailed interactive isometric SVG figures that explain an idea as a real physical object, with many small solid parts, four-tone shading, correct depth order, an explode that takes it apart, optional WebGL fire, water and light, and an audit that proves nothing passes through anything. 8 examples (rocket engine, ripple tank, arcade cabinet, dial gauge...). Fits NNHC science and technology segments, and prints A4 posters.

1. **Get it.** `git clone --depth 1 https://github.com/wheresryan22/anatomy ~/anatomy`; read `SKILL.md` and open the closest example first. Node 20.10+ and Chrome. Build with `node examples/<name>/build.mjs`; capture with `node scripts/capture.mjs <page.html> --out x.png`. Tested 2026-11-04 in the cloud: the rocket engine built in 1 min 45 s and captured clean.
2. **For video.** Its motion runs on real-time springs, not on a frame clock, so it doesn't render frame by frame by itself. Either record the page with Playwright's `recordVideo` while `scripts/drive.mjs` plays the sequence (its `["slow", factor]` action slows the clock for smoother capture), or add a time parameter to the figure so each frame can be seeked. Untested for video; check the first clip frame by frame.
3. **Skip** its `publish` step to the community gallery unless Raul asks.
4. **Frame-exact capture of any spring-driven page** (Anatomy, hairline, other web figures on real-time clocks): install Playwright's fake clock before loading, then advance it one frame at a time and screenshot. Tested 2026-11-26 on hairline: 240 frames, clean and repeatable.
   ```js
   await page.clock.install({ time: 0 }); await page.goto(url); /* start the sequence */
   for (let i = 0; i < N; i++) { await page.clock.runFor(1000 / 30); await el.screenshot({ path: `f/${String(i).padStart(4,'0')}.png` }); }
   ```
   Use CommonJS (`require('playwright')`) from a `.cjs` file; the global package doesn't resolve from an ES module.

### anatomy-reveal (one object as a dissection page and a finished film)
github.com/annnguyentt/anatomy-reveal-skill (MIT; ships Anatomy's kit with credit in THIRD_PARTY_NOTICES.md). Builds one physical object from its real dimensions as convex parts, then outputs the interactive page and a silent H.264 film (3 to 60 s; 9:16, 4:5, 1:1 or 16:9; 30 fps; motion blur sized per frame). Paper look by default.

1. **Get it.** `git clone --depth 1 https://github.com/annnguyentt/anatomy-reveal-skill ~/anatomy-reveal`, read `SKILL.md` and its `references/`. `export CHROME_PATH=/usr/bin/google-chrome`, then `node ~/anatomy-reveal/scripts/new-project.mjs <dir>`. Tested 2026-11-26 in the cloud: the scaffold built the 82-part espresso example and `motion/render.mjs stills` rendered clean frames.
2. **Budget.** An object takes hours of geometry work, and the final blur render takes about 2 minutes per second of film; run it in the background. For a 10 s piece plan most of a session.
3. **Fit.** Science and history objects (an astrolabe, a printing press, an orrery, a lamp, a clock). It's geometry only: no images, no logos. Never rebuild a branded product as the subject of a video; generic or historical objects only.
4. **Sound.** The film is silent; cut it to our narration and music afterwards.

### hairline (isometric line figures)
github.com/lucasmarkes/hairline (MIT, npm `@lucasmarkes/hairline`). 33 isometric line figures in one stroke (pillars, cards, layered window, conveyor, turntable, keyboard, elevator, phone...), light and dark themes (`?theme=dark`), and a `hairline-create` skill that writes a new figure in the same style as one self-contained HTML file. Built for pointer interaction; for video, use its play `tour` (an unseen pointer walking set stops) and the fake-clock capture above.

1. **Get it.** `git clone --depth 1 https://github.com/lucasmarkes/hairline ~/hairline`. Node 22+. Build a figure page with `node ~/hairline/skills/hairline-create/build.mjs <figure>.js`, click `#play`, capture. Tested 2026-11-26: the terrain example filmed at 30 fps in under a minute.
2. **New figures.** Follow `skills/hairline-create/SKILL.md` (concept, ten rules, `look.mjs` check). Skip its step that waits for a person to pick a concept when Raul already said what he wants.
3. **Fit.** Minimal, calm B-roll and section cards for NNHC; an abstract idea as a small machine. Pair it with narration; it says nothing by itself.

### Every Frame is Code (motion-kit)
github.com/kiselas/every-frame-is-code (MIT; works as a skill for Claude, Codex and ChatGPT). A knowledge kit plus a renderer: one HTML page draws every frame (Canvas, WebGL, Three.js, GLSL), `runtime/film.js` structures long films into shots and chapters, and 18 numbered guides cover pipeline, prompting, style, easing, transitions, montage, effects, kinetic type, audio sync, Three.js, render QA, performance, long form, pixel art, chiptune and demoscene. `render/analyze.mjs ref.mp4 out/` breaks a reference video into a report and sheets (use it with style-clone, as inspiration only).

1. **Get it.** `git clone --depth 1 https://github.com/kiselas/every-frame-is-code ~/motion-kit && cd ~/motion-kit/render && npm install`. `export CHROME_PATH=/usr/bin/google-chrome`.
2. **Render.** `node render.mjs film.html out.mp4 [--draft] [--from S --to S] [--voice voice.wav] [--music track.wav] [--workers 2]`; contact sheet with `render/contact-sheet.sh`, full-size frames with `render/still.mjs`. Tested 2026-11-26: 12 s of the GPS explainer in draft took 14 s here; Google Fonts loaded fine.
3. **When to use it over Remotion.** Pure code-drawn films with shaders, particles, pixel art or demoscene looks, and long explainers built on `film.js` shots. Read `00-agent-brief.md` first (mandatory rules), then only the guides the task needs, as its SKILL.md lists. Its examples (demo, GPS, pixel) are for learning, never to re-render as ours.

### cinematic-video-skill (fact-checked documentary-style films with an original score)
github.com/mylxsw/cinematic-video-skill (MIT). A one-line brief becomes a researched motion-graphics film: brief, research (every on-screen date and number verified, post-cutoff facts searched, self-reported claims attributed), story (cold open, title, 4-6 acts with chapter cards, finale, outro), pacing (text fully shown by 40-60% of a scene, then a 3-5 s hold; cuts on bar lines), Remotion scenes, a numpy-synthesised score read from the same `timeline.json`, an in-page layout probe (clipped, overflowing or overlapping text must be 0), and delivery with a sources document.

1. **Use it as the method for any NNHC documentary on a person or a history** (for example the Conny Méndez idea): its `references/research.md` and `story-and-pacing.md` are the parts we lack. Narration and our visual rules still come from narrated-explainer.
2. **Score.** `template/tools/music.py` writes `build/music.wav` from `video/src/timeline.json` in ~5 s here (tested 2026-11-27, 72 s, levels rising per act). Its default is an upbeat corporate groove at 120 BPM; for NNHC rewrite the arrangement slower and darker before using it.
3. **Setup caveat here.** Its `setup.sh` lets Remotion download Chromium, which is blocked: point Remotion at `/usr/bin/google-chrome` (`browserExecutable`) as narrated-explainer does.

### video-motion-craft (motion case law)
github.com/vibegameengine/video-motion-craft (MIT for its own parts, Apache-2.0 for the parts borrowed from video-shotcraft; see THIRD-PARTY-NOTICES.md). Remotion plus FFmpeg and Whisper, built around rules learned from real redos ("go slower, hold longer"). Mostly overlaps video-shotcraft, which we have; read its `references/motion-laws.md` and `review-checklist.md` before a review pass when shotcraft isn't already loaded.

### teardown (3D machine simulators filmed at 60 fps)
github.com/elvarofficial/teardown (MIT, built on whaleyxbt/claude-motion): one machine as one offline HTML page (three.js), every panel and chart read from the same function that poses the parts, cutaways, camera views, and an auto tour. `render(t)` is a pure function of time, so capture is frame-exact at 60 fps and the procedural score (Python, mastered to -14 LUFS) is built on the same `timeline.json`. 3 examples: cross-plane V8, Cessna 337 landing gear, Strandbeest. Pick it over Anatomy when the machine has to run and be filmed; Anatomy for isometric figures, posters and static explodes.

1. **Get it.** `git clone --depth 1 https://github.com/elvarofficial/teardown ~/teardown`, then `cd ~/teardown && npm install`. Playwright's Chromium download is blocked in the cloud: skip `npx playwright install chromium` and run every capture with `CHROMIUM=/usr/bin/google-chrome` (check with `which google-chrome chromium`). Read its `SKILL.md` and copy the closest example (`sims/<name>-shared|-film|-live`). Outputs land in `./teardown-out` of the folder you run from.
2. **Commands.** `node ~/teardown/sims/build.mjs <name>-film`; review with `CHROMIUM=/usr/bin/google-chrome node ~/teardown/sims/capture.mjs <name>-film --size 1600x900 --dpr 1.2 --stills beats --cols 4 --out beats.png`; video with the same command plus `--out silent.mp4`; score with `python3 ~/teardown/run_sfx.py ~/teardown/sims/<name>-shared/score.py`; mux with ffmpeg; check sound with `wave.mjs`. The cloud renders on SwiftShader (software): stills are quick, a full 60 fps film is slow, so draft at lower `--dpr` and render the final once.
3. **Cost and limits.** Each new machine is custom code (kinematics, geometry, console, film script): hours, not minutes. It needs a real reference and real dimensions first; invented machines come out generic. The console layout is fixed at 1600x900 landscape, so a vertical Short needs the layout redone. Look is a light engineering studio: good for NNHC science and tech, not for the esoteric segments.
4. **Reusable on any project:** `sheet.mjs` (contact sheets per timeline beat from any mp4), `wave.mjs` (waveform with beat lines plus LUFS and true peak) and the `sfx/` procedural sound engine.
5. **Raul's defaults on top:** -14 LUFS, QA pass 4g, the review loop of its own SKILL.md before delivery.

Tested 2026-11-07 here: v8-film built in 0.1 s (811 KB) and the beat sheet captured clean with system Chrome on SwiftShader.

### vibe-knowledge-film (wordless knowledge shorts)
github.com/HeyChengC/vibe-knowledge-film (MIT; docs in Chinese): 2-5 min 16:9 knowledge films with no narrator; the viewer reads one subtitle line while the picture acts the sentence out. Its core is the explanation design: find an image a layperson recognises for each concept, draw it as itself (not dots and circles), make the verb actually happen on screen. Two looks (night and fable), a storyboard format, a Canvas engine with `seek(t)`, synthesized score and effects. Good for NNHC psychology and behaviour topics, and a strong lesson for our explainers too.

1. **Get it.** `git clone --depth 1 https://github.com/HeyChengC/vibe-knowledge-film ~/vibe-knowledge-film`; `pip install playwright numpy scipy Pillow`, then `python3 engine/get_fonts.py` once. New film: `python3 scripts/new_film.py`. Review with `python3 engine/render.py <project> --sheet 16` before rendering the whole film with `python3 engine/render.py <project>`. Tested 2026-11-04 in the cloud: fonts downloaded from GitHub and the pigeon example rendered its contact sheet.
2. **Its four example films are for learning only**; never publish them or pieces of them as Raul's.
3. **Raul's defaults on top:** Spanish subtitles (check accents render in the chosen font), facts sourced, -14 LUFS with our mastering, QA pass 3c. It is 16:9 only.

### huashu-art-motion (art styles and explainer grammars)
github.com/alchaincyf/huashu-art-motion (MIT, by Huashu; skill and references in Chinese, README in English): 36 art styles drawn and animated in code (cave painting to Gothic illumination to flat vector, with paintings redrawn from the Met's CC0 originals using each painter's brushwork), 9 explainer grammars (whiteboard, chalk maths, flat-vector science, keynote UI, finance charts, kinetic type, storytime...) and 8 parameterised clip types driven by narration. Very good fit for NNHC history, art and esoteric topics.

1. **Get it.** `git clone --depth 1 https://github.com/alchaincyf/huashu-art-motion ~/huashu-art-motion` (144 MB); read `SKILL.md`, then only the references a step names. Render: `python3 scripts/engine/render.py --out <file.mp4>`, `--stills 5,30` for check frames, `--spec clip.json` for a parameterised clip (`--audit` checks text layout). Tested 2026-11-04 in the cloud: stills of its era film rendered correctly.
2. **Not under MIT, never use:** Huashu's cartoon likeness and character frames (`scripts/engine/demos/_shared/hero/`, `long_scroll/frames/`, `assets/角色/`) and the Clawd demo. Some demos are named after famous channels (`y1_kurzgesagt`, `y2_vox`): learn the grammar, never their names, characters or identity on screen.
3. **Voice.** Its voice setup (`scripts/capabilities.py`) asks for a recording, a system voice or a cloned voice: give it Kokoro (3d) lines or Raul's recording. Skip its AI-generated character frames unless Raul asks; on the laptop ComfyUI can make them.
4. **Raul's defaults on top:** Spanish, fluid narration, facts sourced, -14 LUFS, QA pass 3c.

### pixelfx (pixel-art effects)
github.com/patch-gg/pixelfx (MIT, parts adapted from MIT projects listed in its NOTICE): 244 pixel effects as code (fire, explosions, water, ice, lightning, magic, weather, impacts, pickups, transitions), each acted out by a character, recolourable and exportable as sprite sheets. `git clone --depth 1 https://github.com/patch-gg/pixelfx ~/pixelfx`, `npm i`, then `node tools/list.mjs <words>` to search and `node tools/render.mjs fire/torch` to render (tested in the cloud 2026-11-04: 60 frames and a contact sheet). Composite the frames or sheets in Remotion or FFmpeg.

### perspective-illusion (flat-to-3D dolly-zoom loops, from simcraft)
The skill is `skills/video/perspective-illusion/` in github.com/dotslashsimran/simcraft (by Simran Sachdeva; MIT since 2026-12). Prompt-driven: Raul describes a scene, you build it in three.js from the skill's templates, choreograph the camera, review stills with him, then render. The scene needs a long axis; open landscapes or close-ups of a person don't work.

1. **Get it.** Clone the whole repo, because the skill uses `motion_check.py` from its sibling `vox-explainer`: `git clone --depth 1 https://github.com/dotslashsimran/simcraft ~/simcraft` (or `git -C ~/simcraft pull`), then `npm i` in the repo and `npx playwright install chromium`. Each project gets `three@0.170.0` and `playwright@1.60.0` plus the copied templates.
2. **Follow it.** Read `skills/video/perspective-illusion/SKILL.md` and do what it says. Start new scenes from `scramble_night.html` and replace only the scene section, keeping the camera rig, timeline and post pass.
3. **Estimate before rendering, and tell Raul.** The author's figures (about 1.5 min for the half-size preview, about 30 min per 10 s for the final) assume a GPU; here Chromium renders WebGL in software on 2 CPUs, so expect it to be several times slower. Measure instead of guessing: time one still at full size, multiply by frames (fps × seconds) and by the jitter sub-samples the renderer uses, and give Raul that number for the preview and for the final before starting either. If the final would run past an hour or two, suggest waiting for the laptop.
4. **Long renders here.** A foreground command stops at 10 minutes and background jobs die a few minutes after the reply ends, so render in chunks of frames that each fit under 10 minutes, then join them with ffmpeg.
5. **Checkpoints with Raul.** Iterate on stills (cheap here); render the preview once the scene is approved, and the final only after the preview.
6. **Raul's defaults on top:** original characters and invented brands only (copy the technique, never a reference's artwork); one accent colour; QA pass 3c on the final file.
7. **License.** No license is stated. Before using output in a monetized NNHC video, tell Raul it's a grey area and let him decide.

Not tested here yet. Record the measured still time and real render times in this section on first use.

### OpenMontage (agentic production pipelines)
github.com/calesthio/OpenMontage (AGPL-3.0: the videos made with it are Raul's; the licence only matters if he modifies it and offers it as a service). A full pipeline-driven studio with ~12 pipelines and 140 skills. Use it for its pipelines, not as a second router: Video Studio Cloud still decides.

1. **Get it.** `git clone --depth 1 https://github.com/calesthio/OpenMontage ~/openmontage`, then its setup (`python3 -m venv .venv`, `pip install -r requirements.txt`, `npm install` in `remotion-composer`). Read its `AGENT_GUIDE.md` and the chosen pipeline's manifest in `pipeline_defs/` and stage skills in `skills/pipelines/` before running anything.
2. **The two pipelines worth it for NNHC.** Documentary Montage (prompt "documentary montage ... use real footage only"): builds a CLIP-searchable corpus from Archive.org, NASA and Wikimedia Commons and cuts real clips into a timeline. Reference video: give it a link or local clip; it returns 2-3 concepts with a cost estimate before generating anything.
3. **Network here.** This workspace's shell only reaches package registries and GitHub, so archive and stock downloads will likely be refused (Wikimedia already is). Check with one small download first; if refused, tell Raul the montage pipeline needs the laptop, or ask him to attach the clips. Planning from a reference he attaches still works.
4. **Money.** Keep it on free paths unless Raul approves a cost: Kokoro (3d) or Piper for narration. Show its cost estimate before any paid step. No local video generation here (no GPU).
5. **Archive licences.** Keep its source list and put the credits in the video description.
6. **Raul's defaults on top:** narration fluid and natural; -14 LUFS with 3b; QA pass 3c.

Not tested yet.

### gsap-skills (official GSAP guidance)
github.com/greensock/gsap-skills (MIT, by GreenSock; GSAP and all its plugins are free for commercial use). Eight short skills on the core API, timelines, plugins, React and performance. Clone once to `~/gsap-skills` and read the relevant `skills/*/SKILL.md` before writing GSAP: in HyperFrames (video-director, OpenMontage), in hand-built pages, or inside Remotion. In Remotion, build the timeline paused and drive it from `useCurrentFrame()` (`tl.progress(frame / total)`), never from wall-clock time; ignore its ScrollTrigger advice for video. GSAP from jsDelivr is blocked here: load it from npm (`gsap@3.14.2`), as in the video-director section.

### motionmaxxing (polish pass for motion graphics)
github.com/Tejashmakwana/motionmaxxing (Apache-2.0; early release). Pushes motion graphics from "slide deck that moves" to designed: one idea per film, eases measured from 53 professional motion moments, cuts on motion, and scripted gates (G0-G5, `lint.mjs`) that fail corner labels, counters, held left headlines and fades everywhere. Renders HTML with Chrome and ffmpeg (Node 22+; check `node --version` and install it if older).

1. Clone to `~/motionmaxxing` and read its `SKILL.md` and `docs/KNOWN-LIMITS.md`.
2. Use it as a final polish pass or critic on a piece built elsewhere (Remotion, HyperFrames): apply its eases and run its gates, then fix in the original tool. Main builder only for launch films, brand stings or kinetic type when Raul asks.
3. Its "capture the brand from a website" step is for Raul's own brands only; never imitate a third party's brand.

Not tested yet.

### remotion-clone-video (rebuild a video as Remotion code)
github.com/crafter-station/remotion-clone-video (by Crafter Station; the repo states no licence). Probe the source, extract frames at 10 fps, storyboard every scene, sample exact colours, crop only what can't be code with real alpha via its `scripts/alpha_floodfill.js`, build one Remotion component per scene from its 15 recipes (`references/animation-recipes.md`), then compare stills against source frames until they match.

1. Clone to `~/remotion-clone-video` and follow its `SKILL.md` (its loops assume zsh `${=var}`; here use plain bash word-splitting).
2. Best uses: making Raul's own intros, stings and separators editable as code, and studying a piece's craft before making an original one.
3. A clone of someone else's piece stays a study: never publish another creator's logo, music or identity. Credit the source in the report.
4. Not for live-action footage: that's style-clone. Keep clones under about 90 s here (Remotion renders slowly without a GPU).

No licence is stated: tell Raul before using it in a monetized NNHC video. Not tested yet.

### video-director (direct a short with option rounds and a storyboard page)
github.com/SallyRS/video-director (MIT, by Sally Slater; very new, first public version 2026-11): a Claude Code skill that directs 6 s to 3 min films from brief to render, built with HyperFrames (HeyGen's HTML-to-video engine, Apache-2.0, `npx hyperframes`). It covers 8 film types, each with its own defaults, films to study and a "default versus better" table. It has 57 animation styles and rules for text size, position, reading time and motion that it measured from real films. Nothing is animated before Raul approves it as stills, and every visual decision is a pick from 2-3 real options. Its strongest pieces are:
- a single HTML storyboard page where Raul flips frames, zooms and pins numbered notes, then copies them back;
- a motion spec with a named move, timing and easing for every change;
- music fitted to the cut on bar lines;
- render checks for both sides of every cut, choppy motion, text size and reading time by role, and continuity.
Use it when Raul wants to direct the film himself, decision by decision. cinecode is the alternative for a cinematic finish, and `narrated-explainer` stays the default for NNHC explainers.

1. **Get it.** `git clone --depth 1 https://github.com/SallyRS/video-director ~/video-director`; read `~/video-director/skills/video-director/SKILL.md` and the references each stage names. Its scripts are in `skills/video-director/scripts/` (`build_storyboard.py`, `check_render.py`, `fit_music.py`, `check_sources.py`...). `npx hyperframes init` installs HyperFrames' own skills (hyperframes, hyperframes-cli, hyperframes-registry, media-use); read them before writing composition HTML.
2. **Send the review pages as files.** Its storyboard and options pages are single HTML files that keep Raul's notes in his browser. Send them with SendUserFile and ask him to paste back the notes he copies.
3. **Skip or ask first.** Its live-action story ads rely on paid generated footage (Higgsfield); offer the `ai-video` briefs instead unless Raul has it. The motion watch (`watch_cut.py`) sends the cut to Google's Gemini with Raul's key, so ask before using it. HyperFrames' MusicGen music fallback is non-commercial: never use it. Its paid extras (Pro templates, cloud render, HeyGen credits) are only used if Raul asks.
4. **Voice and music.** Narration: Kokoro (3d) lines, or Raul's recording. Music: Suno (his paid plan) or his own tracks, fitted with its `fit_music.py`. Effects: real-sfx with sounds he owns or CC0 and CC BY, logged in its sources list.
5. **Raul's defaults on top:** Spanish or English as asked, fluid narration, facts sourced, -14 LUFS with our mastering, QA pass 3c.
6. **Cloud.** Re-tested 2026-12-13 on HyperFrames 0.10.40 (Apache-2.0; needs Node 22.19 or newer, and this sandbox has 22.23): only `export HYPERFRAMES_BROWSER_PATH=/usr/bin/google-chrome` is needed now. The compiler fetches GSAP from its own mirror, so the old vendored-GSAP fix is no longer required (keep it as a fallback if a render fails on GSAP). `npx hyperframes init NAME -e warm-grain --non-interactive` then `npx hyperframes render -o out.mp4` gave 10 s of 1080p in 23 s (screenshot capture on software GL; heavy compositions can stall here, so send those to Colab). givemotion is about twice as fast here for plain motion graphics. Newer pieces worth knowing: `npx hyperframes check` (lint, runtime, layout, motion, contrast) and `snapshot --at 1,3,5` before every render; `init --audio voz.mp3 --language es` transcribes locally with Whisper into `transcript.json` for word-timed captions (needs the Whisper model download, which may be blocked here; on the laptop it works); `hyperframes update` refreshes the CLI and its skills. Paid or off-limits without Raul's yes: avatar video through HeyGen (about USD 6 a minute at 1080p), `hyperframes auto` when it transcribes on HeyGen's speech model, and the Pro skills; `/reverse-any-video` rebuilds someone else's video, which our no-imitation rule rules out except for Raul's own old videos.
   Earlier test, 2026-11-06 on 0.9.19: the swiss-grid example rendered 10 s of 1080p in 28 s after vendoring GSAP. The storyboard page built from test frames and works. Not tested yet: a whole film through the skill, `check_render.py`, and real-sfx, which needs FFmpeg with `drawtext` and `rubberband` (check `ffmpeg -filters` first).

### motionforge (100 styles, 3D templates and faceless presenters)
github.com/aykutucesai/motionforge (MIT, by Aykut Üçeş; first public version 2026-11; bundles no third-party code, fonts or models): a set of agent skills (`motion-director` leads, plus `script-and-hooks`, `voice-and-timing`, `style-library`, `brand-kit`, `faceless-ugc`, `qa-review`) that turns a request into a checked MP4 through fixed stages: brief, hook and script, voice, word timing, style and brand, scenes, QA, delivery. Scenes run on HyperFrames by default (Remotion or a canvas engine when they fit better). Its pieces worth having:
- 100 styles in 20 categories, each a full spec (palette, type, layout, motion, edit rhythm, sound, signature scenes). For NNHC the documentary ones fit best: `archival-newsreel`, `history-map-campaign`, `cosmos-scale`, `true-crime-board`, `interview-doc`.
- 3D templates in three.js, all frame = f(time): globe with arcs, product turntable, city pin, house build, tactics pitch, 3D bars.
- Faceless routes made in code and free: a 3D presenter (`character-3d`, five presets) or Raul's own photo or illustration as a talking puppet (`photo-avatar`), mouths driven by the voice-over, with a lip-sync offset check. Paid AI avatars (fal.ai, Wiro) only after its cost estimate and Raul's yes. Avatars of real people need their consent.
- Script rules in 10 languages, Spanish included (pacing, numbers read aloud, hook patterns, banned phrases), and a QA stage with an independent critic.
Use it for a Short in one of its ready styles or a faceless video with a presenter. cinecode and video-director cover similar ground; when two fit, show Raul the style previews and let him choose.

1. **Get it.** `git clone --depth 1 https://github.com/aykutucesai/motionforge ~/motionforge`; read `AGENTS.md`, then `skills/motion-director/SKILL.md`, and the other skills as its stages name them. Style previews: `skills/style-library/styles/README.md`.
2. **Spanish.** Its Spanish file (`skills/script-and-hooks/i18n/es.md`) defaults to "tú", writes "vídeo" and reads prices in euros: switch to the register Raul chose for NNHC and to Argentine usage, and keep his rule against clipped, repetitive AI rhythm.
3. **Voice.** Kokoro through `kokoro-onnx` (3d): its own `pip install kokoro` downloads from Hugging Face, which is blocked here; or Raul's recording. Paid TTS (ElevenLabs, OpenAI) only after its cost gate and his yes. Word timings need faster-whisper, blocked here: its `word_timings.py` falls back to segment mode, or time from our sentence-by-sentence voice lines.
4. **Licences it flags.** GSAP is installed from npm (its own free licence). Remotion is free for individuals and companies up to 3 people. Piper voices each carry their own licence: read the model card before using one on the monetized channel.
5. **Raul's defaults on top:** facts sourced (it lists the claims to verify; check them), -14 LUFS with our mastering, QA pass 3c.
6. **Cloud.** Tested 2026-11-08: set up scenes with its own `engines/hyperframes/scripts/new-scene.sh <name> --dest <dir> --template <path> --three` after `npm i gsap@3.14.2 three@0.170.0 @fontsource/inter @fontsource/instrument-serif @fontsource/jetbrains-mono world-atlas topojson-client` in the working folder (the script copies GSAP, three.js and fonts locally, so nothing loads from a CDN), then `export HYPERFRAMES_BROWSER_PATH=/usr/bin/google-chrome` and `npx hyperframes render <scene> --output out.mp4`. The `cosmos-scale` (3D Earth and Moon to scale) and `archival-newsreel` styles rendered correctly at 1080x1920 in about 20-30 s each. Copying a style folder without that script gives a silent, motionless video. Not tested yet: a whole job through `motion-director`, the 3D presenter and the photo avatar.

### sweety-handdraw-video (whiteboard videos drawn by hand while narrated)
github.com/threerocks/sweety-handdraw-video (MIT, by threerocks / LeiLiu, v3.0.2, very active; docs and skill in Chinese). A topic, article or story becomes a narrated video where an on-screen hand (six arm presets or pen only) sketches each illustration, traces its line art stroke by stroke, erases the sketch, colours it light to dark with a marker, and handwrites titles. It plans the storyboard from the real voice timing (strokes per second per image), rejects images too complex for their window, checks subtitles against the voice, and has 22 transitions, named camera moves, charts, maps and formulas as overlays. It vendors huashu-art-motion (already ours) and an MIT director method. Different from Animate and huashu: those draw procedurally; this one draws a given illustration the way a person would. Good for NNHC fables, psychology and "why we do X" explainers.

1. **Get it.** `git clone --depth 1 https://github.com/threerocks/sweety-handdraw-video ~/sweety`; the skill is `~/sweety/skills/sweety-handdraw-video/`. Python deps in their own venv: `python3 -m venv ~/sweety-venv && ~/sweety-venv/bin/pip install -r scripts/requirements.txt`; run every script with `~/sweety-venv/bin/python` and FFmpeg 7 first on PATH (section 3). Read its `SKILL.md`, `references/runtime-contract.md` and `references/production-kit.md`; commands are `scripts/handdraw_video.py doctor|build|render|verify|finalize JOB`.
2. **Spanish.** Set `"language": "es"` in `job.json`; Latin text is handwritten by tracing the font's glyphs. Its defaults are Simplified Chinese and 1280x1920 (2:3); set Spanish, the size Raul wants and his register.
3. **Images.** It needs an illustration per shot (line art first, then a coloured edit registered to it with `line_first.py`). There is no image generation here: Raul attaches the art, or it is drawn on the laptop (ComfyUI, or its `codex_image.py` through Codex on his ChatGPT plan). Follow its art-direction records and image gates; they block the build if skipped.
4. **Voice.** Its engines (VoxCPM2 on MLX, VoiceStudio) are Apple-only or local services, and `align.py` transcribes with mlx-whisper. Here: one Kokoro WAV per beat (3d, resampled to 48 kHz), and for a beat with several sentences generate them separately and write `caption_cues` from their lengths (the build refuses long subtitles otherwise). Master the final mix (3b).
5. **Skip:** the `waner-brush` hand (inspired by a game character, third-party rights) and its two "realistic" voices (their references aren't distributed). Never clone a public figure's voice.
6. **Raul's defaults on top:** facts sourced, -14 LUFS, QA pass 3c. It writes an AI-generated mark into the file; label the video as AI-assisted on YouTube when required.

Tested 2026-11-08 here: its offline smoke test passed (15 s), and a 13 s Spanish 1080x1620 clip (handwritten title, an hourglass traced and coloured, Kokoro voice) built and rendered in about 30 s. The gates worked: it refused an image that needed 4.3 s in a 3.1 s window and an over-long subtitle. Not tested: a full production job with its art-direction records.

### line-art-animation (ink figures and living scenes in SVG)
github.com/JDhruv14/line-art-animation (MIT, by JDhruv14; first public version 2026-11-10, v0.1, one author). A skill plus four dependency-free TypeScript modules: `ink.ts` (pen strokes, limbs drawn as two open strokes, the style's signature), `gait.ts` (walk, shuffle and run solved from the legs, so feet stay planted and the hip rises over each step), `motion.ts` (springs, pendulums, pointer wind, keyed sequences) and `daynight.ts` (a palette for any time of day: dark ink on warm paper by day, pale ink on indigo with glowing windows at night). Two examples: a walker in about 150 lines and a full village street. It only makes the picture: no voice, captions or story. Use it for loops, channel intros, ambient backgrounds under narration and small living scenes for history or culture segments; composite it in Remotion or FFmpeg. Animate and sweety draw in other ways; this is the one for characters that move.

1. **Get it.** `git clone --depth 1 https://github.com/JDhruv14/line-art-animation ~/line-art`, `npm i` (Node 22.18+). Read `SKILL.md`, then the reference each step names (`style`, `motion`, `scenes`, `verify`, `video`). Copy `lib/` into the project; Vite + TypeScript, no framework.
2. **Follow its workflow.** Show one figure or one corner to Raul and get a yes before building the rest; it says a whole set built at once comes back generic.
3. **Render.** `npx vite --port 5173` in the background, then `CHROME=/usr/bin/google-chrome node scripts/capture.ts "http://localhost:5173/<page>/?debug&capture" out 900 30 1920 1080` and `ffmpeg -framerate 30 -i out/f%04d.png ...`. Capture advances exactly one frame per screenshot, so the result doesn't depend on machine speed.
4. **New means new.** Its village is a Japanese street with its own characters: study it, don't publish it. Its `clip.ts` and `frames.sh` measure a reference clip's timing and poses; use them only to learn how a movement works, never to copy another creator's characters or scene.
5. **Raul's defaults on top:** his palette and accent colours, safe zones for vertical, QA pass 3c.

Tested 2026-11-10 here: the walker captured 120 frames at 720p in 6 s; the village (morning to night and back) took 2 min 50 s for 12 s at 1080p, so a heavy scene costs about 0.5 s per frame on this CPU. Gait, lit windows and night palette came out clean.

### video-editor-architect (Spanish reel editor trained on Raul's own style)
github.com/Hainrixz/video-editor-architect (MIT, by Enrique Rocha; keep its NOTICE and credit if redistributed). Edits Raul's raw talking-head takes into vertical reels with a style profile learned from his own published reels and refined by every correction he makes. The full pipeline (whisper.cpp large-v3 transcription, face tracking) is laptop work: its models come from Hugging Face, blocked here. See the `video-studio` section for the whole flow. What works here: `npm ci`, its test suite, `validar.ts` and rendering an edit (`edicion-vN.json`) that already exists, for example one started on the laptop.

1. **Get it.** `git clone --depth 1 https://github.com/Hainrixz/video-editor-architect ~/vea && cd ~/vea && npm ci`; `uv venv .venv --python 3.12` and `uv pip install --python .venv/bin/python fonttools==4.63.0 skia-pathops==0.9.2` (exact versions), then `sh biblioteca/fuentes/preparar.sh`.
2. **Render.** `npx remotion render src/index.ts Reel out.mp4 --props=<edicion-vN.json> --browser-executable=/usr/bin/google-chrome` after `npx tsx herramientas/validar.ts <edicion-vN.json>`. It asks for Node 24; Node 22 rendered fine here.

Tested 2026-11-13 here: 1429 tests passed; a 5 s Spanish test edit (2-3 word subtitles, a keyword card, a sticker) rendered at 1440x2560 in about 25 s with accents correct, and the validator caught a sticker without the white border its rules ask for. TikTok Sans and Instrument Sans prepared; Inter stopped on a checksum mismatch on Linux (the subtitles don't use it).

### OpenFilm (film as one HTML file, with a real editor)
github.com/openfilm/openfilm (MIT code; the OpenFilm name and logo are trademarks, so don't name a fork or product after it; launched 2026-11. On 2026-12-13 the GitHub repo was no longer public, but the npm package lives on, MIT, 0.5.5 on 2026-12-10: install from npm and read what it prints). A film is a folder with `film.html`: tracks (`<section>`) of clips (pages, video, stills, sound) styled with CSS. Each page is a web page with `window.film = { frame(t), duration, ready }`; the one rule is that the same `t` always draws the same picture. No framework, so three.js, canvas, SVG, CSS and GSAP all work. Studio is a local editor in the browser: move, scale and restyle anything inside a page, trim and cut on the timeline, edit subtitles, save named versions; it exports MP4, GIF, stems, subtitles, transparent video and the timeline for Final Cut, Premiere and DaVinci. Its library (music, SFX, transitions, effects, filters, text, stickers, templates) is CC0, free for commercial use with no credit, so it suits the monetized channel. `look` draws every frame twice in shuffled order and flags any that differ, plus page errors, missing fonts or sounds and text cut off by the frame. Overlaps HyperFrames; pick OpenFilm when Raul wants to edit the result himself, HyperFrames when it stays in code.

1. **Get it.** `npm i openfilm@latest` in a work folder (or `npx -y openfilm@latest`); read what `openfilm` prints, then `openfilm skill edit`, `media`, `canvas` as needed.
2. **Browser here.** Its Chromium download is blocked: `mkdir ~/pw && for d in /opt/pw-browsers/*; do ln -sfn $d ~/pw/$(basename $d); done`, then link the revision it asks for (`grep -A3 chromium-headless-shell node_modules/playwright-core/browsers.json`), e.g. `ln -sfn /opt/pw-browsers/chromium_headless_shell-1243 ~/pw/chromium_headless_shell-1228`, and `export PLAYWRIGHT_BROWSERS_PATH=~/pw`. `openfilm doctor` should then show the browser (software WebGL).
3. **Render.** `openfilm render --loudness=-14` in the film folder; `openfilm look` before delivery. Pages must not load from jsDelivr here: vendor three.js and GSAP from npm (the `one-prompt` example loads three from jsDelivr and won't render here as is).
4. **Library here.** `openfilm get music-search --prompt ...` lists matches, but the files download from its server, blocked here: take music and SFX on the laptop. Generated voice, music, images and video need Raul's own keys or an OpenFilm sign-in: cost and his yes first. Voice here stays Kokoro (3d).
5. **Skip** `openfilm/skill-replicate` on another creator's video: never imitate another creator. On Raul's own videos it's fine.
6. **Raul's defaults on top:** facts sourced, -14 LUFS (its flag or 3b), QA pass 3c.

Tested 2026-11-13 here: a 6 s vertical Spanish title page (word-by-word entrance, accents and ¿) rendered at 1080x1920 in 14 s, and `look` confirmed same t, same picture. Not tested: Studio, the library downloads, the examples.

### AI Video Factory (topic to a narrated YouTube episode)
github.com/ersinkoc/ai-video-factory (MIT, by Ersin Koç, v0.6, one author, very active; part of the docs in Turkish). A pipeline from a topic to a finished episode, with approvals in a web Studio. Production is laptop work: see the `video-studio` section. Here only `pnpm ys render-demo` works (a synthetic 10 s episode, no paid calls), useful to check an install.

1. **Get it.** `git clone --depth 1 https://github.com/ersinkoc/ai-video-factory ~/avf && cd ~/avf && npx -y pnpm@11.25.0 install --frozen-lockfile`. It asks for Node 24; Node 22 worked here.
2. **Browser here.** Remotion's own download (remotion.media) is blocked and `/usr/bin/google-chrome` crashes in it: `export YS_BROWSER_EXECUTABLE=$(ls /opt/pw-browsers/chromium_headless_shell-*/*/chrome-headless-shell | head -1)`.
3. **Demo.** `npx -y pnpm@11.25.0 ys render-demo`, then `ys episode approve <id> preview` and `ys episode run <id> --only render` (about 45 s).

Tested 2026-11-13 here: the demo rendered at 1920x1080 with captions. Its content is test patterns, not a quality sample. No real episode was made.

### rea-video (how a video was made, shot by shot)
github.com/JuneYaooo/rea-video (Apache-2.0, by JuneYaooo, very active; skill and CLI messages in Chinese, reports in English with `--lang en`). `rea-video decompose` cuts a video into shots and judges each one: filmed (setups, framing, camera moves, lighting), AI-generated, avatar, 3D, code or template, screen recording. It also logs every subtitle and styled text line with times (exports SRT/ASS), stickers, cut rhythm, voice versus music, music BPM, where each sound effect lands, and separates stems (voice, music, original). Output: `report.html`/`report.md` for Raul, `VIDEO.md` for an agent, `storyboard.jpg`, stems.

Use it next to `style-clone`: style-clone measures the editing and look; rea-video says how each shot was produced. Good for studying a reference before making something original, and for checking Raul's own videos.

1. **Get it.** `git clone --depth 1 https://github.com/JuneYaooo/rea-video ~/rea-video && python3 -m venv ~/rea-venv && ~/rea-venv/bin/pip install -e "~/rea-video[ocr]"`. Read `skills/rea-video/SKILL.md`.
2. **Run.** `~/rea-venv/bin/rea-video decompose <video> -o <dir> --lang en --no-asr` (its local speech recognition doesn't do Spanish; add an SRT if Raul has one). FFmpeg 7 first on PATH (section 3).
3. **Be its eyes.** Without a vision model it judges from pixel statistics only (confidence about 0.55). Run `rea-video review`, look at the flagged shots yourself, and merge with `apply-review`. Its VLM option (Gemini, Doubao, GPT-4o) uses Raul's key and sends the frames out: ask first.
4. **Never remake another creator's video.** Skip `remake`, `code-remake`, `remake-plan`, `remake-run` (paid, through capsule-cinema), `drive` and `capsule-*` on someone else's video. Take the lesson (lighting, rhythm, technique) and make an original piece. On Raul's own videos, everything is fine.

Tested 2026-11-17 here: its 67 s 3D explainer sample took 5.6 min on 2 CPUs; verdict 91% 3D, 29 shots, 41 subtitle lines, 110 BPM, 6 sound effects, stems separated (the models downloaded fine).

## 4. Output defaults

- YouTube (NNHC): 1920×1080, 30 fps. Shorts/Reels/TikTok: 1080×1920, 30 fps, text inside the central safe area (avoid top 250 px and bottom 400 px).
- Default length unless told: Shorts 30-45 s.
- **Every Short, Reel or TikTok opens on a cover frame.** Besides following the channel's brand kit, frame 0 must work as the cover on its own: a clear subject and a short title readable on a phone, inside the safe area (so it survives the profile grid crop). No black, fade-in or half-finished animation on that frame. Make it the first beat of the hook rather than a separate title card. Also export it as a PNG next to the MP4, and check it in QA.
- Narration and on-screen text: fluid, natural phrasing, not clipped AI rhythm. Spanish or English per request.
- Check 3-4 key frames before every full render. Master audio per 3b before muxing; run 3c on the final file. Send the MP4 with SendUserFile.
- **After every finished 16:9 video, remind and ask about Shorts/Reels.** Always, in the delivery message: does the user want Shorts, Reels or TikTok clips from it? Propose 2 or 3 moments with their timecodes, each able to stand on its own, reframed for 9:16 rather than just cropped. Make none without a yes. If it is left for later, write it as pending in the brief and remind them when the video comes up again. This does not apply when the video itself is a Short or Reel.
- **After every finished 16:9 video, remind and ask about Shorts/Reels.** Always, in the delivery message: does the user want Shorts, Reels or TikTok clips from it? Propose 2 or 3 moments with their timecodes, each able to stand on its own, reframed for 9:16 rather than just cropped. Make none without a yes. If it is left for later, write it as pending in the brief and remind them when the video comes up again. This does not apply when the video itself is a Short or Reel.
- If the project should be finished later on the laptop (voice, captions, AI shots), say what's pending and keep the source files (Remotion project, scripts, stems) so they can be moved over.

## 5. Handoffs to existing skills

Script/hook: `short-form-video-script`, `hook-writer`, `youtube-shorts`. Thumbnails: `thumbnail-design`. Captions craft: `captions-and-clipping`. Voice direction: `ai-voiceover`. Music: `suno-v6`. Publishing metadata: `youtube-publishing-and-metadata`. Use them for the words and strategy; this skill owns the building and rendering.

### CinemaOS handoff (llamada a CinemaOS)

**Fuente de dirección:** la skill instalada `cinemaos-produccion`. Cargá su entrada vigente cuando haga falta resolver la puesta en imagen de un guion o una idea. En un entorno con activación de skills, usá esa función para pedir `cinemaos-produccion`. Si el entorno trabaja con archivos, leé el `SKILL.md` vigente de esa skill y las referencias que indique. En un proyecto configurado con ambos archivos, usá el CinemaOS que el proyecto identifique como fuente.

### Qué le pasa Video Studio

- Guion o idea, audiencia, formato, duración, estética fijada y los materiales inspeccionados.
- Inventario de la sesión y rutas pertinentes del router activo. Marcá qué herramientas y entradas están verificadas, pendientes o no disponibles.
- Pedile a CinemaOS que defina la función de cada bloque y el soporte visual que la cumple, con una justificación y un criterio de prueba. Esta llamada termina en un encargo de dirección; Video Studio retoma la ejecución después.

| ID y tiempo | Función narrativa | Soporte y acción visible | Recursos, evidencia o procedencia | Prueba observable |
|---|---|---|---|---|
| B01 · estimado | Qué debe entender o sentir el público | Qué ve al entrar, qué cambia y qué ve al salir | Referencia, material, dato o condición por confirmar | Cómo comprobar la intención con la prueba más pequeña razonable |

### Qué retoma Video Studio

Validá la ruta con tu inventario y las recetas de tu versión. Registrá herramienta primaria, alternativa viable y prueba previa al render. Si el soporte propuesto requiere algo no disponible, conservá su función y adaptá la ejecución. Usá el encargo recibido si CinemaOS ya lo produjo en este trabajo. Una edición técnica definida, como recorte, conversión o reencuadre, entra directamente a su ruta.

Si `cinemaos-produccion` no está disponible, señalalo. Podés preparar una recomendación provisional con la tabla del Studio o continuar una ejecución ya especificada. El próximo encargo creativo vuelve a cargar la skill cuando esté disponible.