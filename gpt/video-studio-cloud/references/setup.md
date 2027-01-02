# video-studio-cloud: setup

Part of the `video-studio-cloud` skill; SKILL.md has the routing table.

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

