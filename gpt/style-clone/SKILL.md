---
name: "style-clone"
description: "Raul's method for learning a video's editing and graphics style as inspiration. Use when he hands over a reference video and says \"make mine like this\", \"clone this style\", \"break down how this is edited\", wants an intro or its graphics studied for NNHC, or wants a house style learned from his own finished videos."
---

# Style clone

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

A reference video in, a style guide out, then a video of Raul's built to that guide and measured against it. Written for Raul from public ideas (forensic style guides for reels, learning a house style from finished edits); no code or text from those sources is used. The scanner below is our own and was tested 2026-11-04 in the cloud: on a test reel it found all 7 cuts, 120 BPM and that every cut sat on the beat; on our dark explainer it found both fades and the slow push.

An editing style is a system you can count and name: how often something changes, what each kind of shot is for, the rules that switch the text look, one signature move. Extract the system, not the vibe, and it can be applied to footage the reference never had.

## Two modes

- **Clone a reference** (someone else's video): learn the technique and apply it to Raul's material.
- **House style** (Raul's own finished videos): scan 2-3 of his best, write `styles/<series>.md` (for example `styles/nnhc-longform.md`, `styles/nnhc-shorts.md`), and after every finished video add what Raul corrected, so the guide improves with each edit. Keep it at `/c/Users/hp/Videos/studio/_styles/` on the laptop; in the cloud, keep it in the project and send it so it can move over. When a rule has held for 3 videos, offer to fold it into the right skill.

When both exist, the house style wins on identity (palette, type, voice, intro, music character) and the reference contributes technique (pacing, devices, structure).

## What we take and what we never take

Take: pacing numbers, shot grammar, the rules for when text changes look, named devices and what they're for, the energy arc, how the peak is built, loudness and music character, and the graphics system as inspiration: what kinds of graphics appear and what each is for, how they enter, move and leave, their layering, density and texture, and the type and colour roles they follow.
Never take: the footage, frames, characters, logos, music, sound effects, script or wording, the creator's name, catchphrases, intro sting or any mark that identifies them. NNHC is monetized and must not read as an imitation of another channel: if the result could be mistaken for that creator's video, it's too close. Change palette, type and voice until it can't.

## Inputs

1. **The reference as a file Raul supplies.** The cloud can't download from YouTube, Instagram or TikTok, and platform terms generally forbid it, so ask him to send the file (a screen recording works). Use yt-dlp only for videos Raul owns.
2. **Raul's material**: footage, a script, or only a topic. Not needed until step 5.
3. **Words in the reference** (optional): an SRT, or on the laptop faster-whisper on `evidence/audio.wav`. In the cloud without either, read captions off the sheets.

## Flow

1. **Scan.** `python style_scan.py ref.mp4 ref_scan` (script below). It writes `report.json` and `evidence/` with contact sheets (2 fps, 20 frames = 10 s per sheet), the first frame of every shot, the spectrogram and the waveform. It measures:
   - hard cuts and fades (fades as dips through dark);
   - shot lengths, overall and per third;
   - builds inside shots, meaning things popping on;
   - changes per second, which is cuts plus builds;
   - brightness, saturation, 3 colours and the camera move per shot;
   - LUFS, peak, energy per second;
   - BPM with Essentia, and the share of cuts on the beat.
   About 20 s for a 12 s reel in the cloud.
2. **Look.** Open every sheet and the shot frames with Read. The numbers say how often things change; the frames say what changes. Fades and camera moves are estimates: confirm them on the frames. If subagents are available, give one sheet to each (text and graphics, framing, grade), one the shot frames (what each cut lands on), and one the audio evidence. Otherwise do the same passes in order.
2b. **Graphics inventory.** Go through the sheets and shot frames again looking only at what is drawn or laid over the picture, and list each graphic type once with: what it is (title card, kinetic word, lower third, map, diagram, chart, icon, archival cut-out, frame or border, texture or grain, light leak, particles, transition element); its job ("names the topic", "proves the claim", "marks a new chapter"); where it sits and how big; how it enters, moves and leaves (direction, speed, easing feel: snappy, floaty, springy, mechanical; pull a 12 fps strip around one entrance to see it); how long it stays; its layering (behind or in front of the subject, depth, shadows, blur); its drawing style (flat vector, hand-drawn, 3D, photo cut-out, line art, glow); type class (serif or sans, weight, case, tracking) and colour role (which colour means what); and what triggers it (a word in the voice, a beat, a cut). For a per-shot account of how each shot was made (filmed, AI, 3D, code) and a log of every on-screen text with its times, add rea-video (router "Outside toolkits"; analysis only).
2c. **Intros.** When the reference is an intro or opening, scan the first 30 s at high density: `ffmpeg -i ref.mp4 -t 30 -vf fps=6,scale=320:-2,tile=6x5 intro_%02d.jpg`. Note the cold open or hook before the title, the second the title lands and how, the logo or channel mark moment (never copied), the music entry and its hits, and the exact length. If Raul sends several intros from the same channel, scan them all and keep only what repeats: that is the system, the rest is one-off.
3. **Find the peak.** Look for the 1-2 moments that hit hardest: a lift in `energy_per_s_db`, a flash, a burst of cuts. For each, pull a dense strip (`ffmpeg -ss A -to B -i ref.mp4 -vf fps=12,scale=320:-2,tile=6x2 peak.jpg`) and write down how it's built: the build-up, the held breath, the frame where it lands, how long it holds, what the sound does.
4. **Write `STYLE-GUIDE.md`** with these sections:
   - **Identity line:** medium (live action, 2D vector, collage, 3D...), format, length, and the feel in one sentence.
   - **Pacing:** cuts/s, builds/s, changes/s, median shot, the split by third (hooks usually run faster), cuts on beat or not.
   - **Framing and camera:** the shot types and what each is used for, and the moves.
   - **Text and captions:** position, case, font family, colour, size, and the conditions that switch them.
   - **Devices:** each recurring trick gets a name and a job (for example "proof card: the screenshot that backs the claim just spoken").
   - **Graphics:** the inventory from step 2b, as a table (type, job, placement, entrance and exit, duration, layering, drawing style, trigger), then its NNHC translation: the same job and motion feel drawn in NNHC's own palette, type and drawing style (for example their flat neon map becomes an engraved map with our warm accent, entering with the same speed and ease).
   - **Intro** (when it applies): second-by-second structure of the opening from step 2c, and the NNHC intro built on that structure with our own title, mark and music.
   - **Colour and grade:** hexes, brightness, saturation, and how the palette shifts across the video.
   - **Sound:** music character written as a Suno prompt, BPM, where hits land, ducking, LUFS.
   - **Signature move:** the one spike. Use it once.
   - **Do not copy:** the reference's identifying marks, listed so the build avoids them.
   - **Build directives:** one row per line or shot of Raul's script, giving cut points, visual, text treatment and sound hit, at the reference's density.
5. **Build** with the tool that matches Raul's material:

   | Raul's material | Builder |
   |---|---|
   | His own footage (interview, vlog, tutorial, trailer) | video-agent (router "Outside toolkits"): the directives become its treatment and EDL |
   | His talking-head take into a reel | CLIdeo on the laptop, or the reel styles from artemnovitckii |
   | A narrated explainer from a topic | `narrated-explainer`: directives go into its storyboard; reference pacing must still respect its rules (shot ≥ 4 s, holds) unless Raul wants the faster grammar |
   | Kinetic text, motion graphics, promo | Remotion, with video-shotcraft cards for the moves |
   | A new animated piece in the reference's 2D look | Animate, Lemo-Opuscar or the Vox-style collage, whichever look is closest |
   | An intro or title sequence, or the reference's graphics translated to NNHC | huashu-motion (Raul can point at frames to fix them), HyperFrames or Remotion with video-shotcraft cards; anidoodle for drawn titles, 3dviz-pro-max or cinecode for 3D openings |

6. **Compare.** Scan our render (`python style_scan.py ours.mp4 ours_scan`) and run `python style_scan.py --compare ref_scan/report.json ours_scan/report.json`. Aim for changes/s and median shot within about 20% of the reference, the same cuts-on-beat habit and a loudness of -14 LUFS (we never match a reference's loudness when it's off-spec). Then put both sets of contact sheets side by side and judge the feel, not just the numbers. Finish with the jury review from `narrated-explainer`.

## Reading rules (what separates a clone from a costume)

1. **Look for conditions, not constants.** Editors run rules like "lowercase sans while the face is on screen, serif caps when a graphic takes over". Catch the switch and what triggers it, or the clone feels wrong at once.
2. **Count what changes inside shots.** Perceived pace is cuts plus builds. A clone that matches cuts but not builds feels slow next to the original.
3. **One signature move, once.** Used once it is a signature; repeated it becomes a gimmick.
4. **Name every device and give it a job.** "White serif on black" describes; "the authority card, used when a claim must land as fact" can be deployed on lines the reference never had.
5. **Pace by section.** Measure the hook, body and ending separately; an average of 2 cuts/s can hide a 4 cuts/s hook and a slow middle.
6. **Sound is half the style.** Note where hits land against cuts and builds, and how the music thins out under key lines.
7. **Graphics are inspiration, not assets.** Take the job, the timing and the motion feel of each graphic; redraw it in NNHC's look. Never trace their artwork, reuse their icons, fonts that are part of their brand, colour scheme as a whole, or animated logo. Test: show our intro to someone who knows the reference; if they name the other channel, change palette, type and drawing style until they don't.

## Setup

```bash
pip install scenedetect opencv-python-headless numpy soundfile pyloudnorm librosa essentia   # cloud: add --break-system-packages; laptop: essentia only in WSL (librosa fallback, check for double tempo)
```
The scanner needs `ffmpeg` and `ffprobe` on PATH (FFmpeg 6 or 7). Save the script below as `style_scan.py` in the project.

```python
#!/usr/bin/env python3
"""style_scan.py - measure a video's editing style into evidence/ + report.json.

Usage:
  python style_scan.py VIDEO OUTDIR                 # scan one video
  python style_scan.py --compare REF.json OURS.json # side-by-side numbers

Needs: ffmpeg/ffprobe on PATH, numpy, opencv, scenedetect, soundfile/librosa
(Essentia used for tempo when installed), pyloudnorm.
"""
import json, os, subprocess, sys
import numpy as np, cv2


def sh(cmd):
    return subprocess.run(cmd, capture_output=True, text=True, check=True).stdout


def probe(path):
    d = json.loads(sh(['ffprobe', '-v', 'error', '-show_streams', '-show_format', '-of', 'json', path]))
    v = next(s for s in d['streams'] if s['codec_type'] == 'video')
    num, den = map(int, v['r_frame_rate'].split('/'))
    return dict(w=int(v['width']), h=int(v['height']), fps=round(num / den, 3),
                dur=round(float(d['format']['duration']), 2),
                audio=any(s['codec_type'] == 'audio' for s in d['streams']))


def cuts(path, fps):
    """Hard cuts via PySceneDetect's adaptive detector (soft transitions are found in builds())."""
    from scenedetect import open_video, SceneManager
    from scenedetect.detectors import AdaptiveDetector
    sm = SceneManager(); sm.add_detector(AdaptiveDetector())
    sm.detect_scenes(open_video(path))
    return {'hard': [round(s[0].get_seconds(), 2) for s in sm.get_scene_list()][1:]}


def shot_stats(path, bounds, fps):
    """Per shot: length, brightness, contrast, saturation, 3 dominant colours, camera move."""
    cap = cv2.VideoCapture(path); res = []
    for a, b in zip(bounds[:-1], bounds[1:]):
        mids = [a + (b - a) * f for f in (0.25, 0.5, 0.75)]
        frames = []
        for t in mids:
            cap.set(cv2.CAP_PROP_POS_MSEC, t * 1000); ok, f = cap.read()
            if ok: frames.append(cv2.resize(f, (320, round(320 * f.shape[0] / f.shape[1]))))
        if not frames: continue
        f = frames[len(frames) // 2]
        hsv = cv2.cvtColor(f, cv2.COLOR_BGR2HSV); g = cv2.cvtColor(f, cv2.COLOR_BGR2GRAY)
        px = f.reshape(-1, 3).astype(np.float32)
        _, lab, cen = cv2.kmeans(px, 3, None, (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 10, 1), 2, cv2.KMEANS_PP_CENTERS)
        share = np.bincount(lab.ravel(), minlength=3) / lab.size
        cols = ['#%02x%02x%02x' % tuple(int(c) for c in cen[i][::-1]) for i in np.argsort(-share)]
        move = 'static'
        if len(frames) >= 2:
            g0, g1 = (cv2.cvtColor(x, cv2.COLOR_BGR2GRAY) for x in (frames[0], frames[-1]))
            fl = cv2.calcOpticalFlowFarneback(g0, g1, None, 0.5, 3, 15, 3, 5, 1.2, 0)
            h, w = g0.shape; yy, xx = np.mgrid[0:h, 0:w]
            mx, my = fl[..., 0].mean(), fl[..., 1].mean()
            div = ((fl[..., 0] * (xx - w / 2) + fl[..., 1] * (yy - h / 2)) / (np.hypot(xx - w / 2, yy - h / 2) + 1)).mean()
            mag = np.hypot(fl[..., 0], fl[..., 1]).mean()
            if mag > 0.6:
                move = 'push-in' if div > 0.4 else 'pull-out' if div < -0.4 else ('pan' if abs(mx) >= abs(my) else 'tilt') if np.hypot(mx, my) > 0.5 else 'busy (subject motion)'
            elif mag > 0.15:
                move = 'slow drift'
        res.append(dict(start=round(a, 2), len=round(b - a, 2), bright=round(g.mean() / 255, 3),
                        contrast=round(g.std() / 255, 3), sat=round(hsv[..., 1].mean() / 255, 3),
                        colours=cols, move=move))
    return res


def builds(path, bounds):
    """Changes inside shots (text popping on, elements entering): spikes in frame difference away from cuts.
    Also soft transitions: dips through dark (fade out/in) relative to the surrounding 3 s."""
    cap = cv2.VideoCapture(path); fps = cap.get(5) or 30; prev = None; diffs = []; lum = []
    step = max(1, round(fps / 10))  # 10 samples per second
    k = 0
    while True:
        ok = cap.grab()
        if not ok: break
        if k % step == 0:
            _, f = cap.retrieve(); g = cv2.cvtColor(cv2.resize(f, (160, 90)), cv2.COLOR_BGR2GRAY).astype(np.float32)
            lum.append((k / fps, float(np.percentile(g, 99))))
            if prev is not None: diffs.append((k / fps, float(np.abs(g - prev).mean())))
            prev = g
        k += 1
    if not diffs: return [], []
    v = np.array([d for _, d in diffs]); thr = max(np.median(v) * 4, 3.0)
    hits, last = [], -1
    for t, d in diffs:
        if d > thr and t - last > 0.3 and all(abs(t - c) > 0.25 for c in bounds):
            hits.append(round(t, 2)); last = t
    lt = np.array([t for t, _ in lum]); lv = np.array([l for _, l in lum]); soft = []
    for i in range(1, len(lv) - 1):
        w = lv[(lt > lt[i] - 1.5) & (lt < lt[i] + 1.5)]
        side = min(np.interp(lt[i] - 0.6, lt, lv), np.interp(lt[i] + 0.6, lt, lv))
        if lv[i] <= lv[i - 1] and lv[i] <= lv[i + 1] and lv[i] < 0.35 * min(np.median(w), side) and 0.5 < lt[i] < lt[-1] - 0.5 \
                and all(abs(lt[i] - c) > 0.3 for c in bounds) and (not soft or lt[i] - soft[-1] > 1):
            soft.append(round(float(lt[i]), 2))
    return hits, soft


def audio_stats(path, ev):
    wav = os.path.join(ev, 'audio.wav')
    sh(['ffmpeg', '-v', 'error', '-y', '-i', path, '-vn', '-ac', '2', '-ar', '44100', wav])
    import soundfile as sf, pyloudnorm as pyln
    x, sr = sf.read(wav, always_2d=True)
    out = dict(lufs=round(pyln.Meter(sr).integrated_loudness(x), 1),
               peak_db=round(20 * np.log10(np.abs(x).max() + 1e-9), 1))
    mono = x.mean(1).astype(np.float32)
    rms = [float(np.sqrt((mono[i:i + sr] ** 2).mean())) for i in range(0, len(mono), sr)]
    out['energy_per_s_db'] = [round(20 * np.log10(r + 1e-9), 1) for r in rms]
    try:
        import essentia.standard as es
        bpm, beats, conf, _, _ = es.RhythmExtractor2013(method='multifeature')(mono)
        out.update(bpm=round(float(bpm), 1), bpm_conf=round(float(conf), 2), beats=[round(float(b), 2) for b in beats], tempo_by='essentia')
    except Exception:
        import librosa
        t, b = librosa.beat.beat_track(y=mono, sr=sr)
        out.update(bpm=round(float(np.atleast_1d(t)[0]), 1), beats=[round(float(s), 2) for s in librosa.frames_to_time(b, sr=sr)], tempo_by='librosa (check for double tempo)')
    sh(['ffmpeg', '-v', 'error', '-y', '-i', wav, '-lavfi', 'showspectrumpic=s=1600x500:legend=1', os.path.join(ev, 'spectrogram.png')])
    sh(['ffmpeg', '-v', 'error', '-y', '-i', wav, '-lavfi', 'showwavespic=s=1600x240:split_channels=0', '-frames:v', '1', os.path.join(ev, 'waveform.png')])
    return out


def sheets(path, ev, bounds):
    sh(['ffmpeg', '-v', 'error', '-y', '-i', path, '-vf', 'fps=2,scale=360:-2,tile=5x4:padding=4', os.path.join(ev, 'sheet_%02d.jpg')])
    os.makedirs(os.path.join(ev, 'cuts'), exist_ok=True)
    cap = cv2.VideoCapture(path)
    for i, t in enumerate(bounds[:-1]):
        cap.set(cv2.CAP_PROP_POS_MSEC, (t + 0.05) * 1000); ok, f = cap.read()
        if ok: cv2.imwrite(os.path.join(ev, 'cuts', f'shot_{i + 1:03d}_{t:07.2f}s.jpg'), cv2.resize(f, (480, round(480 * f.shape[0] / f.shape[1]))))


def scan(path, out):
    ev = os.path.join(out, 'evidence'); os.makedirs(ev, exist_ok=True)
    p = probe(path); c = cuts(path, p['fps'])
    bl, soft = builds(path, c['hard'])
    bounds = [0.0] + sorted(c['hard'] + soft) + [p['dur']]   # shots split at hard cuts and fades
    shots = shot_stats(path, bounds, p['fps'])
    lens = np.array([s['len'] for s in shots]) if shots else np.array([p['dur']])
    third = p['dur'] / 3
    rep = dict(file=os.path.basename(path), **p,
               cuts=dict(hard=c['hard'], soft=soft,
                         per_s=round(len(c['hard']) / p['dur'], 3), shots_per_s=round((len(bounds) - 1) / p['dur'], 3),
                         shot_len=dict(mean=round(lens.mean(), 2), median=round(float(np.median(lens)), 2),
                                       min=round(lens.min(), 2), max=round(lens.max(), 2)),
                         by_third=[sum(1 for t in c['hard'] if k * third <= t < (k + 1) * third) for k in range(3)]),
               builds=bl, shots=shots,
               look=dict(bright=round(float(np.mean([s['bright'] for s in shots])), 3) if shots else None,
                         sat=round(float(np.mean([s['sat'] for s in shots])), 3) if shots else None,
                         moves={m: sum(1 for s in shots if s['move'] == m) for m in {s['move'] for s in shots}}))
    rep['builds_per_s'] = round(len(rep['builds']) / p['dur'], 3)
    rep['changes_per_s'] = round(rep['cuts']['per_s'] + rep['builds_per_s'], 3)
    if p['audio']: rep['audio'] = audio_stats(path, ev)
    sheets(path, ev, bounds)
    if p['audio'] and rep['audio'].get('beats') and c['hard']:
        beats = np.array(rep['audio']['beats'])
        rep['cuts']['on_beat_share'] = round(float(np.mean([np.abs(beats - t).min() < 0.08 for t in c['hard']])), 2)
    json.dump(rep, open(os.path.join(out, 'report.json'), 'w'), indent=1)
    a = rep.get('audio', {})
    print(f"{p['w']}x{p['h']} {p['fps']}fps {p['dur']}s | {len(c['hard'])} hard cuts ({rep['cuts']['per_s']}/s), "
          f"{len(rep['cuts']['soft'])} soft, shot median {rep['cuts']['shot_len']['median']}s | "
          f"{len(rep['builds'])} in-shot builds -> {rep['changes_per_s']} changes/s | "
          f"bright {rep['look']['bright']} sat {rep['look']['sat']} moves {rep['look']['moves']} | "
          f"{a.get('lufs')} LUFS, {a.get('bpm')} BPM ({a.get('tempo_by')}), on-beat cuts {rep['cuts'].get('on_beat_share')}")


def compare(ref, ours):
    r, o = json.load(open(ref)), json.load(open(ours))
    rows = [('length s', 'dur'), ('hard cuts / s', ('cuts', 'per_s')), ('median shot s', ('cuts', 'shot_len', 'median')),
            ('builds / s', 'builds_per_s'), ('changes / s', 'changes_per_s'), ('brightness', ('look', 'bright')),
            ('saturation', ('look', 'sat')), ('LUFS', ('audio', 'lufs')), ('BPM', ('audio', 'bpm')), ('cuts on beat', ('cuts', 'on_beat_share'))]
    def get(d, k):
        for p in (k if isinstance(k, tuple) else (k,)):
            d = d.get(p) if isinstance(d, dict) else None
        return d
    print(f"{'':16}{'reference':>12}{'ours':>12}")
    for name, k in rows:
        print(f"{name:16}{str(get(r, k)):>12}{str(get(o, k)):>12}")


if __name__ == '__main__':
    if sys.argv[1] == '--compare': compare(sys.argv[2], sys.argv[3])
    else: scan(sys.argv[1], sys.argv[2])
```

End of SKILL.md
