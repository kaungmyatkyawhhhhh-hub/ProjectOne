# NIGHTKEEPERS patterns buffer (Lauren Tan's buffer doc, started 22 Dec 2026)

One line per mistake: `date | what went wrong | class | check`. A class seen TWICE becomes a check or a design change, not a memory line. Checks live in `Roblox Playbook/Tools/NightkeepersDocCheck.py`.

## Log
- 22 Dec | said "Blender (connected on this PC)" in the clip plan; Blender was not running and its add-on was outdated | stated a tool was ready without testing it | P-001 (check says: no "connected" claims; call the tool first)
- 22 Dec | invented an El Silbón boss rule ("whistle disables wards") and presented it as legend; sources disagree | made-up fact shown as lore | P-002 (banned phrases; boss rules are always labelled ours)
- 22 Dec | predicted ~7/10 for a design; blind reviewers scored ~5.5. Same drift on earlier versions | judged my own work (author = verifier) | P-003 (any score or view threshold must carry UNVERIFIED / (U)); rule: only blind reviewers score
- 22 Dec | asked the owner to run a 6-clip test that cost a day before any playtest; owner: "just wastes our usage and time" | proposed a costly test before a cheaper check | design change: run the cheap slice first (see CLAUDE.md rule 5)
- 22 Dec | first saved "Lauren Tan" as an unknown name; owner meant the vault notes | did not search the vault before asking/guessing | rule: search the vault before saying "unknown" (already in vault CLAUDE.md: "check the vault before asking")
- 22 Dec | did not read the vault rules (CLAUDE.md, Preferences, Brain) at the start of the NIGHTKEEPERS work | skipped the study-first step | rule: CLAUDE.md rule 1
- 22 Dec | quoted a revenue forecast ~5x too high (2,000 new/day = 265K R$) and told the owner 300K needs ~3,200 new players/day; GYM ARC's real month was already in the vault | forecast not tested on our own live game | design change: revenue sim v2 + rule "reproduce the closest live game first"
- 22 Dec | the test Studio lost its connection mid-edit with nothing saved for ~40 min (autosave and Team Create kept it) | no save points while building | rule: save_place after every working step, and keep src/ on disk identical
- 22 Dec | 39 MB free memory (5 video tabs + 2 Studios) made Studio drop out twice and lose unsaved script edits | swarmed more browser work than this PC can hold | rule: at most 2 video tabs at once while Studio is open, check free memory first, builders work on disk, compare script lengths after every reconnect
- 2026-12-22, owner on the Play screenshots: "the game looks pretty boring". I had been fixing small faults (Flare colour, covered boss) and calling the shots "great". **Check:** before showing any screenshot, ask "would a kid stop scrolling for this frame?" about an ordinary mid-wave moment, not only the boss. If not, fix that before any small fault.
- 22 Dec | phone taps on the left did nothing; I had blamed my own test clicks and moved on. A blind tester found the real cause (Roblox's invisible thumbstick button) | explained away a failed test | rule: a failed tap is a bug until the cause is seen in the code
- 22 Dec | trees, bushes and my own camera hid the best moment (finding the boss); I only saw it when the tester said "I never saw the boss fall" | checked that it works, not what the player SEES | check: screenshot the payoff itself (find, win, loss) on PC and phone after every camera or map change
- 22 Dec | one lucky bot win was my proof that night 1 is fair; 16 games showed 5 wins | judged balance from one run | rule: at least 16 games per night and player type before any balance claim
