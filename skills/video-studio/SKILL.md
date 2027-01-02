---
name: "video-studio"
description: "Video production on Raul's Windows laptop with GPU. Use to direct, build, edit, and render videos with the local tools, including CinemaOS for visual treatments, when the session runs on that laptop. In cloud sessions use video-studio-cloud instead."
---

# Video Studio (laptop, full power)

Raul describes a video; you pick the tools, build it, and send or save the MP4. This version runs in a local Claude Code session on his Windows laptop, with the GPU and the open internet. Also follow the `video-making` skill for render discipline (one file per scene, concat with `-c copy`, check frames before the full render).

**Check first:** if `uname` shows plain Linux with no `nvidia-smi` (the cloud workspace or the desktop app's Linux VM), you're not on the laptop; use `video-studio-cloud` instead.

## 1. The machine

Windows laptop, RTX 3050 with 4 GB VRAM, 64 GB RAM. Commands run in Bash (Git Bash) on Windows: use forward slashes, `/c/Users/hp/...` paths, and `python` or `py` rather than `python3` (check which exists). Desktop doesn't read PowerShell profiles, so anything missing from PATH must be added to the Windows environment variables, then the desktop app restarted.

Projects: `C:\Produccion\<CANAL>\<id>` (`/c/Produccion/...`), one folder per video, created and archived with the `produccion-videos` skill (a separate skill, Raisen's shared system: channels in its `canales.json`, ABRAZO first; archive to Google Drive `G:\Mi unidad`). Start every new video with its `nuevo` command, never by making a folder by hand; for a video already in progress elsewhere, use its `adoptar`. Inside a project:
- `01_guion`: script, notes, SRT.
- `02_assets`: footage, stills, generated clips (Flow, ComfyUI, Higgsfield). Camera footage stays in Drive, in the channel's `5 Crudos\Cámara\<aaaa-mm>`; copy what the video uses into `02_assets`.
- `03_audio`: voice, music, stems, SFX.
- `04_proyecto`: the editable build (Remotion, Manim, Blender, HyperFrames, a cloned toolkit's project).
- `05_renders`: scene renders, drafts, contact sheets. Not archived, because they can be regenerated.
- `06_final`: the delivered MP4 and the thumbnail, and nothing else. Archiving takes this as the final.

Tools folder: `C:\Users\hp\Videos\studio` (`/c/Users/hp/Videos/studio`) keeps only shared tools: the `_<toolkit>` clones below, `ENVIRONMENT.md`, `_styles`. No new projects go there. Raul's footage lives under `Videos` (OBS recordings in `Videos\OBS`, captures in `Videos\Captures`).

4 GB VRAM reality: image models (SD 1.5, SDXL, Flux GGUF Q4) work with `--lowvram`, slowly; small video models (Wan 2.1 1.3B class) only with offloading and short clips; Wan 2.2 TI2V-5B (Apache-2.0, text or image to video) as GGUF in ComfyUI with the ComfyUI-GGUF node: Q3_K_M (2.6 GB) or Q4_K_M (3.4 GB) in `models/unet`, the umt5-xxl text encoder in fp8 kept on CPU, the Wan 2.2 VAE, `--lowvram`; start at 480p and 2-3 s (24 fps), and try the Turbo GGUF for fewer steps; expect tens of minutes per clip; the Wan 2.2 A14B models (27B MoE) don't fit; Whisper large-v3 int8 and Qwen3-TTS 0.6B fit. The 64 GB RAM makes CPU offloading viable. Warn Raul before promising anything heavier. When the laptop can't deliver photoreal generated footage, use Google Flow through flow-mcp (4t) on his AI Plus credits; Higgsfield (4s) and the cloud-model briefs (`ai-video`, `kling`, `veo-3`) are the other paid routes.

## 2. First run on this machine (inventory, then install only what's missing)

Raul already has a working Whisper here (he has used it from Codex). Find and reuse it before installing anything:
```bash
nvidia-smi | head -15
which python py node npm ffmpeg git blender 2>/dev/null; python --version; node --version
python -m pip list 2>/dev/null | grep -iE "whisper|torch|ctranslate|manim|librosa|numba|pedalboard|pyloudnorm|opencv"
python -c "import torch; print(torch.__version__, torch.cuda.is_available())"
ls /c/Users/hp/.codex 2>/dev/null   # Codex config may show how Whisper was set up
ls -d /c/Users/hp/lemo-opuscar 2>/dev/null   # Lemo-Opuscar may already be cloned here
```
Write what you find into `/c/Users/hp/Videos/studio/ENVIRONMENT.md` (versions, which Whisper variant and model, CUDA working or not) and read that file at the start of later sessions instead of re-checking everything.

Install only what a job needs, telling Raul what and where first:
- FFmpeg: `winget install Gyan.FFmpeg` (then reopen the app so PATH updates).
- Node LTS: `winget install OpenJS.NodeJS.LTS`.
- Python libs: `python -m pip install manim librosa pedalboard pyloudnorm opencv-python numba soundfile scipy auto-editor taichi kokoro-onnx demucs`.
- JS libs per project: `npm i d3 @react-three/drei three-custom-shader-material @mojs/core two.js --legacy-peer-deps`.
- Manim LaTeX (only for MathTex): `winget install MiKTeX.MiKTeX`.
- PyTorch with CUDA, if missing: pick the wheel index matching the driver's CUDA version from `nvidia-smi` (e.g. `--index-url https://download.pytorch.org/whl/cu124`).

These Windows install steps are untested on this laptop. Verify each one the first time and correct this skill (via a proposal to Raul) when something differs.

## 2a. CinemaOS · Choose visual support from the script

When a script or idea needs a visual treatment, load the installed `cinemaos-produccion` skill and read its current instructions after the laptop inventory. Send it the script, constraints and the pertinent candidates from this router. Follow the CinemaOS handoff (the section "CinemaOS handoff" at the end of this file) to get a visual brief. Use the laptop routing notes (the section "CinemaOS laptop routing notes" at the end of this file) to confirm the builder and fallback. For production, test the critical visual beat first. For planning, report pending capabilities.

Keep any given visual treatment or channel brief. If CinemaOS already supplied a brief, reuse it and check the tools on this machine. For a trim, conversion or other specified technical edit, go directly to that route.

## 2b. When Raul wants to choose a style

CinemaOS recommends the visual support in section 2a. Use these two short rounds when Raul wants to explore a look or has kept a style decision that would materially change the piece. Use one AskUserQuestion per round (or a plain question when that tool is missing). With a fixed look, a reference or "elegí vos", continue with the viable recommendation. When unattended, state the chosen treatment and assumption in one line. Offer options supported by the laptop or label their dependencies.

**Round 1, the family.** Show the families in one line each, then ask with the three that fit the topic best as options:

1. **Dibujado a mano.** Ink, pencil, engraving, cut paper, riso, sketchbook, whiteboard with a hand, ink-line characters.
2. **Papel, collage y archivo de época.** Vox collage, public-domain engravings and paintings in motion, period styles.
3. **Motion graphics y tipografía.** Kinetic type, clean vector, line-art isometric figures, icons, titles and transitions.
4. **Explicativo y diagramas.** Narrated essay, math and physics, self-drawing diagrams, data and maps, machines that come apart.
5. **3D y cine.** Lit 3D worlds, miniatures, Blender photoreal and rigs, cinematic hero shots, camera journeys.
6. **Generativo y abstracto.** Sacred geometry, fractals, particles, shaders, music-driven visuals, AI B-roll (ComfyUI).
7. **Retro y pantalla.** Pixel art, CRT phosphor vector, synthwave, HUD.

**Round 2, the style inside the family.** Offer 3 or 4 concrete styles with tool and one line each, best fit first:

| Family | Styles to offer (tool) |
|---|---|
| Dibujado a mano | anidoodle (grabado, tinta, lápiz, acuarela); Animate (papel recortado, trama, riso, cuaderno); sweety (pizarra con mano); line-art-animation (personajes de tinta); claude-animation (2D detallado); Rough.js (boceto); Tegaki (títulos manuscritos) |
| Papel, collage y archivo | papercraft (diórama pop-up de cartulina en 3D); Vox-style collage; Papermorph (grabados y pinturas de dominio público con la voz); Lemo-Opuscar (99 estilos con nombre); mg-styles-15 (papel, collage) |
| Motion graphics y tipografía | Remotion + GSAP; mg-styles-15; hairline; huashu-motion; video-shotcraft; raea para render rápido en GPU |
| Explicativo y diagramas | narrated-explainer; Manim; animated-diagrams; D3; Anatomy, anatomy-reveal; Every Frame is Code; vibe-knowledge-film; cinematic-video-skill |
| 3D y cine | Three.js; webgl-film; diorama; teardown; 3dviz-pro-max; cinecode; Blender (blender-forge, ESCAPEMENT method); Claude Animated Shorts |
| Generativo y abstracto | NumPy + Numba; Taichi; shaders; librosa visualizer; ComfyUI B-roll |
| Retro y pantalla | crt-vector-video; pixelfx, sprite-stacking; mg-styles-15 synthwave and HUD |

Point him to the "Mapa de Video Studio" artifact (https://claude.ai/artifact/71pKodJ1s26MFuGZEdCwvC) when it helps. If two styles are still close and the piece runs over a minute, render 3 stills of each before building the whole thing.

## 2c. How to work on any film made in code

Adapted from make-the-film by James Dimachkie (github.com/JamesDimachkie/make-the-film, Apache-2.0).

1. **Say what happens** in two sentences where each moment causes the next; open a first picture within minutes.
2. **Test the biggest doubt first** (a transition, a contact, the logo landing) with the smallest test that settles it.
3. **Workprint early:** the whole piece end to end with sound on the same clock, any quality; keep it as baseline.
4. **Look where films break:** first and last frame, both sides of every join, fastest motion at full size, small text; name what a viewer would miss, fix the cause.
5. **Check the delivered MP4:** clean decode (`ffmpeg -v error -xerror -i out.mp4 -f null -`), right length, A/V sync, loudness and true peak measured on the MP4, frames decoded from it. With headless OpenGL, print the renderer string first: it may be the CPU renderer even with the RTX present.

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

## 2d. Ask before rendering: intro, outro and CTAs

For every video that will be published, ask these together with the brief, **before the first render**, in one message with a concrete proposal. Do not assume an answer. If the answer is already in the brief or was given for this video, do not ask again.

1. **Intro and outro:** does it want an intro, an outro, both or neither?
2. **CTAs:** does it want reminders to like, subscribe and turn on the bell, plus join as a member where it applies? Propose how many and where.

**Finding intro and outro.** Look in the channel's `3 Marca` folder on Drive, including all its subfolders (they may sit in `Intros y outros`, `Animaciones` or `Kit de marca`). Laptop: `G:\Mi unidad\<channel folder>\3 Marca`; without `G:`, use the Drive connector. The channel folder is the `drive` value in `canales.json` of `produccion-videos`. A program has its own folder inside its channel (NNHC: `02 ABRAZO\7 Podcast NNHC\3 Marca`): look there first, and if it has none, offer the channel's and say so. List what you found with name and length. If there are several versions, let the user pick (a file marked `USAR_ESTE` is the one to propose). If there is none, say so and ask; never borrow another channel's and never build a new one without a yes. Copy the chosen file into the project's `02_assets`.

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

Write the chosen intro, outro and CTA times into the brief or `01_guion`, and include them in the QA pass before the final render.

**Outro fit for YouTube end screens.** YouTube does not let end screen elements overlap. They go in the last 5 to 20 s, the video must be at least 25 s long, 16:9 takes up to 4, and made-for-kids videos get none. Approximate sizes at 1920x1080 (third-party figures, not from YouTube's help page): video or playlist 615x345, subscribe 294x294 circle.

- Before using an outro, existing or new, draw those boxes on its final frame and look at it: every slot holds its element with no overlap, nothing leaves the frame and no text ends up underneath. Say how many videos it takes.
- Default layout for a new one (2 videos + subscribe): 640x360 slots at x=110 and x=1170, y=380; a 300 px subscribe circle centred at (960, 560). Other layouts are fine with at least 50 px between elements.
- Draw a place for every element the outro asks for, the subscribe circle included.
- Hold the slots still for the whole end screen (up to 20 s).
- If it only takes one video, tell the user before rendering.

## 3. Routing table

| He asks for | Tool | Add-ons |
|---|---|---|
| Narrated explainer or video essay (voice, subtitles, chapters) | `narrated-explainer` skill | Qwen3-TTS for Raul's cloned voice |
| A short film in a named look (ukiyo-e, watercolour, blueprint, newsreel, chalkboard, 99 styles) | Lemo-Opuscar (see "Outside toolkits"; its docs say to use WSL on Windows) | |
| An illustration that draws itself on screen, or a hand-drawn film, loop or explainer in one of 32 drawn styles (engraving, woodcut, sumi-e, blueprint, chalkboard, watercolour, scratchboard, embroidery, cut paper...) | anidoodle (see "Outside toolkits") | Animate |
| A hand-drawn 2D film with detailed living creatures, cross-sections of whole worlds and sound synthesised from the same timeline, with no browser | claude-animation (`video-studio-cloud` "Outside toolkits"; apply its memory fix) | anidoodle |
| A short motion piece Raul wants to fix by pointing at the frame (whiteboard reasoning, kinetic type, data chart, 3D object, talking-head packaging), with a composed score, word-timed voice and its own QA | huashu-motion (see "Outside toolkits") | HyperFrames, OpenFilm |
| A cinematic 3D shot or short film with a strong look, from one of 630 ready styles with their code (rain at night, a bakery, painted worlds) | C++ 3D Styles (`video-studio-cloud` 3f21; MIT, credit Peter Gostev). On Windows run `bash run.sh` from WSL or Git Bash with clang++ and FFmpeg; it needs no GPU, so a cloud session or Colab can render it too | `webgl-film`, Shader Skills |
| A photoreal turntable or shot of a GLB (a Sculta or Blender model) path-traced on the RTX, a stylized VFX moment (slash, beam, aura, explosion, water wave), or a character animated from Raul's own filmed motion | FormFrame (see "Outside toolkits"; experimental) | `blender-forge`, `webgl-film` |
| A procedural B-roll shot or symbolic still-life in code (a flower opening, light through trees, water, a butterfly, a material close up, clouds, terrain, an abstract motif) | Shader Skills + GLSL Studies, 1,000 MIT shaders (`webgl-film`, "Shader Skills and GLSL Studies"); `npx skills add gokayfem/shader-skills` installs the skill; render on the RTX with `--use-angle=d3d11`, or on Colab for heavy volumes | `webgl-film` three.js scenes |
| Motion graphics, titles, kinetic type, animated charts, diagrams, UI demos, logo stings, vertical shorts with word-timed captions, or a transparent overlay to lay over footage, when render speed or many revisions matter | givemotion (see "Outside toolkits") | Remotion, HyperFrames |
| A long history sweep in one continuous camera move (cave wall to the whole Earth, monuments on a night globe, orchestral score in code) | study civilization-film (`video-studio-cloud` "Outside toolkits") and build our own | 3dviz-pro-max, cinecode |
| A subscriber or milestone reveal, an animated chart loop, a 3D title sequence, or a fixed motion brief for the channel | motion-graphics-skills (`video-studio-cloud` "Outside toolkits") | |
| Hand-drawn procedural story or explainer (cut paper, ink crosshatch, riso, sketchbook, math, pixel, isometric) | Animate (see "Outside toolkits") | |
| Whiteboard or doodle video: a hand draws each illustration stroke by stroke, colours it with a marker and handwrites the key words while the narration plays (fable, concept explainer, "why we do X") | sweety-handdraw-video (see "Outside toolkits") | |
| Raul's talking-head take into a vertical reel in his own trained style (air and retake cuts, 2-3 word subtitles, keyword cards, stickers, SFX, face framing), learning from his corrections | video-editor-architect (see "Outside toolkits") | |
| Raul's talking-head take into a vertical reel (cuts, split screen, b-roll, word captions) | video-editor-architect, or Scarlet when he wants to steer the edit himself (see "Outside toolkits") | CLIdeo only if it is already installed: its repo was removed by 2026-12-13 |
| A 55-70 s vertical story Short with 2D cartoon characters in an inked 3D world (a surprising history or science fact told as a tale) | Claude Animated Shorts (see "Outside toolkits") | |
| A living line-art scene: thin ink figures on paper that walk, ride and react, a street, shop or park with wind, lit windows and a day-to-night cycle (loops, intros, ambient backgrounds under narration) | line-art-animation (see "Outside toolkits") | |
| A move for one shot (title or word entrance, transition, data reveal, camera move, opening, outro) | Adapt a card from video-shotcraft or an element from motion-prompt (see "Outside toolkits") | |
| Product promo or app demo from a website or app screens | video-shotcraft (see "Outside toolkits") | |
| Make his video like a reference ("edit mine like this", clone an editing style) or learn his house style from his finished videos | `style-clone` skill, then the builder it picks | |
| How a video was made, shot by shot (filmed, AI-generated, 3D or code), with its subtitles, music BPM, SFX hits and stems: to learn from a reference or check one of his own | rea-video (see "Outside toolkits"), together with `style-clone` | |
| Rebuild a motion-graphics video (intro, sting, promo, UI walkthrough) as editable Remotion code | remotion-clone-video (see "Outside toolkits") | |
| A documentary or video essay cut from real archival footage (Archive.org, Wikimedia, NASA), or "something like this reference video" with a costed plan first | OpenMontage pipelines (see "Outside toolkits") | narrated-explainer for a narration-led essay |
| A history, philosophy or biography documentary built from public-domain engravings, paintings and maps moved in step with the voice, recut as upright Shorts; also a paper-puppet story or an explorable map | Papermorph (see "Outside toolkits") | narrated-explainer when the visuals are drawn in code |
| Final polish on a motion-graphics piece that looks like a moving slide deck | motionmaxxing (see "Outside toolkits") | |
| A cinematic short, an ad or product film, a music video on his own song, or a long documentary built entirely in code with real camera language, 3D light and designed sound | cinecode (see "Outside toolkits") | |
| A hero 3D moment in true film light built from hand-written shaders with an HDR bloom and grade chain (fire, molten metal, glass, plasma, a zoom from a beach to an atom, a glowing circuit city), or a short interactive 3D film to publish as an artifact | `webgl-film` skill (1-3 scenes by default; cost estimate to Raul before more); capture with Chromium on the RTX (`--use-angle=d3d11`). For a landscape or hero structure from a reference image (sky, clouds, golden hour, filmed camera), its threejs-cinematic-scenes section; on the 4 GB RTX lower the sky and shadow quality first | narrated-explainer around it |
| A short (6 s to 3 min) he wants to direct step by step: picking between 2-3 still options at each decision, a storyboard page he can pin notes on, then the animated film (launch, explainer, brand, demo, social, event or data video) | video-director (see "Outside toolkits") | |
| Isometric cut-away figure of a machine, instrument or mechanism that comes apart (an engine, a clock, a concept shown as a physical device) | Anatomy (see "Outside toolkits") | anatomy-reveal when it has to be a finished film of one object |
| Quiet isometric line figure as B-roll or a section card (a field of pillars, layered window, conveyor, turntable, an idea as a minimal object) | hairline (see "Outside toolkits") | |
| A wordless knowledge short: no narrator, one subtitle line, the picture acts out each sentence (psychology, behaviour, an abstract idea as a fable) | vibe-knowledge-film (see "Outside toolkits") | |
| A segment in the style of an art period or painter, a painting that moves, or an explainer in a named grammar (whiteboard, chalk maths, flat-vector science, kinetic type) | huashu-art-motion (see "Outside toolkits") | |
| Pixel-art effects (fire, magic, lightning, explosions, weather) or a game-style Short | pixelfx (see "Outside toolkits") | |
| A looping perspective-illusion clip: an illustrated line-drawing scene along a long axis (street, crossing, station, aisle, rooftop) that looks flat under a telephoto lens, then dolly-zooms and opens into 3D while objects swap depth | perspective-illusion from simcraft (see "Outside toolkits") | |
| A Short or reel in one of 100 ready styles (archival newsreel, history map campaign, cosmos scale, true-crime board, data, 3D globe, product turntable), or a faceless video fronted by a code-built 3D presenter or a talking photo avatar | motionforge (see "Outside toolkits") | |
| A film Raul wants to open and change by hand afterwards (move text, recolour, trim and re-cut on a timeline, export to Premiere or Resolve), or commercial-safe CC0 music, sound effects, transitions and effects | OpenFilm (see "Outside toolkits") | |
| A whole long-form YouTube episode from a topic (history, culture), with drawn characters, maps with that year's borders and a publishing package, when Raul accepts paid voice | AI Video Factory (see "Outside toolkits"); otherwise narrated-explainer | |
| Edit Raul's own footage (interview, documentary, trailer, montage, tutorial, vlog) into a finished cut | video-agent (see "Outside toolkits") | |
| Raul wants to edit a long recording himself with an agent beside him (the NNHC or ABRAZO podcast with Isma and Enzo, a talking head, a session with Carina): ums, dead air, retakes, multi-cam sync, J and L cuts, captions, a 9:16 mix of the same project | Scarlet desktop app (see "Outside toolkits") | video-agent, auto-editor |
| Cut one of his long videos (NNHC episode, Carina session, livestream) into stand-alone vertical Shorts | `clips` from Melvynx (see "Outside toolkits", Vox-style collage section) | |
| Paper-collage segment (halftone cut-out, torn paper, stop-motion) for history or philosophy | Vox-style collage (see "Outside toolkits") | |
| A specific vertical reel format around Raul speaking (trial reels A/B, graphics behind him, tier list, orbiting photos) | Talking-head reel styles (see "Outside toolkits") | |
| One calm, single effect on a moment of a talking-head reel or podcast clip (ABRAZO, NNHC, Carina): huge words as said, small middle captions, a title behind the head, proof photos behind the head, pictures of named things popping in a row, a stacked three-word title, the clip as a card on a cutting mat or on cream | Naomi's editing cookbook (see "Outside toolkits") | Talking-head reel styles, ContentSkills |
| Kinetic text, titles, lower thirds, social promos, data/charts animating, templated series | Remotion | Anime.js, Motion or GSAP; Lottie |
| Raul asks to try raea, or the trial below has passed and a Remotion-style piece needs a much faster GPU render | raea (experimental, see "Outside toolkits") | |
| Math, science, physics, philosophy diagrams, equations | Manim | Remotion or FFmpeg for titles/music |
| 3D objects, product spins, abstract 3D, particles, space | Three.js inside Remotion | postprocessing, three.quarks |
| Photoreal 3D stills or slow beauty shots | three-gpu-pathtracer in a page captured by Remotion, or Blender Cycles | |
| Scene modelling, real 3D animation, rigs, final 3D renders | Blender: headless `bpy` scripts for renders, blender-mcp for interactive building. For a software interface or screen inside a 3D scene: build the UI as an HTML page, screenshot it at 3x as the texture, cut it into one slab per panel, keep every layout number in one `timeline.py` that the HTML, the Blender scene and the synthesized sound all read, and hide the big area lights from glossy rays (UI specular about 0.1, roughness about 0.3) or the screens mirror them as white blocks | Remotion for overlays |
| A history or geography story that moves across one engraved paper map: flying camera, halftone cut-outs, marker ink, ransom-note numbers, all in code | the `map-story-collage` skill (Python, NumPy, OpenCV, Pillow, Natural Earth data; tested in the cloud 2026-12-07) | Remotion with D3 maps |
| An exact hard-surface prop (instrument, gear, vessel, lettered plaque) or a part for the 3D printer, made in seconds | Sculta, formerly Forma (see "Outside toolkits"; `blender-forge` drives it) to GLB or STL, then Three.js or Blender | Blender modelling for organic shapes |
| A themed vertical reel from a storyboard, or Raul's or Carina's talking-head take cut, face-tracked and dressed (text behind the head, themed captions, overlays), with a storyboard page to approve and a review page to leave notes per moment | ContentSkills (see "Outside toolkits") | video-editor-architect or CLIdeo for his learned reel style |
| Data-driven charts, maps, networks | D3 in Remotion | |
| Bursts, shape explosions, vector scenes | mo.js or Two.js in Remotion, seeked to the frame | |
| Custom shader looks on lit 3D | three-custom-shader-material + drei in Remotion | |
| Generative visuals: flow fields, fractals, sacred geometry | NumPy + Numba piped to FFmpeg (4c) | Remotion for text |
| Particle/physics simulations | Taichi (`ti.init(arch=ti.cuda)` on the RTX; run from a file) | |
| Real fluid splashes for a hero shot | SPlisHSPlasH → Blender, only if Raul really wants it (slow to set up) | |
| Gaussian-splat scenes | Spark in Three.js | |
| Music visualizer, beat-synced cuts | Essentia for tempo, beats and key (see `video-studio-cloud` 3e; no Windows wheels, so run it in WSL or in a cloud session), librosa for onsets and envelopes | Demucs to isolate vocals for lyric timing |
| Captions / subtitles | Raul's existing Whisper → SRT/word timestamps → Remotion captions (animated) or FFmpeg burn-in | WhisperX (BSD-2, `pip install whisperx`) when word timing must be exact (karaoke, word-by-word reveals): faster-whisper plus wav2vec2 forced alignment; Spanish has an alignment model. Skip its diarization (pyannote, gated on Hugging Face) unless Raul asks for speaker labels. Use `--compute_type int8` on the 4 GB card |
| Narration / voiceover | Qwen3-TTS (4e), Kokoro as the fast fallback | `ai-voiceover` for script and direction; Chatterbox Multilingual V3 (github.com/resemble-ai/chatterbox, MIT, 0.5B, zero-shot cloning from a short reference, every output carries Resemble's inaudible PerTh watermark) as a third option, untested: check its Spanish against Qwen3-TTS before using it |
| Photoreal generated shots: cinematic B-roll, establishing shots, an impossible image for NNHC, a still brought to life as a 3-15 s clip | Google Flow via flow-mcp (4t): stills free, clips on AI Plus credits | `image-prompt`, `veo-3` for prompt craft; QA 4g |
| Real filmed B-roll of common subjects (fog, forests, cities, sea, hands, skies) without spending credits | Adobe Stock free collection through the Adobe connector (4u3) | Firefly (4u) or Flow (4t) when the shot doesn't exist in stock |
| A photoreal hero shot, a generated take longer than 8 s, or a shot built from many references (Seedance 2.5), and B-roll on the 4,000 monthly Adobe credits (Kling 3.0, Veo 3.1 Lite) | Adobe Firefly in Chrome (4u), cost told first | Flow via flow-mcp (4t); QA 4g |
| A short paper-collage B-roll clip that assembles itself under one narrated line | the gbro method on Flow (end of 4t) | Vox-style collage in code |
| A heavy GPU job the 4 GB card can't take: free generated clips with Wan 2.2 (an approved still brought to life, slow background shots), a long upscale, a bigger model | Google Colab on the AI Plus account (4x) | Flow (4t) when motion or speed matter; Higgsfield |
| AI-generated images or B-roll that must run locally (offline, a custom model or LoRA, no credits) | ComfyUI (4f) | `flux`, `image-prompt` for prompts |
| Generated footage Flow can't do (motion transfer, a start and end frame pair, upscale to 4K, a model Flow lacks) | Higgsfield CLI (4s), paid credits, cost check first | ComfyUI (4f) for free local drafts; `ai-video` for the brief |
| Trim, cut, join, convert, reframe 9:16, OBS footage cleanup | FFmpeg (NVENC available) | |
| Cut silences out of footage | auto-editor | |
| Smooth slow motion, 24→60 fps | RIFE (4i) | FFmpeg `minterpolate` as fallback |
| Separate stems (voice, drums, bass, other) | Demucs (4j) | |
| Clean a noisy voice recording (OBS take, phone memo, Carina's sessions, street or room noise, hum, fans) | Inworld Voice Isolator (4j2) | Demucs two-stems when the background is music |
| Upscale old or low-resolution footage, archival photos or stills (2x-4x) | Real-ESRGAN (4q) | |
| Cut a person out of footage without a green screen, or mask and track any object through a shot | RobustVideoMatting or SAM 2 (4r) | |
| Inside a HyperFrames, OpenFilm or Remotion page: hand-drawn sketchy shapes, a smooth morph between two shapes, small flat illustrated 3D, or flowing ink and smoke | Rough.js, Flubber, Zdog, WebGL Fluid (`video-studio-cloud` 3g; same recipe here) | |
| A pixel-art object that turns in fake 3D (an idol, obelisk, temple, ship, lamp) for a retro segment | sprite-stacking (`video-studio-cloud` 3g; same recipe here, Python with Pillow and NumPy) | Three.js or Blender for real 3D |
| A crafted 3D science or nature study (orrery with Kepler orbits, double pendulum, optics, Fourier, magnetic field, gears, anatomy) or a lit miniature (cottage, tower, village at blue hour) | 3dviz-pro-max (see "Outside toolkits") | cinecode |
| A tiny staged world on a slab (a market, a temple, a battle, a workshop) in pixel or stroked-toon look, with toy-scale people that move | diorama (see "Outside toolkits") | line-art-animation |
| Sound effects made to order (whooshes, impacts, textures, ambiences) | Lumina SFX (4k2) first: 2,882 ready effects, offline, commercial use without credit | Stable Audio 3.0 Small SFX (4k) when nothing fits |
| Convert a recording or a TTS line into Raul's own voice, including singing | RVC (4l), only with his voice or someone's explicit consent | |
| Music bed | `suno` / `suno-v6`, Flow Music, or Raul's tracks; free and local: ACE-Step 1.5 (4n) | |
| A song he already has (Flow Music, Suno, his own) cut to the video: sections changing on the cuts, stems in and out per shot, exact length | music-fit (4w) | ReelCue's finish for the mix when installed |
| An analogue look on footage or a finished clip: worn VHS tape, colour lag, tracking bands, a picture tube, halftone, film grain and print wear, tape and glitch transitions | VHS Productions (see "Outside toolkits") | crt-vector-video for our own phosphor-CRT engine |
| Find every cut in a finished video or in footage (for music-fit cues, style-clone, picking Shorts) | PySceneDetect (BSD-3, `pip install scenedetect opencv-python-headless`; `scenedetect -i in.mp4 detect-adaptive list-scenes -n`). Tested 2026-12-05 in the cloud: both cuts of an 11.5 s test found to the frame in 2 s | FFmpeg scene detection; ReelCue's `video_analyzer.py` |
| Follow several people across a shot when reframing to 9:16 (more than the one face MediaPipe tracks) | Ultralytics YOLO tracking (AGPL-3.0 code and weights: fine for running on our own videos, never ship it inside something we distribute) | MediaPipe for a single face |
| An original score composed for the cut from samples and synthesis, in the feel of a reference video, with synced SFX and dialogue kept | ReelCue (see "Outside toolkits") | |
| A music track that should sound like a reference (his earlier tracks, a genre benchmark) | Matchering (4o), then master to target (4d) | |
| A real recorded sound, ambience or music track under a free licence (rain, a bell, a crowd, a period instrument) | Openverse search (4p) | Stable Audio SFX (4k) when nothing fits |
| Any voice or final mix | Pedalboard + pyloudnorm (4d) | |
| Realistic three.js rain, wet streets, snow, lava or glass | Threejs-Awesome-Graphics-Agent-Skills (see "Outside toolkits"; untested) | |
| Physically based sky and volumetric clouds, aerial or Earth-from-space views | three-geospatial (see "Outside toolkits"; untested) | |
| Every delivery | QA pass (4g) | |

Fish Speech (github.com/fishaudio/fish-speech, checked 2026-12-18): since October 2026 the code and the Fish Audio Drama 3 weights are under the Fish Audio Community License: free commercial use while total yearly revenue stays under USD 500,000 (Raul is under it; tell Fish Audio within 30 days if that ever changes), outputs are ours, no hosted service, no cloning a real person's voice without consent. The S2-Pro weights stay research-only: never use them. Untested; a fourth voice option behind our current ones.

Audio models not to use on the monetized channel: MusicGen/AudioGen (weights CC-BY-NC 4.0), XTTS-v2 from Coqui (non-commercial weights, no licence for sale), so-vits-svc (AGPL, archived; RVC covers it). Bark (MIT) works but is unmaintained and weaker than Qwen3-TTS. Not used: Theatre.js and cables.gl (visual editors for humans), Babylon.js (Three.js covers it), OpenToonz, Audacity and Subtitle Edit (desktop apps Raul can use himself for hand fixes), OBS (Raul records), LosslessCut (FFmpeg does it), Tweakpane (only for previews he tweaks himself), Puppeteer (Remotion drives Chrome), Jolt Physics (only if a scene genuinely needs rigid-body physics; prefer Rapier then: `@dimforge/rapier3d-compat` or `@react-three/rapier`, MIT, deterministic with a fixed step. Simulate offline at one step per frame, save positions to JSON, have Remotion read them; never on its own loop. Untested). Tone.js only for a one-off synthetic sound effect.

When a request mixes several, build each part in its best tool, render each to MP4 at the same size/fps, and join with FFmpeg.

## 4. Recipes

### 4a. Remotion
```bash
cd /c/Produccion/<CANAL>/<id>/04_proyecto && npm init -y >/dev/null
npm i remotion @remotion/cli react react-dom
npm i three @react-three/fiber @remotion/three                 # 3D
npm i animejs @remotion/lottie lottie-web                      # as needed
npm i postprocessing three.quarks --legacy-peer-deps
npx remotion render src/index.ts <CompId> out.mp4 --gl=angle   # Remotion fetches its own headless Chrome here
```
Read the official Remotion skills before writing Remotion code: `git clone --depth 1 https://github.com/remotion-dev/skills /c/Users/hp/Videos/studio/_remotion-skills` (router: `skills/remotion-best-practices/SKILL.md`; effects/3D/audio: `skills/remotion-markup/`; captions: `skills/remotion-captions/`). Animation libraries must be driven by `useCurrentFrame()`, never wall-clock timers (mo.js: build the timeline paused and call `setProgress(frame / total)`). Preview stills with `npx remotion still ... --frame=N`.

### 4b. Manim
`manim -qh --disable_caching scene.py SceneName` (`-ql` drafts, `-r 1080,1920` vertical). Output in `media/videos/<file>/<quality>/`.

### 4c. Generative visuals (NumPy + Numba)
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
Swap the body of `frame` for the pattern; feed librosa arrays in for music-reactive visuals. For heavy fields, `numba.cuda` can move the kernel to the GPU. Prefer smooth fields and slow motion; fine detail turns to mush after YouTube compression.

### 4d. Audio mastering (Pedalboard + pyloudnorm)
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

### 4e. Voice (Qwen3-TTS first, CosyVoice only if needed)
Qwen3-TTS (Apache-2.0, `pip install -U qwen-tts`, fresh Python 3.12 venv recommended) speaks Spanish and English and clones a voice from a ~3 s reference clip plus its transcript. Use the 0.6B models for 4 GB VRAM (fp16/bf16). Windows support isn't documented: try it natively first, then WSL2. The best NNHC setup: clone Raul's own voice from a clean recording he provides, then generate sentence by sentence inside `narrated-explainer`. Kokoro (`kokoro-onnx`, models from GitHub, see `video-studio-cloud` 3d) is the quick fallback. CosyVoice stays a last resort (native Windows installs often fail on `pynini`). Always master the output (4d).

### 4f. ComfyUI
Use the portable Windows build from the ComfyUI GitHub releases, unpacked to `C:\Users\hp\ComfyUI` (ask first), launched with `run_nvidia_gpu.bat` plus `--lowvram`. Drive it through its local API: export the workflow in API format, POST it to `http://127.0.0.1:8188/prompt`, poll `/history/<prompt_id>`, collect files from its `output` folder. Keep resolution modest (SDXL at 1024, video at 480p, 2-4 s) and upscale or reframe after.

### 4f2. Colour grade with a LUT (colour-science)
github.com/colour-science/colour (BSD-3-Clause; `pip install colour-science`). Build one 33-point `.cube` LUT in Python and apply it to every shot with FFmpeg `-vf lut3d=look.cube` (or load it in Resolve). Index the table `[r][g][b]` (`np.meshgrid(x,x,x, indexing='ij')` over r, g, b); keep the black lift near 0.01. Tested in the cloud 2026-11-27.

### 4g. QA before delivery (OpenCV + Pillow)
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
View the contact sheet before delivering; a frozen run may be an intentional hold. Also confirm with `ffprobe` that size, fps, duration and audio stream match the plan, that the audio lasts as long as the video, and measure the final file's loudness. For dark videos the black check uses near-max brightness, so a dark frame with real content isn't flagged.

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

### 4h. Blender
For renders, write a `bpy` script and run `blender -b -P scene.py -- <args>` (Cycles with `CUDA`/`OPTIX` device, or Eevee for speed). For building scenes interactively with Raul watching, use blender-mcp (`uvx blender-mcp` as the MCP server plus its addon installed in Blender); set it up only when he asks. For craft depth on any Blender job, use blender-skills (see "Outside toolkits").

For a whole short film made in Blender, study ESCAPEMENT first (github.com/Leonxlnx/escapement, code MIT): a 36 s film made by Claude Code driving Blender 5.2 headless from Python on a Windows laptop with an integrated GPU. Models, materials, light and camera are all scripts in `shots/` and `lib/`; `shotlist.json` drives everything; `tools/render_queue.py`, `gpu_guard.py` and `stay_awake.ps1` keep long renders alive; `tools/edit.py` and `mix.py` do the conform, grade, grain, letterbox and mix in numpy and FFmpeg. Copy the workflow and tools, never its film, car design or shots. Its music and effects (Mixkit licence, Freesound CC0) are listed in `audio/manifest.json` and are not in the repo; pick our own. Our RTX 3050 renders faster than its 780M, but keep its GPU guard.

### 4i. Slow motion (RIFE)
Clone Practical-RIFE (github.com/hzwer/Practical-RIFE), download its model per the README, and run `python inference_video.py --multi=2 --video=in.mp4` (or `--multi=4`). Should work on 4 GB VRAM at 1080p, slowly; split long clips. Fallback: `ffmpeg -i in.mp4 -vf minterpolate=fps=60:mi_mode=mci out.mp4`.

### 4j. Stems (Demucs)
Maintained fork: github.com/adefossez/demucs (MIT); `pip install demucs`. Weights download on first run (blocked in the cloud).
`python -m demucs --two-stems=vocals -n htdemucs -o stems in.wav` (voice vs everything else); drop `--two-stems` for drums/bass/other/vocals. On 4 GB VRAM add `--segment 7`; if it still runs out of memory, `-d cpu` (slow but fine with 64 GB RAM).
Uses: isolate a Suno vocal to time lyrics word by word (Whisper on the vocal stem is far more accurate than on the mix) and for karaoke-style typography; pull Raul's voice out of footage with background music; remove a song from a clip before re-editing. Output is a separated estimate: listen before using a stem on its own.

### 4j2. Voice cleanup (Inworld Voice Isolator)
github.com/inworld-ai/voice-isolator (code and weights Apache-2.0; weights on Hugging Face `inworld/voice-isolator`, checked by sha256 on first download). 48 kHz speech denoising that keeps the speaker's identity: `voice-isolator-v1` (64M parameters, offline, 8 s chunks) for recordings, `voice-isolator-v1-realtime` (58M, 20 ms look-ahead) for live audio.

1. **Install.** `pip install inworld-voice-isolation` (Python 3.10+, PyTorch 2.1+), then `voice-isolate-doctor`. Skip the `[fast]` extra: its Mamba kernels need a CUDA build toolchain and only speed up big NVIDIA cards. Inworld only tested A100-class GPUs and CPU: try `--device cuda` on the 3050 and fall back to `--device cpu` (fine with 64 GB RAM) if it errors or runs out of memory; note the speed of the first run in `ENVIRONMENT.md`.
2. **Run.** `voice-isolate in.wav out_clean.wav` writes the voice and `out_clean_background.wav` (what was removed) as float32 48 kHz; `--output-sr 0` keeps the input rate, `--no-background` skips the second file. Extract the audio from video first (`ffmpeg -i take.mp4 -vn -ac 1 -ar 48000 take.wav`).
3. **Where it goes.** First step of the voice chain: isolate, then the 4d mastering chain (high-pass, shelf, compressor, -14 LUFS). Also before Whisper or WhisperX on noisy takes, before RVC or voice cloning (clean references clone better), and on Raul's phone memos used as narration.
4. **Limits.** It removes noise; it does not restore a muffled or band-limited recording (planned for its v2), and it is not a speaker selector: with two people talking, both stay. For music under the voice, Demucs two-stems (4j) usually separates better. Listen to the background file too: if it holds words, the cleanup cut into the voice.
5. **Cloud.** Its weights come from Hugging Face, which the cloud blocks; there it runs on CPU only if Raul attaches `denoiser.safetensors` and you pass its path as `--model`.

### 4k. Sound effects (Stable Audio 3.0 Small SFX)
Stability AI's open-weights SFX model (459M parameters, released 2026-05, made for consumer laptops), weights on Hugging Face under the Stability AI Community License: free commercial use while annual revenue is under USD 1M, output owned by Raul. Run it with stable-audio-tools (github.com/Stability-AI/stable-audio-tools, MIT) or the instructions on its model page; untested here, verify the setup on first use. Prompt short and physical ("deep sub boom with long tail", "paper page turn, close mic"), generate 3-4 variants, pick by ear, then master with the mix (4d).

### 4v. Versions and timed review (v2)
github.com/agentnativeinc/v2 (MIT). Saves every version of a video project: code and text through git, footage and renders in its own store, each version with the prompts that asked for it and timed change notes. `v2 diff` opens a browser page to watch any version, compare two side by side and leave timed comments with drawings; `v2 comments` reads them back. Official builds are macOS and Linux only.

1. **Windows build.** A port made on 2026-11-27 (four small files: Windows platform hints, plain copy instead of block cloning, a stat key without inode) cross-compiles cleanly but was not run on Windows yet. Raul has `v2.exe`, the patch and a LEEME. Put `v2.exe` on the PATH, with git and ffmpeg. If it misbehaves, fall back to WSL with the Linux build. To rebuild: apply `v2-windows-port.patch`, `(cd web && npm ci && npm run build)`, `go build -o v2.exe ./cmd/v2` with Go 1.26.
2. **Use it when Raul iterates on a piece over several sessions** (an intro, a long explainer): `v2 init` in the video's own folder (never home, Desktop or Documents), set `assemble` and `render` in `.v2/config.json`, then save after each requested change with `--prompt` (his words, exact) and `--change` lines as its AGENTS.md says. On NTFS each save copies the media, so watch disk use on long projects.
3. **Never run `v2 push` or `publish`** (uploads to v2.video, an outside service) unless Raul asks.

### 4k2. Sound effects and ambiences (Lumina SFX)
github.com/LuminaBench/lumina-sfx (code MIT; library under the Lumina Open Game Audio License 1.0: commercial videos OK, no credit, never redistribute the bank or a collection of renders; source recordings all CC0). Clone to `/c/Users/hp/Videos/studio/_lumina-sfx`, `npm install` (Node 22.12+). `node scripts/choose.mjs "<sound>" --clean` gives an id, `node scripts/install-sfx.mjs <id> --engine wav --dest <abs dir>` renders it; retime and treat with `remix.mjs` per its SKILL.md. Tested in the cloud 2026-11-27. Weak on clocks and bells: use Openverse or Stable Audio there.

### 4k3. Sound effects in words, and ears to check them (Earshot)
github.com/Leonxlnx/earshot (code MIT; renders are ours for any use, no credit; sources CC0 or public domain). `pip install "earshot @ git+https://github.com/Leonxlnx/earshot"`; `earshot make "<a named sound>" -o x.wav`; `earshot build` for missing sounds. Here the listening side works too (CLAP and AST download once): use it to check that each effect fits its description and to get a second-by-second account of a finished mix before delivery. Its MCP server keeps the models loaded for many listening calls. Tested in the cloud 2026-11-29 (make only).

Effects, in order: Earshot or Lumina SFX, real-sfx (inside video-director), Openverse, Stable Audio.

### 4e2. VoxCPM2 (voice design and cloning, Spanish included)
github.com/OpenBMB/VoxCPM (code and weights Apache-2.0, commercial use allowed). 2B-parameter TTS, 30 languages including Spanish (no language tag needed), 48 kHz output, voice design from a text description (age, timbre, tone, pace), controllable cloning from a short reference, streaming. Spanish scores well in its own tests (WER about 1.3%). The default build needs about 8 GB of VRAM, so on the 4 GB RTX 3050 use the GGUF route: `llama.cpp-omni` (github.com/tc-mb/llama.cpp-omni, `voxcpm2-cli`) with the Q8_0 BaseLM from DennisHuang648/VoxCPM2-GGUF, on CUDA with partial offload or on CPU (64 GB RAM). Or the Python package with `--device cpu` for short tests.

- **Use** as an alternative to Qwen3-TTS when we need a designed voice (a fixed male NNHC narrator described in words) or Raul's own voice cloned from a clean 10 to 30 s recording. Its accent defaults to a general Spanish: for Rioplatense, clone from a Rioplatense reference, ideally Raul's own.
- **Consent.** Clone only Raul's voice or a voice whose owner agreed in writing; never a public figure.
- **First run:** the same 60-word paragraph with Kokoro, Qwen3-TTS and VoxCPM2 (designed and cloned), then Raul picks by ear. Untested here yet.

### 4l. Voice conversion (RVC)
github.com/RVC-Project/Retrieval-based-Voice-Conversion-WebUI (MIT, Windows packages available). Train a model on 10-30 minutes of Raul's clean voice, then convert a Kokoro/Qwen3 line or a sung guide into his timbre; inference fits 4 GB VRAM, training is slow. Only his voice, or a person who has explicitly agreed; never a public figure's or another creator's voice. Prefer Qwen3-TTS cloning (4e) for narration; RVC is for singing and for re-voicing existing takes.

### 4m. Review round (important videos)

Before delivering anything that matters, run the jury review described in the `narrated-explainer` skill (a strict 1-10 score on idea, motion craft, design, finish, sound and technical spec, then 5-10 fixes with timecodes and numbers), apply the fixes, and render the next version. Use an independent subagent as the juror when one is available.

### 4n. Music generation (ACE-Step 1.5)
github.com/ace-step/ACE-Step-1.5 (code MIT; weights MIT on Hugging Face, and its model card says generated music can be used commercially; trained on licensed, public-domain, royalty-free and synthetic audio). Full songs or instrumental beds from a text description, from short loops to 10 minutes, lyrics in 50+ languages (Spanish included), plus covers, repainting a section and vocal-to-BGM. Its own README places it between Suno v4.5 and v5. The free, local alternative to Suno for beds under narration.
- **Laptop setting** (RTX 3050, 4 GB): its row for 6 GB or less: the 2B turbo DiT only, LM disabled, INT8 quantization and full CPU offload (64 GB RAM helps). Expect it to be slower than its "under 10 s on a 3090".
- **Get it.** The Windows portable package (link in its README, under Installation) or `uv` and `start_gradio_ui.bat` / `start_api_server.bat`. Weights download from Hugging Face on first run.
- **Use.** Describe mood, tempo, instruments and length in the caption; for a bed under a voice ask for instrumental (no vocals). Then Essentia (`video-studio-cloud` 3e) for beats if the cut follows the music, and master (4d).
- **Rules.** Never prompt for an artist's name or a specific song; describe the sound instead. A cover only of Raul's own songs. Label the video as AI-assisted where YouTube asks. LoRA training on his own style needs 12 GB VRAM: not on this laptop.
- Not tested yet (the cloud has no GPU and Hugging Face is blocked there).

### 4o. Match a reference master (Matchering)
github.com/sergree/matchering (GPL-3.0; using it as a tool puts no terms on the output). `pip install matchering`. Matches loudness, frequency response, peak amplitude and stereo width of a track to a reference:
```python
import matchering as mg
mg.process(target="mine.wav", reference="ref.wav", results=[mg.pcm24("matched.wav")])
```
The reference is only analysed, never copied into the output. The result lands at the reference's loudness (often -8 to -11 LUFS), so run 4d afterwards to bring it to -14. For music tracks only; voice keeps its own chain (4d). Tested in the cloud 2026-11-14: a quiet track at -25.6 LUFS came out at -10.5 against a -10.3 reference, same peak.

Other music tools looked at on 2026-11-14 and not used: YuE2 (weights CC BY-NC with a waiver that lets individual creators monetize outputs, but it needs a 24 GB GPU; tested down to 8 GB), Ultimate Vocal Remover (a GUI over Demucs-type models; 4j covers it), Basic Pitch (audio to MIDI, only if Raul composes), Ableton MCP (needs a paid Ableton Live), and Surge XT, Dexed, VCV Rack and LMMS (instruments and a DAW for Raul to play by hand; GPL puts no terms on his music).

### 4p. Free sounds and music (Openverse)
Openverse (openverse.org, run by WordPress; free API at `https://api.openverse.org/v1/`, no key needed for light use) searches openly licensed audio from Freesound, Jamendo, ccMixter, Wikimedia Commons and others in one place.
```bash
curl -s "https://api.openverse.org/v1/audio/?q=rain%20on%20window&license=cc0,by&page_size=20" | python -c "import json,sys; [print(r['license'], r['license_version'], r['source'], r['duration'], r['title'], r['creator'], r['url']) for r in json.load(sys.stdin)['results']]"
```
- **Licences.** Only `cc0` and `by` (pass `license=cc0,by`, not `license_type=commercial`, which still lets ND through). Never NC; never ND, because ducking or cutting a track under a voice is an adaptation. Check the licence on the source page before using a file, since Openverse only indexes it.
- **Credit.** For CC BY, write title, author, source link and licence into the project's `CREDITS.txt` and paste it in the video description.
- **Use.** Download the file from `url`, trim and level it, and master with the mix (4d). Durations come in milliseconds.
- Not tested yet (blocked in the cloud).

### 4q. Upscaling (Real-ESRGAN)
github.com/xinntao/Real-ESRGAN (BSD-3-Clause; code and weights usable commercially). Restores and upscales photos and video frames 2x-4x; good for archival material, old engravings and low-res stills in NNHC videos. Easiest on Windows: the portable `realesrgan-ncnn-vulkan` build from its Releases (runs on the RTX through Vulkan, no Python): `realesrgan-ncnn-vulkan -i in.png -o out.png -n realesrgan-x4plus` (`realesr-animevideov3` for drawings and animation; `-t 256` tiles if VRAM runs out). For video: extract frames with FFmpeg, upscale the folder, re-encode at the original fps and copy the audio back. It invents fine detail: never on documents, text or faces of real people where accuracy matters; compare with the original before using. Not tested yet.

### 4r. Matting and masks (RobustVideoMatting, SAM 2)
- **RobustVideoMatting** (github.com/PeterL1n/RobustVideoMatting; code GPL-3.0, which puts no terms on the videos made with it): cuts a person out of ordinary footage, frame to frame stable, real time on modest GPUs. Use the `mobilenetv3` model (weights in its Releases) with its `convert_video` (output alpha or green screen) for Raul or Carina talking with graphics behind them. Hair and fast hands may flicker: check the edges.
- **SAM 2** (github.com/facebookresearch/sam2; code and weights Apache-2.0): click or box an object once and it tracks the mask through the whole clip; any object, not just people. Use the `tiny` or `small` checkpoint on 4 GB VRAM. Output masks feed FFmpeg, Remotion or Blender for blur, colour or replacement. Only people who agreed, or public footage used with care.
Neither tested yet.

Looked at on 2026-11-27 for 3D cartoons and not used: TripoSG and UniRig (MIT, but 8 GB VRAM minimum; the 4 GB card can't), Hunyuan3D 2.1 (10-29 GB VRAM), MoMask, 4D-Humans and SMPL-X (SMPL body models are non-commercial), MMAudio (weights CC-BY-NC 4.0). Kept for later: NVIDIA Audio2Face-3D (lip and face animation from a voice line for our own 3D characters, never a real person; has a CPU fallback; read NVIDIA's model and SDK licences before use; plugins are for Maya and Unreal, so Blender needs its blendshape-weight output). FLUX for storyboards runs through ComfyUI (4f): FLUX.1 [schnell] is Apache-2.0; [dev] allows commercial use of its outputs only under its own licence.

Looked at on 2026-11-27 among HyperFrames kits, kept as reading only: design-engineering (MIT; sound family mapped to motion), saas-motion-kit (MIT; variety audit), huashu-design (MIT; launch animations and infographics). Not used: ReelForge, hyperframes-student-kit, hyperframes-motion-library, product-launch-motion (overlap what we have).

Looked at on 2026-12-01 from a 50-repo list, not used: onetake (non-commercial), story-studio (NC), HunyuanVideo, YuE (too big), Amphion (NC models), ShortGPT, short-video-maker, MoneyPrinterTurbo, VideoSOS (paid APIs), waoowaoo (paid OpenRouter generations in a heavy Docker stack), Editkin (frozen GPL source, closed installer since 0.16; OpenChatCut instead), SeeCut (PolyForm Noncommercial; its idea of a Gemini judge comparing two cuts pairwise instead of scoring one is worth reusing in our own QA), vibe-motion/skills (no licence: ideas only; its Chladni-figure render fits NNHC, build our own), SeeCut (PolyForm Noncommercial; its idea of a Gemini judge comparing two cuts pairwise instead of scoring one is worth reusing in our own QA), vibe-motion/skills (no licence: ideas only; its Chladni-figure render fits NNHC, build our own), Kimu, Magic UI, ui-ux-pro-max, OpenDesign, opus-video-prompts, Excalidraw, agent-video-toolkit (paid cloud GPU), video-podcast-maker. LTX-Video (2B distilled) is worth one try through ComfyUI GGUF with offload, like Wan 2.1 1.3B; its weights licence (LTX-2.x Community License) is free under USD 10 M annual revenue. Wan2GP (below) is now the simpler low-VRAM route for these models.

Looked at on 2026-12-01, a 12-repo list: all covered except graphdeco-inria gaussian-splatting (research-only licence; Brush above is the free route) and Microsoft TRELLIS (MIT, but 16-24 GB VRAM; blender-forge already routes it to a rented cloud GPU, cost first). Tone.js (MIT) is fine for sound inside interactive pages; for video, Web Audio rendered offline or our own synths cover it.

Looked at on 2026-11-29 and not used: ComfyReel (code MIT; an AI film canvas inside ComfyUI with script, characters, shots, a timeline and MCP for Claude Code). Its core models don't fit the 4 GB card: MiniMax H3 video is 33B parameters plus a 32B text encoder, and its community licence excludes the US, EU, UK and South Korea, which is risky for a channel watched there; Qwen Image 2.1 is also far over 4 GB. Revisit only if Raul rents a big GPU (estimate the cost first). Z-Image Turbo alone can run through plain ComfyUI (4f) with a quantized build.

Looked at on 2026-11-28 and not used: OmniVoice by k2-fsa (code Apache-2.0, but the model weights are CC-BY-NC, trained partly on Emilia; 0.6B, would fit the 4 GB card; 600+ languages, cloning and voice design). Out for the monetized channel; Kokoro, Qwen3-TTS and Piper stay.

Looked at on 2026-11-27 and not used, all MIT but redundant: ola, Shifty, CreateJS TweenJS (GSAP covers them), Konva, Lume, Proton (Two.js, Three.js and three.quarks cover them), gifenc (FFmpeg makes GIFs), Godot (game engine; Blender and Three.js cover 3D).

Looked at on 2026-11-27 and not used: marketing-videos by sub-level (MIT; AI footage through the paid Higgsfield MCP), motion-lab by berlinify (no licence; ideas only).

Looked at on 2026-11-27 and not used yet: I2VT / i2v-transfer (Apache-2.0 code; LoRAs on ByteDance Bernini-R and Wan2.1 that edit real footage by prompt: relighting, expression, action). Smallest model is 1.3B but it still loads Wan2.1's umt5-xxl encoder (~11 GB) and needs 100+ GB of downloads; on the 4 GB card it would only run with heavy CPU offload, slowly, at low resolution, untested. Check the weights' own licences on Hugging Face before any use. If Raul wants to relight his own recorded footage (for example a scene with Carina), try I2VT-1.3B here with `--offload` options first; never change a real person's expression or action.

Looked at on 2026-11-26 and not used: Chrome DevTools MCP (Apache-2.0; inspects a live page; we judge rendered frames with screenshots and contact sheets instead), Idol by Speridlabs (7.2 GB VRAM, FLUX.2-dev VAE non-commercial, splats not meshes), Taste Skill and Impeccable (websites; Impeccable's motion criteria are kept above), Sakuga VFX (UI controls; its code-drawn smoke and impact effects can be borrowed), reanimate (clones others' animation: against the no-imitation rule), HKUDS VideoAgent (remakes others' videos; paid APIs; fish-speech non-commercial weights, seed-vc voice cloning).

### Footage editors checked 2026-12-18 (8-repo list)

- **video-edit-skill** (github.com/yerinsabraham/video-edit-skill, Apache-2.0; Windows supported): the best fit for a vertical reel from Raul, Isma or Enzo talking to camera. It picks the best take of every line across clips, cuts dead air, adds kinetic captions with the big words behind the head (MediaPipe cut-out on Windows), face-centred punch-ins, synthesised SFX (no samples to license), a natural grade, -14 LUFS, its own QA, and a rough EDL for Resolve or Premiere. Motion graphics go through HyperFrames, which we already have. Install: `git clone https://github.com/yerinsabraham/video-edit-skill` then `python install.py`. For Spanish, use a multilingual whisper.cpp model (`ggml-small.bin` or larger, never the `.en` default) and pass `--language es`. Check its caption look against our house style before delivery. Not yet tried.
- **MakeMyClip Editor** (github.com/MakeMyClip/editor, MIT; Node 24, FFmpeg and whisper.cpp, all local): CLI, MCP and Claude Desktop extension that removes pauses and repeated takes, edits by transcript, captions, J and L cuts, and exports FCPXML or Premiere/Resolve XML. A lighter alternative to Scarlet for a quick talking-head clean-up; for Spanish set `MAKEMYCLIP_WHISPER_MODEL` to a multilingual model. Not yet tried.
- **Daydream** (daydreamvideo/daydream-mcp, MIT connector; the desktop app is a free plan of a commercial product, local footage, Mac and Windows): an editor with a timeline Raul can touch, driven over MCP. Keep for later; Scarlet and Concat already cover this.
- Not used: premiere-claude-bridge (MIT) and resolve-cut (MIT) need Premiere Pro or DaVinci Resolve Studio, which Raul does not use (resolve-cut's idea of keeping the last complete take of each paragraph is already in video-edit-skill and MakeMyClip); claudepipe (MIT, but tied to Gemini ASR for Nepali/English; its Blender VSE project export is a nice idea only); OpenClip skills (MIT skills over a hosted paid service).

Other editing tools looked at on 2026-11-17 and not used: ProPainter (object removal, S-Lab licence: non-commercial only), LatentSync (lip sync to any audio: 8 GB VRAM minimum and too close to a deepfake for NNHC), video-use (needs ElevenLabs Scribe, paid; video-agent and video-editor-architect cover it), FunClip (Chinese ASR, no Spanish), MoviePy (FFmpeg and Remotion cover it), video-subtitle-remover (only ever on Raul's own videos; ask first), AutoSubs and DaVinci Resolve MCP (only if Raul works in Resolve; the MCP needs Resolve Studio, the paid edition, for external scripting), WhisperX (sharper word times than faster-whisper; try it if word-by-word captions drift).

Motion-design libraries looked at on 2026-11-18 and not used: tsParticles (own clock), Motion Canvas (renders from its own editor), Hydra (AGPL live-coding), LYGIA (Prosperity licence: non-commercial unless paid). Rough.js, Flubber, Zdog and WebGL Fluid are in `video-studio-cloud` 3g.

### 4t. Google Flow (flow-mcp): photoreal stills and clips on Raul's AI Plus credits

Prompt method for any generated clip (Flow/Veo, vidIQ's MiniMax, Seedance or Veo, Kling): if the `ai-film-production` skill is installed (github.com/iret77/ai-film-production, MIT, v3.8.2, checked 2026-12-21), use it for the planning and the prompts: stills first, one field per aspect (scene context, references, camera, action, lighting, positive locks), a lint script before each render, repair the 10 % that failed instead of rerolling, and a production bible that carries approved cast, locations and looks across sessions. Its Veo 3.1 and Gemini Omni profiles apply to Flow. CinemaOS still sets the visual treatment; ai-film-production turns it into renderable prompts. Skip its Pixar-look chapter (imitating a studio's style) and keep to our rules on real likeness.

The MCP server `flow` (tools `mcp__flow__*`; load them with ToolSearch "flow") drives Google Flow in its own Chrome window on the laptop. Laptop only: it needs that Chrome window open and the machine awake, so it never runs in the cloud.

**Install and updates.** The code is in `C:\Users\hp\tools\flow-mcp` on branch `windows-fixes`, pushed to the private repo github.com/raul-creates/flow-mcp. `origin` is the upstream GTAI-1/flow-mcp. The branch carries fixes for Flow's December 2026 UI (the aspect-ratio picker, the one-time "Rights to use this image" dialog), reads credits and model prices from Flow's own data, and adds two free tools: `flow_models` and `flow_doctor`. The server is registered at user scope with `FLOW_MCP_AUTO_AGREE=1`, so it accepts that dialog itself (Raul's choice). To update it, run `git fetch origin && git rebase origin/main`, then `npm install && npm run build`. Then ask Raul to press Reconnect for `flow` in `/mcp`, because the running server keeps the old build. If the tools are missing, the server is down: Raul reconnects it. Sign-in lives in `C:\Users\hp\.flow-mcp\chrome-profile`. If `flow_status` says he isn't signed in, run `npm run login` in the repo and let Raul sign in by hand. Never type his password.

**Cost** (Flow's own quote is read before each scene; a scene over `max_credits` is skipped with nothing spent):

| What | Credits |
|---|---|
| Images (Nano Banana 2.1, the default) | 0 |
| Omni 1.2 Flash video (default model), 720p | 3 per second up to 10 s, 6 per second after (8 s = 24, 10 s = 30, 15 s = 60) |
| Omni 1.2 Flash video, 360p | a third of the 720p price (a draft) |
| Veo 3.1 Lite | 10 per fixed 8 s clip |
| `flow_extend` | 1 per second at 360p, 3 per second at 720p |
| `flow_edit`, `flow_continue` | no quote shown first (an edit is about 20 for 4 s): say so and get a yes |

These prices are a fallback. Before quoting, call `flow_models` (free): it returns Flow's live prices for Raul's account, per clip length and resolution (generate, extend, upscale), and each model's retirement date. Always read the live balance from `flow_status`: it also gives the refill date and warns about models retiring within 30 days. Omni 1.1 Flash, Veo 3.1 Fast and Veo 3.1 Quality retire on 2026-12-07; don't plan with them.

**Workflow**
1. Run `flow_status`. Relay any hint it gives, report the balance, and read its prompt playbook once per session. Start with `flow_new_project` (free), named after the studio project.
2. **Stills first, free.** One image per keyframe, with `aspect_ratio` set ("16:9" or "9:16"). Look at every still and get Raul's OK on the look before spending anything.
3. Tell Raul the credit total before queueing video. Set `max_credits` on each scene to its expected quote: the default of 25 blocks a 10 s clip at 720p. To check settings for free, set `max_credits: 0`; the scene goes through the settings and the quote, then is skipped.
4. **Clip from a still.** Use `first_frame: "asset:<title>"`. Titles come from `flow_assets`, and finished items are renamed `<folder>-scene-NN`. This avoids uploading the file again. For a continuous take across clips use `chain_previous`; for one longer shot use `flow_extend`. When a start frame and a character must stay locked together, use `flow_continue`.
5. Call `flow_wait` in a loop until `finished` is true. Jobs run one at a time, with a random 25-70 s pause between them. Measured on 2026-12-04: about 108 s per image and about 94 s for an 8 s clip at 720p. Every job reports `charged` (yes / no / maybe) and, when it fails, `next_action`: follow it. "maybe" means it failed after submitting: check `flow_assets` and use `flow_download` if the clip is there, never generate it again first. An "unusual activity" refusal is not charged and is retried once automatically from a reloaded page; if it fails again, stop generating for 30-60 minutes.
6. Files land in `C:\Users\hp\flow-mcp-out\<folder>\scene-NN.ext`. Copy them into the project's `02_assets`. If a clip finished but the file is missing, use `flow_download` (free). Never generate it again and pay twice.

**Prompts.** Write in English: one shot and one named camera move per scene, in the order subject and action, shot and camera, place, style, light, sound. For collage work, generate empty rooms and backgrounds apart from the people and objects, and put each person or object on a flat bright green background (white backgrounds cut out badly); key it out with FFmpeg `colorkey` or rembg. Keep the same style line and light direction in every prompt. Music notes, symbols and icons drawn from font glyphs read as fake: generate them hand-drawn instead. For video the server adds a no-subtitles clause itself. NNHC look block (tested, it looked right): "Cinematic noir, cold desaturated steel-blue palette, deep crushed shadows, high contrast chiaroscuro, photorealistic, 35mm film grain, anamorphic look. No text." For slow moves state what stays still ("the figure stands completely still", "the room stays unchanged").

**Output and finishing**
- Specs: video comes out at 1280×720, 24 fps, H.264, with its own generated ambient sound (AAC). Images come out at 1376×768 (16:9) or 768×1376 (9:16).
- Getting to 1920×1080 at 30 fps: Flow offers a free 1080p upscale (`download_quality: "upscaled"`, or `flow_download` with `quality: "upscaled"`). Then conform fps with FFmpeg, or with RIFE (4i) for slow moves. The upscale is untested on Raul's plan, so check the first one.
- Sound: replace the generated sound or duck it under the mix, and master with 4d.
- QA: run 4g, and look through every camera move at about 8 frames a second, since morphs happen mid-move.

**Animated AI shorts on Flow: character first.** Ideas taken from the @linusscales free kit (3 skills and a 10-prompt PDF, 2026-12-08; no licence, so ideas only: never copy its prompts or skills into the shared repo). The package can be written in any session; only the generation needs the laptop.
- **Character reference first.** Make one sheet of the main character on a plain paper ground: full body front, three-quarter, a neutral medium close-up and a close-up with the story's emotion. Give the character one simple, high-contrast signature detail that never changes (a red scarf, a bandaged arm, a hat). Generate 4 variations (free), keep one, and pass it as the reference or first frame of every shot (`flow_character` or `first_frame: "asset:..."`). This is what stops faces and outfits drifting between shots.
- **Package order:** 3 title options; the script for the ear at about 2.5 words a second; a shot table (number, seconds, narration line, what we see, camera, reason to cut); the style-lock prompt; one prompt per shot; voice direction; one line of music; the edit. Raul approves titles and script before the shot prompts are written.
- **Shot prompts:** 4-6 s, one action, light and camera named, "in the exact style of the reference image", and always no on-screen text, logos or speech. Captions only in the edit. Draft at 360p, finals at 720p plus the free upscale.
- **Story rules:** the first 2 seconds show the strangest or most emotional image of the whole piece, never a logo or a slow establishing shot ("In 1963..." goes on screen in shot 3 or 4, not first). One question opened by the hook and answered in the last 3 seconds. Pick stories with one unforgettable physical detail.
- **Three starting formats** (always with our own cast, palette and look, never a channel's characters):
  - 2D cel true story with a twist, 30-60 s: held poses with small movements, slow push-ins, a crash zoom on the key moment, faces do the acting. Fits ABRAZO and Archivo Gerardo stories about real seekers and history. The free, code-drawn alternative is the `ink-cel-cartoon` skill.
  - A simple character in a toy-like 3D world explaining "why X works", 40-60 s: the obvious fix fails physically, then the clever fix appears as a diagram inside the world, with a cut every 1-2 s.
  - A warm 3D everyday moment, 15-25 s, often with music and ambience only: a face with a clear emotion, a small disappointment, one gesture, then hold the payoff.

**Rules**
- YouTube requires the "altered or synthetic content" disclosure for realistic generated footage: remind Raul when an NNHC upload uses Flow shots.
- A character made from a photo of a real-looking person can make stills, but Flow may refuse video with it. Draw characters from a description with `flow_character`.
- Prefer our own pipeline for narration, captions and assembly: Qwen3-TTS or Kokoro, Whisper, FFmpeg and 4d. The server's `flow_narrate`, `flow_captions` and `flow_assemble` are fine for quick drafts. Kokoro inside flow-mcp needs `npm install-scripts approve onnxruntime-node sharp protobufjs` first.
- Fragility: it automates Flow's web UI, so it breaks when Google changes that UI. Automated use may also go against Google's terms, which Raul accepted for his own account. When a job fails on a missing button or times out on a control, first run `flow_doctor` (free, about 45 s, submits nothing): it checks every control the jobs use and names the one that changed. Then follow these steps:
  1. Screenshot the Flow tab over CDP (port 9333) and compare it with the code in `src/flow.ts`.
  2. Fix it on `windows-fixes` and test the fix for free (stills, or `max_credits: 0`).
  3. Push to the `raul` remote.

Full test report (all 23 tools, errors, timings): `C:\Users\hp\Videos\flow-test\INFORME-flow-mcp.md`.

**Plan B if flow-mcp breaks for good:** gflow-cli (github.com/ffroliva/gflow-cli, MIT, PyPI `gflow-cli`, CLI and MCP server, actively maintained). It sends most image and video requests as direct HTTP with the browser only minting the reCAPTCHA token, documents which commands were measured headless, and has credit caps (`--max-credits`) and `movie run` manifests. Not installed or tested yet (checked 2026-12-05); try it with free stills before any paid clip.

**Collage B-roll on Flow (the gbro method).** github.com/pyang5166/gbro-collage-broll (MIT) makes a ~5 s editorial halftone paper-collage clip for one narrated line: elements slide in and lock into place from an empty field, stop-motion style, on a flat colour paper ground. Its three approval gates are the part worth keeping: (1) only the visual metaphor in words (core idea, key objects, ground colour, assembly order), no generation; (2) the finished collage still plus a contact sheet; (3) the video from an empty first frame and that still as the last frame, then per-second frame QA. Its own scripts call Codex `image_gen` and the paid Gemini API; run the same gates on Flow instead (stills free, then a first/last-frame clip with `flow_continue` or `first_frame`, cost told first). NNHC grounds instead of its four sample colours; halftone sources only from public domain or our own photos. The Vox-style collage route stays the code-only option.

### 4u. Adobe Firefly (web, through Claude in Chrome): video on the Adobe credits
firefly.adobe.com/generate/video on Raul's Adobe account: 4,000 premium credits a month, which expire at each reset and don't roll over. Checked on 2026-12-20 by opening the page and reading models, prices and balance; no clip has been generated yet, so record what differs on the first real one.

The Adobe connector in Claude does NOT generate images or video. Its only generative tool is `image_generative_expand` (extends a picture's borders). It is useful for background removal, vectorizing, voice cleanup, video resize and Stock search. Generation goes through the web page.

**Which model** (credits per second, from Adobe's price table, 2026-12-20; several are limited-time rates):

| Use | Model | Credits per second | Notes |
|---|---|---|---|
| Hero shot, long take, many references | Seedance 2.5 | 480p 45, 720p 95, 1080p 230 | Up to 30 s in one pass. Firefly rejects reference images or videos with real human faces |
| Everyday B-roll (default) | Kling 3.0 | 720p 20, 1080p 25; with audio 25 and 35 | Up to 15 s |
| Drafts and simple backgrounds | Veo 3.1 Lite | 10 | 8 s clips |
| A step up from Lite | Veo 3.1 Fast | 20 | |
| A person speaking, synced sound | Veo 3.1 | 50 | 8 s clips |
| Animating a photo with a real face | Kling or Veo, never Seedance | | Only people who agreed |

Also listed: Seedance 2.0 (90 at 720p) and 2.0 Fast (50 at 720p), Kling 3.0 Omni (same as Kling 3.0), Kling 2.5 Turbo (15 at 1080p), Firefly Video (100 at 1080p, 50 at 720p; Adobe's commercially safe model). Skip Runway Gen-4.5: 40 credits for 720p only. Kling 4.0 is in Adobe's price table (1080p with audio, 50) but was not in this account's menu; if it shows up, compare it with Seedance 2.5.

Rule: draft on Veo 3.1 Lite, finals on Kling 3.0, Seedance 2.5 for one or two shots per video. For a cheap first try compare with Flow (4t), whose stills are free.

**Workflow**
1. Use Claude in Chrome with Raul's own session. If it is signed out, he signs in; never type his password.
2. Read the balance in the account menu (top right).
3. Set model, resolution, ratio, duration and audio, then read the credit number next to Generate. That number is the real quote; the table is only for planning. The model menu scrolls, so check which model is selected after each pick.
4. Tell Raul model, seconds, resolution, credits and what will be left, and wait for his yes. One clip at a time; no retries or variants without a new yes. Never press Get Credits or Buy.
5. Download the MP4 (ask first unless he already said so), copy it to the project's `02_assets`, conform fps and size, replace or duck any generated sound, then QA (4g).
6. Prompts follow 4t: one shot, one named camera move, what stays still, no text. Remind Raul of YouTube's altered or synthetic content disclosure for realistic footage. Partner models are not covered by Adobe's commercially safe claim.

### 4u3. Adobe Stock free collection (real filmed B-roll)
The Adobe connector searches Adobe Stock from the chat. Creative Cloud Pro includes the free collection (over a million assets, videos up to 4K among them); the rest of the catalogue needs a separate paid Stock plan, and Firefly credits don't work there. Search tested 2026-12-20 ("forest fog" gave 306 free videos, a narrower query gave none); licensing and download not tested yet.

**Use it before generating** when the shot is something cameras film every day. Generate (4u, 4t) only what stock doesn't have: impossible images, a fixed look, the same character across shots.

1. Call `adobe_mandatory_init` once, then `asset_search` with `entityScope: "StockAsset"` and `filters: {"pricing": "free", "contentType": "Video"}`. Queries in English, short and broad (two words); narrow by looking at the thumbnails. Skip results with `isGenTech: true` when real footage is the point.
2. Show Raul the options and let him pick. Never use thumbnails in an edit.
3. `asset_license_and_download_stock` with the id and `size` 1080 (or 2160). If it answers with a quote or `confirmationRequired`, the asset is not free: stop, tell Raul the price and wait for his yes. The link lasts 1 hour.
4. Save the file in the project's `assets/stock/` and add a line to `CREDITS.txt`: asset id, title, licence, date.
5. Conform fps and size, grade it with the rest of the piece (4f2), drop its sound unless it helps, then QA (4g).

**Licence.**
- Videos, templates and 3D carry the Enhanced licence: no cap on copies or viewers, so they suit the monetized channel.
- Most photos, vectors and illustrations carry the Standard licence: 500,000 copies or viewers. Sources disagree on whether YouTube views count, so prefer video, or check again if a piece nears that number.
- Never use assets marked Editorial Use Only.
- Never redistribute a file on its own, inside a template, or in the shared skills repo, and never sell it as a product.
- Free assets have no Adobe indemnity and the licence says nothing about Content ID: the id in `CREDITS.txt` is the proof in a dispute.
- Stock footage of people doesn't make them say or endorse anything: keep it as generic illustration.

### 4u2. Adobe After Effects (by hand only for now)
Raul has a licence and installed it on 2026-12-20. Decision that day: no MCP. The community servers (best candidate: github.com/kumoproductions/mcp-aftereffects, MIT, After Effects 2024-2026, Node 24+) handle text, shapes, masks, keyframes, effects and expressions, which our code tools already cover, and its docs mention no tracking or rotoscoping.
- Use it by hand: Raul does camera tracking or Roto Brush in After Effects, exports, and the result goes into our pipeline.
- Reconsider the community server only for customizing an .aep template he owns, or a base he will finish by hand.
- Also seen (2026-12-21): Dakkshin/after-effects-mcp (MIT, last updated April 2026, compositions, layers, keyframes and expressions through a bridge panel). Older and narrower than kumoproductions'; same decision.

Web UI animation libraries checked 2026-12-21, not added: Emil Kowalski's skills (MIT, taste for interface animation in apps), transitions.dev (MIT, CSS transitions for web apps), react-spring (MIT), React Bits (MIT plus Commons Clause: fine to use inside our videos and pages, never resell the components), Rive and Spline (MIT runtimes, but their editors are hosted commercial apps). They are for app and website interfaces; our video routes (Remotion, HyperFrames, Cinetic, GSAP) already cover motion for video. Keep them in mind for Raul's apps (RaulOS, Mi Plata web pages). tsParticles is already routed.
- Adobe announced an official local MCP for Photoshop, Illustrator, Premiere and After Effects at MAX 2026, private beta in early 2027. When it ships, check whether it exposes camera tracking and Roto Brush; if it does, test it as a route.

### 4t2. Google Flow Music (flow-mcp): songs and beds on Raul's AI Plus plan
Google Flow Music (flowmusic.app, the former ProducerAI, model Lyria 3.5) is a separate app from Flow video, signed in with the same Google account in the same flow-mcp Chrome profile. Raul's Google AI Plus includes its Starter plan: 3000 Flow Music credits a month, about 5 per song, a balance separate from Flow video credits. The same flow-mcp server (4t, branch `windows-fixes`, commit 28dd379 or later) drives it with three tools:
- `flow_music`: composes a new song or instrumental bed from `sound` (English: genre, instruments, mood, tempo in bpm, energy, what to avoid), with `instrumental` (default true), optional `lyrics` and `title`, and `format` (WAV default, MP3, M4A). It presses Generate once and downloads every take into `C:\Users\hp\flow-mcp-out\<project>\music-NN-<title>.wav`. It spends credits: tell Raul first. If it answers `still_working`, wait with `flow_wait` on its `task_id` and never call it again for the same request.
- `flow_music_songs`: lists his library (free). Producer also makes songs on its own while he is away, at no charge.
- `flow_music_download`: downloads existing songs by exact title (free).

Measured on 2026-12-05: one instrumental take of 2:39, WAV 48 kHz stereo, in about 80 s, at -14 LUFS. Duck it about 12 dB under narration and master with 4d. Stems are not automated: Raul can take them from the song's menu (Split stems / Get stems) by hand. If he isn't signed in to flowmusic.app in the Flow Chrome window, he signs in himself. Never type his password. With `FLOW_MCP_NO_SPEND=1`, new songs are refused.

**Rights.** Google says it claims no ownership of the songs, but it grants no explicit commercial licence. Nothing covers monetized YouTube or Content ID, and every track carries a SynthID watermark. Use it for drafts, temp music and private cuts. For a monetized NNHC upload prefer Suno (his paid plan, clear commercial rights), ACE-Step (4n) or his own tracks, unless Raul decides otherwise. Never prompt for an artist's name or a specific song; describe the sound instead.

### 4w. Fit a song's stems to the cut (music-fit)
Our own tool: code and README in raul-creates/video-skills `tools/music-fit/`; on the laptop a working copy lives in `/c/Users/hp/Videos/studio/_music-fit` (refresh it from the repo when the repo is newer). Python with `pip install -r requirements.txt` (numpy, scipy, soundfile, librosa, soxr, pedalboard, pyloudnorm) and FFmpeg with `rubberband` (the Gyan full build has it). It takes a song as stems and places its bars on the picture: a section change on a cut, drums in on a reveal, a breakdown under a quiet line, the exact length of the video. It never composes: for an original score use ReelCue.

1. **Stems.** Flow Music exports 4 Demucs-style stems as m4a at 48 kHz: `vocals`, `drums`, `bass`, `other` (an instrumental comes with a silent `vocals`). Suno exports up to 12. Roles are guessed from file names; silent stems are skipped. If there is only a mix, split it first with Demucs (4j). Unzip downloads into their own folder.
2. **Song.** `python analyze_song.py <stems_dir> song.json`. Fits a fixed beat grid to the drum stem and extends it over the whole song (intros without drums get bars too), finds downbeats, measures each stem per bar, and splits sections where the arrangement changes (a stem entering, dropping out or moving 6 dB) or the harmony changes. It prints a table: label, bar, time, energy, level per stem. Labels are A/B/C by similarity, not verse/chorus; allin1 (WSL) gives functional names if ever needed.
3. **Picture.** `python video_cues.py <video> cues.json [--timeline timeline.json] [--srt subs.srt]`. Our Remotion projects have `public/timeline.json`: use it, the cuts and speech lines are exact to the frame. Without it, ReelCue's `video_analyzer.py` (if installed) or FFmpeg scene detection; soft transitions don't show as cuts there, so look at frames. Speech comes from the timeline or an SRT (Whisper); without one, `speech` is empty and that means unknown, not silent.
4. **Arrangement.** Write `arrangement.json` by hand from both tables (format in `render.py`'s header, example in `example-arrangement.json`): per segment `at` (video time where its source downbeat lands), `src_bar`, `stems` with dB per stem (unnamed stems are muted, `"*"` sets all), `fit`. Craft rules:
   - Land downbeats on cuts and on the hit points of the picture (a reveal, a flash, the peak of a designed swell), not on the first frame of a fade.
   - Pick the start of the first segment so its bars arrive on the first cut: `at = cut - k * bar_s`.
   - Between two cuts, `"fit": "stretch"` fits a whole number of beats with rubberband. Keep it within 3 % on drums; up to 6 % is fine on drumless material. Beyond that, change the beat count or the source bars, or accept a half bar (a dropped beat is common in scoring and a breakdown hides it).
   - Continuous source bars between segments avoid audible seams; jump only on a downbeat.
   - Strip back under dense narration (pads only, or pads plus soft bass); full sections in gaps and reveals.
5. **Render.** `python render.py arrangement.json <vN>` writes `music.wav` (48 kHz, exactly N = round(video_duration*48000) frames, ReelCue's bus format), each placed stem in `stems/`, and `render_report.json` with stretch ratios and beats per span. Check the report, then that drum onsets sit on the planned beats (within about 30 ms) and that joins have no clicks.
6. **Mix and finish.** `python finish.py <video> <vN> <vN>/mix --cues cues.json --voice voice.wav --voice-raw --fx sfx.wav --ceiling -2.0` (`--voice-offset` / `--fx-offset` when those files don't start at video second 0). It builds a ReelCue bus folder (music, voice, fx, `mix.json`), sets the music level by measurement (default 20 dB under the voice while it speaks with a -9 dB duck, so about 11-13 dB under in the gaps), and finishes with ReelCue's `cue.py finish` when ReelCue is found (a `_reelcue` folder next to the music-fit folder, or `REELCUE_DIR`), or with its own equivalent otherwise (`--engine own`). Keep `--ceiling -2.0`: with ReelCue's default -1.35 the music-only MP4 came out at -0.69 dBTP after AAC. Outputs `final/full.mp4`, `final/music.mp4`, both WAVs and `levels.json`.
7. **Review.** Deliver it as a preview until Raul listens; if something is off, revise the arrangement (entries, sections, joins) before the mix.

Tested and approved by ear 2026-12-05 on the laptop: Flow Music "Futuro Cotidiano" (92 BPM, 154 s) fitted to `antes-de-nacer` S01-S03 (32.3 s, 4 segments, stretch 0.3 % and 3.1 %), mixed with Raul's voice and the project's sfx; both engines gave -14.0 LUFS, -1.8 to -2.0 dBTP, music -20.0 dB under the voice. Test project: `/c/Users/hp/Videos/studio/music-fit-prueba`.

### 4x. Google Colab GPUs (Wan 2.2 and other heavy jobs)
Since 2026-09-22 Google AI plans include premium Colab. AI Plus gives priority access to faster accelerators (T4, L4, A100 when free), but no Premium GPUs and no background execution (Ultra only): keep the browser tab open and jobs under about an hour. Use the Google account that holds AI Plus (the Somos Ryzen account); outputs go to that account's Drive.

**How it runs.** As notebooks Raul opens in the browser: Claude writes the `.ipynb` into `C:\Users\hp\Videos\colab-wan22\` (or the project folder), Raul uploads it in Colab, picks the runtime and runs all. The official CLI (github.com/googlecolab/google-colab-cli, Apache-2.0) is Linux and macOS only. Raul allowed its hosts for the cloud sandbox on 2026-12-07, so a cloud session can drive his Colab directly (`video-studio-cloud` 3f19): SDXL levels for an infinite zoom (about 13 s per image on an L4) and GPU capture of heavy three.js scenes (0.10 s per 1080p-wide frame, tested 2026-12-08). From the laptop, the route is now Google's official Colab MCP (`video-studio-cloud` 3f18b has the tools and the file transfer): register `"colab-api": {"type": "http", "url": "https://colaboratory.googleapis.com/mcp", "headersHelper": "node <tools>/colab-api/headers.js"}` in `~/.claude.json` (back it up first), where `headers.js` runs `gcloud auth application-default print-access-token` and prints `{"Authorization": "Bearer ...", "x-goog-user-project": "colab-video-100168"}` without ever writing the token to disk. Setup once: Google Cloud CLI (`winget install --id Google.CloudSDK --exact`, run gcloud from PowerShell, since the space in "Cloud SDK" breaks `gcloud.cmd` in Bash), `gcloud auth login` and `gcloud auth application-default login --scopes=openid,https://www.googleapis.com/auth/cloud-platform,https://www.googleapis.com/auth/userinfo.email,https://www.googleapis.com/auth/colaboratory` as somosraisen, `gcloud config set project colab-video-100168`. Replace the old browser-based colab-mcp if present. Notebooks stay the fallback. Colab itself reaches Hugging Face, so models download there (about 31 GB for Wan 2.2 5B, a few minutes; set an `HF_TOKEN` secret for faster downloads). Read results back with the Google Drive connector when it is on that account.

**Notebook rules (learned the hard way).** Set `PYTORCH_CUDA_ALLOC_CONF=expandable_segments:True` in the first cell, before importing torch. Generate with `output_type='latent'` and `torch.save` the latents to Drive before decoding, so a failure at the end doesn't lose the run; then free the transformer and text encoder, move the VAE (float32) to the GPU, `vae.enable_tiling()`, undo the latent normalisation (`latents / (1/latents_std) + latents_mean`) and decode. Without tiling the VAE ran out of memory on an L4 after 17 minutes of generation. Export with `export_to_video(..., fps=24, quality=9)`: the default quality 5 gave a 138 KB file for 5 s. Log every step and every error to a `log.txt` in Drive. A T4 (16 GB, no real bfloat16) is not worth it for Wan at 720p: wait for an L4.

**Wan 2.2 TI2V-5B, measured 2026-12-05 on an L4.** Text to video, 1280x704, 121 frames (5 s at 24 fps), 40 steps, bfloat16 with `enable_model_cpu_offload()`: load 137 s, generation 1053 s (about 25 s per step), tiled decode 209 s with a 15.6 GB peak. About 21 minutes per 5 s clip, free. The NNHC look block held (steel blue, crushed shadows, matte-painting quality), but motion was weak: the dolly-in barely moved and the dust didn't show. Flow does 8 s in about 94 s for 24 credits with more motion and more photorealism, so Colab Wan is a free complement, not a replacement.

**Best use: animate an approved still.** Make the still in Flow (free) or anywhere, upload it to Drive as `NNHC-colab/wan22/entrada.png`, and run `wan22_i2v_v3.ipynb` (`WanImageToVideoPipeline`, same model and the same latent and tiling scheme). Its prompt only describes the motion: one camera move at a stated pace and what changes (dust, flame, smoke, water), plus what stays still. Good for slow background and establishing shots. The A14B models (27B MoE) need an A100 of 40 GB or more; AI Plus rarely gets one.

### 4s. Higgsfield (paid generated video and images)
Installed 2026-12-02: `@higgsfield/cli` 1.2.2 from npm (its postinstall downloads the `hf` binary from the GitHub release and checks its SHA-256), signed in, workspace `0d5553d6-e525-4dfb-9d14-56008761d593` set. Companion skills `higgsfield-generate` and `higgsfield-youtube-thumbnail` installed with `npx skills add`; `soul-id`, `video-explainer` and `faceless-video` left out on purpose (the last two overlap `narrated-explainer`). Raul is on the Lite plan with few credits.

1. **Credits are real money.** Every CLI generation spends credits; free or unlimited generations only apply on higgsfield.ai. Raul explores looks on the web; the CLI is for shots already decided.
2. **Pick the model.** `higgsfield model list --json`, then `higgsfield model get <id> --json` for its parameters. Seedance 2.5 (`seedance_2_5`) is the default for image-to-video with `--start-image`, `--end-image`, `--video` or `--audio` references. Check the plan limits in the schema (Seedance 2.0 `std` mode needs Plus or higher).
3. **Cost check, always.** Run `higgsfield generate cost <model> <same flags>` and `higgsfield account status`, then show Raul model, duration, resolution, credits and balance, and wait for his ok. This overrides rule 5 of `higgsfield-generate` ("don't pre-estimate cost"). One shot at a time; no retries or variants without a new ok.
4. **Generate.** Prompt in `assets/gen/prompts/<shot>.txt`, frames in `assets/gen/frames/`. `cat assets/gen/prompts/<shot>.txt | higgsfield generate create <model> <flags> --wait --json > assets/gen/<shot>.json`. Ask for a duration at least as long as the shot.
5. **Collect.** Read the result URL from the JSON (note the field name here the first time), download it with curl to `assets/gen/<shot>_<job_id>.mp4`, and add a line to `assets/gen/log.md`: model, flags, credits, job id, URL. Normalise with FFmpeg to the project's fps and size, then check frames (4g) before it goes into the edit.
6. **Never run the bootstrap.** `higgsfield-generate` tells the agent to `curl ... install.sh | sh` when the CLI is missing. Don't. If `higgsfield` is missing or the session has expired, stop and tell Raul (`higgsfield auth login` is his to run). First local session after 2026-12-02: open the installed `higgsfield-generate/SKILL.md` and replace that bootstrap step with "if the CLI is missing, stop and tell Raul".
7. **Thumbnails.** `higgsfield-youtube-thumbnail` for NNHC and ABRAZO covers, same cost check first.
8. **Cloud sessions.** Not set up there; the claude.ai Higgsfield connector only reads balance, catalogue and history, and imports Claude Motion MP4s.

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

## ffmpeg-skill (cuts, captions and Shorts from a talk)

github.com/kajisho5/ffmpeg-skill (MIT). One command cuts pauses and ums, reframes to 9:16 following a face, burns word-by-word captions, sets loudness and checks the output. Tested in the cloud 2026-12-30, **not yet on this laptop**; install only with Raul's ok. Build from source with `cargo build --release --locked` rather than the packaged binary. It can listen with Whisper already here through `FFMPEG_SKILL_LISTENER` (see its `docs/listeners.md`). Its titles and captions do not follow the brand kit, so check frame 0 against the cover rule.

## Ajian Motion (procedural human motion)

github.com/Ajian-Motion/ajian-motion (MIT for the engine and generated motion). Walks, runs, turns, gestures and presets exported as BVH for our own characters in Blender. Tested in the cloud 2027-01-01 as skeleton only; **Blender import and retargeting not tested**, install only with Raul's ok. Never use its Ajian character or the Full Kit (non-commercial). Run `motion.py --check` on every clip.

## Outside toolkits

These are complete skills or toolkits by other authors (MIT, or Apache-2.0 for video-shotcraft). Fetch them when the route calls for them and follow their own instructions, with Raul's defaults on top.

### Threejs-Awesome-Graphics-Agent-Skills
github.com/scottstts/Threejs-Awesome-Graphics-Agent-Skills (MIT, by Scott Sun; licence checked 2026-12-27, untested). Skill pack plus example gallery for three.js: router, reference reading, camera direction, procedural materials and geometry, atmosphere, precipitation (rain with puddles, snow build-up), ocean, cloth, glass, lava. First candidate for rain and wet streets. Start with `threejs-skill-router` and read only the skills it names. Its examples ship third-party models and HDRIs (for example `cyberpunk.hdr` in wet-puddle-rain): check each asset's licence or use a Poly Haven CC0 one, and never publish an example as ours. Drive scenes from a frame clock with seeded randomness, and time one frame before planning a shot. On Isma's PC (Vega 11) send heavy scenes to Colab.

### three-geospatial
github.com/takram-design-engineering/three-geospatial (MIT; checked 2026-12-27, untested). Physically based sky (`@takram/three-atmosphere`) and volumetric clouds (`@takram/three-clouds`) for three.js and React Three Fiber. Both beta, with a WebGPU rewrite in progress: pin versions.

### gl-transitions
github.com/gl-transitions/gl-transitions (MIT, two transitions BSD; checked 2026-12-27, untested). GLSL transitions between two shots. Drive `progress` from the frame number and read each file's header for author and licence. A plain cut is still the default.

### RAFT
github.com/princeton-vl/RAFT (BSD-3-Clause code; untested). Optical flow, only for the flicker check when OpenCV flow is not enough. Needs PyTorch (Colab on Isma's PC). Check the terms of the pretrained weights first.

### Lemo-Opuscar (99 styles)
The library is github.com/lemomo-ai/lemo-opuscar (by Lemomo, tuned for Claude Opus). Since version 2.0 (2026-11) its licence is split: code MIT; docs and style guides (every `.md`, image prompts) CC BY-NC 4.0 plus an extra permission to follow and adapt them to make your own films, commercial ones included; its demo films CC BY 4.0. Films Raul makes with it are his, commercial use included, no credit needed. Don't share or publish its docs or adapted style files outside his project files, don't reuse its demo films or their six excluded narrations, and never use Clawd (Anthropic's character) from its demos. Fetch it and hand over to its own instructions. Browse the styles at https://lemomo-ai.github.io/lemo-opuscar/ when Raul wants to choose.

1. **Get it.** A `lemo-opuscar` folder may already be in Raul's home; otherwise `git clone --depth 1 https://github.com/lemomo-ai/lemo-opuscar ~/lemo-opuscar` (or `git -C ~/lemo-opuscar pull`). Its skill folder is `~/lemo-opuscar/plugin/skills/lemo-opuscar/`; treat that as "the skill base directory" in its instructions.
2. **FFmpeg 7+ is required**, and its docs say to use WSL on Windows. Check with Raul before setting WSL up; in a hurry, the cloud version works (see `video-studio-cloud`).
3. **Follow it.** Read `~/lemo-opuscar/plugin/skills/lemo-opuscar/SKILL.md` and do exactly what it says (setup script, `deps`, then `$LIB/AGENTS.md`). Its `deps voice` tier adds Kokoro and a Whisper check.
4. **Raul's defaults on top:** Spanish or English as he asks; narration fluid and natural, not clipped AI rhythm; facts on screen sourced; master to -14 LUFS; QA pass 4g on the final file. The channel is monetized: films made with it are fine (see the licence note above); any third-party music or footage still needs a licence.

### 3dviz-pro-max (crafted 3D studies and worlds)
github.com/viettranx/3dviz-pro-max (MIT, by Viet Tran; three.js 0.180). A ten-step workflow, a catalog of 223 recipes and 37 runnable studies (anatomy, maths, physics such as orrery, double pendulum, optics and magnetic field, crafted miniatures, night lighting). Install as a Claude Code plugin (see its `docs/installation.md`) or clone to `/c/Users/hp/Videos/studio/_3dviz`. The studies are interactive pages on a real-time clock with UI panels: for video, hide the UI, drive motion and camera from `t` and render through HyperFrames, OpenFilm or Remotion. Anatomy meshes are BodyParts3D (separate download): keep their attribution and check the licence before use. The GPU makes the heavy village and night scenes practical here. Tested in the cloud 2026-11-21 (studies built; orrery and double pendulum rendered); not yet on the laptop.

### diorama (tiny three.js worlds in pixel or toon)
github.com/sloemo01/diorama (MIT, by Nehal Kanak; `npx -y @sloemo/diorama <dir>`). A playbook and code kit for staged scenes on a slab in pixel, stroked-toon or both, with toy-scale people that move, a pure function of `t`, and a QA harness; assets must allow commercial use, logged in `refs/SOURCES.md` and `CREDITS.md`. A full session per scene. Its demos are its own, and one uses Nintendo characters: never a licensed character in NNHC. Not tested yet.

Also looked at on 2026-11-21 and not used: ClaudeAnimationBase (built around Clawd, Anthropic's character, which we never use; anidoodle covers painted looks), Taste Skill, Hallmark, unslop and Open Design (web design, not video).

### claude-animation, civilization-film, motion-graphics-skills
Full notes in `video-studio-cloud` "Outside toolkits"; on the laptop the same steps apply, with three differences: claude-animation still needs the `canvas.data()` memory fix in `lib/film.mjs`; civilization-film's fast engine uses the Mac hardware encoder, so render with `--engine shot` here too (the RTX makes it faster than the cloud's 5 frames/s); motion-graphics-skills can be installed with `npx skills add charlie947/motion-graphics-skills` and used skill by skill (skip `apple-launch-film`). Civilization-film's footage is CC BY 4.0 with a required credit; NNHC builds its own. Tested in the cloud 2026-11-21; not yet on the laptop.

### huashu-motion (motion films you edit by pointing at the frame)
Full notes in `video-studio-cloud` "Outside toolkits". On the laptop: `npx skills add alchaincyf/huashu-motion` or clone to `/c/Users/hp/Videos/studio/_huashu-motion` and `npm install`; `om studio <dir> --lang es` opens the editor in his browser, where he clicks a frame and types the change, and the agent handles it with `om inbox --wait`, `om look`, `om done`. `om samples build` once for the real-instrument pack (about 55 MB). Same rules: turn off the signature (`data-om-signature="off"`), take only the mechanics from the kurzgesagt, math-3b1b and vox-collage templates, never use the "bean Huashu" character, master to -14 LUFS, QA pass 4g. Tested in the cloud 2026-11-23; the studio not yet on the laptop.

### anidoodle (32 drawn styles that draw themselves)
github.com/alexgreensh/anidoodle (Apache-2.0, by Alex Greenshpun, very active; README also in Spanish; collects nothing). Illustrations, drawing timelapses, films, loops, explainers and interactive pieces in 32 code-drawn styles (engraving-like ballpoint and scratchboard, woodcut, sumi-e, cyanotype blueprint, chalkboard, ink and line-wash, charcoal erasure, embroidery, cut paper, riso, pixel art, low-poly 3D and more); a drawing can build itself on screen stroke by stroke; music written in code; backends for Playwright, Remotion and HyperFrames; PNG, MP4, GIF, WebM/APNG with alpha and one offline HTML file; a gate for determinism and dead air. Overlaps Animate: show Raul both when a hand-drawn look is wanted.

1. **Get it.** In Claude Code: `/plugin marketplace add alexgreensh/anidoodle`, then `/plugin install anidoodle@alexgreensh-anidoodle`; or clone to `/c/Users/hp/Videos/studio/_anidoodle` and read `skills/anidoodle/SKILL.md`. Node 20+, FFmpeg; `scaffold.mjs` a project, `npm install`, `npx playwright-core install chromium` once.
2. **Render.** `node tools/still.mjs`, `node tools/render.mjs <name> --out out/x.mp4 --poster-frame N`, `node tools/gate.mjs <name>`.
3. **Its demos are its own** (pocket watch, heron, cheetah, owl, mascots): study them, make new pieces. Its optional sound pack: CC0 instruments plus CC BY 4.0 room recordings that need credit (OpenAIR, University of York).
4. **Raul's defaults on top:** facts sourced, -14 LUFS, QA pass 4g.

Tested in the cloud 2026-11-21 (a still and two drawing demos rendered); not yet on the laptop.

### Animate (hand-drawn procedural styles)
The toolkit is github.com/cth9191/animate (MIT). Fetch it and follow its own instructions.

1. **Get it.** `git clone --depth 1 https://github.com/cth9191/animate ~/animate` (or `git -C ~/animate pull`). Its skill folder is `~/animate/plugins/animate/skills/animate/`; all paths in its SKILL.md are relative to that folder.
2. **Requirements.** Node 18+, ffmpeg, `npm i -g playwright && npx playwright install chromium`. Optional `pip install faster-whisper` for voice timing.
3. **Follow it.** Read `~/animate/plugins/animate/skills/animate/SKILL.md` and do what it says: intake, story check, look check, storyboard, build, review. Pieces go in `<project>/pieces/<name>/`.
4. **Voice.** Qwen3-TTS or Raul's recording, timed with faster-whisper; or Kokoro sentence by sentence.
5. **Raul's defaults on top:** Spanish or English as asked; fluid, natural narration; master to -14 LUFS; QA pass 4g.

Tested 2026-11-02 in the cloud (gallery and a demo export); not yet on Windows.

### CLIdeo (talking-head to reel)
The editor is github.com/matheusbgodoi/clideo (MIT): a skill plus a CLI and a Remotion engine. It transcribes with faster-whisper and cleans audio with DeepFilterNet.

**Unavailable for new installs since 2026-12-13:** both GitHub repos (`clideo`, `CLIdeo-AI`) are gone. A copy already installed in `~/.agents/skills/clideo` still works; otherwise use video-editor-architect or Scarlet.

1. **Install once** (tell Raul first): `npx github:matheusbgodoi/CLIdeo-AI install`, then `node ~/.agents/skills/clideo/scripts/clideo.mjs setup` (Remotion engine, Python venv, fonts). Requirements: ffmpeg, Node 18+, Python 3.10+, Chrome.
2. **Follow it.** Read `~/.agents/skills/clideo/SKILL.md` and its `references/workflow.md`; every command is `node ~/.agents/skills/clideo/scripts/clideo.mjs <command>`. Respect its two gates (edit plan before render, finished reel with QA numbers) unless Raul says to go end to end.
3. **Language.** Set the spoken language explicitly (`es` for Raul in Spanish). Captions are what was said, not a script.
4. **Footage** lives in `C:\Users\hp\Videos` (OBS, Captures). Work on copies; never alter the originals.
5. **Raul's defaults on top:** -14 LUFS, platform safe zones, and the QA pass 4g.

Not tested yet. Verify on first use and update this skill with what differs.

### Claude Animated Shorts (2D characters in an inked 3D world)
The toolkit is github.com/mromidev/claude-animated-shorts (MIT, by Mr omi): a skill plus the full source of one 67 s short, "The Bridge That Fell for a Song", built with three.js inside Remotion (toon characters drawn on Canvas2D cards, painted town, ink outline pass, lens blur, grade, camera rules), synthesized SFX and march score with ducking, and frame-by-frame QA scripts. Use it only when Raul asks for that kind of Short.

1. **Get it.** `git clone --depth 1 https://github.com/mromidev/claude-animated-shorts /c/Users/hp/Videos/studio/_animated-shorts`. Read its `SKILL.md` (the pipeline, look values and gotchas) and start each new short from `templates/bridge/` copied into `src/videos/<name>/` of a Remotion project; sound from `templates/audio/`, QA from `templates/scripts/`.
2. **Dependencies.** Remotion with `@remotion/three`, `@react-three/fiber`, `three`, `postprocessing`, `@react-three/postprocessing` (`--legacy-peer-deps`), Node, Python 3, ffmpeg. The 3D props come from Kenney's CC0 kits (nature kit and similar, kenney.nl), which are NOT in the repo: download the `.glb` files named in `world.ts` (`KENNEY` list) into `public/bridge/kenney/`. Without them only the sky renders (tested 2026-11-03 in the cloud: blank sky frames). It needs the RTX; don't attempt it in a cloud session.
3. **Disk.** Every Remotion bundle copies `public/` (~1.3 GB) into the temp folder and never deletes it; the author filled 110 GB in four look rounds. Before the first render, point `TEMP`/`TMP` at a folder on the drive with the most free space, check `df -h`, and when a project is finished ask Raul before deleting its `remotion-webpack-bundle-*` folders.
4. **Override its rules with Raul's.** Its SKILL.md hard-codes the author's preferences (English only, no captions, its mix levels, "just do it" after the script). For Raul: Spanish or English as he asks; captions only if he wants them; mix to -14 LUFS with 4d; fluid, natural narration, no clipped AI rhythm; facts sourced; checkpoints from `narrated-explainer` (length, script, voice, first 20-30 s).
5. **Never use its reference material for the look.** `references/frames` and `references/sheets` are frames from another creator's channel, included "for style study only". Don't compare against them, don't put them in any output, and don't chase that channel's look or script formula: NNHC is monetized and must not read as an imitation. Keep the engine and the craft (camera rules, ink and lens values, QA loop), and give each short its own palette, characters and world.
6. **Voice and timing.** Its story timing runs on a `words.json` of word times: generate the voice sentence by sentence (Qwen3-TTS or Kokoro) and build word times with faster-whisper on the laptop, then hand-check them.

Not rendered end to end yet; the first real short will be the test. Update this section with what differs.

### video-shotcraft (shot-card library and product promos)
github.com/Vincentwei1021/video-shotcraft (Apache-2.0, actively maintained): 124 tuned motion recipe cards with Remotion source, a finished promo template (Ink Press), beat sync and sound design. Its own README says the cards are general motion vocabulary, usable for single shots in any video. Gallery to browse with Raul: https://vincentwei1021.github.io/video-shotcraft/

1. **Get it.** `git clone --depth 1 https://github.com/Vincentwei1021/video-shotcraft /c/Users/hp/Videos/studio/_shotcraft` (or `git -C /c/Users/hp/Videos/studio/_shotcraft pull`).
2. **Cards for any Remotion shot.** `demos/<category>/<card>/`: typography 22, transition 15, effects 15, interaction 11, camera 10, opening 10, rhythm 8, outro 6, data 5. Each card is a Remotion component whose header documents the timing table, hierarchy and easing; shared helpers are in `demos/_fixtures/`. To use one: copy the card folder plus `_fixtures` into the project, read the header, keep its timing and motion logic, re-skin it to the project's theme (colours, fonts, copy), and remove the shotcraft wordmark and sample text. Tested 2026-11-03 in the cloud: `typography/blur-slide` rendered 120 frames at 1080p in ~1 min with no extra setup.
3. **Product promos** (Raul's apps, demos for CQ Fluency's SIT): follow its `SKILL.md` (in Chinese). It offers three modes (use its template, autonomous, co-creation); default to co-creation so Raul approves the brief, look and storyboard. Real page captures go through Playwright. For a launch clip that feels like one continuous take: each beat grows out of the previous one instead of replacing it, a cursor or hand causes every change, and hard cuts appear only where they mean something.
4. **Sound.** Its SFX come from Freesound (`python assets/scripts/sfx-source.py search "paper slide" --max-duration 1`) and its BGM options from Mixkit (free for commercial use). Prefer CC0 or CC-BY sounds, never NC, and keep the credits file it writes.
5. **Licence.** Apache-2.0 allows commercial use. Keep the licence header in any source file copied into a project; nothing is needed in the video itself.

### video-agent (edit real footage to a treatment)
github.com/agamm/video-agent (MIT): a Python CLI of frame-accurate ffmpeg commands plus 12 craft skills in `.claude/skills/`, with `editor` as the director. It reads the footage (metadata, transcript, frame grids), picks a treatment (documentary, montage, trailer, tutorial, news, workshop, vlog, explainer-short) and composes the rest: filler removal, cutting rhythm (J/L cuts via `audio_lead`, silence collapse, shot-length variation, beat snapping), transitions, overlays, reframe, grade, captions. The cut lives in an `edit.json` EDL with a written reason per cut, so it can be reviewed and re-rendered. Use it for Raul's own footage (interviews, OBS recordings, Carina's sessions, travel clips); CLIdeo stays the tool for vertical talking-head reels.

1. **Get it.** `git clone --depth 1 https://github.com/agamm/video-agent /c/Users/hp/Videos/studio/_video-agent`. Copy `video_agent.py` into the project instead of editing the clone, then patch two Mac-only defaults: (a) `VCODEC = "h264_videotoolbox"` → `VCODEC = "h264_nvenc"`; (b) transcription uses `mlx-whisper` (Apple Silicon only). Replace the body of `whisper_segments()` with faster-whisper (`WhisperModel('large-v3', device='cuda', compute_type='int8_float16').transcribe(src, word_timestamps=True)`, mapped to the same `{start, end, text, words}` shape), or with Raul's existing Whisper. Its EDL renderer uses FFmpeg 7 syntax: check `ffmpeg -version` is 7 or newer. In the cloud, `info`, `tighten`, `edl` (with `--report`) and `reframe` were tested 2026-11-03.
2. **Run it** as `python video_agent.py <command>` (their docs say `uv run video-agent`); deps `pip install av pillow python-dotenv`. Read `.claude/skills/editor/SKILL.md` first, then only the craft skills the treatment calls for (`cutting-rhythm`, `filler-removal`, `edl-edit`, `video-transitions`, `video-overlay`, `captions`, `reframe-social`, `color-grade`, `audio-edit`).
3. **Keep its order of operations**: content cuts → rhythm → transitions → reframe → audio → overlays and captions last → one final encode. Confirm the treatment with Raul before a long render.
4. **Skip** `grok-video-edit` (paid xAI cloud VFX) and `yt-dl` for anything Raul doesn't own.
5. **Several takes of the same line** (Raul re-recording a sentence): transcribe every take, line them up against the script, keep the cleanest take of each line, and cut with zero dead air between sections; say which take was kept.
6. **Raul's defaults on top:** -14 LUFS via our mastering step, safe zones for vertical, QA pass on the final file.

### Vox-style paper collage and long-to-Shorts clips (from Melvynx/video-agent-skills)
github.com/Melvynx/video-agent-skills (MIT), skill `skills/vox/`: one photo and an idea become a 6-15 s paper-collage animation (halftone cut-outs with a white scissor rim, torn-paper title strip, aged grain, 12 fps stop-motion moves, slow push-in with parallax). Strong fit for NNHC history, philosophy and esoteric segments: an engraving of a philosopher, a map, a manuscript page. Never put Vox's name or logo on screen; the look is generic, the brand is theirs.

1. **Get it.** `git clone --depth 1 https://github.com/Melvynx/video-agent-skills /c/Users/hp/Videos/studio/_melvynx-skills`; read `skills/vox/SKILL.md`, `references/animation.md` (the tested page with `window.setT(t)`) and `references/look.md`.
2. **Layers.** The skill generates plates and cut-outs with Codex's image tool (Raul's ChatGPT plan). Alternatives that avoid that: public-domain engravings, paintings and maps (download them from Wikimedia Commons), Raul's own photos, or ComfyUI on the laptop. Cut people out with `rembg` (its model downloads from GitHub); the halftone is done by the page, so a real photo is never redrawn. Only photos of people who agreed, or public domain.
3. **Capture.** Use its `capture.mjs` as written (`npm i puppeteer@24` in the project folder). Check 3 frames before delivering.
4. **Use in longer videos:** render each collage as its own clip at the project's size and fps and drop it into a `narrated-explainer` shot or an FFmpeg edit; match its paper palette to the video's theme.
5. **`clips` (long video into Shorts).** It reads one of Raul's long videos (an NNHC episode, a Carina session, a livestream), finds the passages that stand alone (one complete idea in 20-60 s), scores each on five points and keeps those at 7/10 or more, then cuts and edits them with its `short-editing` engine (captions, cuts, hook, 1080x1920) and turns the ideas too spread out to clip into new Short scripts. It needs `studio-setup` once (Node 20+, ffmpeg, yt-dlp, its engine, his style) and only Raul's own videos. On the laptop it transcribes local files with whisper.cpp (free, offline); its face tracking uses MediaPipe off the Mac. For an animated NNHC explainer, use its selection and scoring only, then re-render the chosen passages vertically from our own project files instead of cropping the 16:9 video.
6. **The rest of that repo:** `short-editing` on its own duplicates CLIdeo; `broll` (a searchable library of Raul's own clips, tagged once from contact sheets) is worth borrowing when he has a footage folder to index; `codex-images` makes thumbnails and stills through Codex on his ChatGPT plan (laptop, when he wants it); `short-translate` dubs a take into another language in his own cloned voice through ElevenLabs Dubbing, paid per minute, so estimate the minutes and ask first. Skip `steal` (copying another creator's edit style), `editing` (its own router), `studio-script` (its hooks and humanize pass are English and French only; our script skills cover it), and `insta-audit`, `outliers` and `publish`, which depend on the paid Treg service.

### Scarlet (AI video editor, desktop app)
github.com/Forward-Future/scarlet (MIT, Matthew Berman and contributors; checked 2026-12-09, in active early development). A native Tauri app for Windows x64, macOS and Ubuntu: agents edit a cut list, Scarlet re-renders only the seconds around each change, and every edit waits in **Needs review** with instant before/after, the cut transcript and timeline handles. It signs in with Raul's existing Claude Code plan (no separate AI billing). Transcription is local Whisper large-v3-turbo with forced word alignment in English **and Spanish** and filler detection; footage stays untouched and local.

- **Install:** the Windows build from its GitHub releases (tell Raul first; it is his decision to install an app). Packaged releases send anonymous usage reports to PostHog (no media, transcripts or prompts); offer to turn them off in its settings.
- **Where it fits:** long recordings Raul wants to steer himself: the podcast (its `/podcast` skill chains multi-cam sync, a conversational dialogue pass, levels, J and L cuts, lower thirds and color match), talking heads, tutorials, video essays. Styles hold captions, HTML motion-graphic templates, stings, transitions and LUTs; Mixes give a 9:16 Short from the same project.
- **Its editing skills** (`skills/` in the repo, MIT: `podcast`, `dialogue-pass`, `talking-head`, `video-essay`, `split-edits`, `music-under-speech`, `even-levels`, `hook`, `short`, `fit-length`) are good editorial checklists for our own agent edits too; read the one that matches before cutting with video-agent.
- **Driving it from code, not only the app:**
  - **MCP, on the laptop:** with the desktop app open, add `scarlet-engine mcp` (from the installed app) as a stdio MCP server in Claude Code. It connects to the running app and follows the latest project, so Claude can read the transcript and timeline, propose cuts and run its skills, while Raul sees every proposal in **Needs review** and approves it there. Whole-video MCP requests still need his approval in the app.
  - **Headless engine, Linux only:** `serve --headless` plus `cli` (import, `timeline_propose`, `edit_manage approve_change`, `export`) runs a whole edit from a script with no app (`docs/headless.md`). On Windows that means WSL; in practice, run it on Colab (open internet and a GPU for Whisper).
  - Building from source needs Go 1.27.4, which it downloads from go.dev; the cloud sandbox blocks go.dev and proxy.golang.org, so the build fails there (checked 2026-12-13). Point `SCARLET_GO` at a Go 1.27.4 binary when one is available.
- Not tested end to end yet. The first real test is one podcast episode on the laptop, driven through MCP.

### Wan2GP (open video models on a small GPU)
github.com/deepbeepmeep/Wan2GP (WanGP Community License 2.0, checked 2026-12-16; very active). One app with a web UI and a headless API that runs open video, image, music, speech and 3D models with heavy memory management: some models from 4 GB of VRAM, which suits the RTX 3050 with 64 GB of RAM. Licence: free, including inside a company; outputs are ours and can be sold; credit WanGP only when an output itself is sold or licensed; never resell it, embed it in a paid product or host it as a service. Each model keeps its own weights licence (the table in `video-studio-cloud` 3f22: Wan 2.2 Apache-2.0, LTX-2.x free under USD 10 M revenue, HunyuanVideo not valid in the EU, UK or South Korea). Use the low-VRAM memory profile and short clips; for anything above 480p or longer than a few seconds, run on Colab instead. Not yet tried on the laptop.

### Cinetic Studio v3 (motion design films in Python)
github.com/Leonxlnx/cinetic (MIT, v3.0.0, checked 2026-12-20). A portable skill, `cinetic-studio`, for kinetic type, logo and title moments, product-style explainers and seamless loops, rendered by Python tools (skia-python, uharfbuzz, numpy, scipy, OpenCV) and FFmpeg; CPU only, so the laptop runs it as well as the cloud (tested there: 4 to 5 s clips at 1080p60 in under a minute). Install it as its own skill; setup and house rules are in `video-studio-cloud` 3f24.

### Video2X (upscale and interpolate in one Windows app)
github.com/K4YT3X/video2x (AGPL-3.0, used as a program, outputs ours; checked 2026-12-21). A Windows GUI and CLI that runs Real-ESRGAN, Real-CUGAN, Anime4K v4 and RIFE through ncnn and Vulkan, so it works on the RTX 3050 without PyTorch or CUDA setup and with modest VRAM. Use it when Raul wants to upscale or smooth a whole clip by himself, or as the simplest laptop route to the same models we already run by script. Not yet tried. Shotcut (GPL) is another free desktop editor Raul can use by hand, like Concat without the MCP.

### FormFrame (headless 3D, VFX, mograph and edit CLI; experimental)
github.com/sungkue/FormFrame (sungkue; checked 2026-12-15, launched 2026-12-07). One pure-Rust binary with zero crate dependencies and 42 ops in six domains: modelling (`make-model` script language, retopo, bake, mesh QA), rigging, motion (multi-view and silhouette mocap, retarget, root motion, clip edits), lookdev (`shot` with VFX presets: slash, beam, aura, slam, explosion, water wave, physics throw, space flyby), cinematic (`edit`, `sound`, `beat-detect`, framing QA, mograph with a sync, layout, readability and motion report) and batch jobs. Jobs are JSON; `formframe tool index --json`, `tool template NAME --minimal`, `tool describe --op shot --fields ...`, `submit --dry-run` first, then `submit --summary report.json job.json`, and read the saved report.

- **Licence:** AGPL-3.0-or-later or a paid commercial licence; it changed twice in its first week (MIT, then GPL, then AGPL on 2026-12-09), so recheck it before each update. What we do is allowed under the AGPL: run an unmodified binary locally as a separate program. **Rendered images, videos, GLBs and motion are ours and free of the AGPL**, monetized YouTube included. Never link it into our code, ship the binary inside another tool, or run it behind a web service.
- **Laptop:** `cargo install --path . --offline --locked` (needs Rust with edition 2024) and FFmpeg 5.1+ on PATH. Its photoreal path (`--photoreal on`) uses an OptiX path tracer on Windows RTX: follow `docs/GUIDE.md` and `pathtrace/README.md` to build `ff-path.exe`, `worker.exe` and `device.ptx`, set `FORMFRAME_PATH_DIR`, and run `python pathtrace/smoke.py`. Not yet tried on the 4 GB RTX 3050.
- **Tested in the cloud 2026-12-15 (CPU renderer):** built in 6 min; its mograph explainer example (8 s at 960x540, 192 frames) rendered with its QA report in 12 s; the quickstart batch modelled a sword with `make-model` and rendered a lightning VFX still. Text needs an installed font for its script (Korean showed as boxes here); Spanish is fine.
- **Where it fits:** photoreal turntables of our Sculta or Blender models on the RTX, quick stylized VFX shots, and character motion from Raul's own filmed movement (`silhouette_mocap`, `retarget`). Never mocap or retarget from footage of other people without their permission. For mograph, givemotion is still the first choice; for a full Blender pipeline, `blender-forge`.

### givemotion (HTML in, MP4 out, built for agents)
github.com/givemotion/givemotion (MIT, npm `givemotion`). Full notes, flags and the cloud test are in `video-studio-cloud` ("Outside toolkits"). On the laptop: `npx givemotion init NAME` (installs the agent skill in the project), `npx givemotion doctor` once to confirm Chrome and ffmpeg, then `check`, `snapshot`, `render`. Add `--hardware` to encode on the RTX (NVENC) and `--gl gpu` for WebGL scenes. Feed it the WhisperX word transcript (`data-words="voice.json"`) so scenes and entrances land on spoken words, and keep the same output name across revisions so the parts cache re-renders only what changed.

### Naomi's editing cookbook (single-effect recipes for talking-head reels)
github.com/naomimetzger/cookbook (own licence, 2026-12-08): free for editing Raul's own videos, monetized ones included, and changes for his own use are allowed. **No redistribution**: never copy its recipes into raul-creates/video-skills, the gpt copy, a zip or any other tool; anyone else installs it from her repo. 11 Python + ffmpeg recipes, each a skill with a wizard and a `prompt.md`, built around one effect per moment with plain talking in between: `bigwords`, `midcaptions`, `slideup`, `titlestack`, `clipsonwhite`, `textbehind`, `topimages`, `printcutaway`, `photobehind`, `gridmat`, `imagepop`. Previews and a prompt builder at naomimetzger.com/cookbook. Use its working rules too (still first, then a half-size rough, then full quality only on "HQ"; never overwrite a version; cut in the breath).

1. **Install** (tell Raul first): `git clone --depth 1 https://github.com/naomimetzger/cookbook` and copy the folders in `recipes/` into `~/.claude/skills/`. On Windows type `python`, not `python3`. Each recipe runs `scripts/check_setup.py` first and asks before installing anything.
2. **Needs:** Python 3.11+, ffmpeg, Pillow; the caption recipes (`bigwords`, `midcaptions`, `imagepop`) use faster-whisper offline (pass `--language es`); the cut-out recipes (`textbehind`, `topimages`, `printcutaway`, `photobehind`) use rembg on Windows (176 MB model, downloaded once with `--allow-download`). Its Mac-only helpers (Apple subject lifting, the face check) fall back on their own.
3. **Tested in the cloud 2026-12-08:** `gridmat` (7 s for a 7 s clip) and `titlestack` (fine with Spanish words) are fast; `textbehind` worked but rembg on CPU took about 3 s per frame (6 minutes for 4 s). On the laptop install `onnxruntime-gpu` for rembg, or run long cut-out clips on Colab. A tight close-up with the head high in the frame leaves no room for the text behind it: pick a shot with headroom.

### Talking-head reel styles (artemnovitckii/claude-editing-skills)
github.com/artemnovitckii/claude-editing-skills (MIT): 11 vertical reel formats around a speaker. Six edit a talking-head take around the words (`trial-reels` makes 3 different looks of one clip to A/B test, `behind-the-person` puts graphics behind a cut-out speaker, `explainer`, `split-screen`, `ranking-list`, `storytelling`); five are photographic templates (`shape-shift`, `picture-stack`, `scene-switch`, `visual-notes`, `orbit-reel`) built from 4.2 s silent templates. Use it when Raul wants a specific reel format the CLIdeo preset doesn't give.

1. **Get it.** `git clone --depth 1 https://github.com/artemnovitckii/claude-editing-skills /c/Users/hp/Videos/studio/_reel-styles`; read the chosen `skills/<name>/SKILL.md`.
2. **Requirements.** ffmpeg, Node 22+, Python 3.9+, macOS or Linux (on Windows use WSL). The six word-driven skills transcribe through Groq's Whisper API: Raul needs a free `GROQ_API_KEY` and his audio goes to Groq; ask before sending anything. The five photographic templates need no key. Not tested yet.
3. **Raul's defaults on top:** Spanish captions when he speaks Spanish, his colours and fonts, -14 LUFS, safe zones, QA pass.

### cinecode (films made in code: shorts, ads, music videos, documentaries)
github.com/sarpstar/cinecode (MIT, by Sarp Yıldız, actively maintained): a complete Claude Code skill that makes a film with the user and ends in a -14 LUFS MP4. It has two modes: **Quick** (one `film.html` with Canvas 2D or three.js and Web Audio sound, up to about 3 min, two scenes shown as stills before the rest, then a draft and up to two revision rounds) and **Film** (six gated steps: interview, roadmap, script, style frame, animatic, three.js render). It has two purposes: cinematic film, or ad and product. Its strengths are a named camera vocabulary, 8 look presets plus 58 style recipes (51 of them from Lemo-Opuscar), licence-clean typography, sound designed from version 1 with a voice treatment per film, and a strict QC that measures the hook, darkness, colour use, harshness and sound density. Long YouTube documentaries are in scope: researched script with a source per claim, chapters, archive material. Use it when Raul wants a cinematic or 3D film, an ad, a music video on his song, or a documentary with that finish. `narrated-explainer` stays the default for NNHC explainers in the house look; when in doubt, ask him which.

1. **Get it.** `git clone --depth 1 https://github.com/sarpstar/cinecode /c/Users/hp/Videos/studio/_cinecode` (or `git -C /c/Users/hp/Videos/studio/_cinecode pull`). Read `/c/Users/hp/Videos/studio/_cinecode/SKILL.md` and follow it, opening a reference only when a step names it. Set a film up with `python /c/Users/hp/Videos/studio/_cinecode/scripts/init_film.py <name> --title "<Title>" --quick` (drop `--quick` for Film mode); renders go through `python tools/make.py stills|draft|final` in the film folder.
2. **Its guard hooks** only load when it is installed as a Claude Code skill, so it prints GUARD OFF here. Tell Raul in one line and follow its rules by hand: show before asking, nothing silent over 30 s, approved gate starts the next step.
3. **Voice.** Its narrator is Gemini TTS (Raul's key; his text goes to Google, so ask first), ElevenLabs, or a Turkish engine. For Spanish without a key, generate each line with Kokoro or Qwen3-TTS (4e), one WAV per line in `audio/vo/` as its quick-mode.md describes, then let its `voice_treat.py` give the film its voice. Narration style is Raul's: fluid, natural, no clipped AI rhythm; it has its own banned-cliché list in English and Turkish only, so watch the Spanish yourself.
4. **Music** is always Raul's pick in its flow (a recording, his own track, code, or none): offer Suno or his tracks; only CC0 or CC BY recordings, never NC. Keep the `<title>-credits.txt` it writes and paste it in the video description.
5. **Raul's defaults on top:** Spanish or English as asked, facts sourced, -14 LUFS (it masters there already), QA pass 4g. Its direction board uses real film stills for mood only; never put them in a frame.
6. **Laptop.** It runs on Windows natively (its own PowerShell route, no WSL) and uses the RTX through Chrome; its author hasn't made a whole film on Windows yet, so check the first one closely. Requirements: Node 22+, Python 3.9+, ffmpeg, Chrome. Its archive and stock search (Wikimedia Commons, Internet Archive, NASA, Pixabay with Raul's free key, Freesound) works here, each item logged in `LICENSES.csv`. Tested in the cloud 2026-11-04 (Quick draft, and the three.js scene with local libraries); not yet on the laptop.

### Concat (local editor an agent can drive through MCP)
github.com/jub0t/Concat (AGPL-3.0; v0.2.14, checked 2026-12-17; very active). A free desktop video editor for Windows, macOS, Linux and Android: multitrack timeline, local auto-captions, voice isolation, background removal and chroma key, masks, keyframes with curves, speed ramps, 100+ effects and transitions, 4K export. It ships its own MCP server: `claude mcp add concat -- "%LOCALAPPDATA%\Programs\Concat\concat.exe" --mcp` (or `C:\Program Files\Concat\concat.exe`). With the window closed it runs headless; it writes only under the home folder unless `CONCAT_MCP_ROOTS` lists more. Tools cover projects, media import, clips, titles and word-styled captions, keyframes, effects, templates, `preview_frame` to look at a composited frame, and `export_start`/`export_wait`. Using the app or its MCP is fine under the AGPL and the exports are ours; only modifying it and offering it as a service would carry obligations. Use it when Raul wants a timeline he can open and adjust by hand afterwards (CapCut-like), instead of a Remotion or FFmpeg render. Download only from concatapp.com or its GitHub releases. Not yet tried on the laptop; the cloud test was not run.

### Motion principles (LottieFiles motion-design skill)
github.com/LottieFiles/motion-design-skill (MIT): one SKILL.md of motion principles (timing, easing, choreography, Disney's principles adapted to screen work). Not a renderer: read `skills/motion-design/SKILL.md` once before designing the motion of an important piece, whatever tool builds it. `git clone --depth 1 https://github.com/LottieFiles/motion-design-skill /c/Users/hp/Videos/studio/_motion-design`.

Second reference, read on demand only: github.com/dylantarre/animation-principles (MIT; 144 short skills applying the 12 principles by domain, mood, role). Never install it as a plugin. Clone to `/c/Users/hp/Videos/studio/_animation-principles` and read only `skills/01-by-domain/video-motion-graphics`, `skills/06-by-emotional-outcome/calm-relaxation` and `skills/03-by-role-persona/educator-teacher` when needed; translate its After Effects numbers to frame-driven easing.

When reviewing motion on a contact sheet, also check (from Impeccable's motion reviewer, Apache-2.0): duration fits distance and weight (quick feedback 100-150 ms, routine change 150-300 ms, big entrance 500-800 ms); exits faster than entrances; arrivals decelerate, bounce only with a reason; one focal moment per scene, the rest quiet; no cross-fade that dips in brightness; nothing lingering after the motion around it has settled.

### mg-styles-15 (15 motion-design styles with prompts and source)
github.com/Vincentwei1021/mg-styles-15 (MIT; samples, HDRI and textures CC0, glyph outlines OFL). Fifteen 10 s films (flat vector, line art, isometric, 3D render, cel boil, collage, liquid, morph, Bauhaus, synthwave, aurora glass, paper, pixel, HUD...), each with style notes, prompt and code. Pages draw the frame for any `t` (`window.renderAt(t)`); `harness/render.mjs` renders deterministically; `lib/audio` synthesises the soundtrack on the same cues.

1. **Style catalogue and prompt reference.** Learn a style from `prompts/<style>.md` and its demo, then build our own piece. Never re-render one of its films as ours.
2. **Get it.** `git clone --depth 1 https://github.com/Vincentwei1021/mg-styles-15 /c/Users/hp/Videos/studio/_mg-styles`, `npm install`. Fonts are not included: a page never becomes ready until the font it asks for exists in `assets/fonts/` (get OFL fonts from github.com/google/fonts). Set `MG_CHROME` to Chrome's path (its default is the Mac one).
3. **Render** `node harness/render.mjs demos/<slug>`; tested in the cloud with stills only (2026-11-26), full renders belong here.

### Kubai Icons (one consistent icon style)
github.com/kubai087/kubai-icons. Icons and packages MIT; the skill is source-available (use it for any work including commercial, drawn icons are ours, never redistribute the skill or ship drawn icons as a standalone pack); website all rights reserved. Three looks: layered animated, two-tone solid, line. For icons in explainer cards; animate by frame. Clone to `/c/Users/hp/Videos/studio/_kubai-icons`.

### video-explainer (Peter Yang)
github.com/petergyang/video-explainer (MIT). Topic to 1-minute explainer on HyperFrames in three looks (Motion, Illustrated, 3D), local Kokoro voice plus Parakeet alignment, synthesised sound, 10 QA checks, a browser review page. Overlaps narrated-explainer: use narrated-explainer by default; borrow this one's second-agent frame review that sends back anything that looks like a slide deck or clip art. Skip its optional Gemini TTS and Lyria (paid; ask Raul first).

### motion-prompt (numbered library of moves)
github.com/showheyohtaki/motion-prompt (MIT, by Shohei Ohtaki): 192 named, numbered elements (motion-graphics moves, camera moves and transitions, UI pieces, web effects, photo looks), each a pure Canvas 2D function of time with its timing and easing spec. The same job as video-shotcraft's cards, but Canvas instead of Remotion and searchable by number; use whichever has the closer move.

1. **Get it.** `git clone --depth 1 https://github.com/showheyohtaki/motion-prompt /c/Users/hp/Videos/studio/_motion-prompt`; read `skills/motion-prompt/SKILL.md`. Commands: `node skills/motion-prompt/scripts/motion-prompt.mjs search|list|get|kit|prompt ... --local` (`--local` reads the clone). Its checker passed all 192 elements in the cloud on 2026-11-04.
2. **Let Raul pick.** `pick --local` opens the gallery in his browser and waits for his picks; or he gives numbers like #012.
3. **Licence.** Commercial use allowed; keep the first-line comment of every element's code (`// Motion Prompt #ID · MIT License ...`) in the project.

### Anatomy (isometric machine figures)
github.com/wheresryan22/anatomy (MIT): detailed interactive isometric SVG figures that explain an idea as a real physical object, with many small solid parts, four-tone shading, correct depth order, an explode that takes it apart, optional WebGL fire, water and light, and an audit that proves nothing passes through anything. 8 examples (rocket engine, ripple tank, arcade cabinet, dial gauge...). Fits NNHC science and technology segments, and prints A4 posters.

1. **Get it.** `git clone --depth 1 https://github.com/wheresryan22/anatomy /c/Users/hp/Videos/studio/_anatomy`; read `SKILL.md` and open the closest example first. Node 20.10+ and Chrome. Build with `node examples/<name>/build.mjs`; capture with `node scripts/capture.mjs <page.html> --out x.png`. Tested 2026-11-04 in the cloud: the rocket engine built in 1 min 45 s and captured clean.
2. **For video.** Its motion runs on real-time springs, not on a frame clock, so it doesn't render frame by frame by itself. Either record the page with Playwright's `recordVideo` while `scripts/drive.mjs` plays the sequence (its `["slow", factor]` action slows the clock for smoother capture), or add a time parameter to the figure so each frame can be seeked. Untested for video; check the first clip frame by frame.
3. **Skip** its `publish` step to the community gallery unless Raul asks.
4. **Frame-exact capture of any spring-driven page** (Anatomy, hairline, other web figures on real-time clocks): install Playwright's fake clock before loading, then advance it one frame at a time and screenshot. Tested 2026-11-26 on hairline: 240 frames, clean and repeatable.
   ```js
   await page.clock.install({ time: 0 }); await page.goto(url); /* start the sequence */
   for (let i = 0; i < N; i++) { await page.clock.runFor(1000 / 30); await el.screenshot({ path: `f/${String(i).padStart(4,'0')}.png` }); }
   ```

### anatomy-reveal (one object as a dissection page and a finished film)
github.com/annnguyentt/anatomy-reveal-skill (MIT; ships Anatomy's kit with credit in THIRD_PARTY_NOTICES.md). Builds one physical object from its real dimensions as convex parts, then outputs the interactive page and a silent H.264 film (3 to 60 s; 9:16, 4:5, 1:1 or 16:9; 30 fps; motion blur sized per frame). Paper look by default.

1. **Get it.** `git clone --depth 1 https://github.com/annnguyentt/anatomy-reveal-skill /c/Users/hp/Videos/studio/_anatomy-reveal`, read `SKILL.md` and its `references/`. Needs Node 20+, Chrome or Edge (`CHROME_PATH` if not found), ffmpeg, ImageMagick 7. Scaffold with `node <skill>/scripts/new-project.mjs <dir>`. Tested 2026-11-26 in the cloud: the 82-part espresso example built and rendered clean stills.
2. **Budget.** Hours of geometry per object; the final blur render takes about 2 minutes per second of film. Run it in the background.
3. **Fit.** Science and history objects (an astrolabe, a printing press, an orrery, a clock). Geometry only, no images or logos; never a branded product as the subject.
4. **Sound.** The film is silent; cut it to our narration and music afterwards.

### hairline (isometric line figures)
github.com/lucasmarkes/hairline (MIT, npm `@lucasmarkes/hairline`). 33 isometric line figures in one stroke, light and dark themes (`?theme=dark`), and a `hairline-create` skill that writes a new figure in the same style as one HTML file. For video, use its play `tour` and the fake-clock capture above.

1. **Get it.** `git clone --depth 1 https://github.com/lucasmarkes/hairline /c/Users/hp/Videos/studio/_hairline`. Node 22+. `node <repo>/skills/hairline-create/build.mjs <figure>.js`, click `#play`, capture. Tested 2026-11-26 in the cloud: 30 fps, clean.
2. **New figures.** Follow `skills/hairline-create/SKILL.md`; skip its wait for a concept pick when Raul already said what he wants.
3. **Fit.** Minimal B-roll and section cards for NNHC.

### Every Frame is Code (motion-kit)
github.com/kiselas/every-frame-is-code (MIT; skill for Claude, Codex and ChatGPT). One HTML page draws every frame (Canvas, WebGL, Three.js, GLSL); `runtime/film.js` for long films in shots; 18 guides from pipeline to demoscene; `render/analyze.mjs` breaks down a reference video (inspiration only). Clone to `/c/Users/hp/Videos/studio/_motion-kit`, `cd render && npm install`, `node render.mjs film.html out.mp4 [--draft] [--voice v.wav]`. Tested in the cloud 2026-11-26 (fast). Read `00-agent-brief.md` first. Use it over Remotion for shader, particle, pixel-art and long code-drawn explainers.

### cinematic-video-skill (fact-checked documentary-style films with an original score)
github.com/mylxsw/cinematic-video-skill (MIT). Brief, verified research, act structure with chapter cards, pacing rules (text shown by 40-60% of a scene, then a 3-5 s hold; cuts on bars), Remotion scenes, a numpy score from the same `timeline.json`, a layout probe, delivery with sources. Use its `references/research.md` and `story-and-pacing.md` for any NNHC documentary on a person or a history; narration and visual rules still come from narrated-explainer. Its default score is upbeat corporate: rewrite slower and darker for NNHC.

### video-motion-craft (motion case law)
github.com/vibegameengine/video-motion-craft (MIT plus Apache-2.0 parts from video-shotcraft). Mostly overlaps shotcraft; its `references/motion-laws.md` and `review-checklist.md` are worth a read before a review pass.

### Tegaki (handwritten titles)
github.com/gkurt/tegaki (MIT, OFL fonts). Text in a real font drawn as handwriting. CLI: `npx -y tegaki "<text>" -f parisienne -m once --size 160 --plugins "taper glow" -o title.svg`, then film with the fake clock. In Remotion: `TegakiRenderer` with `time={{ mode: 'controlled', value: progress, unit: 'progress' }}`. Tested in the cloud 2026-11-27. For NNHC titles, quotes and chapter names.

### animated-diagrams-skill (self-drawing diagrams)
github.com/omkamal/animated-diagrams-skill (Apache-2.0). Self-building diagrams on HyperFrames with 12 styles, camera moves and SRT-synced beats; deterministic. Check each Iconify icon set's licence. Untested.

### Papermorph (documentaries from public-domain pictures, Shorts, paper-puppet films)
github.com/DozenTwelve/Papermorph (code MIT; `site/` books keep their own licences and are examples only). Script, storyboard, Kokoro narration with word times, public-domain pictures animated to the voice, self-checks, and `scripts/export.py <chapter> --url http://localhost:8765/<book>/` to a 1080p or upright MP4 plus SRT. Clone to `/c/Users/hp/Videos/studio/_papermorph`; needs uv, ffmpeg, Playwright Chromium (and Firefox for live sound previews). Tested in the cloud 2026-11-28: a 1.6 min Short exported clean in about 7 minutes. Use Spanish Kokoro, free-licence pictures via its `commons.py`, no paid steps (ElevenLabs, OpenAI painting) without Raul's costed yes. First choice for a documentary on a person or period.

### world-taste (3D worlds with taste)
github.com/StarKnightt/world-taste (MIT). Process for three.js worlds: declare world and hero shot, one of 20 art directions with numbers, reference photos per camera, build system by system, check each with `scripts/world-check.mjs --url <page>` (contact sheet, must-fix flags; run `--headed` here so it uses the RTX). Clone to `/c/Users/hp/Videos/studio/_world-taste`. Its art directions and slop list also guide light, fog and palette for Blender scenes. Tested in the cloud 2026-11-29. References stay out of the video.

### OpenChatCut (AI-driven timeline editor for our own footage)
github.com/0xsline/OpenChatCut (AGPL-3.0: fine to run for our own videos; the exported videos are ours; never host it for others or ship a modified copy without publishing the source). A local, Remotion-based editor with a real multitrack timeline that Claude Code drives through MCP (`http://localhost:5199/api/external-mcp/mcp`): word-level transcript editing with local Whisper (whisper.cpp) and Silero VAD, pause removal, speakers, linked captions that avoid the speaker's face, reframe that follows the subject, transitions, LUTs, auto-grade, keyframes, multicam, scene detection, and exports to MP4 (NVENC on the RTX), audio, captions and FCPXML. Every change stays editable and undoable. The free open-source build is enough; "Pro" is a paid desktop edition (ask Raul before).

1. **Install.** The Windows x64 installer from its GitHub Releases, or from source with Node 24 (`npm install`, `cp .env.example .env.local`, `npm run dev`, open http://localhost:5199). Leave the paid keys (Gemini, OpenAI, ElevenLabs, Fal, AssemblyAI) empty unless Raul approves a cost.
2. **Connect Claude Code.** `npx skills add 0xsline/OpenChatCut`, then say "Set up OpenChatCut"; open the target project in the editor before timeline tools; start with `begin_edit_session` in `manual` approval mode so Raul approves each change.
3. **Use it for** editing recorded material: Carina's Tarot sessions, podcast episodes, talking-head reels, a documentary with lots of archive. It is the free alternative to driving DaVinci Resolve by MCP (which since 21.1 needs Studio). Code-drawn pieces still come from the other tools; import their MP4s into the timeline when a piece mixes both.
4. Untested here yet (it needs Node 24 and downloads models); first run on the laptop: a 2-minute clip, transcript cut, captions, export.

### papercraft-scrollytelling (pop-up dioramas from real illustrations)
github.com/Raymondbuilt/papercraft-scrollytelling (code MIT). Builds on papercraft: transparent PNG cutouts become thick cardstock pieces with pop-up mechanisms (hinge wave, gate folds, sky wheel, pull-tab rail, walker), tilt-shift, an act-by-act camera and paper foley. Cutouts from public-domain engravings, our drawings or images Raul approves (its guide assumes paid Nano Banana); `scripts/process_cutouts.py` keys out magenta. Never show or reuse its fan-art example. For video: seed `Math.random`, fake clock, `h` then `Space`, step frames; the RTX makes it fast here. Tested in the cloud 2026-12-01.

### papercraft (pop-up papercraft worlds)
github.com/xikhar/papercraft (MIT). Three.js kit and skill for scenes, games and videos as pop-up cardstock dioramas with a tilt-shift lens and paper sounds. Clone to `/c/Users/hp/Videos/studio/_papercraft`, or `npx skills add xikhar/papercraft` for Claude Code. Here its own `scripts/capture.py` works on the RTX: `python scripts/capture.py <project> video=10,30 --size 1080p --audio` (or `--size reel`). Design our own subject; its gallery and countryside example are reference only. Tested in the cloud 2026-11-30.

### vork (GPU path-traced 3D and VFX written as code)
github.com/voyager-so/vork (vork Preview License 0.6.x: source-available, free during the research preview including commercial work, and what we make is ours; never redistribute a modified copy or host it for others; later versions may change terms, so note the version used per project). A Rust and Slang engine for agents: the scene is JSON, TypeScript or Python, with custom shaders, materials, cameras, simulation and compositing, rendered with hardware ray tracing on Vulkan, denoised with OIDN, MP4 through NVENC. Faster than Eevee on its own benchmarks; strong for huge counts (a million simulated birds), light and VFX.

1. **Install.** `install.ps1` from its Releases (x64 Windows, NVIDIA RTX with its Vulkan ray-tracing driver; the RTX 3050 qualifies, but 4 GB of VRAM may cap scene size: test). Then `vork init <shot>`, `vork skills add`, `vork render scene.json --profile std/draft --out preview.png`, look, refine, final render.
2. **Use** for a hero 3D shot where Blender would be slow or hard to script: flocks, swarms, particles in light, glass and caustics, a cosmos; and as an option for the Babel library if Eevee falls short. Its "vork cloud" is paid: ask Raul with a cost estimate first.
3. Tested in the cloud 2026-11-30 on CPU (Mesa lavapipe, `VORK_GPU=cpu`): installs and renders, but a draft 800x600 still took about 2 minutes, so video belongs here on the RTX.

### foto-3d (a still photo with a camera move in depth)
When there is only an image and no footage: depth with Depth Anything V2 Small (Apache-2.0, shipped in the npm package img-auto-parallax), displaced mesh, slow camera move. Kit in raul-creates/video-skills `tools/foto-3d/` (`depth.py`, `par.html`, `rec.cjs`). Same commands as in the cloud router; here headless Chrome can use the RTX, so it renders faster. Tested in the cloud 2026-12-01. Keep the relief low (`amt` 0.3 to 0.6) and credit the photo.

### openvector (raster to vector)
github.com/Microck/openvector (AGPL-3.0; converting our images is fine, outputs are ours). CLI and Node library, or its Windows desktop app from Releases, or the browser editor at openvector.app/editor (nothing uploaded). `npm install openvector`, `npx openvector vectorize in.png -o out.svg -f` (`--shrink-source` for big images). Turns engravings, maps, drawings, logos and photos into layered SVG shapes we can animate. Tested in the cloud 2026-12-01.

### ReelCue (original score composed for the cut)
github.com/bmz404/ReelCue (MIT code and docs; its example films are not MIT; v1.0.0-beta.1, first version 2026-12-03, one author). A skill that composes an original score for a video from licensed loops, one-shots and synthesis, optionally in the feel of a reference video's music, times sound effects to key actions and keeps the dialogue. It does not arrange an existing song: for Flow Music or Suno stems use music-fit (4w).

1. **Get it.** Cloned to `/c/Users/hp/Videos/studio/_reelcue` (`git clone --depth 1 --filter=blob:limit=5m` skips its 200 MB of example films), next to `_music-fit` so music-fit finds it. Update with `git pull`; never edit its files, so music-fit can keep using them read-only. Requirements: Python 3.10+, FFmpeg (rubberband for stretching phrases), `numpy scipy soundfile requests librosa soxr`, all present on the laptop. Read its `SKILL.md`, `references/tools.md` and `references/production.md` and follow them.
2. **Scripts.** `video_analyzer.py` (cuts and motion events, tempo fitted to cuts), `cue.py profile` (tempo candidates and energy of a track), `cue.py kits <bpm> <roles>` (candidate loop kits), `loop_fetcher.py` (downloads SampleRadar packs), `arrange.py` (loop grid, hard stops, ducking, guarded pitch shifts), `studio_mixer.py`, `cue.py finish` (mixes the music, fx and voice buses with `mix.json`, calibrates loudness, copies the video), `ledger.py` (a local hash history against reusing its own leads).
3. **Raul's defaults on top.** Music 20 dB under the voice while it speaks: its `finish` only ducks during speech by `duck_db` (default -8.5), so set the music bus level yourself or pass it through music-fit's `finish.py`, which measures it. Set `"ceiling": -2.0` in `mix.json` (with -1.35 its music-only MP4 measured -0.69 dBTP). -14 LUFS, QA pass 4g. Clean tonal instruments, no noise beds or noisy synthetic percussion (his feedback on earlier scores).
4. **Licences.** The CC0 libraries it indexes (VSCO 2 CE, VCSL, Osiris Piano, Karoryfer) are fine; SampleRadar loops are royalty-free under MusicRadar's terms, not CC0: read them before a monetized video and never redistribute the files. Plate reverb responses in oramics/sampled may need credit. Keep its manifest of sources per project.
5. **Never sample the reference's soundtrack**, and never ask it to imitate a specific song or artist; it composes new material in a described feel.

Analyzer and finish tested 2026-12-05 inside music-fit (read-only use); its own composition workflow not yet run.

### VHS Productions (69 analogue filters for any footage)
github.com/dmitrykurash/vhs-productions (MIT). The filters, the stack address grammar, the export recipe and its timings are in `video-studio-cloud` 3f18 (tested there 2026-12-07). On the laptop run `npm start` in its folder and use the editor in Chrome, where the RTX makes previews and exports much faster than the cloud's 0.85 s per frame; Raul can also use vhs.productions directly, since his file never leaves the browser. Same rule: never use its sample footage in our videos.

### ContentSkills (themed reels and talking-head edits from a storyboard)
github.com/blotato/contentskills (MIT). Full rules, exclusions and the tested cloud recipe are in `video-studio-cloud` 3f15. On the laptop run the full `npm run setup` (about 2.5 GB in `.tools/`, Node 22+, FFmpeg, uv; watch for Windows Smart App Control blocking its Python): that adds the transcriber, so `npm run cut <name> <raw.mp4> -- --list` removes stumbles and silences, `npm run footage <name> clean.mp4 words.json --theme historical` finds the face and writes a starter storyboard, and `npm run voice <name> -- --from <recording>` times a Spanish voice take. Pass `--model small` (multilingual) wherever it transcribes, since `small.en` is English only. `npm run dashboard` serves the storyboard and review pages at localhost:4600. Same exclusions as in the cloud: no gta6, no look-alike app kits, no mushroom presenter, no paid generate or scheduler.

### Sculta, formerly Forma (exact hard-surface props in a pipe language)
github.com/wrong-nebula/sculta (renamed from Forma by 2026-12-13; the commands are now `sculta`, the language `Sculta-Pipe`, npm `sculta-3d`; for the modelling loop follow `blender-forge`, which is current. GPL-3.0-or-later since 2026-12-03, MIT before; making models and renders with it is unaffected, but never copy its code into our repos). A few lines of `Forma-Pipe` give a watertight mesh in milliseconds, with a measured report, a 4-view preview and a dimensioned SVG blueprint; exports GLB (PBR), STL, 3MF, OBJ, faceted STEP and `.blend` through the local Blender. Clone to `/c/Users/hp/Videos/studio/_forma` and run `node <repo>/bin/forma.mjs eval --strict --out part.glb --render part.png part.forma` (the repo is newer than npm `forma-3d` 0.4.0); or `cargo build --release` for the native binary. MCP for Codex or Claude Code: `npx -y -p forma-3d forma-3d-mcp` (4 tools: eval, inspect, tx, export). Rules and the Three.js filming recipe are in `video-studio-cloud` 3f14 (tested there 2026-12-02 with a brass astrolabe). Use it for props that then go into a Blender or Three.js scene, and for printable parts; blender-forge stays the path for organic models, rigs and final renders.

### img2threejs (one object from a reference image, as code-only Three.js)
github.com/img2threejs/img2threejs (Apache-2.0). Reference image to a procedural, animation-ready `THREE.Group` in TypeScript through staged, reviewed passes. `npx --yes img2threejs@latest install`. Costly in passes: one hero object at a time. References only from public domain or our own photos and renders; never licensed characters, brands, game assets or real people (skip its likeness path). Untested.

### EffectCraft (a free After Effects for agents)
github.com/storytold/effectcraft (MIT or Apache-2.0). Native compositor with 308 effects, keyframes, expressions, 3D cameras and lights, roto, Lottie export; Windows MSI in its Releases. Agents drive it with `effectcraft-cli` (JSON commands, `render-frame`, `render`) or `effectcraft-cli mcp`; with the app open, `--bridge 9877` lets Claude see and click its UI too. Tested in the cloud 2026-12-01 (demo rendered headless in 6 s). For layer-by-layer motion design and roto over footage.

### remocn (792 Remotion components)
github.com/Remocn/remocn (MIT). Claude Code plugin (`/plugin install remocn --marketplace Remocn/remocn`) with a storyboard-first `/remocn:video` flow and 792 Remotion components. Here remocn.dev is reachable, so its MCP and `npx shadcn@latest add @remocn/<name>` work. Restyle to the NNHC kit. Untested.

### Brush (turn our own phone footage into a Gaussian-splat scene)
github.com/ArthurBrussee/brush (Apache-2.0). Gaussian-splat training on any GPU through WebGPU (NVIDIA, AMD, Intel), native on Windows or in Chrome 134+; takes COLMAP or Nerfstudio data (run COLMAP on frames extracted from a slow walk-around video). Light enough to try on the 4 GB RTX with small scenes; export `.ply` and view or film it with Spark in Three.js. Only for places and objects we film ourselves; never people without consent. The original graphdeco-inria gaussian-splatting is research-only (Inria licence): don't use it. Untested.

### vibe-knowledge-film (wordless knowledge shorts)
github.com/HeyChengC/vibe-knowledge-film (MIT; docs in Chinese): 2-5 min 16:9 knowledge films with no narrator; the viewer reads one subtitle line while the picture acts the sentence out. Its core is the explanation design: find an image a layperson recognises for each concept, draw it as itself (not dots and circles), make the verb actually happen on screen. Two looks (night and fable), a storyboard format, a Canvas engine with `seek(t)`, synthesized score and effects. Good for NNHC psychology and behaviour topics, and a strong lesson for our explainers too.

1. **Get it.** `git clone --depth 1 https://github.com/HeyChengC/vibe-knowledge-film /c/Users/hp/Videos/studio/_vibe-knowledge-film`; `pip install playwright numpy scipy Pillow`, then `python engine/get_fonts.py` once. New film: `python scripts/new_film.py`. Review with `python engine/render.py <project> --sheet 16` before rendering the whole film with `python engine/render.py <project>`. Tested 2026-11-04 in the cloud: fonts downloaded from GitHub and the pigeon example rendered its contact sheet.
2. **Its four example films are for learning only**; never publish them or pieces of them as Raul's.
3. **Raul's defaults on top:** Spanish subtitles (check accents render in the chosen font), facts sourced, -14 LUFS with our mastering, QA pass 4g. It is 16:9 only.

### huashu-art-motion (art styles and explainer grammars)
github.com/alchaincyf/huashu-art-motion (MIT, by Huashu; skill and references in Chinese, README in English): 36 art styles drawn and animated in code (cave painting to Gothic illumination to flat vector, with paintings redrawn from the Met's CC0 originals using each painter's brushwork), 9 explainer grammars (whiteboard, chalk maths, flat-vector science, keynote UI, finance charts, kinetic type, storytime...) and 8 parameterised clip types driven by narration. Very good fit for NNHC history, art and esoteric topics.

1. **Get it.** `git clone --depth 1 https://github.com/alchaincyf/huashu-art-motion /c/Users/hp/Videos/studio/_huashu-art-motion` (144 MB); read `SKILL.md`, then only the references a step names. Render: `python scripts/engine/render.py --out <file.mp4>`, `--stills 5,30` for check frames, `--spec clip.json` for a parameterised clip (`--audit` checks text layout). Tested 2026-11-04 in the cloud: stills of its era film rendered correctly.
2. **Not under MIT, never use:** Huashu's cartoon likeness and character frames (`scripts/engine/demos/_shared/hero/`, `long_scroll/frames/`, `assets/角色/`) and the Clawd demo. Some demos are named after famous channels (`y1_kurzgesagt`, `y2_vox`): learn the grammar, never their names, characters or identity on screen.
3. **Voice.** Its voice setup (`scripts/capabilities.py`) asks for a recording, a system voice or a cloned voice: give it Qwen3-TTS or Kokoro (4e) lines or Raul's recording. Skip its AI-generated character frames unless Raul asks; on the laptop ComfyUI can make them.
4. **Raul's defaults on top:** Spanish, fluid narration, facts sourced, -14 LUFS, QA pass 4g.

### pixelfx (pixel-art effects)
github.com/patch-gg/pixelfx (MIT, parts adapted from MIT projects listed in its NOTICE): 244 pixel effects as code (fire, explosions, water, ice, lightning, magic, weather, impacts, pickups, transitions), each acted out by a character, recolourable and exportable as sprite sheets. `git clone --depth 1 https://github.com/patch-gg/pixelfx /c/Users/hp/Videos/studio/_pixelfx`, `npm i`, then `node tools/list.mjs <words>` to search and `node tools/render.mjs fire/torch` to render (tested in the cloud 2026-11-04: 60 frames and a contact sheet). Composite the frames or sheets in Remotion or FFmpeg.

### perspective-illusion (flat-to-3D dolly-zoom loops, from simcraft)
The skill is `skills/video/perspective-illusion/` in github.com/dotslashsimran/simcraft (by Simran Sachdeva; MIT since 2026-12). Prompt-driven: Raul describes a scene, you build it in three.js from the skill's templates, choreograph the camera, review stills with him, then render. The scene needs a long axis; open landscapes or close-ups of a person don't work.

1. **Get it.** Clone the whole repo, because the skill uses `motion_check.py` from its sibling `vox-explainer`: `git clone --depth 1 https://github.com/dotslashsimran/simcraft /c/Users/hp/Videos/studio/_simcraft` (or `git -C ... pull`), then `npm i` in the repo. Each project gets `three@0.170.0` and `playwright@1.60.0` plus the copied templates.
2. **Follow it.** Read `skills/video/perspective-illusion/SKILL.md` and do what it says. Start new scenes from `scramble_night.html` (it has the fast-renderer hooks) and replace only the scene section, keeping the camera rig, timeline and post pass.
3. **Render.** `render_fast.mjs` on the RTX (GPU jittered sub-renders with motion blur). Order: stills at every key time, then the half-size preview (about 1.5 min), then the final (about 30 min per 10 s). Run its motion and blink checks on the final. Set `$FFMPEG` if ffmpeg isn't on PATH. Its scripts assume a Unix shell; check paths in Git Bash the first time.
4. **Checkpoints with Raul.** The back-and-forth happens on stills (objects, accent colour, people, signage); render the final only once he approves the scene.
5. **Raul's defaults on top:** original characters and invented brands only (copy the technique, never a reference's artwork); one accent colour; QA pass 4g on the final file.
6. **License.** No license is stated. Before using output in a monetized NNHC video, tell Raul it's a grey area and let him decide.

Not tested yet, on Windows or in the cloud. Update this section with what differs on first use.

### raea (experimental: GPU renderer with a Remotion-like API)
github.com/shinyobjectz/raea ("Render Anything Engine", by Shane Murphy; licence FSL-1.1-ALv2: any use except a product that competes with raea, so NNHC videos are fine; each version turns Apache-2.0 two years after release). A Rust engine on Bevy that renders React/TypeScript compositions on the GPU. Its API mirrors Remotion's names (`Composition`, `useCurrentFrame`, `interpolate`, `AbsoluteFill`, `registerRoot`), so Remotion-style code should port with small changes. Extras: `raea check` (clipped text, contrast, safe areas, freezes, loudness on a finished MP4), `raea cut` (cut a take by its lines), `raea song` (beats, sections, drops), `raea splat train` (footage to Gaussian splat), `raea sao` / `raea tokensynth` (local foley and instrument notes), Bevy 3D and glTF.

Status as of 2026-11-08: canary, changes daily, one maintainer, Windows support is the newest and least tested. Not a replacement for Remotion until the trial passes.

1. **Ask first and read the installer.** The Windows install is `irm https://raea.io/install.ps1 | iex`; it installs under `~\.raea`, adds raea to PATH and writes skills (and, via `raea skills install`, a check hook) into `~/.claude/skills`. Download the script, show Raul what it does, and run it only with his yes. Needs a DX12 or Vulkan driver and the VC++ x64 redistributable.
2. **Trial before any real use.** Take a short piece he already rendered in Remotion, port it to raea, and render it with `raea render FILE.tsx -o out.mp4`. Compare render time, visual match (frame by frame at a few timestamps) and any breakage. Report the numbers to Raul and record them here.
3. **Follow its own skill** (`raea skill`, or `sdk/skills/raea/SKILL.md` and `raea-bevy` for 3D) for project layout, `raea guide craft` and `raea check`. Skip its workspace ceremony (`raea workspace`, brief gates) unless it helps; Raul's checkpoints from `narrated-explainer` still apply.
4. **Network.** The engine sends nothing on its own. `raea gen` calls paid providers (fal, Replicate, OpenRouter, Modal) with Raul's keys: never use it unasked. Set `RAEA_OFFLINE=1` when the job needs no network.
5. **Raul's defaults on top:** Spanish or English as asked; -14 LUFS with 4d; QA pass 4g even when `raea check` passes.

Not used in the cloud version: without a GPU its advantage disappears. Not tested yet.

### OpenMontage (agentic production pipelines)
github.com/calesthio/OpenMontage (AGPL-3.0: the videos made with it are Raul's; the licence only matters if he modifies it and offers it as a service). A full pipeline-driven studio with ~12 pipelines and 140 skills. Use it for its pipelines, not as a second router: Video Studio still decides.

1. **Get it.** `git clone --depth 1 https://github.com/calesthio/OpenMontage /c/Users/hp/Videos/studio/_openmontage`, then follow its Windows PowerShell setup in the README (venv, `requirements.txt`, `npm install` in `remotion-composer`). Read its `AGENT_GUIDE.md` and the chosen pipeline's manifest in `pipeline_defs/` and stage skills in `skills/pipelines/` before running anything.
2. **The two pipelines worth it for NNHC.** Documentary Montage (prompt "documentary montage ... use real footage only"): builds a CLIP-searchable corpus from Archive.org, NASA and Wikimedia Commons (optionally Pexels/Pixabay/Unsplash with free keys) and cuts real clips into a timeline. Reference video: give it a YouTube link or local clip; it analyses pacing and structure and returns 2-3 concepts with a cost estimate before generating anything.
3. **Money.** It defaults to paid providers when keys exist (fal, Kling, Veo, Google TTS). Keep it on free paths unless Raul approves a cost: Piper or our Kokoro/Qwen3 for narration, open archives for footage. Show its cost estimate to Raul before any paid step. Local video generation (`VIDEO_GEN_LOCAL_ENABLED`, Wan 2.x, LTX) only if the GPU's VRAM fits; check first.
4. **Archive licences.** Archival clips carry their own licences (public domain, CC BY, CC BY-SA). Keep its source list and put the credits in the video description.
5. **Raul's defaults on top:** narration fluid and natural; -14 LUFS with 4d; QA pass 4g.

Not tested yet.

### gsap-skills (official GSAP guidance)
github.com/greensock/gsap-skills (MIT, by GreenSock; GSAP and all its plugins, SplitText and MorphSVG included, are free for commercial use). Eight short skills on the core API, timelines, plugins, React and performance. Clone once to `/c/Users/hp/Videos/studio/_gsap-skills` and read the relevant `skills/*/SKILL.md` before writing GSAP: in HyperFrames (video-director, OpenMontage), in hand-built pages, or inside Remotion. In Remotion, build the timeline paused and drive it from `useCurrentFrame()` (`tl.progress(frame / total)`), never from wall-clock time; ignore its ScrollTrigger advice for video.

### motionmaxxing (polish pass for motion graphics)
github.com/Tejashmakwana/motionmaxxing (Apache-2.0; early release). A skill that pushes motion graphics from "slide deck that moves" to designed: one idea per film, eases measured from 53 professional motion moments, cuts on motion, and scripted gates (G0-G5, `lint.mjs`) that fail corner labels, counters, held left headlines and fades everywhere. Its own runtime renders HTML with Chrome and ffmpeg (Node 22+).

1. Clone to `/c/Users/hp/Videos/studio/_motionmaxxing` and read its `SKILL.md` and `docs/KNOWN-LIMITS.md`.
2. Use it as a final polish pass or as a critic on a motion-graphics piece built elsewhere (Remotion, HyperFrames): apply its eases and run its gates, then fix in the original tool. Use it as the main builder only for launch films, brand stings or kinetic type when Raul asks.
3. Its "capture the brand from a website" step is for Raul's own brands only (NNHC, his apps); never imitate a third party's brand.

Not tested yet.

### remotion-clone-video (rebuild a video as Remotion code)
github.com/crafter-station/remotion-clone-video (by Crafter Station; the repo states no licence). One small skill: probe the source, extract frames at 10 fps, storyboard every scene, sample exact colours, crop only what can't be code (logos, photos) with real alpha via its `scripts/alpha_floodfill.js`, build one Remotion component per scene from its 15 recipes (`references/animation-recipes.md`), then compare stills against source frames until they match.

1. Clone to `/c/Users/hp/Videos/studio/_remotion-clone-video` and follow its `SKILL.md`. Its loops assume zsh (`${=var}`); in Git Bash use plain `$var` word-splitting.
2. Best uses: making Raul's own existing intros, stings and separators editable as code, and studying a piece's craft before making an original one.
3. A clone of someone else's piece stays a study: never publish another creator's logo, music or identity. Credit the source in the report.
4. Not for live-action footage: that's style-clone.

No licence is stated: tell Raul before using it in a monetized NNHC video. Not tested yet.

### blender-skills (Blender craft depth)
github.com/arjun988/blender-skills (MIT). 94 skills (modeling, materials, lighting, rigging, art styles, worlds, moods, engine export) routed by a `blender-director` skill and executed through blender-mcp. Clone to `/c/Users/hp/Videos/studio/_blender-skills`; for a Blender job, read `blender-director` first and the specialist skills it names (they live in `.claude/skills/`). Execute through blender-mcp when Raul watches, or translate the steps into a headless `bpy` script for renders (4h). Don't copy its 94 skills into `~/.claude/skills`: read them from the clone. Quality not yet checked: judge the first job's result before relying on it.

### video-director (direct a short with option rounds and a storyboard page)
github.com/SallyRS/video-director (MIT, by Sally Slater; very new, first public version 2026-11): a Claude Code skill that directs 6 s to 3 min films from brief to render, built with HyperFrames (HeyGen's HTML-to-video engine, Apache-2.0, `npx hyperframes`). It covers 8 film types, each with its own defaults, films to study and a "default versus better" table. It has 57 animation styles and rules for text size, position, reading time and motion that it measured from real films. Nothing is animated before Raul approves it as stills, and every visual decision is a pick from 2-3 real options. Its strongest pieces are:
- a single HTML storyboard page where Raul flips frames, zooms and pins numbered notes, then copies them back;
- a motion spec with a named move, timing and easing for every change;
- music fitted to the cut on bar lines;
- render checks for both sides of every cut, choppy motion, text size and reading time by role, and continuity.
Use it when Raul wants to direct the film himself, decision by decision. cinecode is the alternative for a cinematic finish, and `narrated-explainer` stays the default for NNHC explainers.

1. **Get it.** `git clone --depth 1 https://github.com/SallyRS/video-director /c/Users/hp/Videos/studio/_video-director`; read `/c/Users/hp/Videos/studio/_video-director/skills/video-director/SKILL.md` and the references each stage names. Its scripts are in `skills/video-director/scripts/` (`build_storyboard.py`, `check_render.py`, `fit_music.py`, `check_sources.py`...). `npx hyperframes init` installs HyperFrames' own skills (hyperframes, hyperframes-cli, hyperframes-registry, media-use); read them before writing composition HTML.
2. **Send the review pages as files.** Its storyboard and options pages are single HTML files that keep Raul's notes in his browser. Send them with SendUserFile and ask him to paste back the notes he copies.
3. **Skip or ask first.** Its live-action story ads rely on paid generated footage (Higgsfield); Raul has Higgsfield now: generate those shots through 4s with its cost check, or offer the `ai-video` briefs if the credits don't cover it. The motion watch (`watch_cut.py`) sends the cut to Google's Gemini with Raul's key, so ask before using it. HyperFrames' MusicGen music fallback is non-commercial: never use it. Its paid extras (Pro templates, cloud render, HeyGen credits) are only used if Raul asks.
4. **Voice and music.** Narration: Qwen3-TTS or Kokoro (4e) lines, or Raul's recording. Music: Suno (his paid plan) or his own tracks, fitted with its `fit_music.py`. Effects: real-sfx with sounds he owns or CC0 and CC BY, logged in its sources list.
5. **Raul's defaults on top:** Spanish or English as asked, fluid narration, facts sourced, -14 LUFS with our mastering, QA pass 4g.
6. **Laptop.** Requirements: Node, Python 3, ffmpeg (real-sfx needs the `drawtext` and `rubberband` filters, which the Gyan full build has), Chrome. HyperFrames uses the GPU through Chrome here. Tested in the cloud 2026-11-06 (HyperFrames example render, storyboard page); not yet on the laptop.

### motionforge (100 styles, 3D templates and faceless presenters)
github.com/aykutucesai/motionforge (MIT, by Aykut Üçeş; first public version 2026-11; bundles no third-party code, fonts or models): a set of agent skills (`motion-director` leads, plus `script-and-hooks`, `voice-and-timing`, `style-library`, `brand-kit`, `faceless-ugc`, `qa-review`) that turns a request into a checked MP4 through fixed stages: brief, hook and script, voice, word timing, style and brand, scenes, QA, delivery. Scenes run on HyperFrames by default (Remotion or a canvas engine when they fit better). Its pieces worth having:
- 100 styles in 20 categories, each a full spec (palette, type, layout, motion, edit rhythm, sound, signature scenes). For NNHC the documentary ones fit best: `archival-newsreel`, `history-map-campaign`, `cosmos-scale`, `true-crime-board`, `interview-doc`.
- 3D templates in three.js, all frame = f(time): globe with arcs, product turntable, city pin, house build, tactics pitch, 3D bars.
- Faceless routes made in code and free: a 3D presenter (`character-3d`, five presets) or Raul's own photo or illustration as a talking puppet (`photo-avatar`), mouths driven by the voice-over, with a lip-sync offset check. Paid AI avatars (fal.ai, Wiro) only after its cost estimate and Raul's yes. Avatars of real people need their consent.
- Script rules in 10 languages, Spanish included (pacing, numbers read aloud, hook patterns, banned phrases), and a QA stage with an independent critic.
Use it for a Short in one of its ready styles or a faceless video with a presenter. cinecode and video-director cover similar ground; when two fit, show Raul the style previews and let him choose.

1. **Get it.** `git clone --depth 1 https://github.com/aykutucesai/motionforge /c/Users/hp/Videos/studio/_motionforge`; read `AGENTS.md`, then `skills/motion-director/SKILL.md`, and the other skills as its stages name them. Style previews: `skills/style-library/styles/README.md`.
2. **Spanish.** Its Spanish file (`skills/script-and-hooks/i18n/es.md`) defaults to "tú", writes "vídeo" and reads prices in euros: switch to the register Raul chose for NNHC and to Argentine usage, and keep his rule against clipped, repetitive AI rhythm.
3. **Voice.** Qwen3-TTS or Kokoro (4e); or Raul's recording. Paid TTS (ElevenLabs, OpenAI) only after its cost gate and his yes. Word timings with faster-whisper (`tools/word_timings.py`, `medium` model or larger for names).
4. **Licences it flags.** GSAP is installed from npm (its own free licence). Remotion is free for individuals and companies up to 3 people. Piper voices each carry their own licence: read the model card before using one on the monetized channel.
5. **Raul's defaults on top:** facts sourced (it lists the claims to verify; check them), -14 LUFS with our mastering, QA pass 4g.
6. **Laptop.** Node 18+ (22 recommended), ffmpeg, Python 3.10+ with numpy; optional faster-whisper, rembg, fonttools, mediapipe. It can also be installed as a Claude Code plugin (`/plugin marketplace add aykutucesai/motionforge`, then `/plugin install motionforge@motionforge`). Tested in the cloud 2026-11-08 (two styles rendered); not yet on the laptop.

### sweety-handdraw-video (whiteboard videos drawn by hand while narrated)
github.com/threerocks/sweety-handdraw-video (MIT, by threerocks / LeiLiu, v3.0.2, very active; docs and skill in Chinese). A topic, article or story becomes a narrated video where an on-screen hand (six arm presets or pen only) sketches each illustration, traces its line art stroke by stroke, erases the sketch, colours it light to dark with a marker, and handwrites titles. It plans the storyboard from the real voice timing (strokes per second per image), rejects images too complex for their window, checks subtitles against the voice, and has 22 transitions, named camera moves, charts, maps and formulas as overlays. It vendors huashu-art-motion (already ours) and an MIT director method. Different from Animate and huashu: those draw procedurally; this one draws a given illustration the way a person would. Good for NNHC fables, psychology and "why we do X" explainers.

1. **Get it.** `git clone --depth 1 https://github.com/threerocks/sweety-handdraw-video /c/Users/hp/Videos/studio/_sweety`; the skill is `skills/sweety-handdraw-video/`. It supports macOS and Linux only: run it in WSL (its `scripts/setup.sh` installs FFmpeg, Noto CJK and a venv there), or in a cloud session. Read its `SKILL.md`, `references/runtime-contract.md` and `references/production-kit.md`; commands are `scripts/handdraw_video.py doctor|build|render|verify|finalize JOB`.
2. **Spanish.** Set `"language": "es"` in `job.json`; Latin text is handwritten by tracing the font's glyphs. Its defaults are Simplified Chinese and 1280x1920 (2:3); set Spanish, the size Raul wants and his register.
3. **Images.** It needs an illustration per shot (line art first, then a coloured edit registered to it with `line_first.py`). Make them with ComfyUI (4f) or its `codex_image.py`, which drives Codex on Raul's ChatGPT plan. Follow its art-direction records and image gates; they block the build if skipped.
4. **Voice.** Its engines (VoxCPM2 on MLX, VoiceStudio) are Apple-only or local services, and `align.py` transcribes with mlx-whisper. Here: one Qwen3-TTS or Kokoro WAV per beat (4e, 48 kHz), and for a beat with several sentences generate them separately and write `caption_cues` from their lengths, or word times from faster-whisper. Master the final mix (4d).
5. **Skip:** the `waner-brush` hand (inspired by a game character, third-party rights) and its two "realistic" voices (their references aren't distributed). Never clone a public figure's voice.
6. **Raul's defaults on top:** facts sourced, -14 LUFS, QA pass 4g. It writes an AI-generated mark into the file; label the video as AI-assisted on YouTube when required.

Tested in the cloud 2026-11-08 (smoke test and a 13 s Spanish clip); not yet on the laptop or in WSL.

### line-art-animation (ink figures and living scenes in SVG)
github.com/JDhruv14/line-art-animation (MIT, by JDhruv14; first public version 2026-11-10, v0.1, one author). A skill plus four dependency-free TypeScript modules: `ink.ts` (pen strokes, limbs drawn as two open strokes, the style's signature), `gait.ts` (walk, shuffle and run solved from the legs, so feet stay planted and the hip rises over each step), `motion.ts` (springs, pendulums, pointer wind, keyed sequences) and `daynight.ts` (a palette for any time of day: dark ink on warm paper by day, pale ink on indigo with glowing windows at night). Two examples: a walker in about 150 lines and a full village street. It only makes the picture: no voice, captions or story. Use it for loops, channel intros, ambient backgrounds under narration and small living scenes for history or culture segments; composite it in Remotion or FFmpeg. Animate and sweety draw in other ways; this is the one for characters that move.

1. **Get it.** `git clone --depth 1 https://github.com/JDhruv14/line-art-animation /c/Users/hp/Videos/studio/_line-art`, `npm i` (Node 22.18+). Read `SKILL.md`, then the reference each step names (`style`, `motion`, `scenes`, `verify`, `video`). Copy `lib/` into the project; Vite + TypeScript, no framework.
2. **Follow its workflow.** Show one figure or one corner to Raul and get a yes before building the rest; it says a whole set built at once comes back generic.
3. **Render.** `npm run dev`, then `node scripts/capture.ts "http://localhost:5173/<page>/?debug&capture" out 900 30 1920 1080` (it finds the local Chrome, or set `CHROME`) and `ffmpeg -framerate 30 -i out/f%04d.png ...`. Capture advances exactly one frame per screenshot, so the result doesn't depend on machine speed; the GPU makes heavy scenes much faster than in the cloud.
4. **New means new.** Its village is a Japanese street with its own characters: study it, don't publish it. Its `clip.ts` and `frames.sh` measure a reference clip's timing and poses; use them only to learn how a movement works, never to copy another creator's characters or scene.
5. **Raul's defaults on top:** his palette and accent colours, safe zones for vertical, QA pass 4g.

Tested in the cloud 2026-11-10 (walker and village rendered); not yet on the laptop.

### video-editor-architect (Spanish reel editor trained on Raul's own style)
github.com/Hainrixz/video-editor-architect (MIT, by Enrique Rocha, written in Spanish first; keep its NOTICE and credit if redistributed). Claude directs, deterministic scripts do the maths, Remotion renders. From a raw take it transcribes locally (whisper.cpp large-v3 with a second opinion on doubtful words), proposes the text without silences or repeated takes for Raul to approve, frames the face as in his reels, builds 2-3 word subtitles, keyword cards (prompt cards that type themselves), stickers, inserts and SFX from his own library, validates the edit against fixed rules ("passes X of Y"), renders at 1440x2560 (4K if the take is 4K) to -14 LUFS / -1.5 dBTP, and runs QA with contact sheets. A style is a profile (`estilo/estilos/<id>/`) with every number's n and source, and `/ajustar` saves his corrections, dated and in his words, so the next reel starts with them. Use it as the first choice for Raul speaking on camera; CLIdeo stays for split screen and b-roll formats it doesn't cover. On the first real take, compare both and record which wins.

1. **Get it.** `git clone --depth 1 https://github.com/Hainrixz/video-editor-architect /c/Users/hp/Videos/studio/_vea`, `npm ci`, then `npm run instalar` (shows the plan: ffmpeg, whisper.cpp and its ~3 GB of models, uv and the `.venv`, yt-dlp, Chromium, fonts) and `npm run instalar -- --si` only with Raul's yes. It runs on Windows natively (face and OCR with MediaPipe and RapidOCR in Python); Claude Code's sandbox doesn't exist there, so follow its CLAUDE.md rules by hand and stay inside the project. Node 24+. Then `claude` in that folder and `/empezar`; read its `CLAUDE.md` first.
2. **Style only from Raul's own reels** (`/aprender-estilo`) or `base-neutra`. Skip `/entrenar-estilo` from other creators and `estilo/referencia.ts` on someone else's video: never imitate another creator. yt-dlp only for his own published reels.
3. **Spanish.** Its rule 1 says neutral Mexican Spanish with "tú": for Raul use his register and Argentine usage, in chat and on screen.
4. **Money.** Apify and Gemini are paid and optional; ask before any `--si-gasto`. Stickers, SFX, memes and fonts only with a clear licence (his own, CC0, OFL), each one in `biblioteca/LICENCIAS.md`.
5. **Skip unless asked:** the plugins its `docs/habilidades.es.md` recommends (UI UX Pro Max, Emil Kowalski, BRAG, Motion Architect); not evaluated.
6. **Raul's defaults on top:** safe zones, QA pass 4g plus its own `qa.ts`. Remotion is free for him as an individual.

Tested in the cloud 2026-11-13 (tests, validator and a 5 s Spanish render from a hand-made edit); the full pipeline from a raw take is untested until the laptop.

### OpenFilm (film as one HTML file, with a real editor)
github.com/openfilm/openfilm (MIT code; the OpenFilm name and logo are trademarks, so don't name a fork or product after it; launched 2026-11. On 2026-12-13 the GitHub repo was no longer public, so `npx skills add openfilm/openfilm` may fail; the npm package and the desktop app at openfilm.dev live on, npm 0.5.5 on 2026-12-10). A film is a folder with `film.html`: tracks (`<section>`) of clips (pages, video, stills, sound) styled with CSS. Each page is a web page with `window.film = { frame(t), duration, ready }`; the one rule is that the same `t` always draws the same picture. No framework, so three.js, canvas, SVG, CSS and GSAP all work. Studio is a local editor in the browser: move, scale and restyle anything inside a page, trim and cut on the timeline, edit subtitles, save named versions; it exports MP4, GIF, stems, subtitles, transparent video and the timeline for Final Cut, Premiere and DaVinci. Its library (music, SFX, transitions, effects, filters, text, stickers, templates) is CC0, free for commercial use with no credit, so it suits the monetized channel. `look` draws every frame twice in shuffled order and flags any that differ, plus page errors, missing fonts or sounds and text cut off by the frame. Overlaps HyperFrames; pick OpenFilm when Raul wants to edit the result himself, HyperFrames when it stays in code.

1. **Get it.** The desktop app for Windows (openfilm.dev or GitHub Releases) is Studio with a chat beside it for Claude Code and Codex, and ships ffmpeg and the browser. Or `npx skills add openfilm/openfilm`, then `npx -y openfilm@latest open` (Node 22.2+, ffmpeg, git; downloads a ~100 MB headless Chromium once). Read what `openfilm` prints, then `openfilm skill edit`, `media`, `canvas` as needed.
2. **Work loop.** Make the film, `openfilm open` so Raul watches it in Studio, he edits by hand or asks; his edits are saved as `overrides` in the film's files: keep them when editing pages. `openfilm look` before `openfilm render --loudness=-14` (`--4k`, `--blur` for motion blur). The GPU makes looks and renders much faster than in the cloud.
3. **Library.** `openfilm get music-search|sfx-search|transition|effect|filter|sticker|template --prompt ...`, then `--take <id>`. Generated voice, music, images and video need Raul's own keys (ElevenLabs, OpenAI, fal...) or an OpenFilm sign-in: cost and his yes first; video clips are confirmed in Studio. Voice stays Qwen3-TTS or Kokoro (4e) unless he asks.
4. **Skip** `openfilm/skill-replicate` on another creator's video: never imitate another creator. On Raul's own videos it's fine.
5. **Raul's defaults on top:** facts sourced, -14 LUFS, QA pass 4g.

Tested in the cloud 2026-11-13 (a 6 s Spanish title page rendered and passed `look`); Studio and the desktop app not yet on the laptop.

### AI Video Factory (topic to a narrated YouTube episode)
github.com/ersinkoc/ai-video-factory (MIT, by Ersin Koç, v0.6, one author, very active; part of the docs in Turkish). A pipeline from a topic to a finished horizontal episode: style, story, script (approval), cast, concept (approval), voice, shots, keyframes, clips, timeline, render, publishing package (SRT, title, description, chapters, tags, thumbnail), a vertical Short and a review. A web Studio (English or Turkish) shows each stage and holds the approvals; every stage resumes where it stopped. Four motion modes: `vector` (Claude-drawn SVG characters on a rig, the cheapest), `still` (Ken Burns), `mixed` and `animated` (AI video clips, expensive). 64 style packs, among them Ottoman miniature, Byzantine mosaic, Egyptian wall painting, Greek black-figure, ink wash, ukiyo-e, chalkboard, film noir and stained glass, which suit NNHC history. The pieces worth most: drawings are checked by a blind reviewer and a gate agent and redrawn or dropped if they fail; real subjects are drawn from Wikipedia and Commons references; historical maps use that year's borders (Cliopatria, CC BY 4.0, credit added to the description automatically); claims carry sources.

Use it only for a long-form episode when Raul accepts its costs; narrated-explainer stays the default (our own voice, no paid calls).

1. **Costs.** Voice needs ElevenLabs or Gemini TTS (paid): it has no local voice and no way to bring our Qwen3 or Kokoro file. Images and clips go through fal or Gemini (paid) or the local ComfyUI (4f, free). Claude agents run on Raul's own Claude login or an API key, and their usage is not capped by the episode budget. Before the first episode, run `pnpm ys plan` and `pnpm ys episode new ... --budget <usd> --manual`, show Raul the estimate and wait for his yes.
2. **Get it.** `git clone --depth 1 https://github.com/ersinkoc/ai-video-factory /c/Users/hp/Videos/studio/_avf`, Node 24+, pnpm 11 (`npx -y pnpm@11.25.0 install`), FFmpeg; Docker is optional (`STORE=fs`, `LEDGER=jsonl`). Copy `.env.example` to `.env`; Raul writes his own keys there, never read them. `pnpm ys doctor`, then `pnpm studio` (http://localhost:3100, no login: keep it on 127.0.0.1). Set `COMFYUI_URL` for local images.
3. **Spanish.** `--lang es`; voice works in any language its provider speaks, but its number and abbreviation reading rules exist only for Turkish: check how numbers, dates and names are read and write respellings in its pronunciation list. Use Raul's register; an Argentine voice from ElevenLabs if he picks that provider.
4. **Real people.** It builds a likeness sheet from photos of a real person; use it only for historical figures in an educational episode, never for a living creator or a public figure saying things they didn't say.
5. **Raul's defaults on top:** facts sourced (check its claim sources), -14 LUFS, QA pass 4g.

Tested in the cloud 2026-11-13 (free demo render only); no real episode yet.

### rea-video (how a video was made, shot by shot)
github.com/JuneYaooo/rea-video (Apache-2.0, by JuneYaooo, very active; skill and CLI messages in Chinese, reports in English with `--lang en`). `rea-video decompose` cuts a video into shots and judges each one: filmed (setups, framing, camera moves, lighting), AI-generated, avatar, 3D, code or template, screen recording. It also logs every subtitle and styled text line with times (exports SRT/ASS), stickers, cut rhythm, voice versus music, music BPM, where each sound effect lands, and separates stems. Output: `report.html`/`report.md` for Raul, `VIDEO.md` for an agent, `storyboard.jpg`, stems. Use it next to `style-clone`: style-clone measures the editing and look; rea-video says how each shot was produced.

1. **Get it.** `git clone --depth 1 https://github.com/JuneYaooo/rea-video /c/Users/hp/Videos/studio/_rea-video`, a Python 3.10+ venv, `pip install -e ".[ocr]"`; or its `scripts/install_skill.sh` in Git Bash or WSL. Read `skills/rea-video/SKILL.md`.
2. **Run.** `rea-video decompose <video> -o <dir> --lang en --no-asr` (its local speech recognition doesn't do Spanish; use Raul's Whisper SRT instead).
3. **Be its eyes.** Without a vision model its shot calls come from pixel statistics (confidence about 0.55): run `rea-video review`, look at the flagged shots yourself, and merge with `apply-review`. Its VLM option (Gemini, Doubao, GPT-4o) uses Raul's key and sends frames out: ask first.
4. **Never remake another creator's video.** Skip `remake`, `code-remake`, `remake-plan`, `remake-run` (paid, through capsule-cinema), `drive` and `capsule-*` on someone else's video; take the lesson and make an original piece. On Raul's own videos, everything is fine.

Tested in the cloud 2026-11-17 (a 67 s sample analysed in 5.6 min on 2 CPUs); not yet on the laptop.

## 5. Output defaults

- YouTube (NNHC): 1920×1080, 30 fps. Shorts/Reels/TikTok: 1080×1920, 30 fps, text inside the central safe area (avoid top 250 px and bottom 400 px).
- Encode: H.264 `-crf 18 -preset veryfast -pix_fmt yuv420p`, AAC 192k, `-movflags +faststart`; for long footage `-c:v h264_nvenc -cq 21 -preset p5` is much faster.
- Default length unless told: Shorts 30-45 s.
- **Every Short, Reel or TikTok opens on a cover frame.** Besides following the channel's brand kit, frame 0 must work as the cover on its own: a clear subject and a short title readable on a phone, inside the safe area (so it survives the profile grid crop). No black, fade-in or half-finished animation on that frame. Make it the first beat of the hook rather than a separate title card. Also export it as a PNG next to the MP4, and check it in QA.
- Narration and on-screen text: fluid, natural phrasing, not clipped AI rhythm. Spanish or English per request.
- Check 3-4 key frames before every full render. Master audio before muxing; QA the final file. Render scenes and drafts into `05_renders`; save the final MP4 (and the thumbnail) in `06_final` and tell Raul the path. When he says it's done, offer to archive it with `produccion-videos` (it frees the disk; nothing is deleted without his yes).
- **After every finished 16:9 video, remind and ask about Shorts/Reels.** Always, in the delivery message and before offering to archive: does he want Shorts, Reels or TikTok clips from it? Propose 2 or 3 moments with their timecodes, each able to stand on its own, reframed for 9:16 rather than just cropped. Make none without a yes. If he leaves it for later, write it as pending in the brief and remind him when the video comes up again. This does not apply when the video itself is a Short or Reel.
- **After every finished 16:9 video, remind and ask about Shorts/Reels.** Always, in the delivery message and before offering to archive: does he want Shorts, Reels or TikTok clips from it? Propose 2 or 3 moments with their timecodes, each able to stand on its own, reframed for 9:16 rather than just cropped. Make none without a yes. If he leaves it for later, write it as pending in the brief and remind him when the video comes up again. This does not apply when the video itself is a Short or Reel.

## 6. Handoffs to existing skills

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

### CinemaOS laptop routing notes (selección de herramientas en la laptop)

Pedile primero la dirección del soporte gráfico a la skill instalada siguiendo la llamada a CinemaOS (sección anterior). Esta tabla amplía las opciones de ejecución para Video Studio local. Elegí según la función del plano que devuelva CinemaOS, el inventario de la sección 2 y la tabla del router.

| Necesidad de la pieza | Ruta local | Prueba y alternativa |
|---|---|---|
| Rótulos, composición 2D, datos o animación precisa | Remotion, D3 o Manim según el tipo de información. Usá las unidades, etiquetas y fuente del dato. | Probá el estado inicial, el cambio y el estado final. Si hay problemas de navegador o rendimiento, conservá el dato y el diseño en estados fijos, o dibujalos con Pillow y componelos con FFmpeg si están disponibles. |
| Pieza en 3D con geometría, cámara y luz que necesiten control | Blender con blender-forge cuando haga falta una escena editable o un render con materiales. Three.js o webgl-film para escenas de código cuando eso favorezca la integración. | Confirmá el renderizador efectivo y hacé un fotograma o un fragmento con la geometría representativa. Si el efecto depende solo del encuadre, un diagrama, un modelo simplificado o un paralaje pueden sostener el mismo plano. |
| Acabado generado para una metáfora, un fondo o una reconstrucción identificada | ComfyUI para material generado cuando el modelo y su memoria quepan en el equipo. Para planos que requieran otra capacidad, considerá las rutas de servicio externo ya descritas en Video Studio, según disponibilidad y autorización. | Validá primero un fotograma o clip breve. Antes de comprometer duración o costo, comprobá modelos y recursos, y mantené el encargo medio-independiente. Un gráfico, maqueta o rodaje propio puede conservar la función del plano. |
| Datos documentales, personas o archivo | Material propio o autorizado que sostenga la afirmación. Usá gráficos precisos para relaciones y archivo con su contexto. | Registrá procedencia y permiso. Una animación o imagen generada puede ilustrar una idea o una reconstrucción identificada. Cuando falte evidencia, mantené la afirmación pendiente o reformulala. |
| Material grabado que necesita otro soporte | Editá el material propio con las rutas de montaje del router. Si hay un pedido técnico definido, entrá directo por edición, conversión o reencuadre. | Conservá la decisión estética aprobada. Si se agrega un apoyo visual, indicá qué aclara y comprobá voz, legibilidad y continuidad en el encuadre final. |

Si la laptop no está accesible o la ruta elegida no es viable, llevá a Cloud el mismo encargo de CinemaOS. Volvé a comprobar herramientas y activos en el destino nuevo. Mantené la función visual, las restricciones editoriales y la prueba, aunque cambie la implementación.