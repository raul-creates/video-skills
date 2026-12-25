---
name: "blender-forge"
description: "Single entry point for creating anything in Blender (props, characters, scenes, renders, animations, physics and destruction shots, captured splat scenes). Orchestrates Blender MCP, blender-* skills, image-to-3D, image-to-sculpt, charbaby, Sculta/build123d, Physika, Gaussian splats, auto-rigging, mesh cleanup, a render critic and Graphify memory."
---

# Blender Forge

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

One pipeline that chains seven open-source pieces. Each piece does one job; this skill decides which ones a request needs, in what order, and where each one runs.

| Piece | Job here | Runs where | Needed? |
|---|---|---|---|
| **blender-mcp** (ahujasid) | Live link to the open Blender: `execute_blender_code`, `look`, `get_scene_info`, `generate_3d`, `search_assets`/`import_asset` (Poly Haven, Poly Pizza, Sketchfab), `generate_gaussian_world` | Local Blender addon + MCP server | Strongly preferred. Without it, run Blender headless |
| **blender-skills** (EL4CTEO, 28 skills) | The craft: modeling, UV, PBR, baking, rigging, animation, lighting, render, export, QA. Tested scripts with `run(**kw)` | Local Blender 5.2+ (best 5.3) | Required for anything beyond a quick blockout |
| **TRELLIS.2** (Microsoft, MIT) | Image to 3D with PBR, best general quality | Cloud (needs 24 GB VRAM locally) | For generated assets |
| **Hunyuan3D 2.1** (Tencent) | Image to 3D with PBR textures; v3.x is the hosted successor | Cloud (10 GB shape, 29 GB shape+texture locally) | Alternative generator |
| **UniRig** (VAST) | Predicts skeleton + skin weights for any mesh (animals, creatures, props) | Cloud GPU (8 GB+), or ONNX skeleton-only on CPU | Non-humanoid rigs |
| **dream-loop** (achimala) | Target image first, build, critic compares render vs target, repeat | Pattern, run by you + a critic subagent | Hero shots and scenes |
| **Graphify** | Turns past projects into a queryable knowledge graph | Local CLI (`graphify`) | Recall of past work |
| **Tripo Python SDK** (`tripo3d>=1.0`) | Text/image/multiview to 3D, plus auto-rig (bipeds and quadrupeds), retarget, smart low-poly, smart UV | Cloud API, `TRIPO_API_KEY` | Generation and rigging without a GPU |
| **PyMeshLab + xatlas** | Mesh cleanup, repair, decimate, remesh, UV unwrap outside Blender (`mesh_fix.py`) | Local Python, CPU | Every generated or scanned mesh |
| **AutoRemesher** | Clean quad remesh of dense organic meshes (CLI mode) | Local binary, CPU | Character/creature retopo |
| **Sculta** (wrong-nebula, formerly Forma; GPL-3.0-or-later; outputs are ours, never copy its code into our repos) | Headless polyhedral modeler for agents: declarative pipe language, semantic selectors, strict watertight booleans, unit declaration (`units("mm")`), analytic STEP (real planes/cylinders/cones/spheres/tori), assembly lint, built-in 4-view PNG render and dimensioned SVG blueprint, MCP with checkpoint/rollback | `npx sculta-3d` (WASM) or MCP, CPU, milliseconds | Default for parametric/mechanical props |
| **build123d** | Exact CAD-style props in Python (booleans, fillets, holes), STEP/STL/glTF | Local Python | True CAD: real STEP, arbitrary fillets |
| **glTF-Transform / gltfpack** (meshoptimizer) | Final GLB optimization: meshopt, KTX2/WebP, simplify, LOD | `npx`, local | Web/game delivery |
| **Material Maker** | Procedural PBR maps from `.ptex` graphs, CLI export | Local app | Optional texture source |
| **image-to-sculpt** (gokayfem, MIT, separate skill) | One image to a watertight sculpt fitted and measured against that image (normals, outline, metric depth), generated side views registered and screened, every step recorded and replayed in Blender as a timelapse | Local CPU (numpy/scipy) + fal for maps and views (~$2/case) | Figurines, busts, characters for print, when fidelity must be proven |
| **charbaby** (directed-games, MIT code, CC0 base meshes; **experimental**) | Reference photos of a real person to a rigged, textured realistic human: CC0 base with fixed quad topology, 53-bone skeleton, 67 morph targets (52 ARKit + 15 visemes), 4-layer eyes, 4K PBR skin baked from the photos, strand hair; GLB/FBX/USD out; MCP server + director playbook with 3 human checkpoints | Local, Windows-first; Blender 5.3 + MPFB2 extension; NVIDIA CUDA (built on 24 GB), `--cpu-only` path | Realistic digital humans whose face must animate (lipsync, expressions) |
| **Physika** (voyager-so; engine MIT/Apache-2.0, Blender add-on GPL-3.0) | Rigid-body engine for agents: bakes Blender's own rigid bodies and constraints faster and without the pre-impact sag, plus fracture (precut or on impact), debris chips and dust (OpenVDB). Also a Blender-free Python API (`physika.Scene`) and a headless CLI with JSON reports | Local CPU, no GPU; Blender 4.5+; Windows, Linux, Apple Silicon | Destruction, collapses, dominoes, crowds of falling objects |
| **gsplat** (nerfstudio-project) + Blender 5.3 native splat import | Real places and objects captured from photos or phone video as 3D Gaussian splats, imported into Blender as point clouds and rendered in Workbench, EEVEE and Cycles | Training: NVIDIA CUDA (about 4.3 GB at 7k iterations on a standard scene, so marginal on 4 GB) or a phone scanning app / cloud; Blender 5.3 imports PLY, SPZ, USD, glTF splats | Real backdrops and props from capture, not generation |
| **model-viewer** (Google) | One HTML tag that shows a GLB with orbit, AR on phones and poster image | Any web page | Web/AR delivery of a finished asset |

Already covered, do not add again: Manifold is built into Blender 4.5+ as the Boolean solver (modifier and Mesh Boolean node, manifold input only); CadQuery uses the same OpenCASCADE kernel as build123d; OpenSCAD and FreeCAD overlap Sculta and build123d; TripoSR and InstantMesh are superseded by TRELLIS.2, Hunyuan 3.x and Tripo; Open3D overlaps PyMeshLab/trimesh; the original 3DGS code and nerfstudio are research trainers (gsplat is the practical one). LivePortrait animates 2D portraits: it belongs to the video skills, not here. Three.js and Lygia belong to the webgl-film skill.

Looked at on 2026-12-18, kept for later: **Humanoit** (github.com/azakhary/humanoit; code MIT, very new and changing daily). A browser editor (three.js) for realistic invented humans: body and face sliders, strand hair grooming, sewn-pattern clothing with cloth simulation, eye motion; exports GLB and OBJ for Blender. It has a local MCP (pair with a one-time code, `humanoit_inspect`, `humanoit_list_controls`, `humanoit_set_controls` with expected values, `humanoit_capture` triptych of the face) and a matching SKILL.md. Licence traps: only the code and three skin maps are MIT; the character models and rig come from the user's own Epic/MetaHuman pack under the Unreal Engine EULA (free for us below USD 1 M revenue per product, read it before a paid job); photo-to-hair (SAFE-Hair) is internal non-commercial research only, so never use it; skip the stocking and textile add-ons, whose sources are unclear. Needs the Companion app running locally and Chrome or Edge, so it is a laptop route, untested; the 4 GB card may struggle with hair and cloth. Invented faces only, never a real person's likeness. For stylised characters stay with our current routes.

