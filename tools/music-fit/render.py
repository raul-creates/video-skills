"""Render an arrangement of a song's stems to a music bus that fits the picture exactly.

usage: python render.py <arrangement.json> <out_dir>

Writes out_dir/music.wav (48 kHz float, exactly N = round(video_duration*48000) stereo frames,
ReelCue's bus format), out_dir/stems/<stem>.wav (each stem as placed, for revisions) and
out_dir/render_report.json (where each source bar landed, stretch ratios, warnings).

arrangement.json:
{
  "song": "song.json",              # from analyze_song.py
  "video": "in/target.mp4",         # sets N (or "duration": seconds)
  "xfade_ms": 30,                   # crossfade at segment joins (incoming is full on the downbeat)
  "fade_out": 2.0,                  # seconds, at the end of the picture (0 = hard end)
  "segments": [
    {"at": 0.289, "src_bar": 0, "stems": {"other": 0}, "fade_in": 1.5, "note": "S01 intro"},
    {"at": 13.333, "src_bar": 6, "fit": "stretch", "stems": {"*": 0, "bass": -4}},
    ...
  ],
  "ramps": [{"stem": "drums", "t0": 18.5, "t1": 19.0, "from_db": -60, "to_db": 0}]
}
segment fields:
  at          video time (s) where the segment's source downbeat lands
  src_bar     source bar index (song.json bars); or "src_t" in seconds; plus optional "src_beats" offset
  stems       {stem: gain_db}; "*" sets all; stems not named are muted
  fit         "cut" (default): native tempo, cut at the next segment
              "stretch": time-stretch (rubberband) so a whole number of beats fills the span
              "beats": N  -> exactly N beats fill the span (stretched)
  pickup_beats  start this many beats before `at` (a fill or pickup), fading in over it
  fade_in     seconds of fade-in from the segment start
"""
import argparse, json, subprocess, tempfile, os
from pathlib import Path
import numpy as np, soundfile as sf
from common import load_audio, video_duration, SR

MAX_STRETCH = 0.06   # warn beyond +-6 %


def stretch(x, ratio):
    """Time-stretch stereo audio by `ratio` (output length = len/ratio) with FFmpeg rubberband."""
    if abs(ratio - 1) < 1e-4:
        return x
    with tempfile.TemporaryDirectory() as d:
        a, b = os.path.join(d, 'a.wav'), os.path.join(d, 'b.wav')
        sf.write(a, x, SR, subtype='FLOAT')
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', a, '-af', f'rubberband=tempo={ratio:.6f}:transients=crisp',
                        '-c:a', 'pcm_f32le', b], check=True)
        y, _ = sf.read(b, dtype='float32', always_2d=True)
    return y


