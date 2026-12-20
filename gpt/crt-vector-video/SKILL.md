---
name: "crt-vector-video"
description: "Raul's CRT-vector video engine: his SVGs, footage, photos and text animated in code and rendered as if filmed off a phosphor CRT screen. Use for that retro-futurist screen look."
---

# CRT vector video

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

Flat vector graphics, footage and monospaced text, animated in code and then pushed through a shader that makes everything look photographed off a CRT: RGB phosphor mask, bloom, chromatic aberration, barrel, tilted depth of field, grain, flicker. Archival footage can go through a separate warm 16 mm film look. Reverse-engineered from a reference reel Raul liked (2026-11-28); the engine is our own and was tested in the cloud the same day (20.6 s demo at 1080p in about 2.5 min, audio path checked).

The whole look comes from the post pass, not the SVGs. Simple shapes (circles, crosses, stars, rounded squares) are enough.

## What Raul provides

- **SVGs**: any number. Single-colour silhouettes work best for morphs; multicolour SVGs can keep their colours with `"color": "keep"`.
- **Footage / images**: mp4, mov, png, jpg. Archive clips get `look: film`; clips shown on the screen can be halftoned.
- **Text**: titles, terminal lines, slogans. He writes them, in any language.
- **Music** (optional): one audio file; it's cut to the video and faded at the end.

If he only gives a topic, write the spec yourself from the structure below, and ask him for the SVGs or draw simple ones yourself (plain geometric SVG is fine).

## Flow

1. Put the engine (script below) at `crtvec/crtvec.py`, and the fonts in `crtvec/fonts/` (setup). Put Raul's files in a project folder next to a `spec.json`. Paths in the spec are relative to the spec.
2. Write `spec.json` (reference below). Plan it as scenes of 1-5 s, following the grammar section.
3. Check stills first: `python crtvec/crtvec.py spec.json f.png --still T` for 4-6 key moments. Tile them into one image and look at it with Read before any video render.
4. Make a draft: `--half` (half resolution, about 4x faster), optionally `--from A --to B` for one section. Look at a 5 fps contact sheet of it.
5. Full render. Give him the file. At CRF 23, expect about 1.5 MB per second because of the grain. Raise `crf` in the spec to 26-27 for previews on the phone.
6. On the laptop (Windows), the same script runs. rsvg-convert comes from MSYS2 or `choco install rsvg-convert`. Text falls back to Consolas if the fonts folder is missing.

## Spec reference

Top level: `size` [1920,1080] (use [1080,1920] for Shorts), `fps` 30, `audio`, `crf` 23, `transition` (default `glitch`, or `cut`), `glitch_cut` 0.2 s, `crt` {...}, `film` {...}, `scenes` [...].

**Scene:** `dur`; `look` crt|film|none; `transition` (into this scene) glitch|cut; `camera` {`zoom`: [from,to], `dx`/`dy`: [from,to] px, `ease`}; `crt`/`film` overrides; `fade` [in_s, out_s] through black; `bg` hex; `layers` drawn in order.

**Layer (common fields):** `type`; `start`/`end` (s in scene); `x`,`y` centre 0-1 (text: x is the left edge); `h` height as a fraction of frame; `to` {x,y,h} animated over the layer life with `ease` (inout|in|out|linear|back); `in`/`out` {`fx`: fade|pop|glitch|flicker|draw|type, `d`: s}; `opacity`; `blend` over|add; `rotate` 90/-90 (svg and text); `color` hex or gradient list plus `angle`.

| type | fields | job |
|---|---|---|
| `svg` | `src`, `mode` fill/outline/nodes, `stroke`, `color` (`keep` = original colours) | logos, icons. `nodes` + `in: draw` traces the path and shows anchor points, the "it's vectors" wink |
| `morph` | `shapes` [svg...], `hold`, `morph` (s each), `colors` per shape, `mode` fill/outline, `goo` 0.12 | signed-distance morph: any shape to any shape, holes included, with a gooey bulge mid-way |
| `text` | `lines` (string, or [left,right] for dotted leaders), `width` chars, `size` 0.03, `font` space/plex/path, `weight` 400/700, `cps`, `cursor`, `align`, `upper` true | terminal or BIOS lines, titles, slogans. `in: type` types it out |
| `video` / `image` | `src`, `fit` cover/contain/none (none uses `h`), `from` s, `speed`, `halftone` {cell 0.009, tint}, `gain` | footage; halftone turns it into a dot screen |
| `line` | `from` [x,y], `to` [x,y], `stroke`, gradient `color`, `in: draw` | gradient connector between lockup parts |
| `poweron` | `color` | CRT turn-on: dot, line, open, white decay. Give it 1-1.5 s |
| `flash` | `decay`, `color` | hit frame on a beat |

**crt defaults:** cell 12 (phosphor triplet px at 1080p; larger = closer camera), mask 0.9, bloom 0.9, glass [0.055,0.06,0.072], ca 2.5, barrel 0.035, dof 0 (0.4-0.8 with `tilt` 8-15 for the filmed-at-an-angle feel), focus 0.5, vignette 0.45, grain 0.035, flicker 0.02, soft 0.8.
**film defaults:** warmth 0.08, fade 0.06, sat 0.75, grain 0.07, weave 1.5, vignette 0.5.

## Grammar of the look (from the reference, as technique)

