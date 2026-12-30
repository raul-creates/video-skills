---
name: "video-studio"
description: "Video production on Raul's Windows laptop with GPU. Use to direct, build, edit, and render videos with the local tools, including CinemaOS for visual treatments, when the session runs on that laptop. In cloud sessions use video-studio-cloud instead."
---

# Video Studio (laptop, full power)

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

Raul describes a video; you pick the tools, build it, and send or save the MP4. This version runs in a local agent session (Claude Code, Codex or Antigravity) on his Windows laptop, with the GPU and the open internet. Render discipline: one source file and one render per scene, join scenes with `ffmpeg -f concat -c copy` (same codec, size and fps), look at 3-4 frames of each scene before the full render, and never re-encode a file twice.

**Check first:** if `uname` shows plain Linux with no `nvidia-smi` (the cloud workspace or the desktop app's Linux VM), you're not on the laptop; use `video-studio-cloud` instead.

## 0. Codex or Antigravity on Windows

Commands here are written for Git Bash (`/c/Users/hp/...` = `C:\Users\hp\...`). If the agent runs in PowerShell, translate them, or run them through `bash -lc "..."` when Git Bash is installed. Run the inventory in section 2 before anything else, as written.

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

CinemaOS recommends the visual support in section 2a. Use these two short rounds when Raul wants to explore a look or has kept a style decision that would materially change the piece. Ask one short question with options per round. With a fixed look, a reference or "elegí vos", continue with the viable recommendation. When unattended, state the chosen treatment and assumption in one line. Offer options supported by the laptop or label their dependencies.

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

## Moved to reference files

- `references/recipes.md`: 4. Recipes (open it and read only the subsection the route needs).
- `references/toolkits.md`: Outside toolkits (open it and read only the subsection the route needs).

Section references such as 4f or 4l point into those files.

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

End of SKILL.md
