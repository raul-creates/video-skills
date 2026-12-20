---
name: "ink-cel-cartoon"
description: "Turn any story into a vertical animated short in an old hand-inked cartoon cel style, drawn fully in code (Python SVG, rsvg, Pillow, ffmpeg). Use when Raul asks for an ink cel / old cartoon style video."
---

# Ink Cel Cartoon Shorts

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

Turn any story into an animated short that looks like an old hand-inked cartoon cel, drawn fully in code. No AI image or video generators, no stock art, no photos. The style is fixed. Only the story, cast, sets and palette change.

## 0. Inputs (ask first)

Ask for:
- **Story**: a true event, a legend, a "what if", or just a topic (then pitch 5 story ideas).
- **Length**: default 60 to 90 seconds, or a 10 second test scene.
- **Voice**: user uploads own voiceover, Claude writes a script to record, or captions only with no voice.
- Whether a **sound effects pack** and any **reference frames** will be uploaded.

Everything else is decided from the story: cast, era, sets, palette. If references are uploaded, study them at full size and zoomed to pixel level before drawing anything.

## 1. Rules on content

- Design a new original cast for every story. Never copy a character from references or from any existing channel, studio or franchise.
- Historical figures are fine as caricatures. Never draw a real living person.
- Do not reuse a cast or a set from one story in the next.

## 2. Style bible

