# Instructions for Claude

This is my Obsidian vault. It is **public** on GitHub (branch `master`): no keys, private details or bought pack files in a commit.

## Start
- Read `Preferences.md` and `Active-Projects.md` (one page), then the CLAUDE.md of the game you work on. Open other notes only when you need them.
- Check the vault before asking me something. Never ask who I am or what I do. Don't say that you read the vault.
- Follow the communication rules in `Preferences.md` exactly.

## Notes
- Rules files (every CLAUDE.md) stay under 1,500 words: replace a line instead of adding one, details go in a dated note. `vault_doctor.py` checks it.
- Anything new and lasting (decision, status, preference) goes into the right note the same day. Small updates need no permission. Ask before restructuring or deleting.
- Each game's notes stay in its own folder. `Archive/` is read-only. Leave `.obsidian/` alone.
- **Save notes with one command, once, when the task is done:** `bash "Roblox Playbook/Tools/vault.sh" put "message" file…` (online and on this PC). `get`, `show` and `line` are explained at the top of that file. Only your own files. (Myanmar City: `Games/CityLegends/tools/safe_push.sh` instead.) Never reset, stash or switch branches: other sessions work in this folder.
- **One job, one fresh session** with a short brief; hand over in files (a `README.md` next to the work), not in long chats.
- **Save notes with one command, once, when the task is done:** `bash "Roblox Playbook/Tools/vault.sh" put "message" file…` (online and on this PC). `get`, `show` and `line` are explained at the top of that file. Only your own files. Never reset, stash or switch branches: other sessions work in this folder.
- **One job, one fresh session** with a one-page brief; at about 150 steps hand over in files (a `README.md` next to the work) and finish.
- Read only what the task needs. Search long notes, don't read them whole. Test pictures stay in your scratch folder.
- Skills: change a skill = copy it to `Brain/Skills/` and log it; my corrections go into the skill.

## Before game work
- `Brain/00 BRAIN.md`: pick the method that fits. My corrections become a Lessons entry.
- `Roblox Playbook/Roblox Playbook - Rules for every game.md` before a feature, launch, store item, icon or new game. Search the three Playbook guides, never read them whole.
- **Videos I sent for every game** (`Roblox Playbook/Research notes/`), read the one that fits: 3D model = `2026-12-22 Watch study - lihfolk Opus 5.6 3D modeling guide.md`; icon or thumbnail = `2026-12-23 Watch study - nebula.blx Opus 5.6 thumbnails (home page test).md`; cutscene or big effect = `2026-12-22 Watch study - How people use Opus 5.6 for Roblox (4 TikToks).md`.
- `GYM ARC/Art/Bought packs/README.md` (for every game): use a bought pack before making your own.
- **One small finished piece first** (look, movement, sound, phone size), my yes, then the rest of the set. Never a whole set before my yes. Why, and the whole workflow: `Roblox Playbook/2026-12-27 Best workflow, sound included.md`.
- Must it be as good as a reference and one try isn't enough? Skill `reach-the-reference` (`Brain/Skills/`): one piece, one reference, written feedback after every miss, my word decides. Works for shops and pictures too.
- Cheapest test first: before a day of work, ask what quick test answers the question.
- How we work (every game): the section with that name in `GYM ARC/CLAUDE.md`.

## Sound (as important as the look)
- No feature is done without its sound: press, hit, reward, refusal, open, close. Big moments get their own sound, never a reused one. Write the sounds in the brief.
- Real recordings only (Roblox's Pro Sound Effects and APM libraries), never made by code or AI. Heard all the time: 3 to 5 clips with small pitch changes. Clear on a phone speaker, music goes quieter in big moments, always something to see too.
- How: `Brain/Skills/roblox-game-sounds/SKILL.md`. You measure sound but can't hear it: ask me to listen for a minute before you call new sounds good.

## Studio
- Call `list_roblox_studios` first and pick your game's Studio by name or placeId. No match: stop and ask. Never touch another game's Studio, never open one yourself.
- GYM ARC 80031260599632, Myanmar City 121430381830562, Creature Tower Defense 91604380342391.
- Publish only with my yes.

## 3D
Any 3D shape, effects too: read `Brain/Skills/roblox-3d-model-from-sheet/SKILL.md` (this copy, not the installed one), then run `python "Roblox Playbook/Tools/model_gate.py" <file.glb>`. A FAIL is fixed or explained before the model goes in a game.

## Screens
- Use the game's own kit and look, but give each screen its own layout: a screen I liked is not a template. One look in the whole game.
- Never a placeholder: no plain coded rectangle, pill, badge or thin-ring circle. Use art pieces or outlined text.
- The same value never twice on one card. Selected = outline and glow.
- Take a phone-size picture next to a finished screen before you report.

## End of every work report
`Goal: <my ask in your words> | Check: <failed before, passes now> | Verified by: <not the author> | Buffer: <line added, or none> | 3D gate: <PASS / reason / no 3D>`
