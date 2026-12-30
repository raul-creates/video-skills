---
name: "video-studio-cloud"
description: "Video production in a cloud sandbox, when the session is not running on Raul's Windows laptop. Use to direct, build, edit, and render explainers, Shorts, motion graphics, and 3D with CinemaOS and the tools available in the session. On the laptop use video-studio instead."
---

# Video Studio (cloud)

> **Read it whole.** Antigravity preloads only the first 24,000 bytes of a skill and cuts the rest. If you can't see the line `End of SKILL.md` at the bottom, open this file from disk and read on in parts (at most 800 lines or 45 KB each) before choosing a route. Search the files in `references/` for the section you need and read only that part.
> **Portability.** Written for Claude; this copy is adapted for ChatGPT, Codex, Antigravity and Gemini. Source and latest version: https://github.com/raul-creates/video-skills (folder `gpt/`). Where the text still names a Claude tool, translate it:
> questions to Raul = ask in chat, short options he can pick; "send the file" = give him the file (a download link in ChatGPT, the saved path in Codex and Antigravity);
> an "artifact" = one self-contained HTML page: hand over the .html file (claude.ai artifact links open only for Raul);
> `~/.claude/skills` = this platform's skills folder (Codex: `~/.agents/skills`, on Windows `%USERPROFILE%\.agents\skills`; Antigravity: `~/.gemini/config/skills`, on Windows `%USERPROFILE%\.gemini\config\skills`, or `.agents/skills` inside one project);
> `claude mcp add` = `codex mcp add <name> -- <command>` (or a `[mcp_servers.<name>]` table in `~/.codex/config.toml`, `args` as a list); in Antigravity, an entry under `mcpServers` in `~/.gemini/config/mcp_config.json`;
> a Claude Code plugin (`/plugin install ...`) doesn't install here: clone its repo and read its SKILL.md files directly.
> "Claude in Chrome" = this platform's browser tool in Raul's own signed-in browser, or else give him the model, settings and prompt to paste;
> the Adobe connector's tools, when this platform doesn't have them = search stock.adobe.com/free in the browser with the same filters;
> Skills named in backticks that aren't installed here (`suno-v6`, `hook-writer`, `ai-video`, `flux`...): do that part yourself.
> Licences, the channel rules and the no-likeness rules are the same on every platform.

Raul describes a video; you pick the tools, build it, and send the MP4. This is the cloud-only version for when he's away from his laptop. Everything here runs on CPU in the cloud workspace. Render discipline: one source file and one render per scene, join scenes with `ffmpeg -f concat -c copy` (same codec, size and fps), look at 3-4 frames of each scene before the full render, and never re-encode a file twice.

**Check first:** if `uname` reports Windows/MINGW or `nvidia-smi` works, you're on his laptop; use the `video-studio` skill instead, since it has the GPU routes.

## 0. Which sandbox you're in (ChatGPT, Codex cloud, Gemini app)

Section 1 describes the Claude cloud sandbox this skill was tested in. ChatGPT's and Codex cloud's differ, so probe once before routing:

```bash
python3 -V; node -v; ffmpeg -version | head -1; which chromium chromium-browser google-chrome
nproc; free -g; df -h . | tail -1
pip download --no-deps -q -d /tmp/p pillow && echo PIP_OK
npm view remotion version && echo NPM_OK
git ls-remote https://github.com/remotion-dev/remotion HEAD >/dev/null && echo GITHUB_OK
```

- **npm, pip and GitHub work** (Codex cloud with internet access on in the environment settings, ChatGPT agent mode): the routes work as written; install as section 3 says.
- **No package network** (ChatGPT's usual code tool): only what is preinstalled, usually Python with Pillow, NumPy, matplotlib, OpenCV and often ffmpeg. Routes that still work: frames drawn in Python (NumPy or Pillow, piped to ffmpeg), matplotlib animations, ffmpeg filters, cutting and mastering. Remotion, Playwright capture, Manim, Kokoro and anything cloned from GitHub wait for Codex on the laptop (`video-studio`). Tell Raul in one line which route can't run here and offer the closest one that can.
- **No code tool at all, or one that can't write video** (often the case in the Gemini app): do the script, the direction plan and the prompts, and leave the render for Antigravity or Codex on the laptop.
- Keep test renders short (720p, a few seconds); downloads from ChatGPT have size limits.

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

CinemaOS recommends the visual support in section 1a. Use these two short rounds when Raul wants to explore a look or when an unresolved style choice would materially change the piece and he has kept that decision. Ask one short question with options per round. With a fixed look, a reference or "elegí vos", continue with the viable recommendation. When unattended, state the chosen treatment and assumption in one line. Offer options supported by this session or label their dependencies.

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

## Moved to reference files

- `references/setup.md`: 3. Setup (open it and read only the subsection the route needs).
- `references/toolkits.md`: Outside toolkits (open it and read only the subsection the route needs).

Section references such as 3b or 3g point into those files.

## 4. Output defaults

- YouTube (NNHC): 1920×1080, 30 fps. Shorts/Reels/TikTok: 1080×1920, 30 fps, text inside the central safe area (avoid top 250 px and bottom 400 px).
- Default length unless told: Shorts 30-45 s.
- **Every Short, Reel or TikTok opens on a cover frame.** Besides following the channel's brand kit, frame 0 must work as the cover on its own: a clear subject and a short title readable on a phone, inside the safe area (so it survives the profile grid crop). No black, fade-in or half-finished animation on that frame. Make it the first beat of the hook rather than a separate title card. Also export it as a PNG next to the MP4, and check it in QA.
- Narration and on-screen text: fluid, natural phrasing, not clipped AI rhythm. Spanish or English per request.
- Check 3-4 key frames before every full render. Master audio per 3b before muxing; run 3c on the final file. Give him the MP4 as a file.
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

End of SKILL.md
