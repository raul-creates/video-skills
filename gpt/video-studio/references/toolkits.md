# video-studio: toolkits

Part of the `video-studio` skill; SKILL.md has the routing table.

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
2. **Send the review pages as files.** Its storyboard and options pages are single HTML files that keep Raul's notes in his browser. Give them to him as files and ask him to paste back the notes he copies.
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