def ramp(n, a, b):
    return np.linspace(a, b, max(n, 0), dtype=np.float32)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('arrangement', type=Path)
    ap.add_argument('out', type=Path)
    a = ap.parse_args()
    base = a.arrangement.parent
    arr = json.loads(a.arrangement.read_text('utf-8'))
    song = json.loads((base / arr['song']).read_text('utf-8'))
    dur = video_duration(base / arr['video']) if 'video' in arr else float(arr['duration'])
    N = round(dur * SR)
    beat = song['beat_s']
    names = [k for k, v in song['stems'].items() if not v['silent']]
    src = {k: load_audio(song['stems'][k]['path']) for k in names}
    src_n = max(len(x) for x in src.values())
    buses = {k: np.zeros((N, 2), np.float32) for k in names}
    xf = int(arr.get('xfade_ms', 30) * SR / 1000)
    segs = sorted(arr['segments'], key=lambda s: s['at'])
    report, warns = [], []

    for j, s in enumerate(segs):
        at = float(s['at'])
        end = float(segs[j + 1]['at']) if j + 1 < len(segs) else dur
        if end <= at:
            raise SystemExit(f'segment {j}: next segment starts before it')
        s_t = float(s['src_t']) if 'src_t' in s else song['bars'][s['src_bar']]['t']
        s_t += float(s.get('src_beats', 0)) * beat
        span = end - at
        fit = s.get('fit', 'cut')
        if fit == 'cut':
            ratio = 1.0
        else:
            nb = int(s['beats']) if 'beats' in s else max(1, round(span / beat))
            if fit == 'beats' and 'beats' not in s:
                raise SystemExit(f'segment {j}: fit "beats" needs "beats": N')
            ratio = (nb * beat) / span            # >1 = faster
            if abs(ratio - 1) > MAX_STRETCH:
                warns.append(f'segment {j} at {at:.3f}: stretch {ratio:.3f} beyond +-{MAX_STRETCH:.0%}')
        pick = float(s.get('pickup_beats', 0)) * beat / ratio   # output seconds before `at`
        pre = max(pick, xf / SR)                                  # pre-roll for pickup or crossfade
        tail = 1.5 * xf / SR if j + 1 < len(segs) else 0.0        # overlap into the next segment
        out0, out1 = at - pre, min(end + tail, dur)
        src0 = s_t - pre * ratio
        src1 = s_t + (out1 - at) * ratio
        gains = s.get('stems', {'*': 0})
        level = {k: gains.get(k, gains.get('*')) for k in names}
        for k in names:
            if level[k] is None:
                continue
            i0, i1 = int(round(src0 * SR)), int(round(src1 * SR))
            seg = np.zeros((i1 - i0, 2), np.float32)
            lo, hi = max(i0, 0), min(i1, src_n)
            if hi > lo:
                seg[lo - i0:hi - i0] = src[k][lo:hi]
            seg = stretch(seg, ratio)
            o0 = int(round(out0 * SR))
            o1 = o0 + len(seg)
            # trim to the picture and to the exact planned span
            want = int(round(out1 * SR)) - o0
            seg = seg[:want] if len(seg) >= want else np.pad(seg, ((0, want - len(seg)), (0, 0)))
            env = np.ones(len(seg), np.float32) * 10 ** (level[k] / 20)
            # fade in: pickup or crossfade before the downbeat, plus optional musical fade_in
            npre = int(round(pre * SR))
            if j > 0 or pick > 0:
                env[:npre] *= np.sin(ramp(npre, 0, np.pi / 2)) if pick == 0 else ramp(npre, 0, 1)
            fi = int(float(s.get('fade_in', 0)) * SR)
            if fi:
                env[:fi] *= ramp(fi, 0, 1) ** 2
            # fade out into the next segment (equal power)
            if j + 1 < len(segs):
                nxt_pre = max(float(segs[j + 1].get('pickup_beats', 0)) * beat, xf / SR)
                f0 = int(round((end - nxt_pre - out0) * SR))
                f0 = max(0, min(f0, len(seg)))
                env[f0:] *= np.cos(ramp(len(seg) - f0, 0, np.pi / 2))
            if o0 < 0:
                seg, env, o0 = seg[-o0:], env[-o0:], 0
            n = min(len(seg), N - o0)
            buses[k][o0:o0 + n] += seg[:n] * env[:n, None]
        report.append({'segment': j, 'note': s.get('note', ''), 'at': at, 'end': round(end, 4),
                       'src_t': round(s_t, 4), 'src_bar': s.get('src_bar'), 'fit': fit, 'stretch': round(ratio, 4),
                       'beats_in_span': round(span * ratio / beat, 3), 'stems': {k: v for k, v in level.items() if v is not None}})

    for r in arr.get('ramps', []):
        k = r['stem']
        i0, i1 = int(r['t0'] * SR), int(r['t1'] * SR)
        g = np.ones(N, np.float32)
        g[:i0] = 10 ** (r['from_db'] / 20)
        g[i0:i1] = 10 ** (ramp(i1 - i0, r['from_db'], r['to_db']) / 20)
        g[i1:] = 10 ** (r.get('after_db', r['to_db']) / 20) if r.get('hold', True) else 1
        buses[k] *= g[:, None]

    music = sum(buses.values())
    fo = int(float(arr.get('fade_out', 0)) * SR)
    if fo:
        music[-fo:] *= (ramp(fo, 1, 0) ** 2)[:, None]
        for k in buses:
            buses[k][-fo:] *= (ramp(fo, 1, 0) ** 2)[:, None]
    peak = float(np.abs(music).max())
    if peak > 0.98:   # keep headroom; mixing stages set the real level
        music *= 0.98 / peak
        for k in buses:
            buses[k] *= 0.98 / peak
    a.out.mkdir(parents=True, exist_ok=True)
    (a.out / 'stems').mkdir(exist_ok=True)
    sf.write(a.out / 'music.wav', music, SR, subtype='FLOAT')
    for k, x in buses.items():
        sf.write(a.out / 'stems' / f'{k}.wav', x, SR, subtype='FLOAT')
    rep = {'N': N, 'duration': dur, 'bpm': song['bpm'], 'segments': report, 'warnings': warns,
           'peak_db': round(20 * np.log10(peak + 1e-12), 2)}
    (a.out / 'render_report.json').write_text(json.dumps(rep, indent=1, ensure_ascii=False), 'utf-8')
    for r in report:
        print(f"seg {r['segment']} {r['at']:7.3f}-{r['end']:7.3f}  src {r['src_t']:7.3f}  x{r['stretch']:.4f}  "
              f"{r['beats_in_span']:.2f} beats  {r['note']}")
    for w in warns:
        print('WARNING', w)
    print(f"{a.out / 'music.wav'}: {N} frames, peak {rep['peak_db']} dBFS")


if __name__ == '__main__':
    main()
