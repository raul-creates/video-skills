#!/usr/bin/env python3
"""Build the portable copy of the skills (ChatGPT, Codex, Antigravity, Gemini): gpt/<skill>/ and descargas/gpt/*.zip.
Run from the repo root: python3 tools/export-gpt/build.py"""
import pathlib, re, shutil, zipfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC, OUT, DL = ROOT / "skills", ROOT / "gpt", ROOT / "descargas" / "gpt"

HEADER = """
> **Read it whole.** Antigravity preloads only the first 24,000 bytes of a skill and cuts the rest. If you can't see the line `End of SKILL.md` at the bottom, open this file from disk and read on in parts (at most 800 lines or 45 KB each) before choosing a route. Search the files in `references/` for the section you need and read only that part.
> **Portability.** Written for Claude; this copy is adapted for ChatGPT, Codex, Antigravity and Gemini. Source and latest version: https://github.com/raul-creates/video-skills (folder `gpt/`). Where the text still names a Claude tool, translate it:
> questions to Raul = ask in chat, short options he can pick; "send the file" = give him the file (a download link in ChatGPT, the saved path in Codex and Antigravity);
> an "artifact" = one self-contained HTML page: hand over the .html file (claude.ai artifact links open only for Raul);
> `~/.claude/skills` = this platform's skills folder (Codex: `~/.agents/skills`, on Windows `%USERPROFILE%\\.agents\\skills`; Antigravity: `~/.gemini/config/skills`, on Windows `%USERPROFILE%\\.gemini\\config\\skills`, or `.agents/skills` inside one project);
> `claude mcp add` = `codex mcp add <name> -- <command>` (or a `[mcp_servers.<name>]` table in `~/.codex/config.toml`, `args` as a list); in Antigravity, an entry under `mcpServers` in `~/.gemini/config/mcp_config.json`;
> a Claude Code plugin (`/plugin install ...`) doesn't install here: clone its repo and read its SKILL.md files directly.
> "Claude in Chrome" = this platform's browser tool in Raul's own signed-in browser, or else give him the model, settings and prompt to paste;
> the Adobe connector's tools, when this platform doesn't have them = search stock.adobe.com/free in the browser with the same filters;
> Skills named in backticks that aren't installed here (`suno-v6`, `hook-writer`, `ai-video`, `flux`...): do that part yourself.
> Licences, the channel rules and the no-likeness rules are the same on every platform.
"""

RENDER = ("Render discipline: one source file and one render per scene, join scenes with "
          "`ffmpeg -f concat -c copy` (same codec, size and fps), look at 3-4 frames of each scene "
          "before the full render, and never re-encode a file twice.")

ENV0 = """## 0. Which sandbox you're in (ChatGPT, Codex cloud, Gemini app)

Section 1 describes the Claude cloud sandbox this skill was tested in. ChatGPT's and Codex cloud's differ, so probe once before routing:

```bash
python3 -V; node -v; ffmpeg -version | head -1; which chromium chromium-browser google-chrome
nproc; free -g; df -h . | tail -1
pip download --no-deps -q -d /tmp/p pillow && echo PIP_OK
npm view remotion version && echo NPM_OK
git ls-remote https://github.com/remotion-dev/remotion HEAD >/dev/null && echo GITHUB_OK
```

- **npm, pip and GitHub work** (Codex cloud with internet access on in the environment settings, ChatGPT agent mode): the routes work as written; install as section 3 says.
- **No package network** (ChatGPT's usual code tool): only what is preinstalled, usually Python with Pillow, NumPy, matplotlib, OpenCV and often ffmpeg. Routes that still work: frames drawn in Python (NumPy or Pillow, piped to ffmpeg), matplotlib animations, ffmpeg filters, cutting and mastering. Remotion, Playwright capture, Manim, Kokoro and anything cloned from GitHub wait for Codex on the laptop (`video-studio`). Tell Raul in one line which route can't run here and offer the closest one that can.
- **No code tool at all, or one that can't write video** (often the case in the Gemini app): do the script, the direction plan and the prompts, and leave the render for Antigravity or Codex on the laptop.
- Keep test renders short (720p, a few seconds); downloads from ChatGPT have size limits.

"""

LAPTOP0 = """## 0. Codex or Antigravity on Windows

Commands here are written for Git Bash (`/c/Users/hp/...` = `C:\\Users\\hp\\...`). If the agent runs in PowerShell, translate them, or run them through `bash -lc "..."` when Git Bash is installed. Run the inventory in section 2 before anything else, as written.

"""

PORTABLE = {"produccion-videos"}  # works on every platform as is, and carries scripts: no gpt/ copy