**LINE.** Thin dip-pen ink, about 3 to 5 px at 1080 wide. Strokes swell with pressure and end in points. Ink is warm sepia-black (#170b08), never navy or pure digital black. The finest strokes go dark red (#4d140a) and slightly see-through. Outlines wobble a little. Never thick, even, sticker-style outlines.

**COLOUR.** Flat fills, no gradients on characters. Pick 4 or 5 colours per video from the story's world and lock them: one blue (cobalt or periwinkle), one warm skin tone for the whole cast (hot pink, salmon or orange-red), one pale (cream or lilac), and one or two accents (gold, red, green). Skin gets one darker tone where something throws shade and one lighter tone where fat or bone catches light. Nothing else.

**CAST.** Caricature, not anatomy. Every character gets one silhouette and one feature recognisable from across a room: huge jaw, long nose, moustache, gold teeth, hat, hairstyle. Heads are big lumpy masses with small features crowded in the middle. Vary build across the cast: one huge, one thin, one short. Leads get full detail; extras get the same line with fewer marks. Age and weight drawn as structure: jowls, second chin, deep nose-to-jowl folds, stacked eye bags, wrinkles following the skull. Eyes small with a hooded lid, lilac whites and a thick lash line. Facial hair solid black or pale with barbed edges.

**TEXTURE.** Short ticks and dots, never long hatching. Rows of small dashes for fur, wool and knit. Tick marks and pores on skin, bristles for stubble. Patterned cloth gets real pattern: plaid, brocade scrolls, medallions, florals. Stone gets broken course lines and branching cracks. Wood gets grain ticks and plank seams.

**HANDS.** Two separate hands, one lit and one in shade. Padded finger joints, crease ticks at knuckles, a short dark nail that stops at the fingertip, knuckle bumps, a ring where the character would wear one.

**SETS.** Build each location from the story. Light is always two flat tones split by hard diagonal edges. Night: lit surfaces pink or salmon, shadow cobalt, pale moon with a soft halo. Day: pale blue sky, warm sunlit surfaces, blue-violet shadows. Interiors get one shaft of light from a window or door, a warm patch on a cool room. One sparkle glint on any lamp, coin or blade. Behind a close-up, throw the set out of focus.

**PROPS.** Every noun in the script gets a visual. Money, letters, weapons, food and animals drawn in the same ink and flat colour, never left as words.

**EXPRESSIONS.** Each lead gets at least five heads: neutral, blink, anger, smug or joy, shock. Add grief or fear if needed. Open mouths fully drawn: lip rim, dark interior, tongue, both rows of teeth one by one, gums on a grin. When a mouth opens the jaw really drops and chin, jowls and beard go with it. Shock: big lilac discs with pinprick pupils. Anger: small pupils, brows driven down, flared nostrils.

**FINISH.** Every frame gets an old-cartoon pass: soften ink by about 1 px, then unsharp (radius 5, 60 percent) so each stroke gets a faint pale rim. Slow, slight mottling on flat fills. Blur colour channels more than brightness and shift them 2 px off-register. Gentle bloom, warm tone, blacks lifted to deep brown, light vignette, fine grain in brightness only. Fills stay smooth.

## 3. Story structure

1. **Script.** Open in the middle of the worst or strangest moment, present tense, one line. Then who this is, what they wanted, the turn, the twist, and one closing line that lands the point. About 3.5 words per second with almost no pauses (60 s ≈ 210 words). Keep sentences clear and speakable, but write fluid, natural narration: avoid AI-typical fragmented rhythm and repetitive patterns like "No... No... But...". Check every fact in a true story and report anything that could not be confirmed.
2. **Title.** "He [did X] for [Y]" or "How [someone] [outcome]". Give three options.
3. **Shot list.** Break the script into clauses. Every clause gets a shot with: who or what is on screen, an expression, a body action, a camera move. If a clause cannot be acted out, rewrite it.
4. **Shot rhythm.** Cycle close-up, wide, prop insert, reaction. Never the same framing twice in a row. A second character reacting on screen in at least a quarter of the shots.
5. **Pace.** Picture changes about every 2.3 s, something new starts about every second, something moves in at least 95 percent of frames.
6. **Camera.** Never still: push-ins, drifts, orbits around a set, punch-ins on reveals. No hard cuts. Move between locations with a zoom-whip or blur-whip of 4 to 6 frames.
7. **Acting.** Pose changes snap in one frame and overshoot on a spring. Calm: slow breathing and a blink. Smug: chin up, head cocked, silent chuckle. Shock: head back, body recoiling, hands flying off what they hold. Anger: fist up, head forward, chest heaving. Grief: head down, shoulders dropping, slow. Faces change every 0.3 to 0.8 s while on screen.
8. **Background life.** Something always moves behind the action: smoke, embers, birds, water, flags, a crowd.
9. **Captions.** Bold rounded yellow (#ffe21a) with a dark outline, lower middle of frame, 1 to 3 words, timed to spoken words. Each chunk arrives dim for 3 frames, then goes full. Keep clear of faces and hands.

## 4. Build pipeline

First check the toolchain (`python3`, `rsvg-convert`, `ffmpeg`, Pillow, numpy, optionally Whisper) and install what is missing.

1. Python writes SVG, rsvg-convert rasterises it, Pillow and numpy composite frames, ffmpeg encodes. 1080x1920, 30 fps.
2. With a voiceover, time every word first (Whisper if available; otherwise get the script and spread words across the audio by length) and hang every shot, action and caption on those times. No voice: about 1.1 s per caption chunk. When a character speaks on screen, drive the mouth with Rhubarb Lip Sync (github.com/DanielSWolf/rhubarb-lip-sync, MIT, outputs are ours): `rhubarb -r phonetic -f json voice.wav` (phonetic recogniser for Spanish; PocketSphinx is English-only; pass `-d script.txt` with the dialogue to help it). It returns timed mouth shapes A to H plus X for rest; draw one mouth per shape for each lead's head and switch them on those times, holding each shape at least two frames.
3. One ink function turns a point list into a filled, variable-width polygon: Catmull-Rom smoothing, pressure modulation, tapered ends, slight wobble. Every line uses it. Never use SVG stroke.
4. Write the reusable kit once, then build each story from it: ink, ticks, dash rows, fur, cracks, masonry, scrolls, medallions, fingers, teeth, eyes with a lid, jaw-drop warp.
5. Jitter polygon edges so shapes look hand-cut. Fixed random seed, reseeded at the start of every body part, so each part redraws identically every frame and only what changes moves.
6. Each lead is a jointed cut-out rig: body, each arm, collar or shoulders, one head per expression, hands, plus any extra pose the script needs. Each part on its own transparent layer with its own pivot, on a canvas padded left and right, rendered at 2x. Extras can be single drawings with a breathing bob.
7. Each set in depth layers (foreground, mid, back, sky) for parallax.
8. Per frame: pose the joints, multiply by the camera matrix, draw each layer straight to output size with one affine transform. Apply the finish to the composed frame, then burn captions on after so text stays crisp.
9. Encode one mp4 per shot with libx264 CRF 17, whips inside the shot files, join with the concat demuxer and stream copy. Add sound last with video stream copied.
10. **Sound.** If a sound effects pack is uploaded, use it. One effect per event (whoosh on a whip, sting on a shock, hit under an impact, chime on a reveal), each peak on its impact frame, about 8 per 10 seconds, all under the voice.

## 5. Gotchas

- Thick brush outlines look like sticker art.
- Normal face proportions read as generic cartoon: exaggerate the head, shrink the features.
- Long flowing hatch strokes are wrong; use ticks, dots, dash rows.
- Two characters with the same silhouette get confused: change build, hat or hair.
- A nail drawn past the fingertip turns a hand into a claw.
- A beard or moustache covers a grin unless the smile is wide enough to clear it.
- Tight close-ups hide hands and raised arms: pull wider whenever the body acts.
- Clamp the camera so it never shows past the edge of a set.
- If the whole drawing shimmers between expressions, a part is not being reseeded.
- A puppet rig cannot turn a head or change a silhouette: every outline-changing pose needs its own drawn part.
- With references, compare stills side by side at pixel level, give an honest percentage for how close each is, and list what still gives it away. Do not round up.

## 6. Approval flow

Ask the inputs. Then show, in order, waiting for a yes at each step:
1. Script and three titles.
2. Design sheet for cast and sets with the locked palette.
3. Shot list with a contact sheet of one still per shot.

Then render the video, deliver it, and say plainly anything that came out weaker than planned.

End of SKILL.md
