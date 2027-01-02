# video-studio: recipes

Part of the `video-studio` skill; SKILL.md has the routing table.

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