- **Arc:** film-look archive (3-4 s of fast human footage) -> CRT power-on -> boot screen (mark + title + dotted status lines typing) -> mark lockup with a slogan -> chain of shape morphs with the camera pushing in -> halftone photo with vertical text -> outline/nodes redraw -> final lockup -> pull back. Change roughly every 0.7-1.5 s, by a cut or by something entering. Morph holds are short (0.3-0.5 s).
- **Colour roles:** off-white for neutral shapes, one warm accent for the mark, a cyan-violet gradient for "energy" shapes, phosphor green for wireframe or diagnostic moments. The screen is never pure black (glass colour).
- **Devices:** *boot screen* (a system wakes up), *wireframe redraw* (the shape revealed as vectors), *goo morph* (one idea becomes the next), *halftone ghost* (human footage seen by the machine), *glitch cut* (between scenes, 0.2 s).
- **Signature move:** pick one per video (for example a push into the phosphor mask until the subpixels fill the frame: camera zoom to 3-4 with cell 14+). Use it once.
- **Text:** monospace, uppercase, small. The type is not the hero.

## Never copy

The reference creator's marks: their year logo, "Machina Omnium" titles, their slogans, their ringed logo or their exact palette sequence. Use Raul's own marks, words and an NNHC palette. If someone who knows the reference would name it, change marks, words and colours.

## Setup

```bash
pip install numpy opencv-python-headless pillow svgelements   # cloud: add --break-system-packages
# rsvg-convert and ffmpeg must be on PATH (cloud: already there)
mkdir -p crtvec/fonts && cd crtvec/fonts && npm pack @fontsource/space-mono @fontsource/ibm-plex-mono && for f in *.tgz; do tar xzf $f; done && cp package/files/*-latin-{400,700}-normal.woff . && rm -rf package *.tgz
```

## Example spec (the tested demo)

```json
{
  "size": [1920, 1080], "fps": 30,
  "scenes": [
    {"dur": 3, "look": "film", "camera": {"zoom": [1.0, 1.06]},
     "layers": [{"type": "video", "src": "footage.mp4", "fit": "cover"}]},
    {"dur": 1.3, "transition": "cut", "layers": [{"type": "poweron"}]},
    {"dur": 4.2, "transition": "cut", "camera": {"zoom": [1.0, 1.04]},
     "layers": [
       {"type": "svg", "src": "mark.svg", "x": 0.25, "y": 0.3, "h": 0.1, "mode": "nodes", "color": "#ff8a3d", "in": {"fx": "draw", "d": 0.9}, "end": 1.4},
       {"type": "svg", "src": "mark.svg", "x": 0.25, "y": 0.3, "h": 0.1, "color": "#ff8a3d", "start": 1.4},
       {"type": "text", "lines": ["Vacuum Index"], "x": 0.31, "y": 0.285, "size": 0.05, "in": {"fx": "flicker", "d": 0.4}, "start": 0.6},
       {"type": "text", "lines": [["memoria", "intacta"], ["origen", "desconocido"]], "width": 46, "x": 0.25, "y": 0.52, "size": 0.025, "in": {"fx": "type"}, "cps": 55, "start": 1.2}
     ]},
    {"dur": 5.2, "camera": {"zoom": [1.0, 1.35], "ease": "in"}, "crt": {"dof": 0.6, "tilt": 12},
     "layers": [{"type": "morph", "shapes": ["circle.svg", "pair.svg", "rings.svg", "cross.svg", "star.svg"], "h": 0.32, "hold": 0.35, "morph": 0.65,
        "colors": ["#f2f2ea", "#f2f2ea", ["#ff8a3d", "#3de0ff"], ["#3de0ff", "#8a6cff"], ["#ff8a3d", "#c86cff", "#3de0ff"]], "in": {"fx": "pop", "d": 0.35}}]},
    {"dur": 3.4,
     "layers": [
       {"type": "video", "src": "life.mp4", "fit": "cover", "halftone": {"cell": 0.012, "tint": "#7dffa0"}, "opacity": 0.35},
       {"type": "svg", "src": "star.svg", "h": 0.5, "mode": "nodes", "color": "#7dffa0", "in": {"fx": "draw", "d": 1.6}},
       {"type": "text", "lines": ["nada se pierde"], "rotate": 90, "size": 0.03, "color": "#7dffa0", "start": 1.6, "in": {"fx": "glitch", "d": 0.3}}
     ]},
    {"dur": 3.5, "camera": {"zoom": [1.25, 1.0], "ease": "out"}, "fade": [0, 0.8],
     "layers": [
       {"type": "svg", "src": "mark.svg", "x": 0.3, "y": 0.5, "h": 0.09, "color": "#ff8a3d", "in": {"fx": "pop", "d": 0.4}},
       {"type": "text", "lines": ["lo creado", "crea"], "x": 0.345, "y": 0.5, "size": 0.036, "in": {"fx": "type"}, "cps": 30, "start": 0.3},
       {"type": "line", "from": [0.46, 0.5], "to": [0.66, 0.5], "in": {"fx": "draw", "d": 0.6}, "start": 0.8},
       {"type": "svg", "src": "star.svg", "x": 0.56, "y": 0.5, "h": 0.07, "color": ["#ff8a3d", "#3de0ff"], "blend": "add", "in": {"fx": "pop", "d": 0.3}, "start": 1.2},
       {"type": "text", "lines": ["sin dioses", "sin dueños"], "x": 0.68, "y": 0.5, "size": 0.026, "start": 1.6, "in": {"fx": "glitch", "d": 0.25}}
     ]}
  ]
}
```

