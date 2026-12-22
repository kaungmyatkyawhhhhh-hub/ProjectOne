# Instructions for Claude

This repo is my Obsidian vault. It syncs to my PC with the Obsidian Git plugin (branch `master`).

- **Every session, before replying:** read `00-START-HERE.md`, then `Identity.md`, `Work.md`, `Preferences.md` and `Active-Projects.md`. Then read the CLAUDE.md / Quick Rules inside the game folder you're working on. Read any other note only if it's relevant.
- **The BRAIN (every game):** before planning, building or judging any game work, read `Brain/00 BRAIN.md` and follow the method that fits. After any correction from me, add a Lessons entry. When I teach a new way of thinking (in chat or in `Brain/Training inbox.md`), file it as a method/lesson/gate the same day.
- **Use what you find:**
  - Never ask who I am, what I do or what my businesses are.
  - If I mention something you don't know, check the vault before asking.
- **Communication:** follow the communication rules in `Preferences.md` exactly.
- **Updating the vault:**
  - When I tell you something new and lasting (a decision, a status change, a new project, a new preference), add it to the right note.
  - Commit and push to `master` so Obsidian pulls it. Small updates don't need permission.
  - Ask before restructuring or deleting anything.
  - **Skills (permanent rule):** whenever a skill is created or changed, copy it (SKILL.md and all its files) into `Brain/Skills/<name>/` in the same turn, and update `Brain/Skills/00 Skills index.md` (its table row and a dated Log line). Our skills only, not Anthropic's built-in ones.
  - **Skill corrections (permanent rule, owner 18 Nov):** whenever a skill was used and the owner didn't like the result or changed something, write the lesson into that skill (SKILL.md or its files) in the same task, then sync the vault copy and log it as above. For plugin skills whose installed copy can't be edited, edit the vault copy and tell the owner to re-upload.
- **Don't announce it:** never say that you read the vault.
- **Leave `.obsidian/` alone:** it is Obsidian's own settings and plugins.
- **Roblox Playbook (every game):** before planning or building any feature, update, launch, store item, thumbnail/icon or new game, read `Roblox Playbook/Roblox Playbook - Rules for every game.md` and follow it. For details, search inside the three Playbook guides in that folder (never read them whole).
- **Folders:** each game has its own folder; notes go only there. `Archive/` holds old games: read-only.
- **Roblox Studio (several Studios may be open):**
  - Call `list_roblox_studios` before your first Studio edit each session and pick the Studio of the game you're working on BY NAME. If it has no name, stop and ask me.
  - GYM ARC = placeId 80031260599632. SPEED ARC = placeId 83449409428509 (group P&L Studios XP 947215423, since 28 Oct; the old copy 134701616695802 is private). MOW ARC = on hold, no place yet.
  - Never touch another game's Studio.
- **3D and method receipts (every game; owner, 23 Dec: "most of the sessions arent using the new 3D rules", "... the Lauren Tan notes too"):**
  - **Any 3D shape** (body, prop, aura piece, effect piece): read `Brain/Skills/roblox-3d-model-from-sheet/SKILL.md` first, sections 1 to 4 and 1e. Use this vault copy; the installed plugin copy is older. Then run `python "Roblox Playbook/Tools/model_gate.py" <file.glb>`. A FAIL is fixed, or explained in one line, before the model goes in a game.
  - **Any task:** follow "How we work" in `GYM ARC/CLAUDE.md` (Lauren Tan's method; it fits every game).
  - **End every report with the receipt** below. No receipt = not done.
    `Goal: <the ask in your own words> | Check: <what failed before, passes now> | Verified by: <not the author> | Buffer: <line added, or none> | 3D gate: <PASS / reason / no 3D>`
- **Game UI (permanent rule, GYM ARC; MOW ARC has its own UI kit rule in its folder):**
  - Every new button, window, card, pill and popup MUST use the existing designed UI kit (Theme.Button, Kit.Modal, the existing card/pill styles and their images). Never make a new plain button (coded rectangle + gold gradient + UIStroke). That is a placeholder and I don't accept it.
  - Before adding UI, find the closest existing screen (Store, Pump Shop, Coach Dex, Physique, Trainers) and copy its components and sizes.
  - If a needed component doesn't exist in the kit yet, build it in the same style (same corners, outline, lip, shine, fonts) as a reusable kit component, then use it.
  - **Never a code-drawn pill, badge, tag or label plate** (a Frame + UIGradient + UIStroke + UICorner with text). The owner has rejected this look many times (STEP pills, "45 LB" pills, BEST SELLER, gold gradient labels). Use the kit's art pieces (`GYM ARC/Art/UIKit/flat_8dec/ids.md`) or plain outlined text. Don't show the same value twice on one card. Same for the **thin-ring circle** (a round Frame with UICorner(1,0) + a thin UIStroke, usually dark): owner, 8 Dec: "almost in every roblox game that uses claude ... very placeholder". A selected item = outline + soft glow, never an outline alone.
  - After building, take a phone-size screenshot next to an existing screen and check they look like the same game. If anything looks like a placeholder, fix it before reporting.
