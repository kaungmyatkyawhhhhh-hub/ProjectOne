# Patterns buffer (Lauren Tan's "buffer doc", started 19 Dec 2026)

One line per mistake caught: `date | session | what went wrong | class`. The coordinator reads it every few days. A class seen **twice** becomes a GymArcDoctor check or a design change (then mark it `-> check <id>`), never just a memory line.

## Classes already seen twice or more (17-19 Dec)
- 19 Dec | coordinator | "Compiles, not Play-tested" saved as a fix (v4368, v4376, v4379, v4380, v4387, v4410, v4424) | unverified fix -> Play rule + Doctor
- 19 Dec | coordinator | prompt shown but unusable (Ned F, arm table, Enabled off / range 0) | prompt usability -> check Prompts
- 19 Dec | coordinator | lock label not matching the server unlock rule (GS1 "Locked") | state mismatch -> check Prompts
- 19 Dec | coordinator | body pieces apart (sunk head, missing feet, waist gap, elbow spike, headless after machine) | body integrity -> check Bodies
- 19 Dec | coordinator | NPCs naked while loading | clothes-before-visible -> check Clothes
- 19 Dec | coordinator | HUD blocks overlapping / screen packed | UI overlap -> check UI
- 19 Dec | coordinator | guide arrow pointing at the wrong target | guide -> check Guide
- 19 Dec | coordinator | backups kept inside the place | place health -> check Place

