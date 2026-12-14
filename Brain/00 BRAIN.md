---
tags: [brain, index]
created: 2026-11-09
---
# BRAIN: how Claude thinks for every game

Owner (9 Nov): "obsidian is ur brain so i want to train ur brain which makes u smarter for all our games".
Every Claude (Cowork, Claude Code, the night shift) reads this note before planning or judging ANY game work. It's short on purpose: it points to the detail.

## How it works (4 layers)
| Layer | What it holds | Where |
|---|---|---|
| **1. Methods** | HOW to think through a kind of problem, step by step (the owner's named methods) | [[#Methods]] below, folder `Brain/Methods` |
| **2. Lessons** | mistakes we made → the rule that stops them happening again | [[Roblox Playbook/Lessons - Galaxy to +1 SHRINK (feel - sound, VFX, screen FX, lighting)]] |
| **3. Gates** | checklists that must pass before a launch / update / new game | [[Brain/Methods/Launch gate]] |
| **4. Knowledge** | everything researched in 2 months, as 10 short notes (K01-K10) with the key rules and numbers, plus a map of every research note | [[Knowledge map]] |

## Knowledge (read the K note before planning in that area)
| Area | Note |
|---|---|
| Platform, discovery, kids, rules | [[K01 Roblox platform and discovery]] |
| First session, retention | [[K02 First session and retention]] |
| Incremental design, pacing | [[K03 Incremental design and pacing]] |
| Money | [[K04 Monetization and economy]] |
| Ads, storefront, video | [[K05 Marketing, ads and storefront]] |
| Art, UI, VFX, sound, lighting | [[K06 Art, UI, VFX, sound and lighting]] (+ the 11 Nov studio polish rules; full research: [[2026-11-11 Research - Shark game world and polish bible (deep research report)]]) |
| Tech, performance, tools | [[K07 Tech, performance and tools]] |
| Updates, LiveOps, analytics | [[K08 LiveOps, updates and analytics]] |
| Ideas, trends | [[K09 Game ideas and trends]] |
| Deals, how we work | [[K10 Business, deals and how we work]] |

## Methods
Use the method when its trigger fits. Each one lists its steps, its tools and an example.
| Method | Use when | Note |
|---|---|---|
| **Owner eye (ALWAYS)** | before building anything (study first) and before calling anything done; the owner's whole eye as checks, grown with every correction | [[Brain/Methods/Owner eye]] |
| **Impatient kid simulation** | checking or fixing a game's first minutes, "players quit early", before any launch | [[Brain/Methods/Impatient kid simulation]] |
| **Overstimulated kid simulation** | the screen may get too busy: stacked popups / toasts / sounds, kids miss the key message; before any launch with new popups | [[Brain/Methods/Overstimulated kid simulation]] |
| **Quality-nerd kid simulation** | a map, world or UI judged by eye; "does it look cheap / AI-made?"; before any launch | [[Brain/Methods/Quality-nerd kid simulation]] |
| **Debate kids simulation** | "would a group of friends pick ours over X?"; finding kids' objections; before the launch scope / ads | [[Brain/Methods/Debate kids simulation]] |
| **Kid focus group (ChatGPT)** | what goes in an update / new game; "would kids pick ours over X?"; before ads | [[Brain/Methods/Kid focus group (ChatGPT)]] |
| **Dead game method** | new game ideas, new features, "what would make this fun" | [[Brain/Methods/Dead game method]] |
| **Launch gate** | before ANY public launch or big update | [[Brain/Methods/Launch gate]] |
| **Real-world look match** | building a real place / building / object; "it doesn't look like the real one"; scale questions | [[Brain/Methods/Real-world look match]] |
| **Reference study** | before making a video, UI, icon or anything the owner will judge by eye | [[Brain/Methods/Reference study]] |
| **Data first** | any "why is X bad" question (ads, likes, playtime, money) | [[Brain/Methods/Data first]] |
| **Catalogue fix (monetization)** | low payer %, "the shop isn't tempting", items don't sell, before adding any paid item | [[Brain/Methods/Catalogue fix (monetization)]] |
| **Monetization psychology (study of top games)** | "their shop is so tempting", before designing a store / offer / pass icons, or in a new genre: pull the real catalogue by API, watch spend videos, name every trick, filter it with kid rules, rank our changes | [[Brain/Methods/Monetization psychology (study of top games)]] |
| **ChatGPT art pipeline** | any game art (icons, UI, VFX, textures, badges) | [[Roblox Playbook/Prompt for a friend's Claude - ChatGPT art pipeline for Roblox]] (skill: roblox-chatgpt-art-pipeline) |
| **Video pipeline** | TikTok / Roblox page videos | [[Roblox Playbook/Prompt for a friend's Claude - Roblox game video pipeline]] (skill: roblox-game-video-pipeline) |

## How the owner trains the brain
1. **Drop it in the inbox:** write one line in [[Brain/Training inbox]] ("When X, do Y, because Z" or "new method: ..."). Any length, any language.
2. **Or say it in chat:** "teach you this", "make it a method", "remember this rule". Claude files it the same day.
3. **Claude turns it into the right layer:** a method (how to think), a lesson (a rule from a mistake), a gate item (a check), or knowledge (facts). The night shift empties the inbox every night.
4. **Every correction counts:** when the owner says something is bad, Claude writes the cause + the rule in Lessons, so the same mistake never comes back in any game.
5. **Methods get better:** after each use, Claude adds what it learned to the method note ("Used on: ... / Learned: ...").

## Rules for Claude
- Before planning any game work: check this note's Methods table. If a method fits, follow it (and say which one in one line).
- After any owner correction: add a Lessons entry (what felt bad / cause / fix / rule).
  - (14 Dec, Fix a Bot, owner: "rn i feel like our game is just a text reading game of interactions"): cause = every step was a sentence (work order text, "Move closer: X", voltage and RPM numbers, a board to read). Rule: a new player should never have to read to know what to do. Use cues kids already know: one bouncing arrow on the next thing, broken = red + smoke, new = green glow, readouts as pictures (battery icon, bars), buy = step on a green tycoon pad, goal text 2-4 words. Check each step with the sound off and the text hidden.
  - (10 Dec, GYM ARC lift kit sounds, owner: "what is inferno thunder galaxy gold?"): cause = I made sound sets for kits that exist only as unused config themes (Config.LiftFX ready kits), treating "the other paid lifting VFX" as everything in the config. Rule: build assets only for items that are in the game or scheduled with a date; a theme sitting in a config table is not a product. When a task says "the others", list them by name and status first.
  - (9 Dec, GYM ARC talents removal v3356, founder: "your talent removal broke lifting ... every REP errors, owner gets 0 EXP"): cause = I moved TalentService out and trusted `pcall(require, script.Parent.TalentService)`. But `script.Parent.TalentService` is looked up BEFORE pcall runs, so a missing child throws on every rep. My test never pressed REP (MCP taps don't register), so I saved untested. Rule: after removing or moving any module, grep every reference (code lines, not comments) and change each `X.Child` lookup to `:FindFirstChild` or a no-op. Then play ONE real rep (or call the server rep path) before saving. If the core loop can't be exercised, don't save; say so.
  - (9 Dec, GYM ARC North Star stand + Store preview, owner: "his head kind of blocks the price tag ... in the preview, the character look so bad and animations are so bad too"): cause = a pose/float was judged alone, never against the text above it, and the preview copied whatever avatar the player had (a 4'0" rookie in a stiff statue that snapped into a flex). Rule: any moving display body is measured against the text it sits under at the top AND bottom of its motion, plus its FX (a serpent surge rose over the price in 20% of frames). A store preview uses the item's showcase body, a grounded idle that never stops breathing plus an eased beat, and a pose with no fist in front of the face. Full entry in the Lessons note.
  - (10 Dec, GYM ARC lift-VFX sounds, owner: "what is inferno thunder galaxy gold?"): cause = I briefed "make sound sets for the other paid lifting VFX" without checking which exist; the worker took unused config theme names as products and made 4 sets nobody needed. Rule: before any "all the other X" brief, list the real ones in the live game (sold or scheduled) and name them in the brief.
  - (8 Dec, GYM ARC founder shift, my own miss): my first camera fix added more raycasts and the re-test showed the SAME view, because (a) a teleport set the camera after my code and (b) the blocking machine's pads/plates are CanQuery off. Rule: when a visual fix shows no change, first prove which code wrote the value last (temporary Studio prints with os.clock on every writer), then fix; test "what blocks the view" with model boxes projected on screen, never with rays alone.
  - (8 Dec, City Legends doors, owner: "make the doors looks good with no error or invisible parts"): cutting a door out of an imported car breaks things you can't see in a flat render: the knife drops the paint's custom normals (crumpled gloss), a plane cut twice leaves slivers, loose body pieces inside the door's box ride away with the door. Rule: after every mesh cut, copy the original shading back (DataTransfer custom normals), check shading in a lit close-up, run a see-through-gap test with the closed door, and view the door swung open in Studio before switching it on.
  - (8 Dec, GYM ARC season badges, owner: "rn people still getting the pumpkin spice badge"): cause = a badge made after its event plus a "retroactive on join" backfill, so a seasonal reward kept firing months later. Fix = one window check (Seasons.TitleOpen) used by the grant, the rep counter and the join backfill. Rule: every time-limited reward checks its window at EVERY award path (earn, join backfill, retries), not only where progress is counted. Also: in Studio Play the test player may be the owner's real save; check IsPersistent before writing test data, and read the DataStore copy first so it can be restored.
  - (8 Dec, GYM ARC Christmas Climb, owner on STEP pills, outline-only selection and ring nodes): cause = the redesign drew tags, the selected state and track nodes in code (Frame + gradient + stroke + corner) while kit art existed. Fix = Kit.SlantTag tags, thin outline + pulsing HeroSoftGlow, prize-picture nodes. Rule: before shipping a screen, list every coded Frame with a UIStroke/UIGradient on it and swap each for kit art; check the result in Play at 1920 and phone.
  - (7 Dec, GYM ARC, muscle skins: painted textures "always ugly", then a plain smooth body "even worse, no vascularity or anything or gradients or texture-materials"): "ugly texture" does NOT mean "no texture". A premium skin needs relief that follows the body (veins as normal-map tubes along the limb), a value gradient (deep in hollows, light on highs) and a real material (roughness/gloss split). It never has flat paint or drawn lines. Show ONE skin (old | smooth | rich) before rolling a recipe out to all. Full entry in the Lessons note.
  - (7 Dec, GYM ARC, Gym League study): when a rival's shop feels tempting, read its product descriptions before judging (its "2,100/3,500" is real global stock). Copy the honest levers (a 30 R$ permanent entry pass, "A + B" bundles under the real sum, passes others can SEE, a real sold-counter). Never copy anchor-only twin products or paid power in competitions. Premium icons = more light on a dark field in one fixed frame. [[2026-12-07 GYM ARC - Gym League monetization study]]
  - (7 Dec, GYM ARC founder shift): a computed standing spot must be checked for walls, bodies AND CanQuery-off visuals (plates, sleeves) via the model's box; spatial queries miss them. Full entry in the Lessons note.
  - (7 Dec, GYM ARC, owner: "use gemini to measure things, theyre pretty good and accurate at measuring and calculating"): measuring and calculating from shots (text px heights, symmetry, overlaps, gaps) goes to Gemini with ONE image and a short numbered ask; four images in one prompt made it error. Check its findings against world numbers (a 3/4 camera makes symmetric boards look uneven).
  - (7 Dec, GYM ARC north-star v5): `Model:ScaleTo` scales around the pivot, and imported models can have a pivot far away: re-centre the bounding box after scaling, then screenshot.
  - (7 Dec, GYM ARC flat-pills): `open_application "Roblox Studio"` to bring Studio forward LAUNCHED a new Studio start window (the never-open-own-Studio rule). To front an open Studio, just take a computer-use screenshot / click its window; never call open_application for Studio.
  - (7 Dec, GYM ARC, North Star "it look just like a part floating" / "the star dont even move" / "the vfx sucks. we gotta make all vfx in blender"): a premium effect needs light (glow + flare sprites, Neon core), motion that never stops (Reduced Motion = half speed, never frozen) and EVERY layer made in Blender (EEVEE + bloom renders), not one Blender mesh with stock/Python sprites around it. Paid auras are their own whole effect, not a generic preset plus extras. Skill roblox-3d-model-from-sheet updated.
  - (7 Dec, GYM ARC LIFT FX, owner "did u even use the /roblox-3d-model-from-sheet skill"): invoking a skill is not following it. Before reporting, tick each of its steps against a file that exists (sheet, spec, gate image); a step without a file did not happen. Never write a script header or report naming a step that was skipped.
  - (7 Dec, GYM ARC, North Star "NOO, players wont buy if its look only"): a paid limited's description must lead with what it DOES (boost numbers + unique perk), then the scarcity line; never "look only"/"cosmetic". Change every place the text lives (Config, Store card, Creator Hub description). Full entry in the Lessons note.
  - (7 Dec, GYM ARC plates "no design but i like how they are reflecting"): a premium tier in a set keeps the approved shape/finish AND its own surface design (the owner's weight-band refs); never strip the design to make it "match". Entry in Owner eye log.
  - (7 Dec, GYM ARC, auras "this looks so bad" x3): an aura is energy ON the body (spiral wisps, body glow, sparkles at varied depth), judged moving from front/back/3-4 in Play next to an approved aura. Never a row of flat same-size billboards; fix the shared builder for every aura. Chips/pills use the kit's finished badge (lit, rim, lip, icon, live countdown), never a flat hairline pill. Full entry in the Lessons note.
  - (8 Dec, GYM ARC, North Star stand "needs to be bigger" -> "not bigger, i meant wider"; "the 2 icons ... looks bad, gym league one is way better"): ask "bigger in which axis" before scaling a showpiece; measure the free wall run first (here 14.4 studs between doorway and desk) and say the cap. Header = GL style: no dark plate, big framed product tiles with the item name on the tile, title + live stock + price floating free. A try-on mannequin copied from the player must be reset to its rest pose (joints) or it inherits the menu/emote pose (head looking down = hair, no face). Check side views: items lined up in front of the mannequin hide it from oblique angles; keep them level with it.
  - (7 Dec, GYM ARC, Frost Titan "dark grey balls in front of the chest"): judge every wearable VFX from the FRONT at chest height in Play; a see-through puff over a dark shirt reads as a grey disc, so breath/mist only spawns when the camera is beside or behind the face. Reduce Motion is read ONLY via Theme.ReducedMotion() (key `reduceMotion`); test it through the real SetSettings remote, since a plugin-context require is a separate module copy.
  - (7 Dec, GYM ARC, dumbbells "matte" -> "nvm make them reflective"): a black part made shiny with plain Part.Reflectance mirrors the SKYBOX, so indoors it turns BLUE; a gloss MaterialVariant on SmoothPlastic stays flat black in Play. Glossy black = Metal + a chrome MaterialVariant in a near-black colour (#24242A): it picks up the room and gets a crisp edge glint. Smooth shapes (cylinders) only; judge in Play next to the old look.
  - (7 Dec, GYM ARC, Frost Titan HD "skins shouldnt be low poly"): see-through ice on a dark shirt: a PALE shell (#A5F3FC at 0.45) reads milky white and Glass reads grey in Play; a saturated cyan (#6FD3F7) at ~0.58 see-through on SmoothPlastic with a dim Neon core (0.42) shows depth. When Gemini's build-spec numbers and its own sheet disagree (cluster spread), the SHEET wins. Judge ice from the front in Play.
  - (7 Dec, GYM ARC, Frost Titan feet "the bottom look a bit ugly"): ground FX at a character's feet is a SOFT see-through decal that fades to nothing (never an opaque hard-edged mesh, it reads as a paper cutout), with a few small pieces grouped at the heel/toe and SUNK into the floor; size them from the visible boot, not the foot part. A Play frame whose HUD icons are still blank has unloaded textures: never judge (or let anyone judge) a skin from it.
  - (8 Dec, GYM ARC north-star, Studio frozen): never search script sources from `execute_luau` (a loop over every LuaSourceContainer with `gmatch("[^
]*X[^
]*")` is quadratic on scripts with very long lines and froze the shared Studio, which no tool can cancel). Search the vault copies with Grep, or `script_grep` for one string; read one known script with `script_read`. Save BEFORE any risky Studio call.
  - Latest (7 Dec, GYM ARC, Store + Starter Pack "still dont look tempting"): the calm glass style that suits INFO cards (NEXT BOSS) is wrong for SALES cards. An offer needs a product hero (big art lit from behind) and visible value (icon + big number + word, the kit buy button with the Robux icon). Study top games' offer details before building. Full entry in the Lessons note.
  - (7 Dec, GYM ARC, root cause of off-centre phone UI): never size UI in px from `Camera.ViewportSize` (on cutout phones it is the safe area, smaller than a ScreenInsets.None gui); use the gui's own AbsoluteSize / scale, per-side safe padding; test every resolution. Full entry in the Lessons note.
  - (7 Dec, GYM ARC, owner's phone test): always check a WIDE phone (2.17:1, e.g. 896x414) too, open EVERY window (not only the HUD), and hide world ProximityPrompts while a window is open (Kit.Modal does it). Full entry in the Lessons note.
  - (7 Dec, GYM ARC): thumbnails: new ones are variants of the current winner (bright flat colour, light rays, tiny-vs-giant, one sticker number); our map is never the background. Full entry in the Lessons note.
  - (7 Dec, GYM ARC): progress bars: no see-through white top slab; study the method (Owner eye + Reference study) and fix the kit's one bar component. Full entry in the Lessons note.
- If the correction is about a skill's output: also write the fix into that skill and its `Brain/Skills/<name>/` copy, plus a line in `Brain/Skills/00 Skills index.md` (owner, 18 Nov).
- New repeatable way of thinking from the owner → a new method note from [[Brain/Method template]], add it to the table, and offer to make it a skill.
- Keep this index short: details live in the method notes.
- **Skills live in the vault too:** every new or updated skill is copied to [[Brain/Skills/00 Skills index|Brain/Skills]] (`<name>/SKILL.md`) in the same turn, and the index is updated (owner, 13 Nov 2026).

- 9 Dec (owner: "narrow clavicles" on the max body): judge a big body's SILHOUETTE against a top game's top body (traps to the jaw, delt caps over the arm, shirt reaching the delts), not only its widths. Our torso stage was wide enough in numbers but read narrow: a flat collar at chin height. Fix the shape (stage flare), check front / 3-4 / back.
- 9 Dec (owner: serpent "doesnt move smoothly"): a path-follower must move its LIVE TIP every frame (never drop sub-threshold points), keep the path fresh while hidden or blended out, ease re-measures, and update near copies every frame. Measure per-frame speed for spikes before calling motion smooth.
