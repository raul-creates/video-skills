"""Shared helpers for music-fit (stems loading, roles, ffprobe)."""
import json, re, subprocess
from pathlib import Path
import numpy as np

SR = 48000
AUDIO_EXT = {'.wav', '.flac', '.mp3', '.m4a', '.aac', '.ogg', '.opus', '.aiff', '.aif'}
# role guessed from the file name; first match wins
ROLE_WORDS = [
    ('vocals', r'voc|vox|voice|sing|lead.?vocal|acapella'),
    ('drums', r'drum|perc|kick|snare|hat|beat'),
    ('bass', r'bass|sub|808'),
    ('keys', r'piano|key|organ|rhodes'),
    ('guitar', r'guit'),
    ('strings', r'string|violin|cello|orch'),
    ('synth', r'synth|lead|arp|pluck'),
    ('pad', r'pad|ambient|atmo|drone'),
    ('other', r'other|inst|music|backing|rest'),
]


def guess_role(name: str) -> str:
    low = name.lower()
    for role, pat in ROLE_WORDS:
        if re.search(pat, low):
            return role
    return 'other'


def list_stems(stems_dir: Path):
    files = sorted(p for p in Path(stems_dir).iterdir() if p.suffix.lower() in AUDIO_EXT)
    if not files:
        raise SystemExit(f'no audio files in {stems_dir}')
    out, used = {}, set()
    for p in files:
        key = p.stem.lower().replace(' ', '_')
        if key in used:
            key = f'{key}_{len(used)}'
        used.add(key)
        out[key] = {'path': str(p), 'role': guess_role(p.stem)}
    return out


def load_audio(path, sr=SR) -> np.ndarray:
    """Decode any format with ffmpeg to float32 stereo (n, 2) at sr."""
    raw = subprocess.check_output(['ffmpeg', '-v', 'error', '-i', str(path), '-map', '0:a:0',
                                   '-ac', '2', '-ar', str(sr), '-f', 'f32le', '-'])
    return np.frombuffer(raw, dtype='<f4').reshape(-1, 2).copy()


def video_duration(path) -> float:
    """Duration of the first video stream (what ReelCue's finish uses for N)."""
    meta = json.loads(subprocess.check_output(['ffprobe', '-v', 'error', '-show_streams', '-of', 'json', str(path)]))
    v = next(s for s in meta['streams'] if s['codec_type'] == 'video')
    return float(v['duration'])


def db(x) -> float:
    return float(10 * np.log10(np.mean(np.square(x)) + 1e-12))
