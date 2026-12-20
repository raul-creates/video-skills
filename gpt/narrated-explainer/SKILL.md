---
name: "narrated-explainer"
description: "Raul's own pipeline for narrated explainer videos (NNHC style: philosophy, science, esoterica) with voiceover, subtitles and chapter bar, drawn in code with Remotion. Use when he wants an explainer, essay or narrated video from a topic, script or article. Runs in cloud and on his laptop."
---

# Narrated explainer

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

Topic or script in, narrated MP4 out: voice generated line by line (so every subtitle and beat is frame-exact without transcription), shots drawn in Remotion, music ducked under the voice, mastered to -14 LUFS, checked shot by shot. Original method written for Raul; the ideas draw on public explainer workflows, none of their code or text is used. Works in the cloud (Kokoro voice, CPU render ≈ 4 s of render per 1 s of 1080p video) and on the laptop (same kit, plus Qwen3-TTS voice cloning or his own recording).

Also read `video-studio-cloud` or `video-studio` (whichever matches the environment) for setup, mastering and QA basics.

## The rules that make it look professional

1. **Narration is the clock.** Write the script first, generate the voice, and only then design shots against the timeline. After the voice is approved, words don't change (every beat frame moves).
2. **A shot is a paragraph**, 2-4 sentences, at least 4 s. Never one shot per sentence: short sentences join a neighbour. If `voice.py` prints SHORT, merge paragraphs.
3. **One hero per shot.** One element carries the idea, large (≥ 170 px tall or type ≥ 96 px), in the accent colour or with light on it. Everything else is dim and secondary. The accent colour means "this matters now" and nothing else.
4. **Every subtitle block gets a visible change** on its beat (−6 to +3 frames). Elements are invisible before their beat. Nothing sits still for more than 3 s, but never add fake floating or breathing to fill time; use a slow push (1.00 → 1.05) or an action that belongs to the idea (a line drawing, a point travelling).
5. **Land, then hold.** After the last element of a shot lands, hold 1-1.5 s (30-45 frames) with no new elements and no camera move, then exit. Every shot fades to fully transparent before the next begins (`EXIT` curve); no hard cuts on half-visible elements.
6. **Reserved bands.** Subtitle band and chapter bar are never covered, and nothing enters through them.
7. **Restraint with effects.** Big effects (glow sweeps, glitches, flashes) at most twice per video, for the core concept's first appearance and maybe the ending. Write the list down before building.
8. **Facts on screen are sourced.** Every number, name, date and quote shown or spoken must come from a source found during research; keep `research.md` with URLs. If it can't be verified, it doesn't go in.
9. **Chapters bridge.** End a chapter on a hook, open the next by referring back to what was just established. Chapter labels on the bar are short noun phrases that say what the chapter covers (≤ 14 characters), not teasers or metaphors.
10. **Narration style:** fluid, natural sentences, the way Raul speaks; no clipped AI rhythm, no "No... No... But...". Start from the viewer's situation, one through-line, cause before effect, numbers turned into tangible scale, metaphors that carry weight, end by closing the opening loop. Don't describe what's on screen; say what the picture can't.

## The video brief (write it before research)

Every video starts from a short brief in `script/brief.md`. Two parts: a fixed NNHC brief that stays the same for every video, and the five lines that change. Our own method, distilled on 2026-11-21 from the structure of public prompts behind well-received code-made videos (the awesome-ai-motion gallery) and the 8-part brief of motion-graphics-skills (MIT): their structure, never their wording, and never a request to remake someone's video or imitate a creator.

