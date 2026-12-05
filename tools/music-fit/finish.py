"""Mix music-fit's bus with voice and effects, then master and mux onto the picture.

usage: python finish.py <video.mp4> <render_dir> <out_dir> --cues cues.json
                        [--voice voice.wav [--voice-offset S] [--voice-raw]] [--fx fx.wav [--fx-offset S]]
                        [--under-voice -20] [--duck -9] [--lufs -14] [--engine auto|reelcue|own]

1. Builds a ReelCue-format folder (out_dir/bus): music.wav, voice.wav, fx.wav (48 kHz, exactly N
   stereo frames) and mix.json (speech intervals, duck_db, lufs, ceiling).
2. Sets the music level by measurement: while the voice speaks the ducked music sits `under-voice`
   dB under it (Raul's rule: ~20 dB under the voice, ~11 dB under in the gaps -> duck -9).
3. Finishes with ReelCue's `cue.py finish` when ReelCue is installed (read-only use), otherwise with
   its own equivalent (same ducking, pyloudnorm to target, true-peak-safe limiter, video copied).
Outputs out_dir/full.mp4, full.wav, music.mp4, music.wav and out_dir/levels.json.
"""
import argparse, json, os, subprocess, sys
from pathlib import Path
import numpy as np, soundfile as sf
from common import load_audio, video_duration, SR

# ReelCue next to this folder (studio/_music-fit and studio/_reelcue), or REELCUE_DIR
DEFAULT_REELCUE = Path(os.environ.get('REELCUE_DIR', Path(__file__).resolve().parent.parent / '_reelcue'))


def fit_len(x, n):
    return x[:n] if len(x) >= n else np.pad(x, ((0, n - len(x)), (0, 0)))


def speech_mask(speech, n, pad=(0.22, 0.28)):
    m = np.zeros(n, bool)
    for s in speech:
        m[max(0, int((s['start'] - pad[0]) * SR)):min(n, int((s['end'] + pad[1]) * SR))] = True
    return m


