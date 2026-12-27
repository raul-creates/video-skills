---
name: "webgl-film"
description: "Raul's method for cinematic 3D film moments built entirely in code (three.js, hand-written GLSL, HDR bloom and grade), delivered as an interactive artifact or captured to MP4. Use for hero shots of fire, glass, plasma, scale zooms."
---

# WebGL film (cinematic 3D built entirely in code)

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

One HTML page, three.js plus hand-written GLSL. No models, no image files, no footage: every object, texture, light and sound is made in code when the page loads. Each scene is a function that builds its own world, a director plays the scenes in order with eased camera moves and blended transitions, and a custom post chain gives it the film look. Deliver it as an interactive artifact, as an MP4 for NNHC, or both.

Reference: Raul's artifact "We Taught Sand to Talk (Copy)" (https://claude.ai/artifact/PocZEQ4EehC9NChv5Aw5Lt), 12 scenes in about 2,400 lines. It is a copy of someone else's film: read it to study the architecture, never reuse its scenes, shaders, script or story. Write our own code every time.

Second reference, for verification and sync: "Slow Light" (https://github.com/RezAIT00/agent-demos/tree/main/prompts/slow-light), a 20 s street where light travels at 5 m/s. Study its `tools/audit.mjs`, `tools/residual.mjs`, `audio/extract-cues.mjs` and `audio/measure_picture.py`. Same rule: learn the method, write our own code.

## When to use it, and when not

- **Use** for a hero moment that needs real light and matter: fire, molten metal, glass and crystal, plasma, water at sunset, a zoom across orders of magnitude (beach to grain to atom), a glowing city of circuitry, a cosmos. Also for a short interactive film to publish as an artifact.
- **Cost.** One scene is 50 to 250 lines of dense shader code plus several render, look and fix rounds. A whole 12-scene film is weeks of expert human work and many hundreds of thousands of tokens with Claude. Default to 1-3 scenes inside a `narrated-explainer` video. Before building more than 3 scenes, tell Raul the estimate and wait for a yes.
- **Not** for text, diagrams or charts (Remotion, Manim). For a few lit objects without a custom look, Three.js inside Remotion is cheaper; try it first. For photoreal stills or real rigs, Blender on the laptop.

## Architecture (one file, five layers)

1. **Utilities.** A seeded random generator used everywhere (never `Math.random`, or captures flicker and frames differ between runs). Easing helpers: `lerp`, `ease` (cubic in-out), `easeOut`, `easeIn`, `smooth`, `ramp(s, a, b)` = clamp((s-a)/(b-a)).
2. **Renderer.** `WebGLRenderer` without tone mapping. Every scene renders into a half-float render target (MSAA 4 on desktop, 2 on mobile) so lights can go far above 1.0; fall back to 8-bit when `EXT_color_buffer_float` is missing and lower the bloom threshold.
3. **Shared GLSL library** in one template string: hashes, value noise 2D/3D, fbm, a blackbody ramp `bb(T)` for anything hot, and a thin-film cosine palette `film(k)` for iridescence on wafers, mirrors and oil.
4. **Shots.** `shotX()` returns `{scene, camera, fov, fit, post, travelIn, travelOut, tgt, enter(), update(s, dt)}`. `update` gets seconds since the shot started and sets everything from `s`. Camera moves are a lerp between two poses driven by `ease(ramp(s, 0, 7))`, plus a tiny sine drift. No keyframe editor. `fit` widens the FOV on narrow screens so 9:16 still frames the subject.
5. **Director.** A `SLIDES` array: `{shots: [{s, at}], disp, sub, capAt, dwell, tdur, flash, scale}`. Sub-shots inside a slide cut at `at`. During a transition both shots render every frame; they are crossfaded with a short radial blur, each camera is pushed along its view (`travel`), and the post parameters of the two shots are interpolated.

**Post chain** (fullscreen triangle, one pass each): blend of the two shots; downsample with a soft threshold; bloom at 1/4, 1/8 and 1/16 size, each a separable 9-tap gaussian; final pass with chromatic aberration growing with radius, fake depth of field (mix toward the blurred 1/4 image outside an elliptical focus mask), bloom, exposure, ACES, split-tone multipliers for shadows and highlights, vignette, gamma, per-frame grain and fade. Each shot sets `bloom, thr, exp, dof, focus [x, y, rx, ry], ca, vig, sh, hi, grain`.

**Reflections.** At boot, build tiny environment scenes (a gradient dome shader plus a few bright emissive panels: studio, hot furnace, data hall, sunset), bake each with PMREM and a cube camera, and reuse them for every metal and glass material.

## Techniques worth reusing (the method, in our own code)

- **Hot matter.** Patch a standard material with `onBeforeCompile` to add emissive heat by world height (`heatify`). Lava and melts: fbm temperature into `bb(T)`.
- **Ground, water and sky as plane shaders.** One analytic height function written in both JS and GLSL so the camera can sit on the surface; normals by finite differences; wet zones reflect the sky; distance fog mixes toward `sky(dir)`.
- **Glass and crystal.** Fresnel reflection, refraction, absorption by thickness (`dot(N, V)`), frost noise in the refracted ray, a very sharp facet highlight.
- **Huge counts.** `InstancedMesh` with per-instance attributes (birth time, colour, seed); grow in the vertex shader; edge glow from box-local coordinates.
- **Sparks.** Instanced quads stretched along screen-space velocity, from a pooled CPU simulation with gravity, drag and bounce.
- **Soft points** (dust, motes, atoms): size in world units converted to pixels, additive, twinkle by seed.
- **Canvas textures** for phone screens, wood, circuit boards, LED panels; redraw a UI canvas only when its state changes.
- **Zoom across scales.** Interpolate log(camera height) and set `camera.near = h * 0.02` every frame; show a scale readout interpolated in log space.
- **Captions** as DOM over the canvas, word by word with a blur-in and staggered delays (artifact only; see capture rules).
- **Artifact sound.** Web Audio pad: six detuned voices per chord, convolver reverb from decaying noise, lowpass with a slow LFO, a chord change and a band-passed noise swoosh at each transition.

## Workflow

1. **Brief.** One vehicle (a single journey the camera takes), the list of scenes with one sentence each, 16:9 or 9:16, artifact or MP4. Facts in captions are sourced (`research.md` with URLs), as in `narrated-explainer`. Checkpoint with Raul.
2. **Infrastructure and one scene first.** Render stills at the start, middle and end of that scene, at 16:9 and 9:16, and show Raul before building the rest.
3. **Each scene:** build, stills at three moments in both aspects, fix, then render frames across each transition to check the blend.
4. **Test hook** in the page from day one: `window.FILM = { ready, seek(slide, t), step(dt), renderAt(t) }`. `renderAt(t)` poses everything for absolute time t and renders one frame, with no dependence on previous calls. Anything simulated (sparks, particles, fluids) is stepped with a fixed timestep from t = 0 and cached, so `renderAt` replays it. Prefer `renderAt` for capture: frames can be rendered out of order, in parallel, and probed by the audit.
5. **Artifact delivery.** Publish the single HTML. Add a loader that builds and pre-compiles every scene (render each once at 64x64), a tap-to-start gate when audio is blocked, a clear message when WebGL is off, and adaptive resolution that lowers the pixel budget when frames run slow.
6. **MP4 delivery.** Capture (below), then QA and, for important pieces, the jury review from `narrated-explainer`.

## Capture to MP4 (tested in the cloud 2026-11-28; laptop GPU path still untested)

Rules for a capturable page: all randomness seeded; time comes only from `FILM.step(dt)` with a fixed `dt = 1/fps` (no `performance.now`, no requestAnimationFrame loop in capture mode, e.g. `?capture=1`); hide the DOM HUD in capture mode, because CSS transitions run on the wall clock. Add captions afterwards in Remotion or with FFmpeg, so the type matches the rest of NNHC. In the cloud, load three.js from a local file (`npm i three@0.128.0`, copy `build/three.min.js` next to the page), not from a CDN.

```python
import subprocess
from playwright.sync_api import sync_playwright
W, H, FPS, SECS = 1920, 1080, 30, 8
ff = subprocess.Popen(['ffmpeg','-v','error','-y','-f','image2pipe','-framerate',str(FPS),'-i','-',
  '-vf','scale=out_color_matrix=bt709:out_range=tv,format=yuv420p',
  '-c:v','libx264','-preset','veryfast','-crf','18','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','film.tmp.mp4'], stdin=subprocess.PIPE)
with sync_playwright() as p:
    b = p.chromium.launch(executable_path='/usr/bin/google-chrome',   # cloud: Playwright's own browsers aren't installed
        args=['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'])
    pg = b.new_page(viewport={'width': W, 'height': H})
    pg.goto('file:///ABS/PATH/film.html?capture=1')
    pg.wait_for_function('window.FILM && window.FILM.ready', timeout=300000)
    for k in range(FPS * SECS):
        pg.evaluate(f'FILM.step({1/FPS})')
        ff.stdin.write(pg.locator('#gl').screenshot(type='png'))
    b.close()
ff.stdin.close(); assert ff.wait() == 0   # then rename film.tmp.mp4 -> film.mp4
```

- **Cloud, measured 2026-11-28** on a light test scene (fbm lava plane, emissive orb, 400 seeded sparks, half-float target, two bloom levels, ACES, grain): 0.17 s per frame at 1280x720, 0.33 s per frame at 1920x1080, so about 10 s of render per second of 1080p video. Half-float render targets work under SwiftShader. Two captures of the same 60 frames gave identical PNGs (md5), so the seeded, fixed-step page is deterministic. Scenes with MSAA, shadows, many lights or heavy shaders will be several times slower: time a 30-frame sample of the heaviest scene first and give Raul the estimate. The console warning "GPU stall due to ReadPixels" is harmless.
- **Colab L4 (tested 2026-12-08, fastest):** for heavy scenes, capture on Raul's Colab GPU from a cloud session (`video-studio-cloud` 3f19 has the EGL/Vulkan setup and flags). A 12-shot trailer scene ran at 0.10 s per 1920x822 frame with JPEG screenshots, about 23 times faster than SwiftShader here, for well under one compute unit.
- **Laptop:** use the RTX: launch with `--use-angle=d3d11` (or `headless=False` if headless falls back to software); check `chrome://gpu` once and note it in `ENVIRONMENT.md`.
- **Audio (tested):** build the same Web Audio graph in an `OfflineAudioContext(2, sr*secs, 48000)`, `await startRendering()`, write a 16-bit PCM WAV with a `DataView` (44-byte RIFF header, interleaved L/R), `btoa` it in 32 KB chunks and return it through `page.evaluate`; decode in Python and save. Or use a Suno bed. Master to -14 LUFS and mux: `ffmpeg -i film.mp4 -i mix.wav -c:v copy -c:a aac -b:a 192k -shortest -movflags +faststart out.mp4`.
- **Quality options (laptop GPU; time them first in the cloud):** render at 2x and downscale in linear light for clean edges; motion blur by averaging N sub-frames across the shutter (e.g. 16 over 1/60 s) inside `renderAt`; blue-noise TPDF dither at the final resolution so dark frames survive X/YouTube compression. 2x plus 16 sub-frames is about 64x the cost of one plain frame.
- **QA:** run the router's QA pass (contact sheet, black and frozen runs, ffprobe) before delivering, then the verification below.

## Verification: measure, don't assume

**Real GPU before delivery.** SwiftShader hides NaNs that NVIDIA cards produce (tested on a Colab L4, 2026-12-08). From day one, end every post pass with `if (any(isnan(o)) || any(isinf(o))) o = vec4(0,0,0,1);` and do the same at the end of scene materials, and in capture mode disable any adaptive resolution. Before an MP4 is called done, render at least six moments on a real GPU (Colab or the laptop RTX) and look for black blotches or blocks.

Run this before calling an MP4 done. Write each check as a script in `tools/` and save its result as JSON next to the film.

- **Determinism.** Render about 10 frames in order and the same frames in shuffled order through `renderAt`; the PNG bytes must match.
- **Law audit.** When the film claims a rule (a timing, a physical law, a front, a sync point), the shaders and JS read it from one function, and the audit checks it on pixels. Pick 10-20 probe pixels, predict from that function when each one should change, then binary-search in time with `renderAt` (optionally with only the relevant light or layer enabled) for when the pixel crosses a threshold. Every probe must land within half a frame (17 ms at 30 fps). Fix the code, not the tolerance.
- **Residual.** Render a control version without the effect, subtract it, and check what remains where it shouldn't (e.g. light left after everything should be dark).
- **Art-direction log.** In `NOTES.md`, list every place the look bends the rule (exaggerated glow, softened falloff, a cheat light). Timing and geometry are never bent.

## Sound synced to the picture

- Export cue times from the film's own timing code (`cues.json`), never retyped by hand.
- For score hits that must land on a visual event, measure the first frame that shows it from the finished MP4's pixels, and start the hit there.
- After muxing, detect onsets in the WAV and in the decoded MP4 and check each hit is within a few ms of its frame. Render `showspectrumpic` and `showwavespic` images and look at them against the cue sheet. Check loudness with `ebur128=peak=true`.
- Seed the synthesis and confirm two renders give the same WAV hash.
- Claude can't listen: say plainly that Raul should listen before publishing.

## Shader Skills and GLSL Studies (MIT): a library of 1,000 shaders

github.com/gokayfem/shader-skills (MIT, 2026-12-14; skill `shader-art-coding`) and github.com/gokayfem/glsl-studies (MIT; 653 studies in 44 collections plus 347 showcases, 1,000 animated GLSL ES 3.00 shaders: mechanical parts, materials, fur, fibres, leaves, terrain, volumes, fluids, food, ice, astronomy and more). Both are original code with sources credited, and they deliberately copy nothing from Shadertoy, whose shaders default to CC BY-NC-SA. Code reuse is fine, with credit in the description.

- **Use first, before writing a shader from scratch.** Find a study by subject in the glsl-studies README, then open its source. In the skill folder: `python3 scripts/glsl_tools.py search <words>` and `examples <name>` find tested helpers (275 functions in 25 modules: SDFs checked on the GPU, noise, PBR, volumes, atmosphere, temporal); write the shader calling helpers by name; then `bundle shader.glsl -o out.glsl` inlines exactly what it uses, and `check out.glsl --standalone` compiles it (install `glslang-tools`).
- **Harness:** each output is a Shadertoy image pass (`mainImage`, `iTime`, `iResolution`, `iFrame`). Wrap it in a WebGL2 page with a fullscreen triangle, set the uniforms from `FILM.step`, read frames with `toDataURL` after `gl.finish()`. Many set `#define AA 3`; lower it for previews.
- **Tested 2026-12-14:** a poppy (`domPolarSector`), a morpho butterfly on a leaf and a sunlit brook (`phaseIsotropic`) bundled and checked with 0 errors; on SwiftShader here 3-6 s per 960x540 still; on a Colab T4 at 1080p, 120 frames took 10-14 s per shader (0.08-0.12 s a frame).
- **Its review method** (`references/cinematic-shots.md`, `shader-workflow.md`): stage the action with a frame before, at and after each event; check silhouettes at thumbnail size; track contacts across consecutive frames; fix the largest visible error first and confirm on a second angle or time. `prompts/video-to-shader-prompt.md` recreates a reference clip as one shader: use it on footage only to learn technique, never to copy another creator's piece.
- **Where it fits:** B-roll and symbolic moments for Archivo Gerardo and ABRAZO (a flower opening, light through trees, water, a butterfly, materials up close), motifs for CinemaOS, and backgrounds under givemotion titles. For a full 3D world with characters and camera moves, the three.js route above is still better.

## Living creatures and underwater light, after First Song (ideas only)

github.com/gokayfem/first-song (gokayfem, 2026-12-14; no licence file, so ideas only: never copy its shaders, its whales or its score). A 30 s film of a humpback mother and calf in about 2,000 lines of plain WebGL 2 and GLSL, with no models or textures; only the music is a recording. Worth taking when a piece needs an animal or an organic body:

- **A body from cross sections, not a model.** A grid wrapped around a spine; a table of about 17 (height, width, offset) profiles along the spine, interpolated with a Catmull-Rom curve, gives the silhouette. Fins and flukes are their own swept shapes; the spine bends in the vertex shader, and the shadow pass reuses exactly the same deformation so shadows never slip.
- **An eye as a hero detail.** Lid displacement, iris fibres, and a cornea that reflects the moving sea. The close-up on the eye, then the pull-back that reveals the calf, is the film's whole emotional beat: one reveal per film.
- **Underwater light:** wave heights and slopes in one shared function, used both by the surface and by the light below it; light scattered along each camera ray through shadow, with moving caustics brightening the shafts; drifting particles; then lens blur, bloom, a tone curve and exposure in the grade.
- **Second character by rhythm, not by model:** the calf is the same body scaled down with its own stroke rhythm.
- **As a live page:** 24 fps target, one time sample per frame, lower mesh density and adaptive resolution to keep pace with the score; the player opens on the first frame and waits for a click so the sound starts with the picture. For an MP4, use our capture with several sub-frames and adaptive resolution off.
- Fits Archivo Gerardo and ABRAZO for symbolic nature moments (a whale and her calf, a bird in flight, a seed opening); never a real person.

## Volumetric clouds, after Cloud Lab (ideas only)

github.com/lovisdotio/cloud-lab (Lovis Odin, 2026-12-12; WebGL 2, about 1,800 lines, no dependencies; live at cloud-lab-lovis.vercel.app, with a film at `?film=1`). The README invites copying `engine/`, but the repo has **no licence file**, so treat it as ideas only until the author adds one; never copy its shaders or noise tile. When a film needs clouds you can fly into (a sky to cross, a sunset rim, a storm opening), build ours this way:

- **Form apart from light.** A cloud family (cumulus, cumulonimbus, cirrus, lenticular, mammatus, stratocumulus, supercell, a sea of clouds) and a lighting rig (gold, silver backlight, moonlight and so on) are separate choices over the same seed, so the light can change without the cloud or the wind phase jumping.
- **Pipeline:** seeded ellipsoids baked into a coarse signed distance field (about 112 x 80 x 112), eroded per family with tileable 3D noise into a density volume (about 160 x 112 x 160), then a smaller light cache (about 96 x 72 x 96) holding optical depth, upper and lower visibility and lit mass, then the ray march: local extinction, a mix of several Henyey-Greenstein lobes for forward scattering, a few attenuated orders for multiple scattering, then air shafts, temporal accumulation, tone mapping, bloom and grain.
- **Keep a fixed step through clear air.** Warped density can't bound the distance to the next cloud, and skipping ahead loses thin backlit filaments.
- **Motion** comes from a time-varying coordinate field, not a fluid solver: cheap and seed-stable.
- **Debug passes worth having:** a cut section through the density, direct light against the final composite, the seed ellipsoids and a voxel slice. Also a stability test that measures light flicker over ten frames of a moving backlit wisp.
- Volumetric ray marching is heavy: preview at low resolution and capture on the Colab GPU (`video-studio-cloud` 3f18b); temporal accumulation must be driven by `FILM.step`, never by wall time.

## Production method from Watershed (ideas only)

github.com/Leonxlnx/watershed (Leon, author of ESCAPEMENT and Earshot; checked 2026-12-13; **no licence**, so ideas only: never copy its code, shaders or takes, and never reuse its world). A 40 s, 8-shot landscape film (river, alpine lake, surf, reef, islands at sunset) in 4K 60 fps from Python + ModernGL + GLSL, built with an agent from four reference images; 2,400 frames at about 20 s each on an integrated laptop GPU. What to take into our films:

- **A production plan file** (`takes.json` there): per shot the first and last frame, shutter, samples per frame, chunk size and the code revision it was rendered with. Render in chunks of about 60 frames, save each as a checkpoint, and on a rerun reuse every chunk whose settings and revision still match. This makes long renders resumable, which matters on Colab, where a runtime can end mid-job.
- **A cue list** (`cues.csv`): every cut as a frame on the music's beat grid plus one line of intent ("pull out to the whole lake basin"). Cut on the pulse; let one motif (there, water) carry across the cuts.
- **Order of work:** proof stills of key shots, then a low-resolution pilot of the whole edit with the soundtrack (20 fps), and only then the full render. The first complete draft took 2 h 40 m; the master took another 15 h.
- **Samples per shot, not per film:** more sub-frames where fine sparkle aliases (sunlit water), fewer on calm shots; combine sub-frames in linear light, with the subpixel pattern tuned to the camera move.
- **A verification script after delivery:** frame count and duration, no exact duplicate frames, large frame-to-frame changes only at the planned cuts, BT.709 tags, loudness and true peak, checksums of the files sent.
- **Laptop courtesy:** a duty-cycle pause between GPU draws keeps the machine usable during an overnight render (worth copying on the RTX 3050).
- **Another engine, untested by us:** Python with ModernGL and GLSL compute shaders renders headless with no browser. It should run on Colab's GPU through EGL; consider it when a film outgrows the browser capture.
- Its music, "Vastness" by Andrew Ev, comes from Mixkit under the Mixkit Stock Music Free License, which covers YouTube and social video but not TV, radio, games or discs, and forbids registering the track in Content ID.

## Meng To's three.js craft skills (MIT)

github.com/MengTo/Skills (MIT, Meng To; about 120 short skills, checked 2026-12-09). Each is 20-60 lines of tested craft from his own pages, games and films. Clone it when a scene needs one and read only that SKILL.md; never reuse his scenes or films.

- **Film craft** (`agent-skills/procedural-film/`): `direct-procedural-short-films` (give a gesture an intention, let the cut and sound carry it), `design-motion-for-shot-transitions` (carry a shot into the next through a reflection, a matched shape or a change of speed), `block-first-person-camera-motion`, `light-photorealistic-threejs-sets` (fix silhouette and support first, material second, wear third; wear where things touch; judge at delivery size after the encode), and `animate-chrome-wordmarks` (liquid metal beads that form a supplied logo, with a baker for our own lettering: a logo sting for ABRAZO).
- **Scene pieces** (`agent-skills/3d/`): `3d-sky-rays`, `3d-underwater-god-rays`, `3d-ultra-realistic-water`, `3d-harbour-water`, `3d-falling-leaves`, `3d-four-seasons`, `animate-procedural-birds`, `ride-particles-and-clouds`, `3d-paper-material`, `3d-wood-material`, `3d-construction-sequence`, `hover-particle-dissolve`, `interactive-topography`, `scroll-fisheye-dolly-zoom`, `control-camera-lenses`.
- **Illustration looks** (`agent-skills/illustration/`): 15 prompt styles (ink sketch, grainy gouache, halftone line, one line, vintage emblem and more) for Flow or Nano Banana stills and texture plates.

## Cinematic scene from a reference image (threejs-cinematic-scenes, MIT)

github.com/michaelheina/threejs-cinematic-skill-for-agents (MIT, Michael Heina, 2026-12): a skill plus the full source of a 64 s, 12-shot real-time trailer (three.js r187, about 4,500 lines; trees from ez-tree, MIT). Use it when the piece is a landscape or a hero structure with sky, light, weather and a camera that reads as filmed, not a single shader moment. Our architecture above stays; this adds tuned numbers and a review method. Study its example, never reuse its tower, world or story, and never its `music-a.mp3` (ElevenLabs) or its sound names.

- **Setup:** `git clone --depth 1` the repo, then read `skills/threejs-cinematic-scenes/SKILL.md` and only the reference you need (post-chain, sky-clouds-atmosphere, terrain-vegetation, hero-materials, vehicles-life, trailer-music-sound, testing, ai-reference-loop, offline-render, lessons). Read `lessons.md` (symptom → cause → fix) before shipping.
- **Tested in the cloud 2026-12-08:** `npm install`, `npm run build` (one 1 MB HTML), then `CHROME_PATH=/usr/bin/google-chrome node tools/cams.mjs out list.json 1280 548` with `[{name, tt}]` or `{..., dt: 0.041667}` for motion blur: page boot plus 6 stills in about 100 s on SwiftShader, with clouds, god rays, DOF and motion blur all working. Its hooks are `__seek(t)`, `__step(dt)`, `__cam([...])`, `__shotReady`. A full MP4 of a scene this heavy is slow here: time a sample first and give Raul the estimate, or capture on the laptop RTX.
- **Ideas worth taking into our films:**
  - Grade as film, not sepia: warm only mids and highlights, cool shadows, a breath of black lift, an S-curve, +10 % colour (GLSL snippet in its SKILL.md §3).
  - Sun colour from atmospheric transmittance by sun height, instead of hand tinting. Golden hour: the sun 12-15° up, behind the hero.
  - Haze blue-grey away from the sun, warm only toward it.
  - Depth-aware reprojection motion blur, with the shutter from a smoothed dt; clamp pixel luminance to about 14 before the MSAA resolve to stop glint flicker.
  - Every material through one `patch()` that binds shared uniforms; an unpatched one gives NaN black blocks.
  - Camera: per-shot lens, rack focus in dioptres, focus breathing, operator's hand (±5 cm, roll 0.2°), constant-speed moves cut mid-motion, dolly-zoom finale.
  - Shots cut to the bars of the music; the audio clock is the master clock.
  - **AI-reference loop:** render 4-5 key frames, have an image model (Flow / Nano Banana on Raul's account) repaint each as a live-action still keeping the composition, list the differences, implement them in code. Show Raul render | repaint side by side.
  - Never overwrite a version: `versions/vN/`, and always show labelled before/after crops.
  - Offline master: sub-frames per frame for true motion blur; encode in 2 s chunks straight to MP4 and join with the concat demuxer (raw H.264/HEVC concat jumps back).

## Ocean and underwater shots (ideas from AnyWater, checked 2026-12-17)

github.com/apekshik/anywater has **no licence**: study the method, never copy its code, shaders or vendored sea.js. Its pages ran in the cloud under SwiftShader (live ocean and the 12 s dive both drew correctly), so this kind of water is within reach of our capture path. The method, to rebuild in our own code:

- **FFT ocean in cascades.** Several FFT wave tiles at different scales (four in AnyWater) summed in the vertex shader, with an analytic sum-of-waves fallback when float render targets are missing. Sea states as presets (calm harbour, wind sea, squall) that only change spectrum, wind and choppiness.
- **Camera that rides the water.** Sample the displaced surface under the camera, including the sideways displacement, to know its true depth each frame; use it for buoyancy above water and to time the waterline crossing.
- **Crossing the waterline.** One mesh, front and back faces sharing the same waves; at the crossing a lens pass adds a radial glow, a short contrast drop and droplets, then bubbles that separate as the camera sinks.
- **Under the surface.** Snell's window: looking up, the sky fits in a cone of about 97 degrees (refractive index 1.333) and the rest of the underside reflects dark water; the window's edge breaks up with the waves. Caustics by projecting sun rays through the surface normals onto one plane, plus light shafts; depth attenuation toward blue-green.
- **Real references per frame range.** A table of what to check at which frames against filmed references (free stock footage, a Snell's window photo), kept beside the shot.
- **Same shot in three renderers** (three.js, Blender, Unreal) from shared camera poses and recorded wave data: a good QA idea when a three.js shot must match a Blender one.

Assets: the orca and beluga meshes it uses are CC0 from the Innerscene 3D library: download them from innerscene.com, not from the repo. Beluga calls from NOAA Fisheries are US government recordings; check the page's terms before use.

## Seamless ocean loop (recipe noted 2026-12-18 from the zerolang ocean example)

vercel-labs/zerolang (Apache-2.0) is an experiment in writing programs as raw x86-64 bytes; its `examples/ocean` shows that a convincing open sea needs only a known recipe, which we rebuild in GLSL or C (never in hex):

- Two FFT wave cascades of 256x256 from a JONSWAP + Phillips spectrum, inverse 2D FFT per frame, choppy horizontal displacement.
- **Exact loop:** round every wave's angular frequency to a multiple of 2*pi/T (T = 10 s). Frame T is then identical to frame 0, so the clip loops without a seam: ideal for background plates, channel idents and long ambient beds.
- Raymarch the displaced heightfield with a coarse grid of per-block maximum heights to skip empty space (or, in three.js, displace a dense plane in the vertex shader).
- Shading: sky gradient with a two-exponential sun bloom, Fresnel reflection of sky, subsurface tint on crests, GGX sun glint, multi-scale foam on steep crests, distance haze, ACES then sRGB.
- Cost reference: about 2 s per 1200x1200 frame on one CPU core; a GPU three.js page is much faster, and our cloud SwiftShader capture sits in between.

## Fifty-film anthology format (ideas from Silverscreen, checked 2026-12-19)

github.com/gokayfem/silverscreen (same author as First Song) has **no licence** for its own code: ideas only, never copy its shaders, engine or score. It is 50 films of 30 s, each one fragment shader per landscape (space station, aurora fjord, volcano, cathedral, night train on a viaduct, storm fields), all very high quality. The format is worth stealing as a method:

- **One film = one shader, four shots.** Cuts at 7, 14 and 21 s. The shader gets the film clock, the shot number, the shot's progress 0 to 1, and a slower continuous environment clock, so clouds, water and light keep flowing across cuts while the camera jumps. Each shot gets its own slow focal push or pull from a tiny lens pass.
- **Shared modules, many films.** One engine with a float optical pass, shared terrain, trees, atmosphere and an optional spectral ocean; each new film is just a new GLSL file. A cheap way to make a series of short contemplative pieces (Archivo Gerardo interludes, ABRAZO channel breaks).
- **Generative score per film.** Web Audio with nine shared instrumental palettes; each film picks its own pitch sequence and rhythm; seeking rebuilds the voices at that time, so captures are deterministic.
- **Review sheets.** Sample nine moments per film and save a four-shot contact sheet before shipping.

**Licensed pieces we can use directly** (both MIT): **Ultra Water** (github.com/Humpalumps/Ultra-Water), a real-time three.js WebGL2 ocean with shots for open sea, golden hour, aerial, underwater, breakers, lagoon and floating props, about 3 to 6 ms a frame on an RTX 3060; keep its THIRD_PARTY_NOTICES with any code we take. And Sebastien Hillaire's sky-atmosphere reference (github.com/sebh/UnrealEngineSkyAtmosphere, MIT) for physically based skies. Prefer Ultra Water over rebuilding AnyWater's ocean, which has no licence.

## Rain, wet streets, sky and clouds (MIT, untested, checked 2026-12-27)

- **Threejs-Awesome-Graphics-Agent-Skills** (github.com/scottstts/Threejs-Awesome-Graphics-Agent-Skills): first candidate for rain, puddles and wet streets; also snow, lava, glass. Study its examples, and check or replace their third-party HDRIs and models.
- **three-geospatial** (github.com/takram-design-engineering/three-geospatial): physically based sky and volumetric clouds. Beta, pin versions.

Details in the video studio skills, "Outside toolkits".

## Raul's defaults

When it goes into NNHC: dark ground, one warm accent, serif titles, Spanish (Rioplatense) captions and narration unless he asks for English, natural fluid phrasing, no characters, logos or likenesses of real people, sourced facts, -14 LUFS.

End of SKILL.md