**Fixed NNHC brief** (copy it in; change it only when Raul changes the channel's look):
- **The bar:** documentary quality, calm and precise; if a frame would look cheap next to a good science documentary, it isn't done.
- **Look:** dark ground, one warm accent for "this matters now", serif titles, original drawings only (no stock, no other channel's characters or logos).
- **Motion:** eased, nothing linear, land then hold (rule 5), big effects at most twice (rule 7).
- **Voice:** Rioplatense Spanish in Raul's register, fluid sentences, no clipped AI rhythm (rule 10).
- **Never:** invented facts or numbers, placeholder shapes, emoji, a living person's likeness, music without a licence.
- **Before you finish:** stills at every beat, the jury review, -14 LUFS.

**The five lines that change per video:**
1. **Topic and viewer:** what it explains and for whom ("for someone with no science background").
2. **One visual vehicle:** a concrete thing that carries the whole idea, not a list of illustrations ("an hourglass whose grains are one year's memories", "an engine that comes apart piece by piece", "the camera pulls back from a cave hand to the whole Earth").
3. **Style in a few words:** e.g. old engraving on paper, paper-cut shadow theatre, line drawing, chalkboard.
4. **Limits:** length, 16:9 or 9:16, sound (code-made music, Suno track or Raul's), anything off-limits.
5. **Freedom:** "research it properly, cite sources, decide the structure yourself." Give the what, leave the how.

Optional sixth line for short pieces: let sound carry part of the story (fewer words, more ambience and hits on the beats).

Example (NNHC):
> Explain why time seems to speed up with age, for someone with no science background. Vehicle: an hourglass that draws itself, each grain a memory from one year. Style: old engraving on paper. 90 s, vertical, chamber music made in code, Rioplatense narration, calm tone. Research what the evidence says, cite sources, decide the structure.

The brief feeds checkpoint 1, the research and the storyboard. If the vehicle or style matches a toolkit in the router (anidoodle, sweety-handdraw-video, 3dviz-pro-max, civilization-film's long pull-back, claude-animation), say which one in the brief.

## Four checkpoints (stop and wait for Raul at each)

1. **Length, language, format** (16:9 YouTube or 9:16 Short). Pace: Kokoro Spanish ≈ 2.5 words/s, so 1 min ≈ 140 words; English ≈ 2.3 words/s. Under 3 min: one chapter, no chapter bar.
2. **Script** (`script/narration.txt`), with chapter titles listed on their own line and the sentence pairs at each chapter boundary shown side by side. This is the cheapest moment to change anything.
3. **Voice**: send a 15-20 s sample of the chosen voice reading the first paragraph. Kokoro voices: Spanish `em_alex` (male), `ef_dora` (female); English `am_michael`, `am_liam`, `af_heart`. On the laptop: Qwen3-TTS (can clone Raul's voice from a short clip) or his own recording.
4. **First 20-30 s rendered** with final look, type sizes, music and pace, before building the rest.

If Raul says "just do it", skip the stops but still do the work behind each one and report what was decided.

## Flow

0. **Research** (web search): facts, numbers, dates, quotes with URLs into `research.md`. Pick one running example for the whole video.
1. **Script** in this format:
   ```
   # Chapter title
   First sentence of shot one | split into subtitle blocks with a bar.
   Second sentence of shot one.

   First sentence of shot two (blank line = new shot).
   ```
   Blocks ≤ 42 characters. `voice.py` warns about long blocks and short shots.
2. **Voice and timeline**: `python voice.py script/narration.txt public <voice> <lang> <speed> <model_dir>` writes `public/voice.wav` and `public/timeline.json` (chapters, shots, lines, blocks with frame numbers). Gaps: 8 frames between sentences, 30 at shot end, 45 at chapter end.
   - Other TTS (laptop): keep `voice.py` and swap only the `k.create(...)` call; the timeline logic doesn't change.
   - Raul's own recording: needs word timing (faster-whisper on the laptop) to build `timeline.json`; easier is to record sentence by sentence and feed the files in order.
3. **Storyboard** in `script/storyboard.md`: one row per shot with its blocks, the hero, what changes on each block, the camera (push or none), the hold, plus the global lists (effects whitelist, facts list, chapter hooks). A shot that needs generated footage gets `gen:` in its row with the model, duration and a one-line prompt; total the estimated credits for all `gen:` shots and show them to Raul with the storyboard. Show it to Raul with checkpoint 4 if time allows.
4. **Build shots**: one file per shot in `src/shots/Sxx.tsx`, registered in `src/shots/index.ts`. Use `useBeats()` (`b(i)` = frame of block i relative to the shot), `enter(f, at, dur)` for 0→1 entrances, `usePush()` for the slow push. Draw everything in SVG/CSS/Three.js; no stock footage unless Raul supplies it.
   - `gen:` shots (laptop only): generate through the router skill's Higgsfield step (`video-studio` 4s), with its cost check and Raul's ok per shot. Put the clip in `public/gen/Sxx.mp4` and play it with `<OffthreadVideo src={staticFile('gen/Sxx.mp4')} />` under the shot's text layer; subtitles and the chapter bar stay on top. If the clip is shorter than the shot, hold the last frame or slow it with a push, never loop visibly. In cloud sessions, draw the shot in code instead and leave its `gen:` prompt in the storyboard for later.
   - Before inventing a move, look for a matching card in video-shotcraft's library (word entrances, transitions, data reveals, camera moves; see the router skill's "Outside toolkits"). Adapt it: keep its timing and easing logic, re-skin it to `theme.ts`, start its entrances on the shot's beats (`b(i)`), and keep its licence header in the copied file.
   - Render 2-3 stills per shot at its beats (`npx remotion still ... --frame=N`) and look at them before moving on.
   - Long videos: build in groups of 5-7 shots; if subagents are available, one group per agent with the storyboard and one finished shot as the style reference.
5. **Mix**: `python mix.py public/voice.wav public/mix.wav [music.wav | pad] -14`. `pad` synthesizes an ambient drone in code (no licensing issues); a Suno track works too. Music sits at -6 dB alone and ducks to -18 dB under the voice.
6. **Render**: `npx remotion render src/index.ts Main out/vN.tmp.mp4 --concurrency=2` (cloud: add `--browser-executable=/usr/bin/google-chrome`), rename when it exits 0. Keep every version.
7. **Check**: `python shot_check.py out/vN.mp4 public/timeline.json` (longest still per shot ≤ 3 s, hold before exit ≥ 15 frames), the general QA pass from the router skill (contact sheet, black/frozen runs), audio duration = video duration, loudness -14 ±1 LUFS. Fix, re-render, re-check.
8. **Review round** for important videos: run the jury review below (an independent subagent if available, otherwise yourself, strictly), apply the fixes, render the next version.
9. **Deliver** (add `assets/gen/log.md` with credits spent if any shot was generated): final MP4, `research.md` with sources, the script, and a short note of what was checked. On the laptop the Remotion project lives in the video's `04_proyecto` (see `video-studio` 1): copy the approved MP4 to `06_final` and the script and `research.md` to `01_guion`, so `produccion-videos` archives them; `out/` is not archived.

## Jury review

Adapted from the review rubric in mg-styles-15 (MIT, github.com/Vincentwei1021/mg-styles-15). The reviewer did not make the film and judges it harshly:
- Look properly: a contact sheet every 0.5 s, full-size frames at the 5-8 key moments, filmstrips around the fastest moves. Check edges, type, banding, aliasing.
- Spec: duration, resolution, fps, audio present, -14 ±1 LUFS, peak ≤ -1 dBFS, no unintended black or static spans, visual hits on their beats.
- Score 1-10 (5 student, 7 solid professional, 8 high-end agency, 9 award shortlist; most first renders are 5-7): idea and hook in the first second, motion craft (easing, overlap, follow-through), design and typography, finish and texture, sound and sync, technical.
- 5-10 fixes ordered by impact, each with timecode, what's wrong, why it matters, and how to fix it in numbers (frames, px, colours, easing). At least one fix must raise the wow factor. Flag anything that looks generic or templated, and unnatural Spanish.
- Then implement every critical and high-impact fix, re-render, re-check, and report what was applied or skipped.

## Kit (write these files into the project)

Project layout: `<project>/{voice.py, mix.py, master_lib.py, shot_check.py, package.json, tsconfig.json, script/, public/, src/{index.ts, Root.tsx, theme.ts, lib.tsx, Main.tsx, shots/}}`.

Setup:
```bash
pip install -q kokoro-onnx soundfile pedalboard pyloudnorm numba scipy opencv-python-headless   # cloud: add --break-system-packages
mkdir -p ~/kokoro && cd ~/kokoro && for f in kokoro-v1.0.int8.onnx voices-v1.0.bin; do [ -f $f ] || curl -sSLO https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0/$f; done
cd <project> && npm i remotion @remotion/cli react react-dom   # plus three/@remotion/three etc. if shots need them
```
For vertical Shorts set `W = 1080, H = 1920` in `theme.ts`; the bands follow `H`. Tested end to end on 2026-11-02 by extracting these files into an empty folder and rendering.

### `voice.py`
```python
"""Script -> per-line Kokoro voice + frame-exact timeline.
Format: '# Title' starts a chapter; blank line ends a shot (paragraph); each line is one sentence;
'|' splits a sentence into subtitle blocks (timed by character share)."""
import json, sys, re, numpy as np, soundfile as sf
from kokoro_onnx import Kokoro
SRC, OUT = sys.argv[1], sys.argv[2]            # narration.txt, public/
VOICE = sys.argv[3] if len(sys.argv) > 3 else 'em_alex'
LANG = sys.argv[4] if len(sys.argv) > 4 else 'es'
SPEED = float(sys.argv[5]) if len(sys.argv) > 5 else 1.0
MODEL = sys.argv[6] if len(sys.argv) > 6 else '.'
FPS, GAP_LINE, GAP_SHOT, GAP_CHAP, LEAD = 30, 8, 30, 45, 15   # frames
k = Kokoro(f'{MODEL}/kokoro-v1.0.int8.onnx', f'{MODEL}/voices-v1.0.bin')
chapters, shots, cur = [], [], None
for raw in open(SRC, encoding='utf-8').read().splitlines():
    s = raw.strip()
    if s.startswith('#'):
        chapters.append({'title': s.lstrip('# ').strip(), 'shots': []}); cur = None; continue
    if not s: cur = None; continue
    if not chapters: chapters.append({'title': '', 'shots': []})
    if cur is None: cur = []; chapters[-1]['shots'].append(cur)
    cur.append(s)
audio, f = [], LEAD; sr = 24000; tl = {'fps': FPS, 'chapters': [], 'shots': []}
def sil(n): audio.append(np.zeros(int(sr * n / FPS), np.float32))
sil(LEAD)
for ci, ch in enumerate(chapters):
    tl['chapters'].append({'title': ch['title'], 'from': f})
    for si, para in enumerate(ch['shots']):
        shot = {'id': f'S{len(tl["shots"])+1:02d}', 'chapter': ci, 'from': f, 'lines': []}
        for li, line in enumerate(para):
            blocks = [b.strip() for b in line.split('|')]
            a, sr = k.create(' '.join(blocks), voice=VOICE, speed=SPEED, lang=LANG)
            a = a.astype(np.float32); n = round(len(a) / sr * FPS)
            audio.append(np.pad(a, (0, max(0, int(sr * n / FPS) - len(a))))[:int(sr * n / FPS)])
            w = np.array([max(len(b), 1) for b in blocks], float); edges = np.concatenate([[0], np.cumsum(w) / w.sum()])
            shot['lines'].append({'text': ' '.join(blocks), 'from': f, 'to': f + n,
                'blocks': [{'text': b, 'from': f + round(n * edges[i]), 'to': f + round(n * edges[i+1])} for i, b in enumerate(blocks)]})
            f += n
            last_line = li == len(para) - 1; last_shot = si == len(ch['shots']) - 1
            g = (GAP_CHAP if last_shot else GAP_SHOT) if last_line else GAP_LINE
            sil(g); f += g
        shot['to'] = f; tl['shots'].append(shot)
tl['total'] = f + LEAD; sil(LEAD)
sf.write(f'{OUT}/voice.wav', np.concatenate(audio), sr)
json.dump(tl, open(f'{OUT}/timeline.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
for s in tl['shots']:
    d = (s['to'] - s['from']) / FPS
    print(f"{s['id']} ch{s['chapter']} {d:4.1f}s {'SHORT(<4s): merge with neighbour' if d < 4 else ''} | {s['lines'][0]['text'][:60]}")
    for l in s['lines']:
        for b in l['blocks']:
            if len(b['text']) > 42: print(f"   subtitle block too long ({len(b['text'])}>42): {b['text']}")
print(f"total {tl['total']/FPS:.1f}s, {len(tl['shots'])} shots, {len(tl['chapters'])} chapters")
```

### `master_lib.py`
```python
import numpy as np, numba, pyloudnorm as pyln
from scipy.ndimage import minimum_filter1d
@numba.njit(cache=True)
def _release(g, a):
    out = np.empty_like(g); s = g[0]
    for i in range(g.size):
        s = g[i] if g[i] < s else s + (1 - a) * (g[i] - s)
        out[i] = s
    return out
def limit(x, sr, ceiling_db=-1.0, look_ms=5, release_ms=80):
    """Look-ahead peak limiter. x: (n,) or (n, ch). Returns x with peaks <= ceiling."""
    x2 = x if x.ndim == 2 else x[:, None]
    c = 10 ** (ceiling_db / 20); pk = np.abs(x2).max(1)
    g = np.minimum(1.0, c / np.maximum(pk, 1e-9))
    g = minimum_filter1d(g, size=max(1, int(sr * look_ms / 1000) * 2 + 1))
    g = _release(g, np.exp(-1 / (sr * release_ms / 1000)))
    y = x2 * g[:, None]
    return y if x.ndim == 2 else y[:, 0]
def master(x, sr, target=-14.0, ceiling_db=-1.0):
    """Loudness-normalize to target LUFS with a peak ceiling; three passes so limiting doesn't pull it off target."""
    m = pyln.Meter(sr); y = x
    for _ in range(3):
        y = limit(y * 10 ** ((target - m.integrated_loudness(y)) / 20), sr, ceiling_db)
    return y.astype(np.float32), round(m.integrated_loudness(y), 1), round(20 * np.log10(np.abs(y).max()), 1)
```

### `mix.py`
```python
"""Master voice, duck an optional music bed under it, normalize the sum to TARGET LUFS.
usage: python mix.py voice.wav out.wav [music.wav|pad] [target_lufs]"""
import sys, numpy as np, soundfile as sf, pyloudnorm as pyln
from pedalboard import Pedalboard, HighpassFilter, LowShelfFilter, Compressor, Reverb
from scipy.signal import resample_poly
from math import gcd
import os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from master_lib import master
V, OUT = sys.argv[1], sys.argv[2]; MUS = sys.argv[3] if len(sys.argv) > 3 else None; TARGET = float(sys.argv[4]) if len(sys.argv) > 4 else -14.0
SR = 48000
v, sr = sf.read(V, always_2d=True, dtype='float32')
def rs(x, a, b): g = gcd(a, b); return resample_poly(x, b // g, a // g, axis=0).astype(np.float32)   # real sample-rate conversion
if sr != SR: v = rs(v, sr, SR); sr = SR
voice = Pedalboard([HighpassFilter(80), LowShelfFilter(cutoff_frequency_hz=200, gain_db=-2),
                    Compressor(threshold_db=-20, ratio=3, attack_ms=5, release_ms=120)])(v.T, sr).T.mean(1)
n = len(voice)
if MUS == 'pad':      # code-synthesized ambient drone (no licensing questions): A minor-ish, slow beating
    t = np.arange(n) / sr; m = sum(a * np.sin(2 * np.pi * fr * t + np.sin(t * lfo)) for fr, a, lfo in [(110, .5, .11), (164.8, .3, .07), (220.4, .2, .13), (261.6, .12, .05)])
    m = Pedalboard([Reverb(room_size=0.9, wet_level=0.5, dry_level=0.5)])(m.astype(np.float32)[None], sr)[0]
    m *= np.minimum(1, np.minimum(t / 3, (t[-1] - t) / 3))       # 3 s fade in/out
elif MUS:
    m, msr = sf.read(MUS, always_2d=True, dtype='float32')
    if msr != sr: m = rs(m, msr, sr)
    m = np.resize(m.mean(1), n)
else: m = np.zeros(n, np.float32)
if m.any():
    win = int(sr * 0.05); env = np.sqrt(np.convolve(voice ** 2, np.ones(win) / win, 'same'))
    speaking = (env > 10 ** (-45 / 20)).astype(np.float32)
    k = int(sr * 0.4); speaking = np.convolve(speaking, np.ones(k) / k, 'same')     # smooth attack/release
    gain_db = -6 - 12 * np.clip(speaking * 2, 0, 1)                                  # -6 dB alone, -18 dB under voice
    m = m / (np.abs(m).max() + 1e-9) * 10 ** (gain_db / 20) * 0.5
assert abs(len(voice) / sr - sf.info(V).duration) < 0.05, 'duration changed: sample-rate bug'
mix = np.stack([voice + m] * 2, 1).astype(np.float32)          # stereo before measuring
mix, lufs, peak = master(mix, sr, TARGET)
sf.write(OUT, mix, sr)
print('LUFS', lufs, '| peak dBFS', peak)
```

### `shot_check.py`
```python
"""Per-shot motion check against timeline.json: longest static stretch (content area only) and the hold
before each shot's exit. Flags: static > 3 s (slideshow feel), hold < 15 frames (last element still landing at the cut)."""
import sys, json, cv2, numpy as np
video, tlp = sys.argv[1], sys.argv[2]; EXIT = int(sys.argv[3]) if len(sys.argv) > 3 else 14
tl = json.load(open(tlp)); fps = tl['fps']
cap = cv2.VideoCapture(video); diffs = []; prev = None
while True:
    ok, f = cap.read()
    if not ok: break
    h = f.shape[0]; g = cv2.cvtColor(cv2.resize(f[: int(h * 0.82)], (480, 220)), cv2.COLOR_BGR2GRAY).astype(np.int16)  # skip subtitle/bar bands
    diffs.append(0.0 if prev is None else float(np.abs(g - prev).mean())); prev = g
d = np.array(diffs); moving = d > 0.08; bad = 0
for s in tl['shots']:
    a, b = s['from'], s['to'] - EXIT; seg = moving[a:b]
    run = best = 0
    for m in seg: run = 0 if m else run + 1; best = max(best, run)
    hold = 0
    for m in seg[::-1]:
        if m: break
        hold += 1
    flags = []
    if best > 3 * fps: flags.append(f'STATIC {best/fps:.1f}s')
    if hold < 15: flags.append(f'NO HOLD ({hold}f)')
    bad += bool(flags)
    print(f"{s['id']} {(s['to']-s['from'])/fps:5.1f}s  longest still {best/fps:4.1f}s  hold before exit {hold:3d}f  {' '.join(flags) or 'ok'}")
print('shots flagged:', bad)
```

### `package.json`
```json
{"name":"explainer","private":true,"type":"module"}
```

### `tsconfig.json`
```json
{"compilerOptions":{"target":"ES2020","module":"ESNext","moduleResolution":"bundler","jsx":"react-jsx","strict":false,"resolveJsonModule":true,"esModuleInterop":true,"skipLibCheck":true}}
```

### `src/index.ts`
```ts
import {registerRoot} from 'remotion';
import {Root} from './Root';
registerRoot(Root);
```

### `src/Root.tsx`
```tsx
import {Composition} from 'remotion';
import {Main} from './Main';
import tl from '../public/timeline.json';
import {W, H} from './theme';
export const Root = () => (<>
  <Composition id="Main" component={Main} durationInFrames={tl.total} fps={tl.fps} width={W} height={H}/>
</>);
```

### `src/theme.ts`
```ts
// One place for format and look. Vertical: W=1080,H=1920. Horizontal: W=1920,H=1080.
export const W = 1920, H = 1080;
export const C = {bg: '#07080c', ink: '#ece8df', dim: '#8a8578', accent: '#d9b26a', line: 'rgba(236,232,223,0.18)'};
export const F = {serif: '"DejaVu Serif", Georgia, serif', sans: '"DejaVu Sans", Helvetica, Arial, sans-serif'};
// Reserved bands: content never enters these.
export const SUB_Y = H - 170, SUB_H = 90, BAR_Y = H - 46;
export const CONTENT = {top: 90, bottom: SUB_Y - 30};
```

### `src/lib.tsx`
```tsx
import React, {createContext, useContext} from 'react';
import {interpolate, Easing, useCurrentFrame} from 'remotion';
import tl from '../public/timeline.json';
export type Shot = (typeof tl.shots)[number];
export const ShotCtx = createContext<Shot>(tl.shots[0]);
export const EXIT = 14;          // frames: every shot fades to 0 before the next starts
export const SETTLE = 30;        // frames of hold after the last element lands
const ease = Easing.bezier(0.22, 1, 0.36, 1);
// Beat frames relative to the shot: b(0) = first subtitle block, b(1) = second, ...
export const useBeats = () => {
  const s = useContext(ShotCtx);
  const blocks = s.lines.flatMap(l => l.blocks);
  return {len: s.to - s.from, b: (i: number) => blocks[Math.min(i, blocks.length - 1)].from - s.from, blocks, shot: s};
};
// 0..1 entrance starting at frame `at` (relative to shot), `dur` frames. Invisible before its beat.
export const enter = (f: number, at: number, dur = 18) => interpolate(f, [at, at + dur], [0, 1], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: ease});
// Slow push for the whole shot (anti-slideshow): 1.0 -> 1.05 by default, stops before exit.
export const usePush = (amount = 0.05) => {
  const f = useCurrentFrame(); const {len} = useBeats();
  return 1 + amount * interpolate(f, [0, Math.max(1, len - EXIT - SETTLE)], [0, 1], {extrapolateRight: 'clamp', easing: Easing.inOut(Easing.cubic)});
};
// Exit curve applied by Main to the whole shot: 1 -> 0 over EXIT frames with an accelerating curve.
export const exitAlpha = (f: number, len: number) => { const n = f - (len - EXIT); return n <= 0 ? 1 : Math.max(0, 1 - Math.pow(n / EXIT, 1.5)); };
export const Fill: React.FC<{children: React.ReactNode; style?: React.CSSProperties}> = ({children, style}) =>
  <div style={{position: 'absolute', inset: 0, ...style}}>{children}</div>;
```

### `src/Main.tsx`
```tsx
import React from 'react';
import {AbsoluteFill, Audio, Sequence, staticFile, useCurrentFrame, interpolate} from 'remotion';
import tl from '../public/timeline.json';
import {C, F, W, H, SUB_Y, SUB_H, BAR_Y} from './theme';
import {ShotCtx, exitAlpha} from './lib';
import {SHOTS} from './shots';

const rnd = (i: number) => { const x = Math.sin(i * 127.1 + 311.7) * 43758.5453; return x - Math.floor(x); };
const Stars = () => { const f = useCurrentFrame();
  return <svg width={W} height={H} style={{position: 'absolute'}}>{Array.from({length: 140}, (_, i) =>
    <circle key={i} cx={rnd(i) * W} cy={rnd(i + 99) * H} r={rnd(i + 7) * 1.4 + 0.3}
      fill={C.ink} opacity={0.12 + 0.18 * (0.5 + 0.5 * Math.sin(f / 40 + i))}/>)}</svg>; };

const ShotLayer: React.FC<{s: (typeof tl.shots)[number]}> = ({s}) => {
  const f = useCurrentFrame(); const Comp = SHOTS[s.id];
  return <ShotCtx.Provider value={s}><AbsoluteFill style={{opacity: exitAlpha(f, s.to - s.from)}}>
    {Comp ? <Comp/> : <Missing id={s.id}/>}</AbsoluteFill></ShotCtx.Provider>;
};
const Missing = ({id}: {id: string}) => <AbsoluteFill style={{justifyContent: 'center', alignItems: 'center', color: 'red', fontSize: 60}}>{id} missing</AbsoluteFill>;

const Subtitles = () => { const f = useCurrentFrame();
  const b = tl.shots.flatMap(s => s.lines.flatMap(l => l.blocks)).find(b => f >= b.from && f < b.to + 6);
  if (!b) return null;
  const a = interpolate(f, [b.from, b.from + 5, b.to, b.to + 6], [0, 1, 1, 0], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
  return <div style={{position: 'absolute', top: SUB_Y, height: SUB_H, width: W, display: 'flex', alignItems: 'center', justifyContent: 'center',
    fontFamily: F.sans, fontSize: 40, color: C.ink, opacity: a, textShadow: '0 2px 12px #000, 0 0 3px #000'}}>{b.text}</div>; };

const ChapterBar = () => { const f = useCurrentFrame(); const ch = tl.chapters; if (ch.length < 2) return null;
  const w = (W - 160) / ch.length;
  return <div style={{position: 'absolute', top: BAR_Y, left: 80}}>{ch.map((c, i) => {
    const end = i + 1 < ch.length ? ch[i + 1].from : tl.total;
    const p = interpolate(f, [c.from, end], [0, 1], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
    const on = f >= c.from && f < end;
    return <div key={i} style={{position: 'absolute', left: i * w, width: w - 12}}>
      <div style={{height: 3, background: C.line}}><div style={{height: 3, width: `${p * 100}%`, background: on ? C.accent : C.dim}}/></div>
      <div style={{marginTop: 8, fontFamily: F.sans, fontSize: 18, letterSpacing: 2, textTransform: 'uppercase', color: on ? C.ink : C.dim}}>{c.title}</div>
    </div>; })}</div>; };

export const Main = () => (
  <AbsoluteFill style={{background: C.bg}}>
    <Stars/>
    {tl.shots.map(s => <Sequence key={s.id} from={s.from} durationInFrames={s.to - s.from}><ShotLayer s={s}/></Sequence>)}
    <Subtitles/><ChapterBar/>
    <Audio src={staticFile('mix.wav')}/>
  </AbsoluteFill>);
```

### `src/shots/index.ts` (register every shot here)
```ts
import type React from "react";
import {S02} from './S02';
// Missing ids render a red placeholder, so the full timeline can be previewed while shots are being built.
export const SHOTS: Record<string, React.FC> = {S02};
```

### `src/shots/S02.tsx` (example shot: kicker, hero title, accent rule on beats; delete it in a real project)
```tsx
// Hero title, then the accent rule draws under it on the second beat.
import {useCurrentFrame} from 'remotion';
import {C, F, H, CONTENT} from '../theme';
import {useBeats, enter, usePush, Fill} from '../lib';
export const S02 = () => { const f = useCurrentFrame(); const {b} = useBeats(); const push = usePush(0.04);
  const kick = enter(f, 0, 16); const t = enter(f, b(1) - 2, 22); const rule = enter(f, b(1) + 14, 30);
  return <Fill style={{display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', paddingBottom: H - CONTENT.bottom, transform: `scale(${push})`}}>
    <div style={{fontFamily: F.sans, fontSize: 46, letterSpacing: 10, color: C.dim, opacity: kick, transform: `translateY(${(1 - kick) * 20}px)`}}>LOS FILÓSOFOS LO LLAMAN</div>
    <div style={{fontFamily: F.serif, fontSize: 118, color: C.ink, marginTop: 26, opacity: t, transform: `translateY(${(1 - t) * 40}px)`, textShadow: `0 0 40px rgba(217,178,106,${0.25 * rule})`}}>el problema difícil</div>
    <div style={{height: 3, width: 760 * rule, background: C.accent, marginTop: 30}}/>
  </Fill>; };
```

End of SKILL.md