**A film from code by an agent crew (method, checked 2026-12-22).** NVIDIA's Relay Station (github.com/NVlabs/nanolize, branch `code2video-relay-station`): a 15 s 4K Blender Cycles film, three shots, every object, surface, light, camera move and sound generated by Python written by agents working as a crew. The branch carries no licence file of its own (the main repo is Apache-2.0), so take the method, not its scene code. Rendering it takes about 12.5 H100 GPU-hours: never rerun it. The method, for any multi-part Blender scene we build in code:
- **One shared contract** (`docs/CONTRACT.md` there): units and axes, a survey of named constants in one base module, and each region of the set owned by exactly one builder (yard, fence, mast, building, glass, weather), each delivering one `region_<id>.py` with `build()` into one named collection. No one edits another's region.
- **Detail set by pixel size:** work out how many millimetres one pixel covers on each subject in each shot, and check a 1:1 crop of the smallest visible details there; give each region crop windows to check.
- **A record to check against:** keep render settings, per-frame brightness and checksums, so a rebuild can be verified frame by frame.
- Its `nano-skill/nano-code2video` skill (Apache-2.0, on the main branch) has short guides for Blender, three.js, GLSL, C++ and audio from code; worth reading before a large code-built film.

Not in the automated pipeline (GUI tools an agent cannot drive): RetopoFlow (manual hero retopo), ArmorPaint (hand texture painting), the Tripo Blender add-on (blender-mcp `generate_3d` and the SDK cover it). Building Tools (building generator add-on) targets Blender 4.0; test it on 5.x before relying on it, otherwise use geometry nodes + `blender-environment-kits` modular kits.

## Hardware reality (default machine)

The default workstation is a laptop with an **RTX 3050, 4 GB VRAM, 64 GB RAM**. That rules out running TRELLIS.2, Hunyuan3D 2.1 or UniRig locally. Never try to install them on this machine; route them to the cloud (Step 4, Step 6). Blender itself, Cycles/EEVEE previews, and every blender-skills script run fine locally. Keep Cycles previews at 64-128 samples with denoise; full renders can go long and overnight.
If `env_report` shows a GPU with 24 GB or more, local TRELLIS.2/Hunyuan becomes an option (see Setup).

## Step 0: Preflight (first call of a session)

1. Live? Call `get_addon_status`. If it fails, the addon is not connected: tell the user to open Blender, N sidebar, "MCP for Blender", Connect. Meanwhile you can work headless.
2. Run blender-core `env_report.py` (live: import + `run()`; headless: `run_in_blender.py`). Record Blender version, GPU, engines.
3. Check the skills: `blender-core` must be installed (`~/.claude/skills/blender-core`). If missing, say so and give the install line from Setup. Never re-invent its scripts.
4. Check keys only when a step needs them: `FAL_KEY` (generation), image-gen access (targets). Missing key = say which step it blocks, continue with the next rung of the ladder.

## Step 1: Recall (Graphify)

If a projects root exists (default `~/Blender/projects`, or what the user names) and has `graphify-out/`:
```
graphify query "<the asset or look being requested>"     # e.g. "wet cobblestone material", "rigged quadruped"
```
Reuse what it finds: materials, node setups, scale decisions, generator settings that worked, licences already cleared. If there is no graph yet, skip silently; Step 9 builds it.

## Step 2: Brief and mode

Pin down five things before touching Blender (ask only for what you cannot infer; one question max):
**What** (object/scene), **For what** (still render, turntable, animation, game engine X, web/AR, 3D print), **Look** (realistic, stylized, low-poly, toon), **Budget** (tris/texture size if real-time; resolution and samples if render), **Deadline/time box**.

Pick a mode. It decides which steps run:

| Mode | When | Steps |
|---|---|---|
| **Quick** | Blockout, simple object, "make a sphere above the cube" | 5, 8 |
| **Asset** | One prop or object to a quality bar or engine | 4, 5, 8, 9 |
| **Character** | Anything that must move | 4, 5, 6, 8, 9 |
| **Scene** | Environment, mood shot, product shot | 3, 4, 5, 7, 8, 9 |
| **Hero** | "Make it look amazing", key art, references to beat | 3 to 9 with full critic loop |

For multi-stage work, follow the matching playbook in `blender-workflow-recipes` (game prop, high-to-low bake, game character, Roblox, AI asset cleanup, procedural environment, web/AR, product turntable, mood/weather) and use this skill for the parts it lacks: generation, auto-rig, critic, memory.

## Step 3: Target image (dream-loop rule)

For Scene and Hero modes, lock a target picture before building. Order of preference:
1. The user's reference image or a frame they point to.
2. An image model: fal (`fal-ai/nano-banana`, `fal-ai/flux` family) with `FAL_KEY`, or the user's local ComfyUI.
3. No image tool: ask the user for a reference. Do not proceed on vibes for Hero mode.

Prompt it as **"a final rendered frame from Blender"** (or "in-engine screenshot" for game targets), at the final aspect ratio and camera angle. Never "concept art", "painting" or "illustration": the target is something to match pixel by pixel, not an artist's interpretation. If a scene already exists, render it and feed that as the base image so the target refines instead of diverging.
Save as `<project>/.forge/target.png`. The target is locked once building starts; changing it restarts the loop.

## Step 4: Source assets (ladder, top to bottom)

Go down the ladder per asset. Do not jump to modeling by hand to save time, and do not skip generation because it feels like overkill for important assets.

1. **Library asset** via blender-mcp `search_assets`/`import_asset`:
   - Poly Haven: HDRIs, PBR textures, models. CC0, no key. First stop for HDRIs and surfaces, always.
   - Poly Pizza: low-poly models (needs key). About 69% are CC-BY: filter `licence="CC0"` or keep the `polypizza_attribution` property and credit it.
   - Sketchfab: check licence per model.
