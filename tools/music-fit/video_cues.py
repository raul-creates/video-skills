"""Collect the picture's cue points (cuts) and speech intervals into cues.json.

usage: python video_cues.py <video.mp4> <cues.json> [--timeline timeline.json] [--srt subs.srt]
                            [--reelcue DIR] [--scene 0.3]

Cut sources, best first:
  --timeline  a Remotion/project timeline with shots {from,to} in frames and fps (exact cuts)
  ReelCue     its video_analyzer.py, if installed (read-only use; default: a _reelcue folder next to this one, or REELCUE_DIR)
  FFmpeg      scene detection (select='gt(scene,X)')
Speech: lines from the timeline, or an SRT. Without either, speech stays empty (say so).
"""
import argparse, json, os, re, subprocess, sys
from pathlib import Path
from common import video_duration

# ReelCue next to this folder (studio/_music-fit and studio/_reelcue), or REELCUE_DIR
DEFAULT_REELCUE = Path(os.environ.get('REELCUE_DIR', Path(__file__).resolve().parent.parent / '_reelcue'))


def from_timeline(path, dur):
    d = json.loads(Path(path).read_text('utf-8'))
    fps = d['fps']
    cuts, speech, shots = [], [], []
    for s in d['shots']:
        t0, t1 = s['from'] / fps, s['to'] / fps
        if t0 >= dur - 1e-3:
            break
        shots.append({'id': s.get('id'), 'start': round(t0, 4), 'end': round(min(t1, dur), 4)})
        if t0 > 1e-3:
            cuts.append({'t': round(t0, 4), 'kind': 'shot', 'label': s.get('id', '')})
        for ln in s.get('lines', []):
            a, b = ln['from'] / fps, ln['to'] / fps
            if a < dur:
                speech.append({'start': round(a, 3), 'end': round(min(b, dur), 3), 'text': ln.get('text', '')})
    return cuts, speech, shots


def from_reelcue(video, rc_dir):
    sys.path.insert(0, str(rc_dir / 'scripts'))
    import video_analyzer   # ReelCue, used as is
    prof = video_analyzer.analyze_video(str(video))
    return [{'t': e['t'], 'kind': e['kind'], 'diff': e['diff']} for e in prof['motion']['events']]


def from_ffmpeg(video, thr):
    r = subprocess.run(['ffmpeg', '-hide_banner', '-i', str(video), '-vf', f"select='gt(scene,{thr})',showinfo",
                        '-an', '-f', 'null', '-'], capture_output=True, text=True, errors='replace')
    return [{'t': round(float(m), 3), 'kind': 'hard_cut'} for m in re.findall(r'pts_time:([\d.]+)', r.stderr)]


def from_srt(path):
    txt = Path(path).read_text('utf-8-sig')
    ts = lambda h, m, s, ms: int(h) * 3600 + int(m) * 60 + int(s) + int(ms) / 1000
    out = []
    for blk in re.split(r'\n\s*\n', txt.strip()):
        m = re.search(r'(\d+):(\d+):(\d+)[,.](\d+)\s*-->\s*(\d+):(\d+):(\d+)[,.](\d+)', blk)
        if m:
            g = m.groups()
            out.append({'start': round(ts(*g[:4]), 3), 'end': round(ts(*g[4:]), 3),
                        'text': ' '.join(blk.splitlines()[2:]).strip()})
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('video', type=Path)
    ap.add_argument('out', type=Path)
    ap.add_argument('--timeline', type=Path)
    ap.add_argument('--srt', type=Path)
    ap.add_argument('--reelcue', type=Path, default=DEFAULT_REELCUE)
    ap.add_argument('--scene', type=float, default=0.3)
    a = ap.parse_args()
    dur = video_duration(a.video)
    out = {'video': str(a.video), 'duration': round(dur, 4), 'cuts': [], 'speech': [], 'shots': [], 'sources': {}}
    if a.timeline:
        out['cuts'], out['speech'], out['shots'] = from_timeline(a.timeline, dur)
        out['sources']['cuts'] = out['sources']['speech'] = f'timeline:{a.timeline}'
    if (a.reelcue / 'scripts' / 'video_analyzer.py').exists():
        out['visual_events'] = from_reelcue(a.video, a.reelcue)
        out['sources']['visual_events'] = f'reelcue:{a.reelcue}'
    else:
        out['visual_events'] = from_ffmpeg(a.video, a.scene)
        out['sources']['visual_events'] = f'ffmpeg scene>{a.scene}'
    if not out['cuts']:
        out['cuts'] = [e for e in out['visual_events'] if e['kind'] == 'hard_cut']
        out['sources']['cuts'] = out['sources']['visual_events']
    if a.srt:
        out['speech'] = from_srt(a.srt)
        out['sources']['speech'] = f'srt:{a.srt}'
    if not out['speech']:
        out['sources']['speech'] = 'none (no timeline lines or SRT: speech unknown, not silent)'
    a.out.write_text(json.dumps(out, indent=1, ensure_ascii=False), 'utf-8')
    print(f"{a.out}: {dur:.3f} s, {len(out['cuts'])} cuts ({out['sources']['cuts']}), "
          f"{len(out['speech'])} speech lines, {len(out['visual_events'])} visual events")
    for c in out['cuts']:
        print(f"  cut {c['t']:7.3f}  {c.get('label', c['kind'])}")


if __name__ == '__main__':
    main()