## Log
- 19 Dec | map-restyle | map part right in Edit, missing in Play: a runtime script (AdventService XmasHide) moved ProGym.Shell.BackWall out while its replacement had been archived, so the gym opened onto the Winter Yard (fixed v4362) | Edit-vs-Play map mismatch
- 19 Dec | map-restyle | a "stacked duplicate" report (Strongman StoneCalfRaise/StoneRearFly) was really two side-by-side stations 7 studs apart; check positions before deleting | report not checked against the map
- 19 Dec | body-limbs | put an untested rig swap live in the shared Team Create Edit DataModel without holding the Founder lock (any other session's save would publish it); reverted, swap only while holding the lock | team-create edits -> check none
- 19 Dec | auras | backup kept as a folder inside the place (ServerStorage.AurasTo8_Before16Dec) was gone after a Studio restart; rebuilt from edit notes into GYM ARC/Backups | backups as vault files, never in the place
- 19 Dec | auras | after ExecuteLuau require() in Play gives a fresh module copy (empty PlayerData profiles: "no data"); test live state with a temporary Script parented in the Play server | tool VM is not the game VM
- 19 Dec | body-ai-stages | "jagged tank hem" fixed twice by moving LowerTorso UVs (v4419) before seeing it was GEOMETRY: the UpperTorso bottom edge hung in ragged oblique flaps; a 2x zoom of one Play shot settled it (fixed v4422) | guessed the layer (texture vs mesh) instead of zooming the shot first
- 19 Dec | arm-ladder | an "is this write mine?" flag set around `prompt.Enabled = false` never worked: Changed signals are deferred, so the flag was already cleared when the handler ran, and our own "off" was saved as the server's (UnlockGateClient: locked twin born off, prompt stayed off after unlock; fixed v4401 with a pending-write counter) | deferred-signal self-write guard
- 19 Dec | arm-ladder | a copy prompt took MaxActivationDistance from a prompt that MachineKeyClient had already zeroed (reach 0 = never pickable); copy the real reach (BaseReach attribute), never the live value | copied runtime-zeroed reach (prompt usability)
- 19 Dec | lighting | lighting judged in Studio Edit while Play differed 3 ways (GymLightsClient culled Pro's lamps; game pinned to 21:30 with night lamps on; far lamps dropped in Play) = 2nd time after map-restyle's Edit-vs-Play map mismatch | Edit-vs-Play mismatch -> check Lighting.GymLights + Lighting.Fill
- 19 Dec | tutorial-audit | boss prompt text was set only on the 'roamer visible' branch; the hidden-roamer branch `continue`d first, so the prompt kept its first words while the server allowed the match (v4410) | state written on one branch only -> check Bosses.Label
- 19 Dec | tutorial-audit | guide counted an NPC on a machine as 'taken' while the game lets the player take it (NPC steps off): two rules for one question (v4387) | duplicate rule for one state
- 18 Dec | tutorial-audit | set my lock line to WORKING before re-reading the whole top of the lock file (two other WORKING lines); set back to WAITING before touching Studio | lock taken without a full re-read
- 15 Dec + 16 Dec | money-system | a `--` comment placed inside a line that continues (a one-line table / a call's argument list). 15 Dec v4049: it silently commented out the Silver plate's fields and the game hung on "Getting the gym ready". 16 Dec: OfferClient's titan text, caught only by loadstring. SEEN TWICE -> needs a static check (Code.InlineComment: a `--` on a line whose brackets aren't closed before it) | edit inserted a comment mid-expression
- 16 Dec | money-system | a dry run in Edit required Config.Boosts from the tool's module cache (the pre-edit copy), so the first dry run looked wrong; re-ran on a fresh clone. 2nd time after the auras line above (tool VM is not the game VM) | tool VM module cache -> dry runs require fresh clones
- 16 Dec | money-system | relabelled the Pump Shop board rows with a "change every sibling" loop without first dumping the GUI tree (it assumed one row per frame) | edited a GUI before dumping its tree
- 19 Dec | money-system | RetiredSweep's "Old boosts retired" message went through Notify.Passive / Reward, which are muted game-wide, so the player never sees it; nothing warns a session that a Notify call shows nothing | feature routed through a muted channel -> check: list Notify calls whose module function is `muted`
- 19 Dec | money-system | a Studio test switch waited 150 s before the sweep; meanwhile ItemService re-saved boostLeft, so the test lost a running item that a real join keeps (the test path diverged from the real one) | test hook changed the timing it was testing
- 17 Dec | parody-bosses | re-skinned every NPC ProximityPrompt into a custom kit prompt but kept the old HoldDuration 0.4; the kit draws no hold ring and its tap ended the hold next frame, so F did nothing at Ned (v4377) | restyled a control without re-testing its input path -> check Bosses.NpcHold
- 17 Dec | parody-bosses | slid the F prompt aside (SizeOffset) so it would not cover a machine key; it floated off the NPC (v4380) | moved UI away from what it labels -> check Bosses.NpcPin
- 19 Dec | gui-modern | a game-wide behaviour (all toasts muted) shipped with no Decisions entry and was later quoted as an 'owner rule' with no source | undocumented global switch
- 19 Dec | roll-reveal | a generic 'ease the HUD back in' (GuiGuard -> Theme.FadeWindow) also ran on a reveal screen and faded its flash TO its mid-flash value (0.05), stuck white; reveal/moment screens own their animation, never blanket-fade them | blanket fade captures transient values
- 19 Dec | money-system (GymArcLint run) | 3rd and 4th cases of the swallowed-code comment, both from other sessions: GymGoerService:660 (v4171 santa-hat note cut Onyx's `tagLift = 0.55, bias = { all = 1 }`) and StoreClient:1530 (16 Dec offline-coins note cut the North Star `{ "Lift VFX", "Custom" }` row) -> check Code.InlineComment
- 19 Dec | body-limbs | numeric body checks (Doctor 360/360 PASS) passed a rollout that looks wrong on screen (squat, wide); always look at the shot next to the live version before calling a body change good | checks pass != looks right -> pair every body check with a side-by-side shot

- 2026-12-19 npc-pathfinding: a long inline note added at the end of a code line swallowed the code written after it on the same line (3 places, found by GymArcLint Code.InlineComment). Fix: put notes on their own line above the code. Already a check (Code.InlineComment).
- 2026-12-19 npc-pathfinding: StoreClient is over the 200k `.Source` limit, so `script.Source = ...` errors. Use ScriptEditorService:UpdateSourceAsync for big scripts, and check that every job is valid before writing any of them.
- 19 Dec | gui-modern (Doctor) | I ran `git checkout -- "GYM ARC/Founder lock.md"` after a lock push race; that can drop other sessions' uncommitted lock lines. Rebuild from origin with plumbing and sed the working file; never checkout the lock file.
- 19 Dec | gui-modern (Doctor) | a new check measured the hidden R15 Head and the world-up axis and failed every lying/leaning body; a check must measure what the player SEES, in the body's own frame, and be proven on a planted fault before its FAILs are handed out.