2. **Image to 3D** (cloud). Make the input image first: one clean object, centred, plain or transparent background, 3/4 view, even light. When working from a target, crop or regenerate just that object from the target so it matches.
   | Need | Endpoint | Start with |
   |---|---|---|
   | Best overall, hero props, architecture | `fal-ai/trellis-2` (TRELLIS.2) | `{"resolution":"1024","texture_size":"2048","decimation_target":200000,"remesh":true}` |
   | Cheap small props, set dressing | `fal-ai/trellis` (v1) | `{"mesh_simplify":0.95,"texture_size":1024}` |
   | Characters, strong PBR | `fal-ai/hunyuan-3d/v3.1/pro/image-to-3d` (or `/rapid/` for speed) | image only, then check schema |
   | Characters in A/T-pose ready to rig | Meshy or Tripo through blender-mcp `generate_3d` | ask for "A-pose" in the prompt |
   | Whole explorable environment | blender-mcp `generate_gaussian_world` (World Labs, Blender 5.3+) | text or panorama |
   | Generate + rig + low-poly in one provider | Tripo SDK: `image_to_model` / `multiview_to_model`, then `smart_lowpoly(face_limit=..., smart_uv=True)` | async client, `wait_for_task`, `download_task_models` |
   | Sculpt that must match the image and prove it (figurine, bust, creature, toy, statue; 3D print) | **image-to-sculpt** skill: `i2s.py new CASE --input IMG --subject "..."` then `i2s.py run CASE` | read its SKILL.md first; it posts a check sheet per stage |
   | Realistic human from photos, face rigged for animation | **charbaby** (experimental, see below) | `charbaby init` / `build --pipe deterministic` / `deliver` |
   | A real place or object as backdrop, captured not generated | **Gaussian splat**: capture, train with gsplat (or a phone scanning app that exports PLY/SPZ), import in Blender 5.3 | see splat lane below |
   - **Splat lane.** Capture: 150-300 sharp photos or a slow phone video orbiting the subject, fixed exposure, no moving people, overlap between frames. Train: gsplat on a CUDA GPU (cameras from COLMAP first), or a scanning app or cloud service that hands back PLY/SPZ; on the 4 GB laptop keep scenes small or use the app/cloud. Clean floaters before import (SuperSplat in the browser, by hand). Import: Blender 5.3 File > Import PLY/SPZ creates a Gaussian-splat point cloud; the Import PLY and Import SPZ Geometry Nodes do the same procedurally. Use it as background or set: put meshes in front of it, light the meshes to match it, render in EEVEE or Cycles.
   - Splats are not meshes: no UVs, no Booleans, no physics, no rigging, and Blender 5.3 cannot export them (an add-on is needed for that). Lighting is baked into the capture, so the splat keeps the light it was shot in. If you need a mesh of the object, use image-to-3D or photogrammetry instead; blender-mcp's `generate_gaussian_world` is the generated, not captured, alternative.
   - **charbaby lane** (photos of a real person to a digital human). Use it only when the face must animate realistically (lipsync, ARKit expressions) and the person in the photos agreed to be built; for stylized characters, creatures or figurines use the generators above or image-to-sculpt. Its state as of December 2026: author marks it work in progress, no part has passed human visual review, hair is the weakest stage, a fresh end-to-end build is its next roadmap item. Treat every output as a draft and judge it yourself.
     - References: one folder, files named by view (`front.png`, `three_quarter_left.png`, `profile_left.png`, `back.png`; optional `left-eye.png`, `smile.png`, `blink.png`). Even light, neutral expression, hair off the face if possible. Missing views show up in `missing_recommended_views`; get them before building.
     - Run: `charbaby doctor` (Blender path, MPFB2, CUDA, ComfyUI busy) then `charbaby init out/<name> <refs> --name <name>`, `charbaby build out/<name> --from ingest --to eval --pipe deterministic` (always deterministic: same inputs, same geometry), `charbaby deliver out/<name>`. Look at `05_eval/compare_sheet.png` and `metrics.json` before anything else.
     - Over MCP (`charbaby-mcp`), follow its `skills/charbaby-director/SKILL.md`: face, then skin and eyes, then hair, each ending with the user approving the compare sheet. Refine with its bounded parameters (`charbaby_refine` face/skin/hair); never hand-edit the fitted mesh between stages, a rebuild overwrites it.
     - On the 4 GB laptop: `charbaby build ... --cpu-only` (or `CHARBABY_FIT_DEVICE=cpu`). Expect slow builds; run face first (`--to fit_face`), approve, then continue. Close ComfyUI before a build.
     - Output enters Blender like any asset (`normalize_import.py`, no `height` unless it is off). It already has a skeleton and morphs: skip Step 6 auto-rigging, check with `rig_check.py` and `stress_poses.py`, and test the ARKit shapes before animating.
     - Licences: code MIT and base meshes CC0, but its `LICENSES.md` flags Marigold weights and MPFB2 target provenance as "confirm upstream" and lists several TEST ONLY models (Hunyuan3D, SAM 3D Body, Direct3D-V3, BLIP-3D non-commercial). Before a commercial delivery, read that file and confirm the build used none of the TEST ONLY components.
   - image-to-sculpt vs TRELLIS/Hunyuan/Tripo: those give a textured mesh fast and nobody can say how well it matches; image-to-sculpt gives an **untextured**, watertight sculpt with per-view metrics (silhouette IoU, outline distance, normal angle, held-out view) and a build timelapse. It runs on CPU, so it suits the 4 GB machine. Use it when shape fidelity matters more than texture, when the output goes to the printer (STL comes out closed), or to **audit** any other generator's mesh against the reference image (its `check` stage). Out of its scope: scenes and rooms, hair-thin parts, glass/mirror materials, hard-surface CAD parts (use build123d), PBR texturing, rigging.
   - After it: the GLB is a dense sculpt. Run it through the cleanup chain below (`mesh_fix.py`/AutoRemesher, re-UV), then texture: project the reference image from its camera (the `.blend` it writes already has the photo camera) or generate textures. For rigging, hand the cleaned mesh to Step 6.
   - Its budget guard and request-id logging stay on; do not bypass them from this skill. It needs `blender` on PATH or `$BLENDER` for the replay, plus `ffmpeg` for the films; `i2s.py doctor` checks all of it.
   - Tripo SDK must be `tripo3d>=1.0.0` (apiv3). The v2 API shut down on 2026-10-31; 0.x releases fail. `refine_model`/`stylize_model` no longer exist. Multiview input (front/side/back images) beats single image for characters.
   - `fal-ai/hunyuan3d-v21` is deprecated on fal. Hunyuan 2.1 open weights still work on a rented GPU or the official Hugging Face Space.
   - Free path (no fal credits): the official Hugging Face Spaces for TRELLIS.2 and Hunyuan3D-2.1 through `gradio_client`. ZeroGPU quotas apply. Always call `Client(space).view_api()` first: do not guess endpoint names or argument order.
   - Schemas change. Before a first call to any endpoint in a session, read `https://fal.ai/models/<endpoint>/llms.txt`. Inputs differ per model; never copy one model's parameters to another.
   - Jobs are async: submit all assets in parallel, poll, keep job IDs in `<project>/.forge/jobs.json`. "Completed" is not "good": every GLB gets imported and looked at.
   - Licences: TRELLIS.2 is MIT. Hunyuan3D 2.1's licence excludes the EU, UK and South Korea (fine from Argentina; flag it if the client or deliverable is EU/UK/KR). Record generator + prompt on the object (`generator`, `generator_prompt` custom properties) so the manifest captures it.
