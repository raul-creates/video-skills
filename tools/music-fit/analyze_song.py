"""Analyze a song given as stems: tempo, beats, downbeats, bars, per-bar stem energy, sections.

usage: python analyze_song.py <stems_dir> <song.json> [--meter 4]

Beats come from the drum stem when there is one (cleanest onsets), else the full mix.
Downbeats: the beat phase (mod meter) with the strongest low-end accent plus harmonic change.
Sections: novelty on bar-level features (stem energies, chroma, timbre), snapped to 4-bar
boundaries, labelled A/B/C... by similarity, with energy and active stems per section.
This is a librosa estimate; allin1 (run in WSL) gives functional labels when needed.
"""
import argparse, json
from pathlib import Path
import numpy as np, librosa
from scipy.ndimage import median_filter
from scipy.signal import find_peaks
from common import list_stems, load_audio, SR

AN_SR = 22050
HOP = 512


def mono22(x):
    return librosa.resample(x.mean(1), orig_sr=SR, target_sr=AN_SR, res_type='soxr_hq')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('stems_dir', type=Path)
    ap.add_argument('out', type=Path)
    ap.add_argument('--meter', type=int, default=4)
    a = ap.parse_args()
    M = a.meter

    stems = list_stems(a.stems_dir)
    audio = {k: load_audio(v['path']) for k, v in stems.items()}
    n = max(len(x) for x in audio.values())
    audio = {k: np.pad(x, ((0, n - len(x)), (0, 0))) for k, x in audio.items()}
    for k, x in audio.items():
        peak = float(np.abs(x).max())
        stems[k]['peak_db'] = round(20 * np.log10(peak + 1e-12), 1)
        stems[k]['silent'] = peak < 10 ** (-60 / 20)
    live = [k for k in stems if not stems[k]['silent']]
    mix = sum(audio[k] for k in live)
    y_mix = mono22(mix)
    by_role = {stems[k]['role']: k for k in live}

    # --- beats -------------------------------------------------------------------------
    y_beat = mono22(audio[by_role['drums']]) if 'drums' in by_role else y_mix
    onset = librosa.onset.onset_strength(y=y_beat, sr=AN_SR, hop_length=HOP)
    tempo, beats = librosa.beat.beat_track(onset_envelope=onset, sr=AN_SR, hop_length=HOP, units='frames', trim=False)
    tempo = float(np.atleast_1d(tempo)[0])
    bt_det = librosa.frames_to_time(beats, sr=AN_SR, hop_length=HOP)
    # Generated and produced music is usually on a fixed grid: fit t = t0 + k*beat to the detected
    # beats and extend it over the whole song (intros without drums get a grid too).
    k = np.arange(len(bt_det))
    (beat_s, t0), *_ = np.linalg.lstsq(np.vstack([k, np.ones_like(k)]).T, bt_det, rcond=None)
    resid = bt_det - (beat_s * k + t0)
    grid_ok = abs(resid).max() < 0.06
    if grid_ok:
        first = t0 - np.floor(t0 / beat_s) * beat_s
        bt = np.arange(first, n / SR - 0.05, beat_s)
    else:   # tempo drifts: keep detected beats only
        bt = bt_det
    beats = librosa.time_to_frames(bt, sr=AN_SR, hop_length=HOP)
    bpm = 60.0 / beat_s if grid_ok else 60.0 / float(np.median(np.diff(bt)))

    # --- downbeats ---------------------------------------------------------------------
    S = np.abs(librosa.stft(y_mix, n_fft=2048, hop_length=HOP))
    freqs = librosa.fft_frequencies(sr=AN_SR, n_fft=2048)
    low = np.maximum(np.diff(np.log1p(S[freqs < 150]).sum(0), prepend=0), 0)
    chroma = librosa.feature.chroma_cqt(y=y_mix, sr=AN_SR, hop_length=HOP)
    harm_src = mono22(sum(audio[k] for k in live if stems[k]['role'] not in ('drums',)) ) if len(live) > 1 else y_mix
    chroma_h = librosa.feature.chroma_cqt(y=harm_src, sr=AN_SR, hop_length=HOP)
    beat_chroma = librosa.util.sync(chroma_h, beats, aggregate=np.median)
    chroma_change = np.r_[0, np.linalg.norm(np.diff(beat_chroma, axis=1), axis=0)]
    low_acc = np.array([low[max(0, b - 2):b + 3].max() for b in beats])
    def z(v):
        return (v - v.mean()) / (v.std() + 1e-9)
    accent = z(low_acc) + 0.7 * z(chroma_change[:len(beats)])
    active_beats = low_acc > np.percentile(low_acc, 20)      # ignore silent intro/outro beats
    scores = [float(accent[p::M][active_beats[p::M]].mean()) for p in range(M)]
    phase = int(np.argmax(scores))
    down_idx = np.arange(phase, len(bt), M)
    downbeats = bt[down_idx]

    # --- bars and features ----------------------------------------------------------------
    bar_t = list(downbeats)
    bars = []
    stem_db = {k: [] for k in live}
    feats = []
    mfcc = librosa.feature.mfcc(y=y_mix, sr=AN_SR, hop_length=HOP, n_mfcc=13)
    for i, t0 in enumerate(bar_t):
        t1 = bar_t[i + 1] if i + 1 < len(bar_t) else t0 + M * 60 / bpm
        s0, s1 = int(t0 * SR), min(n, int(t1 * SR))
        if s1 - s0 < SR // 10:
            break
        row = {'i': i, 't': round(t0, 4), 'dur': round(t1 - t0, 4)}
        e = {}
        for k in live:
            seg = audio[k][s0:s1]
            e[k] = round(float(10 * np.log10(np.mean(seg ** 2) + 1e-12)), 1)
            stem_db[k].append(e[k])
        row['db'] = e
        f0, f1 = librosa.time_to_frames([t0, t1], sr=AN_SR, hop_length=HOP)
        f1 = max(f1, f0 + 1)
        feats.append(np.r_[[max(e[k], -70) / 10 for k in live], chroma[:, f0:f1].mean(1) * 2, mfcc[1:, f0:f1].mean(1) / 50])
        bars.append(row)
    F = np.array(feats)

    # --- sections ---------------------------------------------------------------------
    # 1) stem activity: a stem is "on" in a bar when within 10 dB of its loud bars; with stems,
    #    arrangement changes (drums drop out, pad enters) are the clearest section boundaries.
    # level class per stem in 6 dB steps below its loud bars (0 = full, -3 = off)
    act = np.array([[int(np.clip(np.round((stem_db[k][i] - np.percentile(stem_db[k], 80)) / 6), -3, 0))
                     for k in live] for i in range(len(bars))])
    act = median_filter(act, size=(3, 1), mode='nearest')
    change = [i for i in range(1, len(bars)) if (act[i] != act[i - 1]).any()]
    # 2) harmonic/timbre novelty (checkerboard on bar self-similarity) for changes stems can't show
    Fn = (F - F.mean(0)) / (F.std(0) + 1e-9)
    R = np.exp(-np.square(Fn[:, None] - Fn[None]).sum(-1) / Fn.shape[1])
    L = 4
    g = np.outer(np.r_[-np.ones(L), np.ones(L)], np.r_[-np.ones(L), np.ones(L)]) * -1
    nov = np.zeros(len(R))
    for i in range(L, len(R) - L):
        nov[i] = (R[i - L:i + L, i - L:i + L] * g).sum()
    nov = np.maximum(nov, 0)
    pk, _ = find_peaks(nov, distance=4, height=np.percentile(nov, 85) if nov.any() else 0)

    def snap(b):   # to the 4-bar phrase grid (counted from the first full bar) when within one bar
        r = int(round(b / 4) * 4)
        return r if abs(b - r) <= 1 else int(b)
    cand = sorted({snap(b) for b in change} | {snap(b) for b in pk})
    bounds = [0]
    for b in cand:
        if 0 < b < len(bars) and b - bounds[-1] >= 2:
            bounds.append(b)
    # merge neighbours whose stems all sit within 4 dB of each other (level wobble, not a new section)
    def lv(b0, b1):
        return np.array([np.mean(stem_db[k][b0:b1]) for k in live])
    merged = True
    while merged and len(bounds) > 1:
        merged = False
        ends = bounds[1:] + [len(bars)]
        for j in range(1, len(bounds)):
            if np.abs(lv(bounds[j - 1], bounds[j]) - lv(bounds[j], ends[j])).max() < 4:
                del bounds[j]
                merged = True
                break
    sections = []
    for j, b0 in enumerate(bounds):
        b1 = bounds[j + 1] if j + 1 < len(bounds) else len(bars)
        if b1 <= b0:
            continue
        lv = {k: round(float(np.mean(stem_db[k][b0:b1])), 1) for k in live}
        sections.append({'bar': b0, 'bars': b1 - b0, 't': bars[b0]['t'],
                         'end': round(bars[b1 - 1]['t'] + bars[b1 - 1]['dur'], 4),
                         'stem_db': lv, 'feat': Fn[b0:b1].mean(0)})
    # labels: greedy clustering by feature distance
    labels, protos = [], []
    for s in sections:
        d = [np.linalg.norm(s['feat'] - p) for p in protos]
        if d and min(d) < 0.9 * np.sqrt(Fn.shape[1]) * 0.5:
            labels.append(chr(65 + int(np.argmin(d))))
        else:
            protos.append(s['feat'])
            labels.append(chr(64 + len(protos)))
    loud = np.array([np.mean([10 ** (v / 10) for v in s['stem_db'].values()]) for s in sections])
    ranks = np.argsort(np.argsort(loud)) / max(1, len(loud) - 1)
    for s, lab, r in zip(sections, labels, ranks):
        s['label'] = lab
        s['energy'] = ['low', 'mid', 'high'][min(2, int(r * 3))]
        s['active'] = [k for k, v in s['stem_db'].items() if v > max(stem_db[k]) - 18]
        del s['feat']

    out = {
        'stems': stems, 'duration': round(n / SR, 3), 'bpm': round(bpm, 2), 'meter': M,
        'beat_s': round(60 / bpm, 5), 'bar_s': round(M * 60 / bpm, 5),
        'downbeat_phase_scores': [round(s, 3) for s in scores],
        'first_downbeat': round(float(downbeats[0]), 4) if len(downbeats) else None,
        'beats': [round(float(t), 4) for t in bt], 'downbeats': [round(float(t), 4) for t in downbeats],
        'sections': sections, 'bars': bars,
    }
    a.out.write_text(json.dumps(out, indent=1, ensure_ascii=False), 'utf-8')
    print(f"{a.out}: {out['duration']} s, {out['bpm']} BPM, {len(bars)} bars, phase scores {out['downbeat_phase_scores']}")
    for s in sections:
        lv = ' '.join(f"{k}={v:.0f}" for k, v in s['stem_db'].items())
        print(f"  {s['label']} bar {s['bar']:3d} x{s['bars']:2d}  {s['t']:7.2f}-{s['end']:7.2f}s  {s['energy']:4s}  {lv}")


if __name__ == '__main__':
    main()