EX = {"video-studio-cloud": "3b or 3g", "video-studio": "4f or 4l"}

SPLITS = {  # skill: (heading that starts the moved block, file) in order; block ends at next listed heading or at keep_from
    "video-studio-cloud": ([("## 3. Setup", "setup.md"), ("## Outside toolkits", "toolkits.md")], "## 4. Output defaults"),
    "video-studio": ([("## 4. Recipes", "recipes.md"), ("## Outside toolkits", "toolkits.md")], "## 5. Output defaults"),
}

def subs(t):
    t = re.sub(r"Also follow the `video-making` skill for render discipline \([^)]*\)\.", RENDER, t)
    t = t.replace("each one AskUserQuestion (or a plain question when that tool is missing)", "each one a short question with options")
    t = t.replace("each one AskUserQuestion (or a plain question)", "each one a short question with options")
    t = t.replace("Use one AskUserQuestion per round (or a plain question when that tool is missing).",
                  "Ask one short question with options per round.")
    t = t.replace("Send them with SendUserFile", "Give them to him as files")
    t = t.replace("Send the MP4 with SendUserFile.", "Give him the MP4 as a file.")
    t = t.replace("Send it with SendUserFile.", "Give him the file.")
    t = t.replace("This version runs in a local Claude Code session on his Windows laptop",
                  "This version runs in a local agent session (Claude Code, Codex or Antigravity) on his Windows laptop")
    return t

def build(name):
    source = SRC / name
    text = subs((source / "SKILL.md").read_text(encoding="utf-8"))
    fm_end = text.index("\n---", 3) + 4
    front, body = text[:fm_end], text[fm_end:]
    refs = {}
    if name in SPLITS:
        parts, keep_from = SPLITS[name]
        marks = [h for h, _ in parts] + [keep_from]
        idx = [body.index("\n" + m) + 1 for m in marks]
        for (h, fname), a, b in zip(parts, idx, idx[1:]):
            refs[fname] = body[a:b]
        body = body[:idx[0]] + "## Moved to reference files\n\n" + "".join(
            f"- `references/{f}`: {h.lstrip('# ')} (open it and read only the subsection the route needs).\n"
            for h, f in parts) + f"\nSection references such as {EX[name]} point into those files.\n\n" + body[idx[-1]:]
    first_h2 = body.index("\n## ") + 1
    extra = ENV0 if name == "video-studio-cloud" else LAPTOP0 if name == "video-studio" else ""
    body = body[:first_h2] + extra + body[first_h2:]
    h1 = body.find("\n# ")
    at = body.index("\n", h1 + 1) + 1 if h1 >= 0 else 0
    body = body[:at] + HEADER + body[at:]
    authored_refs = {p.name: p for p in (source / "references").glob("*.md")}
    overlap = authored_refs.keys() & refs.keys()
    if overlap:
        raise ValueError(f"{name} authored references overlap generated files: {', '.join(sorted(overlap))}")
    d = OUT / name
    shutil.rmtree(d, ignore_errors=True)
    d.mkdir(parents=True)
    if refs or authored_refs:
        (d / "references").mkdir()
    (d / "SKILL.md").write_text(front + body.rstrip("\n") + "\n\nEnd of SKILL.md\n", encoding="utf-8", newline="\n")
    for f, c in refs.items():
        (d / "references" / f).write_text(f"# {name}: {f[:-3]}\n\nPart of the `{name}` skill; SKILL.md has the routing table.\n\n" + c, encoding="utf-8", newline="\n")
    for f, path in authored_refs.items():
        shutil.copyfile(path, d / "references" / f)
    return d

def zipdir(d, z):
    for p in sorted(d.rglob("*")):
        if p.is_file():
            z.write(p, p.relative_to(d.parent))

if __name__ == "__main__":
    shutil.rmtree(DL, ignore_errors=True); DL.mkdir(parents=True)
    names = sorted(p.name for p in SRC.iterdir() if (p / "SKILL.md").exists() and p.name not in PORTABLE)
    dirs = [build(n) for n in names]
    with zipfile.ZipFile(DL / "video-skills-gpt-todas.zip", "w", zipfile.ZIP_DEFLATED) as allz:
        for d in dirs:
            with zipfile.ZipFile(DL / f"{d.name}.zip", "w", zipfile.ZIP_DEFLATED) as z:
                zipdir(d, z)
            zipdir(d, allz)
        for extra in (OUT / "README.md", OUT / "proyecto-chatgpt" / "INSTRUCCIONES.md"):
            if extra.exists():
                allz.write(extra, extra.relative_to(OUT))
    for d in dirs:
        print(d.name, [(p.name, p.stat().st_size) for p in d.rglob("*.md")])