Known limits: the morph works on silhouettes (it ignores inner colours), and `nodes` mode needs real path data (not embedded bitmaps). Rendering is CPU only, about 4 fps at 1080p in the cloud; use `--half` while iterating.

## Engine: crtvec.py

```python
#!/usr/bin/env python3
"""crtvec.py - vector graphics + footage rendered as if filmed off a CRT screen.

Usage:
  python crtvec.py spec.json out.mp4                 # full render
  python crtvec.py spec.json out.mp4 --half          # half resolution draft
  python crtvec.py spec.json frame.png --still 12.5  # one frame at t=12.5 s
  python crtvec.py spec.json out.mp4 --from 8 --to 14

Needs: python3, numpy, opencv-python(-headless), pillow, svgelements, rsvg-convert, ffmpeg.
"""
import json, math, os, subprocess, sys, functools
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
FONTS = {'space': 'space-mono-latin-{w}-normal.woff', 'plex': 'ibm-plex-mono-latin-{w}-normal.woff'}
CRT_DEFAULT = dict(cell=12, mask=0.9, bloom=0.9, glass=[0.055, 0.06, 0.072], ca=2.5, barrel=0.035,
                   dof=0.0, focus=0.5, tilt=0.0, vignette=0.45, grain=0.035, flicker=0.02, soft=0.8)
FILM_DEFAULT = dict(warmth=0.08, fade=0.06, sat=0.75, grain=0.07, weave=1.5, vignette=0.5, soft=1.0)


# ---------------------------------------------------------------- helpers
def hexrgb(h):
    h = h.lstrip('#'); return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)], np.float32)

def ease(p, kind='inout'):
    p = min(max(p, 0.0), 1.0)
    if kind == 'linear': return p
    if kind == 'out': return 1 - (1 - p) ** 3
    if kind == 'in': return p ** 3
    if kind == 'back': c = 1.7; return 1 + (c + 1) * (p - 1) ** 3 + c * (p - 1) ** 2
    return 4 * p ** 3 if p < .5 else 1 - (-2 * p + 2) ** 3 / 2

def lerp(a, b, t): return a + (b - a) * t

def resolve(path, base):
    return path if os.path.isabs(path) else os.path.join(base, path)

def colorize(alpha, spec, angle=0):
    """alpha HxW -> rgb HxWx3 using '#hex' or a gradient list."""
    h, w = alpha.shape
    if isinstance(spec, str): return np.ones((h, w, 3), np.float32) * hexrgb(spec)
    cols = [hexrgb(c) for c in spec]
    a = math.radians(angle); yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    t = ((xx / max(w - 1, 1) - .5) * math.cos(a) + (yy / max(h - 1, 1) - .5) * math.sin(a)) + .5
    t = np.clip(t, 0, 1) * (len(cols) - 1); i = np.minimum(t.astype(int), len(cols) - 2); f = (t - i)[..., None]
    c = np.stack(cols); return c[i] * (1 - f) + c[i + 1] * f

def rot(a, deg):
    k = int(round(deg / 90)) % 4
    return np.rot90(a, k) if k else a


# ---------------------------------------------------------------- svg
@functools.lru_cache(maxsize=256)
def svg_rgba(path, hpx):
    png = subprocess.run(['rsvg-convert', '-h', str(int(hpx)), path], capture_output=True, check=True).stdout
    im = cv2.imdecode(np.frombuffer(png, np.uint8), cv2.IMREAD_UNCHANGED)
    if im.shape[2] == 3: im = np.dstack([im, np.full(im.shape[:2], 255, np.uint8)])
    rgb = im[..., 2::-1].astype(np.float32) / 255; a = im[..., 3].astype(np.float32) / 255
    return rgb, a

@functools.lru_cache(maxsize=64)
def svg_geometry(path, hpx):
    """Ordered polyline points and node points in sprite pixel space."""
    from svgelements import SVG, Path, Shape
    doc = SVG.parse(path); vb = doc.viewbox
    vx, vy, vh = (vb.x, vb.y, vb.height) if vb else (0, 0, doc.height)
    s = hpx / vh; polys, nodes = [], []
    for el in doc.elements():
        if not isinstance(el, Shape): continue
        p = Path(el)
        if len(p) == 0: continue
        for sub in p.as_subpaths():
            sub = Path(sub)
            L = sub.length(error=1e-3)
            if not L: continue
            n = max(8, int(L * s / 2))
            pts = np.array([sub.point(t) for t in np.linspace(0, 1, n)], dtype=np.float64)
            polys.append(np.stack([(pts[:, 0] - vx) * s, (pts[:, 1] - vy) * s], 1))
            for seg in sub:
                if seg.end is not None: nodes.append(((seg.end.x - vx) * s, (seg.end.y - vy) * s))
    return polys, nodes

def sdf(alpha):
    inside = (alpha > .5).astype(np.uint8)
    return (cv2.distanceTransform(1 - inside, cv2.DIST_L2, 5) - cv2.distanceTransform(inside, cv2.DIST_L2, 5)).astype(np.float32)


# ---------------------------------------------------------------- compositing
def paste(canvas, rgb, a, cx, cy, mode='over'):
    H, W = canvas.shape[:2]; h, w = a.shape
    x0, y0 = int(round(cx - w / 2)), int(round(cy - h / 2))
    xa, ya, xb, yb = max(x0, 0), max(y0, 0), min(x0 + w, W), min(y0 + h, H)
    if xa >= xb or ya >= yb: return
    r = rgb[ya - y0:yb - y0, xa - x0:xb - x0]; al = a[ya - y0:yb - y0, xa - x0:xb - x0, None]
    dst = canvas[ya:yb, xa:xb]
    if mode == 'add': dst += r * al
    else: dst[:] = dst * (1 - al) + r * al

def glitch(img, amt, rng):
    if amt <= 0: return img
    out = img.copy(); H = img.shape[0]
    for _ in range(int(3 + 10 * amt)):
        y = rng.integers(0, H); h = int(rng.integers(2, max(3, int(H * .08 * amt) + 3)))
        out[y:y + h] = np.roll(out[y:y + h], int(rng.normal(0, img.shape[1] * .06 * amt)), axis=1)
    k = max(1, int(6 * amt)); out[..., 0] = np.roll(out[..., 0], k, 1); out[..., 2] = np.roll(out[..., 2], -k, 1)
    if amt > .5:
        y = rng.integers(0, H); h = int(H * .15); b = out[y:y + h]
        if b.size and b.shape[0] > 8:
            s = cv2.resize(b, (max(1, b.shape[1] // 24), max(1, b.shape[0] // 12)), interpolation=cv2.INTER_AREA)
            out[y:y + h] = cv2.resize(s, (b.shape[1], b.shape[0]), interpolation=cv2.INTER_NEAREST)
    return out

def halftone(rgb, cell, tint=None):
    H, W = rgb.shape[:2]; lum = rgb.mean(2) if tint is None else rgb @ np.array([.3, .59, .11], np.float32)
    small = cv2.resize(lum, (max(1, W // cell), max(1, H // cell)), interpolation=cv2.INTER_AREA)
    big = cv2.resize(small, (W, H), interpolation=cv2.INTER_NEAREST)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    d = np.hypot((xx % cell) - cell / 2, (yy % cell) - cell / 2)
    dots = np.clip(cell * .55 * np.sqrt(np.clip(big, 0, 1)) - d + .5, 0, 1)
    col = (cv2.resize(cv2.resize(rgb, (small.shape[1], small.shape[0]), interpolation=cv2.INTER_AREA), (W, H), interpolation=cv2.INTER_NEAREST)
           if tint is None else np.ones_like(rgb) * hexrgb(tint))
    return col * dots[..., None] / np.maximum(np.sqrt(np.clip(big, 1e-3, 1))[..., None], .35)


# ---------------------------------------------------------------- media
class Video:
    def __init__(self, path):
        self.cap = cv2.VideoCapture(path); self.fps = self.cap.get(5) or 30; self.idx = -1; self.frame = None
    def at(self, t):
        want = max(0, int(t * self.fps))
        if want < self.idx or want > self.idx + 30:
            self.cap.set(cv2.CAP_PROP_POS_FRAMES, want); self.idx = want - 1
        while self.idx < want:
            ok, f = self.cap.read()
            if not ok: break
            self.frame = f; self.idx += 1
        return None if self.frame is None else self.frame[..., ::-1].astype(np.float32) / 255

_videos = {}
def media_frame(path, t):
    if path.lower().endswith(('.png', '.jpg', '.jpeg', '.webp')):
        return _img(path)
    v = _videos.setdefault(path, Video(path)); return v.at(t)

@functools.lru_cache(maxsize=32)
def _img(path):
    return cv2.imread(path)[..., ::-1].astype(np.float32) / 255

def fit(img, W, H, mode='cover'):
    h, w = img.shape[:2]; s = (max if mode == 'cover' else min)(W / w, H / h)
    r = cv2.resize(img, (max(1, int(w * s)), max(1, int(h * s))), interpolation=cv2.INTER_AREA)
    out = np.zeros((H, W, 3), np.float32); y0, x0 = (H - r.shape[0]) // 2, (W - r.shape[1]) // 2
    ys, xs = max(0, -y0), max(0, -x0); yd, xd = max(0, y0), max(0, x0)
    hh, ww = min(H - yd, r.shape[0] - ys), min(W - xd, r.shape[1] - xs)
    out[yd:yd + hh, xd:xd + ww] = r[ys:ys + hh, xs:xs + ww]; return out


# ---------------------------------------------------------------- layers
class Ctx:
    def __init__(self, W, H, base, rng): self.W, self.H, self.base, self.rng = W, H, base, rng

def anim(L, lt, dur):
    """Position/size over the layer's life, plus the in/out envelope."""
    p = ease(lt / dur if dur > 0 else 1, L.get('ease', 'inout'))
    to = L.get('to', {})
    x = lerp(L.get('x', .5), to.get('x', L.get('x', .5)), p); y = lerp(L.get('y', .5), to.get('y', L.get('y', .5)), p)
    h = lerp(L.get('h', .3), to.get('h', L.get('h', .3)), p)
    fin, fout = L.get('in', {}), L.get('out', {})
    di, do = fin.get('d', .3), fout.get('d', .3)
    pin = 1.0 if fin.get('fx', 'none') == 'none' else min(1, lt / di) if di else 1
    pout = 1.0 if fout.get('fx', 'none') == 'none' else min(1, (dur - lt) / do) if do else 1
    return x, y, h, pin, pout

def envelope(L, rgb, a, pin, pout, ctx):
    for key, pr in (('in', pin), ('out', pout)):
        fx = L.get(key, {}).get('fx', 'none')
        if pr >= 1 or fx == 'none': continue
        if fx == 'fade': a = a * ease(pr)
        elif fx == 'glitch':
            st = np.dstack([rgb, a]); st = glitch(st, 1 - pr, ctx.rng); rgb, a = st[..., :3], st[..., 3] * (pr > .15 or ctx.rng.random() > .5)
        elif fx == 'flicker': a = a * (1.0 if ctx.rng.random() < pr ** .5 else 0.15)
    return rgb, a

def layer_svg(L, lt, dur, ctx, canvas):
    x, y, h, pin, pout = anim(L, lt, dur); src = resolve(L['src'], ctx.base)
    hmax = max(L.get('h', .3), L.get('to', {}).get('h', 0)) * ctx.H
    rgb0, a0 = svg_rgba(src, int(hmax))
    s = h * ctx.H / hmax; mode = L.get('mode', 'fill')
    if mode == 'fill':
        a = a0; rgb = rgb0 if L.get('color', 'keep') == 'keep' else colorize(a0, L['color'], L.get('angle', 0))
        if L.get('in', {}).get('fx') == 'pop' and pin < 1:
            s *= ease(pin, 'back') if pin > 0 else 0.001
    else:  # outline / nodes, optionally drawn on
        polys, nodes = svg_geometry(src, int(hmax))
        draw = ease(pin, 'inout') if L.get('in', {}).get('fx') == 'draw' else 1.0
        lw = max(1, int(L.get('stroke', .006) * ctx.H)); m = np.zeros(a0.shape, np.uint8)
        total = sum(len(p) for p in polys); left = int(total * draw)
        for p in polys:
            k = min(len(p), left); left -= k
            if k > 1: cv2.polylines(m, [np.round(p[:k] * 4).astype(np.int32)], False, 255, lw, cv2.LINE_AA, shift=2)
        if mode == 'nodes':
            r = max(2, int(lw * 1.6)); shown = int(len(nodes) * draw)
            for nx, ny in nodes[:shown]: cv2.circle(m, (int(nx * 4), int(ny * 4)), r * 4, 255, -1, cv2.LINE_AA, shift=2)
        a = m.astype(np.float32) / 255
        rgb = colorize(a, L.get('color', '#7dffa0'), L.get('angle', 0))
        if pin < 1 and L.get('in', {}).get('fx') == 'draw': pin = 1.0
    if L.get('rotate'): rgb, a = rot(rgb, L['rotate']), rot(a, L['rotate'])
    if abs(s - 1) > 1e-3:
        sz = (max(1, int(a.shape[1] * s)), max(1, int(a.shape[0] * s)))
        rgb, a = cv2.resize(rgb, sz, interpolation=cv2.INTER_AREA), cv2.resize(a, sz, interpolation=cv2.INTER_AREA)
    rgb, a = envelope(L, rgb, a * L.get('opacity', 1), pin, pout, ctx)
    paste(canvas, rgb, a, x * ctx.W, y * ctx.H, L.get('blend', 'over'))

@functools.lru_cache(maxsize=16)
def morph_fields(srcs, hpx):
    al = [svg_rgba(s, hpx)[1] for s in srcs]
    bw = max(a.shape[1] for a in al) + 40; bh = hpx + 40; out = []
    for a in al:
        b = np.zeros((bh, bw), np.float32); y0, x0 = (bh - a.shape[0]) // 2, (bw - a.shape[1]) // 2
        b[y0:y0 + a.shape[0], x0:x0 + a.shape[1]] = a; out.append(sdf(b))
    return out

def layer_morph(L, lt, dur, ctx, canvas):
    x, y, h, pin, pout = anim(L, lt, dur); srcs = tuple(resolve(s, ctx.base) for s in L['shapes'])
    hpx = int(L.get('h', .3) * ctx.H); fields = morph_fields(srcs, hpx)
    n = len(fields); hold, mt = L.get('hold', .5), L.get('morph', .6); step = hold + mt
    k = min(int(lt // step), n - 1); f = lt - k * step
    p = 0.0 if (f < hold or k >= n - 1) else ease((f - hold) / mt, L.get('morph_ease', 'inout'))
    j = min(k + 1, n - 1); d = lerp(fields[k], fields[j], p) - L.get('goo', .12) * hpx * math.sin(math.pi * p)
    cols = L.get('colors', ['#f2f2ea']); ca, cb = cols[k % len(cols)], cols[j % len(cols)]
    mode = L.get('mode', 'fill')
    if mode == 'fill': a = np.clip(.5 - d, 0, 1)
    else: lw = L.get('stroke', .006) * ctx.H; a = np.clip(lw / 2 - np.abs(d) + .5, 0, 1)
    rgb = colorize(a, ca, L.get('angle', 0))
    if cb != ca: rgb = lerp(rgb, colorize(a, cb, L.get('angle', 0)), p)
    s = h / L.get('h', .3)
    if L.get('in', {}).get('fx') == 'pop' and pin < 1: s *= max(ease(pin, 'back'), .001); pin = 1
    if abs(s - 1) > 1e-3:
        sz = (max(1, int(a.shape[1] * s)), max(1, int(a.shape[0] * s)))
        rgb, a = cv2.resize(rgb, sz), cv2.resize(a, sz)
    rgb, a = envelope(L, rgb, a * L.get('opacity', 1), pin, pout, ctx)
    paste(canvas, rgb, a, x * ctx.W, y * ctx.H, L.get('blend', 'over'))

@functools.lru_cache(maxsize=16)
def font(name, px, weight):
    if name in FONTS: name = os.path.join(HERE, 'fonts', FONTS[name].format(w=weight))
    for cand in (name, '/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf', 'C:/Windows/Fonts/consola.ttf'):
        try: return ImageFont.truetype(cand, px)
        except OSError: continue
    return ImageFont.load_default()

def layer_text(L, lt, dur, ctx, canvas):
    x, y, h, pin, pout = anim(L, lt, dur)
    px = int(L.get('size', .03) * ctx.H); fnt = font(L.get('font', 'space'), px, L.get('weight', 400))
    width = L.get('width', 0); lines = []
    for ln in L['lines']:
        if isinstance(ln, list):  # [left, right] -> leader dots
            w = max(width, len(ln[0]) + len(ln[1]) + 4); lines.append(ln[0] + ' ' + '.' * (w - len(ln[0]) - len(ln[1]) - 2) + ' ' + ln[1])
        else: lines.append(ln)
    if L.get('upper', True): lines = [s.upper() for s in lines]
    shown = None
    if L.get('in', {}).get('fx') == 'type':
        shown = int(max(0, lt) * L.get('cps', 40)); pin = 1
    lh = int(px * L.get('leading', 1.25)); tw = max(int(fnt.getlength(s)) for s in lines) + px
    im = Image.new('L', (tw, lh * len(lines) + px // 2)); dr = ImageDraw.Draw(im); left = shown; cur = None
    for i, s in enumerate(lines):
        vis = s if left is None else s[:max(0, left)]
        if left is not None: left -= len(s)
        xo = 0 if L.get('align', 'left') == 'left' else (tw - fnt.getlength(s)) // 2
        dr.text((xo, i * lh), vis, font=fnt, fill=255)
        if left is not None and left <= 0 and cur is None: cur = (xo + fnt.getlength(vis), i * lh)
    if L.get('cursor', True) and shown is not None and (int(lt * 2.5) % 2 == 0):
        cx, cy = cur or (fnt.getlength(lines[-1]), (len(lines) - 1) * lh)
        dr.rectangle([cx + 2, cy + px * .15, cx + 2 + px * .55, cy + px * 1.05], fill=255)
    a = np.asarray(im, np.float32) / 255
    if L.get('rotate'): a = rot(a, L['rotate'])
    rgb = colorize(a, L.get('color', '#e8ecef'), L.get('angle', 0))
    rgb, a = envelope(L, rgb, a * L.get('opacity', 1), pin, pout, ctx)
    ox = x * ctx.W + (a.shape[1] / 2 if L.get('align', 'left') == 'left' and not L.get('rotate') else 0)
    paste(canvas, rgb, a, ox, y * ctx.H, L.get('blend', 'over'))

def layer_media(L, lt, dur, ctx, canvas):
    x, y, h, pin, pout = anim(L, lt, dur)
    f = media_frame(resolve(L['src'], ctx.base), L.get('from', 0) + lt * L.get('speed', 1))
    if f is None: return
    if L.get('fit', 'cover') in ('cover', 'contain'):
        rgb = fit(f, ctx.W, ctx.H, L.get('fit', 'cover')); a = np.ones(rgb.shape[:2], np.float32); x, y = .5, .5
    else:
        s = h * ctx.H / f.shape[0]; rgb = cv2.resize(f, (int(f.shape[1] * s), int(h * ctx.H)), interpolation=cv2.INTER_AREA)
        a = np.ones(rgb.shape[:2], np.float32)
    if 'halftone' in L:
        ht = L['halftone']; rgb = halftone(rgb, max(3, int(ht.get('cell', .009) * ctx.H)), ht.get('tint'))
    if 'gain' in L: rgb = rgb * L['gain']
    rgb, a = envelope(L, rgb, a * L.get('opacity', 1), pin, pout, ctx)
    paste(canvas, rgb, a, x * ctx.W, y * ctx.H, L.get('blend', 'over'))

def layer_line(L, lt, dur, ctx, canvas):
    pin = min(1, lt / L.get('in', {}).get('d', .4)) if L.get('in', {}).get('fx') == 'draw' else 1
    (x1, y1), (x2, y2) = L['from'], L['to']; p = ease(pin)
    m = np.zeros((ctx.H, ctx.W), np.uint8); lw = max(1, int(L.get('stroke', .004) * ctx.H))
    cv2.line(m, (int(x1 * ctx.W * 4), int(y1 * ctx.H * 4)), (int(lerp(x1, x2, p) * ctx.W * 4), int(lerp(y1, y2, p) * ctx.H * 4)), 255, lw, cv2.LINE_AA, shift=2)
    ys, xs = np.nonzero(m)
    if not len(xs): return
    ya, yb, xa, xb = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
    a = m[ya:yb, xa:xb].astype(np.float32) / 255; rgb = colorize(a, L.get('color', ['#ff8a3d', '#3de0ff', '#8a6cff']), L.get('angle', 0))
    paste(canvas, rgb, a * L.get('opacity', 1), (xa + xb) / 2, (ya + yb) / 2, 'add')

def layer_poweron(L, lt, dur, ctx, canvas):
    p = lt / dur; W, H = ctx.W, ctx.H; c = hexrgb(L.get('color', '#dfe6ee'))
    if p < .35: cv2.circle(canvas, (W // 2, H // 2), max(2, int(H * .004)), c.tolist(), -1, cv2.LINE_AA)
    elif p < .6:
        w = int(W * ease((p - .35) / .25, 'in')) // 2; cv2.rectangle(canvas, (W // 2 - w, H // 2 - 1), (W // 2 + w, H // 2 + 1), c.tolist(), -1)
    elif p < .72:
        hh = int(H * ease((p - .6) / .12, 'out')) // 2; canvas[H // 2 - hh:H // 2 + hh + 1] = c
    else: canvas[:] = np.maximum(canvas, c * (1 - ease((p - .72) / .28, 'out')))

def layer_flash(L, lt, dur, ctx, canvas):
    canvas[:] = np.maximum(canvas, hexrgb(L.get('color', '#ffffff')) * math.exp(-lt / L.get('decay', .12)) * L.get('opacity', 1))

LAYERS = dict(svg=layer_svg, morph=layer_morph, text=layer_text, video=layer_media, image=layer_media,
              line=layer_line, poweron=layer_poweron, flash=layer_flash)


# ---------------------------------------------------------------- looks
class Looks:
    def __init__(self, W, H):
        self.W, self.H = W, H; self.k = H / 1080; self._mask = {}; self._maps = {}
        yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); self.nx, self.ny = xx / W - .5, yy / H - .5
        self.rad = np.hypot(self.nx * W / H, self.ny)

    def mask(self, cell):
        cell = max(3, int(round(cell * self.k)))
        if cell in self._mask: return self._mask[cell]
        sub = cell / 3; rh = cell; tw, th = cell * 2, rh * 2
        yy, xx = np.mgrid[0:th, 0:tw].astype(np.float32) + .5; tile = np.zeros((th, tw, 3), np.float32)
        for col in range(2):
            off = 0 if col == 0 else rh / 2
            for ch in range(3):
                cx = col * cell + (ch + .5) * sub
                fx = np.exp(-((xx - cx) / (sub * .42)) ** 2)
                yl = (yy - off) % rh; fy = np.clip(np.minimum(yl, rh - yl) / (rh * .2), 0, 1) ** 1.5
                tile[..., ch] += fx * fy
        m = np.tile(tile, (self.H // th + 2, self.W // tw + 2, 1))[:self.H, :self.W]
        self._mask[cell] = m; return m

    def maps(self, ca, barrel):
        key = (round(ca, 2), round(barrel, 3))
        if key in self._maps: return self._maps[key]
        r2 = self.rad ** 2; d = 1 + barrel * r2 - barrel * .25; out = []
        for sc in (1 + ca * self.k / self.W * 2, 1.0, 1 - ca * self.k / self.W * 2):
            out.append((((self.nx * d * sc) + .5) * self.W, ((self.ny * d * sc) + .5) * self.H))
        self._maps[key] = [(mx.astype(np.float32), my.astype(np.float32)) for mx, my in out]; return self._maps[key]

    def blur(self, img, sigma):
        if sigma <= .5: return img
        f = 4 if sigma > 6 else 1; s = cv2.resize(img, (self.W // f, self.H // f), interpolation=cv2.INTER_AREA) if f > 1 else img
        s = cv2.GaussianBlur(s, (0, 0), sigma / f); return cv2.resize(s, (self.W, self.H), interpolation=cv2.INTER_LINEAR) if f > 1 else s

    def camera(self, img, zoom, dx, dy):
        if abs(zoom - 1) < 1e-4 and not dx and not dy: return img
        M = np.float32([[zoom, 0, (1 - zoom) * self.W / 2 + dx * self.k], [0, zoom, (1 - zoom) * self.H / 2 + dy * self.k]])
        return cv2.warpAffine(img, M, (self.W, self.H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)

    def crt(self, img, c, zoom, dx, dy, rng):
        img = self.blur(img, c['soft'] * self.k)
        m = self.mask(c['cell']); img = img * (m * c['mask'] + (1 - c['mask'])) * (1 + c['mask'] * 1.35)
        g = np.array(c['glass'], np.float32); img = img + g * (1 - np.clip(img.max(2, keepdims=True), 0, 1))
        img = img + c['bloom'] * (.55 * self.blur(img, 14 * self.k) + .45 * self.blur(img, 42 * self.k))
        img = self.camera(img, zoom, dx, dy)
        if c['dof'] > 0:
            t = math.radians(c['tilt']); w = np.clip(np.abs(self.nx * math.sin(t) + (self.ny - (c['focus'] - .5)) * math.cos(t)) * 2.4, 0, 1) ** 1.4
            img = lerp(img, self.blur(img, c['dof'] * 14 * self.k), w[..., None])
        mp = self.maps(c['ca'], c['barrel'])
        img = np.dstack([cv2.remap(img[..., i], mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_CONSTANT) for i, (mx, my) in enumerate(mp)])
        img = img * (1 - c['vignette'] * np.clip(self.rad * 1.15, 0, 1) ** 2.2)[..., None]
        n = cv2.GaussianBlur(rng.normal(0, 1, (self.H // 2, self.W // 2)).astype(np.float32), (0, 0), .9)
        img = img * (1 + rng.normal(0, c['flicker'])) + cv2.resize(n, (self.W, self.H))[..., None] * c['grain'] * 1.6
        return img

    def film(self, img, c, zoom, dx, dy, rng):
        img = self.blur(img, c['soft'] * self.k); lum = img.mean(2, keepdims=True)
        img = lerp(lum, img, c['sat']); img = img * np.array([1 + c['warmth'], 1, 1 - c['warmth'] * 1.4], np.float32)
        img = c['fade'] + img * (1 - c['fade'] * 1.6)
        w = c['weave'] * self.k; img = self.camera(img, zoom * 1.01, dx + rng.normal(0, w), dy + rng.normal(0, w))
        n = cv2.GaussianBlur(rng.normal(0, 1, (self.H // 2, self.W // 2)).astype(np.float32), (0, 0), .8)
        img = img + cv2.resize(n, (self.W, self.H))[..., None] * c['grain']
        img = img * (1 - c['vignette'] * np.clip(self.rad * 1.1, 0, 1) ** 2)[..., None]
        return img * (1 + rng.normal(0, .025))


# ---------------------------------------------------------------- main
def render(spec_path, out, half=False, still=None, t0=None, t1=None):
    base = os.path.dirname(os.path.abspath(spec_path)); S = json.load(open(spec_path))
    W, H = S.get('size', [1920, 1080]); fps = S.get('fps', 30)
    if half: W, H = W // 2, H // 2
    crt_g = {**CRT_DEFAULT, **S.get('crt', {})}; film_g = {**FILM_DEFAULT, **S.get('film', {})}
    looks = Looks(W, H); scenes = S['scenes']; starts = np.cumsum([0] + [sc['dur'] for sc in scenes]); total = float(starts[-1])
    gd = S.get('glitch_cut', .2)

    def frame(t, fi):
        rng = np.random.default_rng(fi * 7919 + 13)
        i = int(np.searchsorted(starts, t, side='right') - 1); i = min(max(i, 0), len(scenes) - 1)
        sc = scenes[i]; st = t - starts[i]; ctx = Ctx(W, H, base, rng)
        canvas = np.zeros((H, W, 3), np.float32) + (hexrgb(sc['bg']) if 'bg' in sc else 0)
        for L in sc.get('layers', []):
            s0 = L.get('start', 0); s1 = L.get('end', sc['dur'])
            if s0 <= st < s1: LAYERS[L['type']](L, st - s0, s1 - s0, ctx, canvas)
        tr = sc.get('transition', S.get('transition', 'glitch'))
        if tr == 'glitch' and i > 0 and st < gd: canvas = glitch(canvas, 1 - st / gd, rng)
        nxt = scenes[i + 1].get('transition', S.get('transition', 'glitch')) if i + 1 < len(scenes) else None
        if nxt == 'glitch' and sc['dur'] - st < gd * .6: canvas = glitch(canvas, 1 - (sc['dur'] - st) / (gd * .6), rng)
        p = st / sc['dur']; cam = sc.get('camera', {})
        zoom = lerp(cam.get('zoom', [1, 1])[0], cam.get('zoom', [1, 1])[1], ease(p, cam.get('ease', 'inout')))
        dx = lerp(*cam.get('dx', [0, 0]), p); dy = lerp(*cam.get('dy', [0, 0]), p)
        look = sc.get('look', 'crt')
        if look == 'crt': img = looks.crt(canvas, {**crt_g, **sc.get('crt', {})}, zoom, dx, dy, rng)
        elif look == 'film': img = looks.film(canvas, {**film_g, **sc.get('film', {})}, zoom, dx, dy, rng)
        else: img = looks.camera(canvas, zoom, dx, dy)
        if 'fade' in sc:  # [in_s, out_s] through black
            fi_, fo = sc['fade']; img = img * min(1, st / fi_ if fi_ else 1, (sc['dur'] - st) / fo if fo else 1)
        return (np.clip(img, 0, 1) ** (1 / S.get('gamma', 1.0)) * 255).astype(np.uint8)

    if still is not None:
        cv2.imwrite(out, frame(still, int(still * fps))[..., ::-1]); print('wrote', out); return
    a, b = (t0 or 0), min(t1 or total, total); n = int(round((b - a) * fps))
    cmd = ['ffmpeg', '-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', f'{W}x{H}', '-r', str(fps), '-i', '-']
    if S.get('audio'):
        cmd += ['-ss', str(a), '-i', resolve(S['audio'], base), '-af', f"afade=t=out:st={max(0, b - a - 1.5)}:d=1.5", '-c:a', 'aac', '-b:a', '192k', '-shortest']
    cmd += ['-c:v', 'libx264', '-preset', 'veryfast', '-crf', str(S.get('crf', 23)), '-pix_fmt', 'yuv420p', '-movflags', '+faststart', out]
    pr = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    for k in range(n):
        t = a + k / fps; pr.stdin.write(frame(t, k).tobytes())
        if k % fps == 0: print(f'\r{t:6.1f}/{b:.1f}s', end='', flush=True)
    pr.stdin.close(); pr.wait(); print('\nwrote', out)


if __name__ == '__main__':
    args = sys.argv[1:]; kw = {}
    def opt(name, cast=float):
        if name in args: i = args.index(name); v = cast(args[i + 1]); del args[i:i + 2]; return v
    kw['still'] = opt('--still'); kw['t0'] = opt('--from'); kw['t1'] = opt('--to')
    if '--half' in args: args.remove('--half'); kw['half'] = True
    render(args[0], args[1], **kw)
```

End of SKILL.md