3. **Procedural or modeled in Blender** with blender-skills: hard-surface (`blender-hardsurface-modeling`), geometry nodes (`blender-geometry-nodes`), terrain/scatter (`blender-environment-kits`), sculpt. Right call for architecture blockouts, modular kits, anything that must be exact (dimensions, mechanical fit, 3D print tolerances) and anything stylized-simple.
   - **Sculta first** for parametric props and parts: flanges, enclosures, bolts, mugs, brackets, panels, simple assemblies. Default unit is metres, Z-up (same as Blender); for print or CAD parts write `units("mm")` on the first line and model in mm: STEP and 3MF carry the unit, GLB is scaled to metres automatically, so no conversion either way. Loop: write Sculta-Pipe, `sculta eval --strict --critique` (reject anything not `WT=ok NM=0`), read the spatial diff (`bbox`, `vol`, genus `g` = number of through-holes), `sculta lint` for assemblies (reports parts that interpenetrate), look at `--render preview.png` (works without Blender), then export GLB and `normalize_import.py` it (no `height`). Over MCP, `tx checkpoint` before risky cuts and `undo` on failure. Run `sculta spec` once per session for the current language. Rules from its docs: cutters taller than the part, joined solids overlap ~0.02 m (0.5 mm in mm models), bevel before shell, batch holes with `cut(..., at=[...])`.
   - Strict mode refuses a boolean that only works by nudging the cutter (`SCULTA_BOOLEAN_APPROXIMATE`, exit code 3, no file written). Fix the cutter clearance instead of switching to `--no-strict`.
   - Sculta's STEP is now analytic (verified: an enclosure in mm opened in OpenCASCADE as one valid solid of planes and true cylinders, exact bounding box), so it can go to a machinist or another CAD program. Imported or deformed meshes still fall back to faceted STEP. Limits that remain: bevels work on semantic rims (`vertical`, `top_rim`...), not on any edge you pick; `lint` is not exhaustive (it caught an interpenetrating post but not a 0.3 mm floating gap); the benchmark table is self-reported. Its sister engines (Hullyeah, BoneDry, Jolteon, goal planner) are unverified: do not route work to them until tested.
   - **Bob** (github.com/bndrwe/bob, MIT, checked 2026-12-21; very new, changing daily): a 1.15 MB headless modeler and CPU path tracer whose script language is mostly Sculta's (659 of 719 Sculta test scripts give the same result), with per-part checks (watertight, pieces, holes, volume, box, parts that almost touch), HDRI and physical skies, glass, metals, subsurface, depth of field, and GLB/STL/OBJ export plus a Blender add-on for materials, camera and lights. Its benchmarks claim about 2x Sculta's build speed. Use it when a code-modelled prop also needs a quick photoreal still or turntable without opening Blender, or when Sculta's licence (GPL) matters for code we keep; keep Sculta for nurbs, remesh, decimate and GLB/STEP import, which Bob lacks. One material per part. Linux binary; on Windows its PowerShell installer runs it in WSL, and an experimental CUDA/OptiX renderer exists for NVIDIA. Install: `tools/install.sh` (Linux, cloud) or `tools/install.ps1`; it also installs its own `bob` skill and MCP server (`spec`, `eval`, `render`, `inspect`). Not yet run here: the cloud test of its prebuilt binary was blocked by a safety check; run it on the laptop first or when Raul asks.
   - **text-to-cad** (github.com/earthtojake/text-to-cad, MIT, Thompson Labs, checked 2026-12-21; very active): an agent plugin built on build123d and OpenCASCADE, with a local viewer, manufacturing checks (machining, sheet metal, moulding, 3D printing), stress checks with CalculiX, dimensioned PDF drawings, print-ready 3MF, and a Blender render skill for stills and turntables. The best fit when a code-modelled part must also be printed on Raul's 3D printer or drawn to size. Its installer pipes a remote script (`irm https://www.texttocad.dev/install.ps1 | iex`): read it first or install by hand from docs/install.md. Skip its ordering services (SendCutSend, PCB fabs) unless Raul asks. Not yet tried.
   - Also checked 2026-12-21 from a 17-repo 3D list (the rest is already routed here): PartCrafter (MIT code, makes a mesh in separate parts from one image; its background remover RMBG-1.4 is non-commercial, so feed it our own cut-out, and read its weights card before use; heavy GPU, Colab only), SHARP (Apple, one image to a Gaussian scene in under a second, but the model is research-only: not usable), MaterialX (Apache-2.0, a portable material standard; only relevant if a pipeline outside Blender needs our materials).
   - **build123d** when Sculta falls short: real STEP for CAD/CNC, fillets on arbitrary edges, constraint-heavy parts (watch gears, precise assemblies). Parametric, exact parts (crates, brackets, enclosures, anything for the 3D printer): Python CAD with real booleans and fillets, exports STEP (for CAD) and STL/glTF. Model in **millimetres** (its convention): `export_gltf` converts mm to metres by default, so a part modeled in metres arrives 1000x too small. Import the GLB with `normalize_import.py` (no `height`, scale is already right), then bevel/material in Blender.

**Cleanup chain for every generated, scanned or downloaded mesh** (generated meshes are never shipped unreviewed):
1. Keep the original GLB untouched as `<name>_src.glb`: it is the bake source for textures.
2. Geometry outside Blender: `python mesh_fix.py <name>_src.glb <name>_clean.glb --faces <budget> [--unwrap]` (PyMeshLab: debris, duplicates, degenerate faces, non-manifold, decimate; xatlas: UVs). For characters and organic shapes that need clean quads instead of triangles, use AutoRemesher CLI instead of `--faces`: `autoremesher --input in.obj --output out.obj --target-quads 8000 --sharp-edge 90 --adaptivity 1.0` (Windows release zip ships the exe), then `mesh_fix.py --unwrap` on its output. Tripo's `smart_lowpoly` is the cloud alternative when the asset came from Tripo.
3. `normalize_import.py` both the clean mesh and the source (scale to real size, fix up-axis, ground at z=0, origin at the base, transforms applied).
4. In Blender: `scene_audit.py --fix purge scale`, `qa_check.py`, then bake the source's look onto the clean mesh: `bake_maps.py --low <name> --high <name>_src --maps basecolor normal ao` (basecolor via emission override). Remeshing, decimating or re-unwrapping always destroys the original texture; skipping the bake gives a grey model.
5. If `mesh_fix` reports `non_manifold_edges > 0` or `watertight: false` and the asset is for 3D printing or physics, fix before continuing.

Textures: Poly Haven first, then image-generated textures/normal maps over flat colours or plain procedural noise. Build materials with `blender-pbr-materials` (`build_pbr_material.py`), wear and grime with `blender-texturing`.

## Step 5: Build in Blender

Live session (blender-mcp): small steps, print only what you need, re-import modules every call (fresh namespace each call). Headless: `run_in_blender.py --blend in.blend script.py -- args --save out.blend`.

Route each subtask to its blender-skill (full table in `blender-core`). The ones used most here:
`blender-scene-setup` (units, collections, naming) · `blender-hardsurface-modeling` · `blender-retopology-uv` · `blender-pbr-materials` · `blender-texture-baking` · `blender-lighting-lookdev` (HDRI, studio, turntable) · `blender-time-of-day` / `blender-weather-fx` (mood) · `blender-stylized-npr` (toon) · `blender-rendering` · `blender-export-pipelines` · `blender-asset-qa` (always).

Rules that matter most (from blender-core; it has the full list):
- 1 unit = 1 m. Apply rotation/scale before bevels, physics, rigging, baking, export.
- Data API (`bpy.data`, `bmesh`, numpy `foreach_get/set`) over `bpy.ops`. If an operator is unavoidable, use `temp_override` and check `{'FINISHED'}`.
- Find nodes by `type`, never by name (names are localized). Never trust default names like `Cube.001`; rename explicitly.
- Blender 5.x broke old tutorials: `scene.node_tree` is `scene.compositing_node_group`, `BLENDER_EEVEE_NEXT` is `BLENDER_EEVEE`, fcurves live in channelbags, bone layers are bone collections. On AttributeError, read `blender-core/references/api-changes-5x.md` before guessing.
- The open file is the user's work: never `read_factory_settings`, never delete what you did not create, `save_as_mainfile(copy=True)` backup before destructive batches.
- Save to `<project>/<name>.blend` after every stage.

