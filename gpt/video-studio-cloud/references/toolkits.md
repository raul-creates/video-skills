# video-studio-cloud: toolkits

Part of the `video-studio-cloud` skill; SKILL.md has the routing table.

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
2. **Send the review pages as files.** Its storyboard and options pages are single HTML files that keep Raul's notes in his browser. Give them to him as files and ask him to paste back the notes he copies.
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