def active_db(x, mask):
    """RMS (dB) of the louder half of 50 ms blocks inside mask: level while actually sounding."""
    if not mask.any():
        return None
    m = x.mean(1)[mask]
    b = 2400
    blocks = np.sqrt(np.mean(m[:len(m) // b * b].reshape(-1, b) ** 2, axis=1) + 1e-12)
    blocks = blocks[blocks > np.median(blocks)] if len(blocks) > 3 else blocks
    return float(20 * np.log10(np.mean(blocks) + 1e-12))


def duck(music, speech, duck_db):   # same envelope as ReelCue's arrange.duck_for_dialogue
    env = np.where(speech_mask(speech, len(music)), duck_db, 0.0)
    win = int(0.08 * SR)
    env = np.convolve(env, np.ones(win) / win, mode='same')
    return music * (10 ** (env / 20))[:, None]


def own_finish(video, bus, out, plan):
    import pyloudnorm as pyln
    from scipy.signal import resample_poly
    from scipy.ndimage import maximum_filter1d, uniform_filter1d
    load = lambda k: sf.read(bus / f'{k}.wav', always_2d=True, dtype='float64')[0]
    music = load('music')
    full = duck(music, plan['speech'], plan['duck_db']) + load('fx') + load('voice')
    meter = pyln.Meter(SR)
    ceil = 10 ** (plan['ceiling'] / 20)

    def tp_limit(x):
        for _ in range(3):
            up = np.abs(resample_poly(x, 4, 1, axis=0)).max(1)
            env = up.reshape(-1, 4).max(1)[:len(x)]
            if env.max() <= ceil:
                break
            env = uniform_filter1d(maximum_filter1d(env, 97), 49)
            x = x * np.minimum(1, ceil / np.maximum(env, 1e-9))[:, None]
        return x
    out.mkdir(parents=True, exist_ok=False)
    rep = {}
    for name, x in [('music', music), ('full', full)]:
        for _ in range(3):
            x = tp_limit(x * 10 ** ((plan['lufs'] - meter.integrated_loudness(x)) / 20))
        sf.write(out / f'{name}.wav', x, SR, subtype='PCM_24')
        subprocess.run(['ffmpeg', '-n', '-v', 'error', '-i', str(video), '-i', str(out / f'{name}.wav'), '-map', '0:v:0',
                        '-map', '1:a:0', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart',
                        str(out / f'{name}.mp4')], check=True)
        rep[name] = {'lufs_wav': round(meter.integrated_loudness(x), 2)}
    return {'encoded_audio': rep, 'engine': 'own'}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('video', type=Path)
    ap.add_argument('render_dir', type=Path)
    ap.add_argument('out', type=Path)
    ap.add_argument('--cues', type=Path, required=True)
    ap.add_argument('--voice', type=Path)
    ap.add_argument('--voice-offset', type=float, default=0.0, help='voice file time at video t=0')
    ap.add_argument('--voice-raw', action='store_true', help='apply the 4d voice chain (HPF, shelf, compressor)')
    ap.add_argument('--fx', type=Path)
    ap.add_argument('--fx-offset', type=float, default=0.0)
    ap.add_argument('--fx-under-voice-peak', type=float, default=9.0)
    ap.add_argument('--under-voice', type=float, default=-20.0)
    ap.add_argument('--duck', type=float, default=-9.0)
    ap.add_argument('--lufs', type=float, default=-14.0)
    ap.add_argument('--ceiling', type=float, default=-1.35)
    ap.add_argument('--engine', choices=['auto', 'reelcue', 'own'], default='auto')
    ap.add_argument('--reelcue', type=Path, default=DEFAULT_REELCUE)
    a = ap.parse_args()

    N = round(video_duration(a.video) * SR)
    cues = json.loads(a.cues.read_text('utf-8'))
    speech = [{'start': s['start'], 'end': s['end']} for s in cues['speech']]
    music = fit_len(sf.read(a.render_dir / 'music.wav', always_2d=True, dtype='float32')[0], N)
    voice = np.zeros((N, 2), np.float32)
    if a.voice:
        v = load_audio(a.voice)[int(round(a.voice_offset * SR)):]
        v = fit_len(v, N)
        if a.voice_raw:
            from pedalboard import Pedalboard, HighpassFilter, LowShelfFilter, Compressor
            v = Pedalboard([HighpassFilter(80), LowShelfFilter(cutoff_frequency_hz=200, gain_db=-2),
                            Compressor(threshold_db=-20, ratio=3, attack_ms=5, release_ms=120)])(v.T.copy(), SR).T
            v = np.repeat(v.mean(1, keepdims=True), 2, 1)
        voice = v.astype(np.float32)
    fx = np.zeros((N, 2), np.float32)
    if a.fx:
        f = fit_len(load_audio(a.fx)[int(round(a.fx_offset * SR)):], N)
        if np.abs(f).max() > 0 and np.abs(voice).max() > 0:
            f *= np.abs(voice).max() * 10 ** (-a.fx_under_voice_peak / 20) / np.abs(f).max()
        fx = f.astype(np.float32)

    # music level by measurement
    mask = speech_mask(speech, N)
    levels = {'rule': f'music {a.under_voice} dB under the voice while it speaks, duck {a.duck} dB'}
    vdb = active_db(voice, mask) if a.voice else None
    mdb = active_db(music, mask) if mask.any() else None
    if vdb is not None and mdb is not None:
        g = (vdb + a.under_voice) - (mdb + a.duck)
        music *= 10 ** (g / 20)
        gaps = ~mask & (np.abs(music).max(1) > 1e-4)
        levels.update(voice_active_db=round(vdb, 1), music_gain_db=round(g, 1),
                      music_under_voice_while_speaking_db=round(active_db(music, mask) + a.duck - vdb, 1),
                      music_under_voice_in_gaps_db=round(active_db(music, gaps) - vdb, 1) if gaps.any() else None)
    else:
        levels['note'] = 'no voice or no speech intervals: music level left as rendered'
    peak = max(np.abs(music).max(), np.abs(voice + fx + music).max())
    if peak > 0.99:   # keep every bus below full scale; the finish stage sets the final loudness
        for x in (music, voice, fx):
            x *= 0.99 / peak

    bus = a.out / 'bus'
    bus.mkdir(parents=True, exist_ok=True)
    for k, x in [('music', music), ('voice', voice), ('fx', fx)]:
        sf.write(bus / f'{k}.wav', x, SR, subtype='FLOAT')
    plan = {'speech': speech, 'duck_db': a.duck, 'lufs': a.lufs, 'ceiling': a.ceiling}
    (bus / 'mix.json').write_text(json.dumps(plan, indent=1), 'utf-8')

    final = a.out / 'final'
    use_rc = a.engine == 'reelcue' or (a.engine == 'auto' and (a.reelcue / 'scripts' / 'cue.py').exists())
    if use_rc:
        r = subprocess.run([sys.executable, str(a.reelcue / 'scripts' / 'cue.py'), 'finish', str(a.video), str(bus), str(final)],
                           capture_output=True, text=True)
        if r.returncode:
            raise SystemExit(r.stderr)
        result = json.loads(r.stdout)
        result['engine'] = f'reelcue:{a.reelcue}'
    else:
        result = own_finish(a.video, bus, final, plan)
    result['levels'] = levels
    (a.out / 'levels.json').write_text(json.dumps(result, indent=1), 'utf-8')
    print(json.dumps({'engine': result['engine'], 'levels': levels,
                      'encoded': {k: {kk: v.get(kk) for kk in ('input_i', 'input_tp', 'lufs_wav') if kk in v}
                                  for k, v in result['encoded_audio'].items()}}, indent=1))


if __name__ == '__main__':
    main()