**Physics and destruction shots: Physika** (rigid bodies only: falling, colliding, breaking, dust; no cloth, fluids, soft bodies or hair, those stay with Blender's own solvers and blender-skills).
- Build the scene with normal Blender rigid bodies, worlds, constraints and cache range; Physika bakes those. Leave meshes that must break **without** a rigid body so Physika uses the material density (an existing body's mass, even the default 1 kg, gets divided among the pieces).
- Script, run headless with `blender -b scene.blend --python-exit-code 1 -P script.py`:
  ```python
  import bpy, physika as v
  wall = bpy.data.objects["Wall"]
  v.fracture(wall, material="concrete", count=200, seed=1)   # bonded pieces, breaks under load
  # or local damage: v.fracture(wall, mode="impact", material="concrete", min_size=0.05)
  v.debris(wall); v.smoke(wall)
  bpy.ops.wm.save_mainfile(); report = v.bake(); bpy.ops.wm.save_mainfile()
  v.preview([1, 48, 96], "stills")
  ```
  `v.help("fracture")` / `"debris"` / `"smoke"` for presets. Close-ups: `count=64, detail=4, relief=1.2` (precut only).
- Loop: look at the stills, change the scene, `v.clear()` (keeps the declarations), rebake. Read `report` numbers (`broken`, `chips`, `moving`, `fast`, `outside`) as well as the pictures: `outside`/`fast` lists usually mean a body escaped or exploded. On failure, read `v.Error.report` and do what its `fix` says.
- Pipelines: `uvx physika bake scene.blend -o result.blend --json` (refuses to overwrite without `--overwrite`). Blender-free previs or USD/Alembic for other apps: `physika.Scene` (`box`, `sphere`, `mesh`, `joint`, `fracture`, `bake`, `export`), with `pip install "physika[usd]"` for USD.
- Debris writes an external PC2 cache and smoke an external OpenVDB sequence: keep both folders beside the .blend and ship them with it, or the render loses them.
- The critic loop (Step 7) applies: render stills at the key frames (before impact, impact, settle) and compare against the target.

## Step 6: Rig (Character mode)

Pick by body type:
- **Already rigged by charbaby**: do not re-rig. Its 53-bone skeleton and 67 morphs are the deliverable; only verify and fix weights.
- **Humanoid, needs to animate well**: `blender-character-rigging` Rigify flow (`rigify_build.py --add basic_human --fit Body`, place joints, generate, `bind_mesh.py`, `stress_poses.py`). Retarget mocap with `blender-animation` `retarget.py`. Mixamo is an acceptable shortcut for humanoids if the user prefers it.
- **Fastest cloud path, any body type: Tripo SDK.** `rig(task_id, model=..., rig_type=..., spec=...)` then `retarget(rig_task_id, animations=["preset:walk", "preset:run"])` (max 5 per task). Version matters: `v3.0-20260909` rigs everything and has humanoid + serpentine/aquatic presets but no quadruped presets; `v2.5-20260210` has quadruped/hexapod/octopod presets but no humanoid ones; `v1.0` is biped only. `spec`: `tripo`, `mixamo`, `actorcore` work on all versions; `unity`, `unreal`, `vrm` need v2.5 or v3.0. External meshes enter with `import_model("file.glb")` first. Check `check_riggable` before paying for a rig.
- **Anything else, or when you want it free and editable** (quadrupeds, creatures, tails, wings, stylized mascots, mechanical props): **UniRig**, on a cloud GPU (Colab, RunPod, Lightning; needs 8 GB+ VRAM and Python 3.11):
  ```
  git clone https://github.com/VAST-AI-Research/UniRig && cd UniRig
  conda create -n UniRig python=3.11 -y && conda activate UniRig
  pip install torch torchvision && pip install -r requirements.txt
  pip install spconv-cu1XX            # match the CUDA version
  pip install torch_scatter torch_cluster -f https://data.pyg.org/whl/torch-<ver>+<cuda>.html
  pip install numpy==1.26.4
  bash launch/inference/generate_skeleton.sh --input in.glb --output out/skel.fbx [--seed 42]
  # inspect skeleton, fix missing tail/wing bones in Blender, re-export as skel.fbx
  bash launch/inference/generate_skin.sh   --input out/skel.fbx --output out/skin.fbx
  bash launch/inference/merge.sh --source out/skin.fbx --target in.glb --output out/rigged.glb
  ```
  Merging the skeleton file gives no weights: always merge the **skin** output. Skinning quality depends on the skeleton, so fix the skeleton before skinning. Try 2-3 seeds when the skeleton is wrong.
  Local fallback for this 4 GB machine: the ONNX export of the UniRig skeleton stage (`fernandotonon/QtMeshEditor-unirig-onnx` on Hugging Face) runs on CPU, skeleton only; then weight with `bind_mesh.py` (automatic weights) and fix by hand.
- After any rig: import into Blender, `rig_check.py`, `stress_poses.py`, `look(mode="frames")`. Gate: no collapse at elbows/knees/shoulders/neck; fix weights before animating. Game export: `rigify_build.py --game-skeleton` then `export_asset.py --preset unity_skeletal|unreal_skeletal`.

## Step 7: Critic loop (dream-loop, adapted to Blender)

Runs in Scene and Hero modes, after a first full build.

1. Render the current state from the target's camera at the target's aspect ratio (`render_batch.py --preset preview`, or `look(mode="camera", shading="rendered")` for quick rounds) to `<project>/.forge/round_N.png`.
2. `python critic_sheet.py target.png round_N.png sheet_N.png --label "round N"`.
3. Spawn a **fresh critic subagent** (no shared context; it must not see your reasoning or code). Give it only: the sheet, the brief, this prompt:
   > You are an art director. Left is the TARGET, right is the CURRENT Blender render. Score 0-10 each: composition/camera, silhouette and proportions, materials, lighting and value structure, colour, detail density. Then list at most 3 changes, ordered by visual impact, each concrete enough to execute ("key light is 40° too high; shadows under the eaves are missing", not "improve lighting"). End with VERDICT: PASS or ITERATE. PASS only if a viewer would accept the right image as the left one.
4. Apply the fixes yourself (or hand them to a worker subagent with the target, the sheet and the brief; tell it it is the worker and must not run this loop). Fix bugs you notice even if the critic missed them: wrong orientation of generated assets is the usual one.
5. Repeat. Stop on PASS, after **3 rounds** (then show the user the sheets and offer more rounds), or when two consecutive rounds do not raise the total score. Do not lower fidelity to finish faster.
6. Optional: once PASS, regenerate a better target from the current render (Step 3, refine mode) and run another set of rounds, only if the user wants to push further.

## Step 8: QA and deliver

Required before saying "done" (blender-core verify rule):
1. Numbers: tris, objects, materials, `ob.dimensions`, output files written with non-zero size.
2. `qa_check.py --profile game|render|roblox` passes (z-fighting, floating parts, non-manifold, flipped normals, scale).
3. Look at it: `look(mode="angles")` with material and wireframe shading; headless `review_shots.py` contact sheet.
4. Exports: `export_asset.py --preset <target>`, then re-import or GLB summary to confirm dimensions, skins and clips.
4b. Final GLB pass for web/game (outside Blender, run from a neutral folder):
   - `npx @gltf-transform/cli optimize in.glb out.glb --compress meshopt --texture-compress webp` (add `ktx2` for GPU textures; needs `toktx` installed). `npx @gltf-transform/cli inspect out.glb` prints the size, draw calls and texture memory report.
   - LOD chain: `npx gltfpack -i in.glb -o lod1.glb -si 0.5 -cc` (`-si` = keep ratio; repeat 0.25, 0.1). Or keep `make_lods.py` in Blender when the engine wants LODs in one FBX.
   - Gate: re-open the optimized file (Blender import or `inspect`) and check it still looks right; meshopt and simplify can break skinned meshes, so test skins and morph targets after optimizing.
4c. Web/AR showcase: one HTML page with `<script type="module" src="https://ajax.googleapis.com/ajax/libs/model-viewer/4.0.0/model-viewer.min.js"></script>` and `<model-viewer src="out.glb" camera-controls auto-rotate ar shadow-intensity="1" poster="poster.webp"></model-viewer>`. Use the optimized GLB from 4b; add `ios-src` with a USDZ for iPhone AR. Check the current version on its site before pinning. Publish it as an artifact when the user wants to share it.
5. Deliver: the `.blend`, the export, the final render or turntable, and the critic sheets for Hero work. Credit CC-BY assets.

## Step 9: Remember (Graphify)

1. Write the manifest: `scene_manifest.py` with `out=<project>/PROJECT.md`, the brief, tags, and notes with lessons ("Trellis output came in lying on its side, up=Y fixed it", "Hunyuan PBR roughness too low, multiplied by 1.6"). The manifest is what Graphify reads; `.blend` files are opaque to it.
2. Keep useful scripts you wrote in `<project>/scripts/`. Graphify parses code locally for free.
3. Update the graph: `graphify update <projects-root>` (or `graphify <projects-root>` the first time). Docs and images need a model pass; code is offline.

## Project layout

```
~/Blender/projects/<project>/
  <project>.blend        PROJECT.md (manifest)      scripts/
  textures/              exports/                   renders/
  .forge/  target.png  round_N.png  sheet_N.png  jobs.json  inputs/ (image-to-3D source images)
```

## Setup (once, on the user's machine)

- Blender 5.3 (5.2 LTS minimum).
- blender-mcp: `uvx blender-mcp` as an MCP server in Claude Desktop/Code; install `addon.py` in Blender (Preferences, Add-ons, Install from disk), N sidebar, "MCP for Blender", tick Poly Haven, Connect. Windows: the repo ships `install.ps1`.
- blender-skills: in Claude Code `/plugin marketplace add EL4CTEO/blender-skills` then `/plugin install blender-agent-skills@blender-agent-skills`; or clone and run `install\install.ps1` (Windows) / `install/install.sh`. Windows + Git Bash: prefix headless runs with `MSYS_NO_PATHCONV=1`.
- Generation: a fal.ai key in `FAL_KEY`, or a Hugging Face token for Spaces via `pip install gradio_client`. blender-mcp's own generators (Tripo, Meshy, Hunyuan on Tencent Cloud) take keys in its addon preferences.
- Graphify: `uv tool install graphifyy` then `graphify install`.
- Sculta: nothing to install for the CLI (`npx -y sculta-3d eval --strict --out part.glb --render part.png part.sculta`); MCP: `{"command":"npx","args":["-y","-p","sculta-3d","sculta-mcp"]}`. The `forma-3d` npm package is deprecated (renamed); replace any old Forma MCP entry. npm can lag the GitHub release; if a feature from the repo is missing, run `node bin/sculta.mjs` from a clone.
- Physika: `uvx physika install-blender` (installs the extension into the Blender 4.5+ profile), then `uvx physika doctor --json` and fix what it reports. Agent manual: `npx skills add voyager-so/physika`. Standalone: `pip install "physika[usd]"` (without `[usd]`, `export` fails with `No module named 'pxr'`).
- charbaby (Windows, PowerShell): `git clone https://github.com/directed-games/charbaby`, `python -m venv .venv`, activate, `python -m pip install -e ".[dev,gpu]"`; install the MPFB2 extension (`blender_org.mpfb`) in Blender 5.3; set `CHARBABY_BLENDER` if Blender is not found. Its `[dev]` extra alone is not enough even for the non-GPU tests: they also import PyTorch. Optional: the Vitruvian CC0 base needs its assets fetched into `.cache/vitruvian_cc0/`.
- image-to-sculpt: in Claude Code `claude plugin marketplace add gokayfem/image-to-sculpt` then `claude plugin install image-to-sculpt@image-to-sculpt`; `pip install numpy scipy scikit-image Pillow fal-client matplotlib`; `ffmpeg` on PATH.
- Mesh tools: `pip install pymeshlab xatlas trimesh build123d "tripo3d>=1.0.0,<2.0.0"`. AutoRemesher: Windows zip from its GitHub releases. glTF tools run through `npx` (Node 18+). Material Maker (optional): CLI export is `material_maker --export -t <target> -o <dir> --size <px> file.ptex`; check `--help` on the installed version first.
- Local TRELLIS.2/Hunyuan only on a 24 GB+ NVIDIA GPU on Linux (TRELLIS.2 `setup.sh --new-env --basic --flash-attn --nvdiffrast --nvdiffrec --cumesh --o-voxel --flexgemm`; Hunyuan `gradio_app.py --low_vram_mode`).

## Gotchas

- Generated GLBs arrive with random scale and often Y-up or lying down. Always `normalize_import.py`, then look.
- TRELLIS.2 exports alpha in the texture but the material is OPAQUE: connect alpha by hand for glass, leaves, hair cards.
- Image-to-3D quality is decided by the input image. A cluttered or cropped input wastes the call; regenerate the input instead of re-running the model.
- UniRig weights depend on the skeleton; a missing tail bone ruins the whole skin pass.
- Poly Pizza CC-BY needs visible credit. The importer stores it; the manifest lists it; the deliverable must show it.
- The critic sees pictures, not code. If it keeps asking for the same thing, the fix is not landing: check the render settings and camera before changing materials again.
- Blender 4.5+ Boolean solver "Manifold" is the fastest and cleanest, but refuses non-manifold input. Generated meshes usually need `mesh_fix.py` first; otherwise fall back to Exact.
- Physika takes: frames are indexed from 0, so a 600-frame bake reads `take.poses(599)` for the last frame (`poses(600)` raises "Unpublished tick"). Bodies that roll off the floor keep falling for the whole bake; give the ground enough margin or a kill plane.
- charbaby builds a real person's likeness. Only from photos of someone who agreed to it (the user, or someone who gave permission); never from a public figure's or a stranger's photos.
- image-to-sculpt's generated side views are invented. The held-out view measures consistency, not truth: say so when presenting its numbers, and treat the back of a front-only subject as a guess.
- Tools that look like a pipeline step but need a human (RetopoFlow, ArmorPaint) are not automation. Offer them for hero work the user wants to do by hand; never plan an unattended step around them.
- Sculta's GLB (as Forma's did) splits vertices at UV/normal seams, so trimesh and similar checkers call it "not watertight" until vertices are merged. Trust its own `WT/NM` report, or check the STL export, or merge vertices before checking.
- build123d exports are in mm by default; Blender works in metres. Model in mm, export with the default unit.
- `mesh_fix --unwrap` splits vertices at UV seams; the JSON reports watertightness before the split, which is the number that matters.
- Do not narrate the pipeline to the user. Report the mode chosen, what was generated vs sourced vs built, the numbers, and the files.

## Appendix: bundled scripts

If `scripts/` does not exist next to this file, write these four files there on first use. The Blender scripts are tested on Blender 5.3; `mesh_fix.py` and `critic_sheet.py` run in plain Python.

### scripts/normalize_import.py
```python
"""Import a generated/downloaded model and make it scene-ready.

Fixes what AI image-to-3D outputs (TRELLIS.2, Hunyuan3D, Tripo, Meshy) usually get wrong:
arbitrary scale, wrong up/forward axis, origin off the base, floating above or sunk below z=0.

Run live (blender-mcp execute_blender_code):
    import sys; sys.path.insert(0, r"<forge>/scripts"); import normalize_import as n
    print(n.run(path=r"C:/assets/chair.glb", name="SM_Chair", height=0.9))
Run headless:
    blender -b --factory-startup -P normalize_import.py -- --path chair.glb --name SM_Chair --height 0.9 --save out.blend
"""
import bpy, json, math, os, sys
from mathutils import Vector, Matrix

IMPORTERS = {
    ".glb": lambda p: bpy.ops.import_scene.gltf(filepath=p),
    ".gltf": lambda p: bpy.ops.import_scene.gltf(filepath=p),
    ".fbx": lambda p: bpy.ops.import_scene.fbx(filepath=p),
    ".obj": lambda p: bpy.ops.wm.obj_import(filepath=p),
    ".ply": lambda p: bpy.ops.wm.ply_import(filepath=p),
    ".stl": lambda p: bpy.ops.wm.stl_import(filepath=p),
}

def _world_bbox(objs):
    dg = bpy.context.evaluated_depsgraph_get()
    lo = Vector((math.inf,) * 3); hi = Vector((-math.inf,) * 3)
    for ob in objs:
        if ob.type != "MESH":
            continue
        ev = ob.evaluated_get(dg)
        for c in ev.bound_box:
            w = ob.matrix_world @ Vector(c)
            lo = Vector(map(min, lo, w)); hi = Vector(map(max, hi, w))
    return lo, hi

def run(path, name=None, height=None, longest=None, up="Z", rotate_z=0.0,
        collection="Imported", apply=True):
    """height: target Z size in metres. longest: target longest side (use one or neither).
    up: which source axis is really 'up' (Z, Y, -Y, X, -X). rotate_z: degrees to spin after."""
    path = bpy.path.abspath(path)
    ext = os.path.splitext(path)[1].lower()
    if ext not in IMPORTERS:
        return {"ok": False, "error": f"unsupported {ext}", "supported": sorted(IMPORTERS)}
    before = set(bpy.data.objects)
    res = IMPORTERS[ext](path)
    if "FINISHED" not in res:
        return {"ok": False, "error": f"import returned {res}"}
    new = [o for o in bpy.data.objects if o not in before]
    if not new:
        return {"ok": False, "error": "nothing imported"}

    coll = bpy.data.collections.get(collection) or bpy.data.collections.new(collection)
    if coll.name not in bpy.context.scene.collection.children:
        bpy.context.scene.collection.children.link(coll)
    for ob in new:
        for c in list(ob.users_collection):
            c.objects.unlink(ob)
        coll.objects.link(ob)

    roots = [o for o in new if o.parent is None]
    base = name or os.path.splitext(os.path.basename(path))[0]
    pivot = bpy.data.objects.new(base, None)
    pivot.empty_display_type = "CUBE"; pivot.empty_display_size = 0.25
    coll.objects.link(pivot)
    for r in roots:
        r.parent = pivot
    bpy.context.view_layer.update()

    fix = {"Z": Matrix.Identity(4),
           "Y": Matrix.Rotation(math.radians(90), 4, "X"),
           "-Y": Matrix.Rotation(math.radians(-90), 4, "X"),
           "X": Matrix.Rotation(math.radians(-90), 4, "Y"),
           "-X": Matrix.Rotation(math.radians(90), 4, "Y")}[up]
    pivot.matrix_world = Matrix.Rotation(math.radians(rotate_z), 4, "Z") @ fix @ pivot.matrix_world
    bpy.context.view_layer.update()

    meshes = [o for o in new if o.type == "MESH"]
    lo, hi = _world_bbox(meshes)
    size = hi - lo
    s = 1.0
    if height:
        s = height / max(size.z, 1e-9)
    elif longest:
        s = longest / max(max(size), 1e-9)
    pivot.scale = Vector(pivot.scale) * s
    bpy.context.view_layer.update()
    lo, hi = _world_bbox(meshes)
    centre = (lo + hi) / 2
    pivot.location -= Vector((centre.x, centre.y, lo.z))
    bpy.context.view_layer.update()

    if apply:
        # bake the pivot transform into the meshes, keep the empty as a clean root
        for ob in meshes:
            mw = ob.matrix_world.copy()
            ob.parent = None
            ob.matrix_world = mw
        for ob in meshes:
            if ob.data.users > 1:
                ob.data = ob.data.copy()
            ob.data.transform(ob.matrix_world)
            ob.matrix_world = Matrix.Identity(4)
        for ob in meshes:
            ob.parent = pivot
        pivot.matrix_world = Matrix.Identity(4)
        for o in new:
            if o.type == "EMPTY" and o is not pivot and not o.children:
                bpy.data.objects.remove(o)
        pivot.name = f"{base}_ROOT"
        for i, ob in enumerate(meshes):
            ob.name = base if len(meshes) == 1 else f"{base}_{i:02d}"

    pivot["source_file"] = os.path.basename(path)
    bpy.context.view_layer.update()
    lo, hi = _world_bbox(meshes)
    tris = sum(sum(len(p.vertices) - 2 for p in m.data.polygons) for m in meshes)
    return {"ok": True, "root": pivot.name, "meshes": [m.name for m in meshes],
            "dimensions_m": [round(v, 4) for v in (hi - lo)],
            "min_z": round(lo.z, 5), "scale_applied": round(s, 5), "tris": tris,
            "materials": sorted({s.material.name for m in meshes for s in m.material_slots if s.material})}

if __name__ == "__main__":
    import argparse
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    ap = argparse.ArgumentParser()
    ap.add_argument("--path", required=True); ap.add_argument("--name")
    ap.add_argument("--height", type=float); ap.add_argument("--longest", type=float)
    ap.add_argument("--up", default="Z"); ap.add_argument("--rotate-z", type=float, default=0.0)
    ap.add_argument("--save")
    a = ap.parse_args(argv)
    out = run(a.path, a.name, a.height, a.longest, a.up, a.rotate_z)
    if a.save and out.get("ok"):
        bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(a.save))
    print("@@JSON@@" + json.dumps(out))
```

### scripts/scene_manifest.py
```python
"""Write a Markdown manifest of the current scene next to the .blend (or to --out).

Graphify can't read .blend files. This manifest is what makes a project searchable later:
objects, tris, materials, textures, asset sources + licences/attribution, camera, render setup,
plus the brief and decisions you pass in.

Live:  import scene_manifest as m; print(m.run(out=r"C:/proj/castle/PROJECT.md", brief="...", notes=["..."]))
"""
import bpy, json, os, sys, datetime

LICENCE_KEYS = ("polyhaven_licence", "polypizza_licence", "polypizza_attribution",
                "source_file", "generator", "generator_prompt", "licence", "attribution")

def _tris(ob):
    return sum(len(p.vertices) - 2 for p in ob.data.polygons) if ob.type == "MESH" else 0

def run(out=None, brief="", notes=None, tags=None):
    sc = bpy.context.scene
    blend = bpy.data.filepath
    if not out:
        out = os.path.join(os.path.dirname(blend) if blend else os.getcwd(), "PROJECT.md")
    meshes = [o for o in sc.objects if o.type == "MESH"]
    total = sum(_tris(o) for o in meshes)
    L = [f"# {os.path.splitext(os.path.basename(blend))[0] if blend else 'Untitled scene'}", "",
         f"- Updated: {datetime.date.today().isoformat()}",
         f"- Blender: {bpy.app.version_string}",
         f"- File: `{blend or 'unsaved'}`",
         f"- Engine: {sc.render.engine}, {sc.render.resolution_x}x{sc.render.resolution_y}, "
         f"frames {sc.frame_start}-{sc.frame_end} @ {sc.render.fps}fps",
         f"- Camera: {sc.camera.name if sc.camera else 'none'}"
         + (f" ({sc.camera.data.lens:.0f}mm)" if sc.camera and sc.camera.type == 'CAMERA' else ""),
         f"- Totals: {len(meshes)} meshes, {total:,} tris, {len(bpy.data.materials)} materials",
         f"- Tags: {', '.join(tags or [])}", ""]
    if brief:
        L += ["## Brief", brief, ""]
    L += ["## Objects", "| Object | Type | Tris | Dimensions (m) | Materials | Collection |",
          "|---|---|---|---|---|---|"]
    for o in sorted(sc.objects, key=lambda o: o.name):
        mats = ", ".join(s.material.name for s in o.material_slots if s.material)
        dims = " x ".join(f"{d:.2f}" for d in o.dimensions)
        L.append(f"| {o.name} | {o.type} | {_tris(o):,} | {dims} | {mats} | "
                 f"{o.users_collection[0].name if o.users_collection else ''} |")
    L += ["", "## Materials"]
    for m in bpy.data.materials:
        if not m.users:
            continue
        imgs = sorted({n.image.name for n in (m.node_tree.nodes if m.node_tree else [])
                       if n.type == "TEX_IMAGE" and n.image})
        L.append(f"- **{m.name}**: {', '.join(imgs) if imgs else 'procedural/flat'}")
    L += ["", "## Sources and licences"]
    seen = False
    for idb in list(bpy.data.objects) + list(bpy.data.materials) + list(bpy.data.images) + list(bpy.data.worlds):
        props = {k: idb[k] for k in LICENCE_KEYS if k in idb.keys()}
        if props:
            seen = True
            L.append(f"- {type(idb).__name__} `{idb.name}`: " + "; ".join(f"{k}={v}" for k, v in props.items()))
    if not seen:
        L.append("- none recorded")
    if sc.world:
        L += ["", f"World: `{sc.world.name}`"]
    if notes:
        L += ["", "## Decisions and lessons"] + [f"- {n}" for n in notes]
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    with open(out, "w", encoding="utf-8") as f:
        f.write("\n".join(L) + "\n")
    return {"ok": True, "out": os.path.abspath(out), "meshes": len(meshes), "tris": total}

if __name__ == "__main__":
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    import argparse
    ap = argparse.ArgumentParser(); ap.add_argument("--out"); ap.add_argument("--brief", default="")
    ap.add_argument("--note", action="append"); ap.add_argument("--tag", action="append")
    a = ap.parse_args(argv)
    print("@@JSON@@" + json.dumps(run(a.out, a.brief, a.note, a.tag)))
```

### scripts/critic_sheet.py
```python
"""Build a side-by-side comparison sheet (TARGET | CURRENT) for the critic subagent.

Plain Python + Pillow, no Blender needed.
    python critic_sheet.py target.png render_r2.png sheet_r2.png --label "round 2"
Prints JSON with the sheet path and a coarse colour-distance score (0 = identical palette/value
layout). The score is a sanity signal only; the critic's written verdict decides.
"""
import json, sys
from PIL import Image, ImageDraw, ImageStat, ImageChops

def run(target, current, out, label="", height=720):
    a = Image.open(target).convert("RGB"); b = Image.open(current).convert("RGB")
    def fit(im):
        return im.resize((round(im.width * height / im.height), height), Image.LANCZOS)
    a, b = fit(a), fit(b)
    bar = 36
    sheet = Image.new("RGB", (a.width + b.width + 12, height + bar), (24, 24, 24))
    sheet.paste(a, (0, bar)); sheet.paste(b, (a.width + 12, bar))
    d = ImageDraw.Draw(sheet)
    d.text((10, 10), "TARGET", fill=(240, 240, 240))
    d.text((a.width + 22, 10), f"CURRENT {label}".strip(), fill=(240, 240, 240))
    sheet.save(out)
    # coarse layout/colour distance on 32x32 thumbnails
    ta = a.resize((32, 32)); tb = b.resize((32, 32))
    diff = ImageStat.Stat(ImageChops.difference(ta, tb)).mean
    score = round(sum(diff) / (3 * 255), 4)
    return {"ok": True, "sheet": out, "coarse_distance": score}

if __name__ == "__main__":
    args = [x for x in sys.argv[1:] if not x.startswith("--")]
    label = sys.argv[sys.argv.index("--label") + 1] if "--label" in sys.argv else ""
    if label in args:
        args.remove(label)
    print(json.dumps(run(args[0], args[1], args[2], label)))
```

### scripts/mesh_fix.py
```python
"""Clean, decimate and UV-unwrap a mesh OUTSIDE Blender (PyMeshLab + xatlas + trimesh).

For AI-generated or scanned meshes before they enter the scene: removes debris, duplicate and
degenerate geometry, fixes non-manifold edges, optionally remeshes or decimates to a face
budget, optionally re-unwraps with xatlas. Geometry path only: any remesh/decimate/unwrap
invalidates the original texture, so re-bake from the original in Blender afterwards
(blender-texture-baking bake_maps.py --high <original>).

    pip install pymeshlab xatlas trimesh      (Linux also needs libopengl0)
    python mesh_fix.py in.glb out.glb --faces 20000 --unwrap
    python mesh_fix.py scan.obj clean.obj --remesh 0.01        # isotropic remesh, edge 1 cm
Prints JSON: before/after counts, debris removed, non-manifold edges left, watertight.
"""
import argparse, json, os, sys, tempfile

def stats(ms):
    m = ms.current_mesh()
    t = ms.get_topological_measures()
    return {"verts": m.vertex_number(), "faces": m.face_number(),
            "components": t.get("connected_components_number"),
            "non_manifold_edges": t.get("non_two_manifold_edges"),
            "boundary_edges": t.get("boundary_edges")}

def run(src, dst, faces=None, remesh=None, keep_ratio=0.02, unwrap=False):
    import trimesh, pymeshlab
    tmp = tempfile.mkdtemp()
    ply_in = os.path.join(tmp, "in.ply")
    scene = trimesh.load(src, force="scene")
    mesh = scene.to_geometry() if hasattr(scene, "to_geometry") else scene.dump(concatenate=True)
    trimesh.Trimesh(mesh.vertices, mesh.faces, process=False).export(ply_in)

    ms = pymeshlab.MeshSet(); ms.load_new_mesh(ply_in)
    before = stats(ms)
    ms.meshing_remove_duplicate_vertices()
    ms.meshing_remove_duplicate_faces()
    ms.meshing_remove_null_faces()
    ms.meshing_remove_unreferenced_vertices()
    # floating debris: drop components smaller than keep_ratio of the bbox diagonal
    ms.meshing_remove_connected_component_by_diameter(
        mincomponentdiag=pymeshlab.PercentageValue(keep_ratio * 100))
    ms.meshing_repair_non_manifold_edges()
    ms.meshing_repair_non_manifold_vertices()
    if remesh:
        ms.meshing_isotropic_explicit_remeshing(targetlen=pymeshlab.PureValue(remesh))
    if faces and ms.current_mesh().face_number() > faces:
        ms.meshing_decimation_quadric_edge_collapse(targetfacenum=int(faces), preservenormal=True,
                                                    preserveboundary=True, planarquadric=True)
    ms.meshing_re_orient_faces_coherently()
    ms.meshing_remove_unreferenced_vertices()
    after = stats(ms)
    ply_out = os.path.join(tmp, "out.ply"); ms.save_current_mesh(ply_out)

    out = trimesh.load(ply_out, process=False)
    watertight = bool(out.is_watertight)  # check before UV seams split vertices
    if unwrap:
        import xatlas
        vmap, idx, uvs = xatlas.parametrize(out.vertices, out.faces)
        out = trimesh.Trimesh(out.vertices[vmap], idx, process=False,
                              visual=trimesh.visual.TextureVisuals(uv=uvs))
    out.export(dst)
    return {"ok": True, "out": os.path.abspath(dst), "before": before, "after": after,
            "debris_removed": (before["components"] or 0) - (after["components"] or 0),
            "watertight": watertight, "uv": bool(unwrap)}

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("src"); ap.add_argument("dst")
    ap.add_argument("--faces", type=int); ap.add_argument("--remesh", type=float)
    ap.add_argument("--keep-ratio", type=float, default=0.02)
    ap.add_argument("--unwrap", action="store_true")
    a = ap.parse_args()
    print(json.dumps(run(a.src, a.dst, a.faces, a.remesh, a.keep_ratio, a.unwrap)))
```

End of SKILL.md
