---
tags: [gymarc, ui, overhaul]
created: 2026-12-14
---
# GYM ARC: GUI calm pass, every window (14 Dec, Studio v3771)

Owner: some GUIs are good, some are complicated and bad; make them all consistent and calmer. Codex restyled the HUD in v3767 (charcoal) and ran out of usage. This pass carries that HUD look into every window through the shared kit. Saved v3771, **not published, not Play-tested** (owner rule).

## The calm look (from Codex's HUD)
Charcoal `#1C1F22` surfaces, `#24282B` cards, `#292D30` header plate, a warm `#D5CCC0` hairline edge, warm white text `#F4EFE5` / `#D8D1C6`. Kit buttons stay finished plates (gloss art). One colour per job: red close, gold active tab / CTA, green GO.

## Shared levers changed (each reaches every window)
| Where | Change |
|---|---|
| `Theme.Colors` + new `Theme.Calm` | every neutral is the HUD charcoal (was blue-black `#0E0F13` / `#15171C`) |
| `Theme.Surfaces` | panel, hud_box, card, card_selected, card_gold, well, chip, pill, banner_gold = calm charcoal + warm hairline; no glass rim art, no gold inner line, no hex mesh. Old recipes kept as `<name>_old` |
| `Theme.Gradients.Quiet` | warm slate `#4C5257 -> #2E3236` (was a bright cyan-blue that shouted next to the CTA) |
| `Theme.Gradients.Flat`, `ButtonText.Flat` | inactive tabs charcoal with warm grey words |
| `Theme.SetButtonStyle` | no diagonal shine streak on CTAs; button words get a thin edge (size/16, was size/11) |
| `Theme.Pulse` | the main CTA breathes 1.015 every ~3.4 s (was 1.03 every 1.6 s) |
| `Theme.HexAlpha` | 0.95 (the mesh is a faint texture now, was 0.82) |
| `Kit.Button` | white words: thin dark edge (textSize x 0.07, was 0.13) |
| `Kit.Modal` | a single tab is built but hidden (it only repeated the title); runs `Kit.Calm(panel)` on every open (`spec.keepLook = true` opts out) |
| `Kit.Calm(root)` (new) | inside a window: frame outlines over 2 px -> 1.5, painted glass rims on cards hidden, hex mesh faint, leftover navy faces -> charcoal. Skips kit buttons and anything with attribute `KeepLook = true` |
| `GlassClient` | `CALM = true`: dark frames keep their solid face, no see-through glass + painted rim; a heavy dark outline goes soft. `CALM = false` brings the 30 Nov glass back |
| `CalmScreensClient` (new LocalScript) | runs `Kit.Calm` on the windows that are not Kit.Modal (list below) |

Backups: `ServerStorage.Backup_GUICalm14Dec` (Theme, Kit, Pieces, GlassClient).

## Per window
| Window (ScreenGui) | Script | What it gets |
|---|---|---|
| HUD: top bar, side buttons, More drawer, hotbar, stamina, objective + quest cards | Codex, v3767 | already calm (untouched here) |
| Store | StoreClient | calm frame + Kit.Calm; product art, glows and sales layout kept (approved sales look) |
| Items / Inventory | TitlesClient | calm frame, calm cards, slate quiet buttons |
| Trainers | TrainerClient | calm frame + Kit.Calm (thin outlines, no glass rims) |
| Physique (Muscles / Lifts / Genes) | StatsClient | calm frame + Kit.Calm |
| Genetics screen + coach | GeneticsClient | Kit.Calm via CalmScreensClient |
| Settings | SettingsClient | calm frame, slate toggles/buttons |
| Pump Shop / Coach Dex / Plate Shop | PumpShopClient | calm frame + Kit.Calm |
| Quests (Daily / Streak / Goals) | DailyClient | calm frame + Kit.Calm |
| Christmas calendar | AdventClient | calm frame + Kit.Calm |
| Christmas pass | XmasPassClient | calm frame + Kit.Calm |
| Winter Lifts | WinterLiftsClient | calm frame + Kit.Calm |
| Star Track | StarTrackClient | calm frame + Kit.Calm |
| Your Road | RoadClient | calm frame + Kit.Calm |
| Ranks | LiftRankClient | calm frame + Kit.Calm |
| Record Lift | MaxOutClient | calm frame + Kit.Calm |
| Train next (SpurtNeeds) | ProgressClient | calm frame + Kit.Calm |
| Run cards / My build / Keep 1 card | RunCardsClient | calm frame + Kit.Calm |
| Hall of Fame choice, New Alters 16-20 | HallChoiceClient | calm frame + Kit.Calm |
| Hall of Fame Agency | AgencyClient | calm frame + Kit.Calm |
| Hall of Fame info | LiveEventClient | calm frame + Kit.Calm |
| Starter Pack | StarterPackClient | calm frame + Kit.Calm (offer art kept) |
| Crew | CrewClient | calm frame + Kit.Calm |
| Profile | ProfileClient | calm frame; lone tab hidden |
| Codes | CodesClient | calm frame; lone tab hidden |
| Favourite (like reward) | LikeRewardClient | calm frame; lone tab hidden |
| Emotes | EmoteClient | calm frame; lone tab hidden |
| Smoothie Bar | MealClient | calm frame; lone tab hidden |
| Updates | MenuClient | calm frame; lone tab hidden |
| Admin | AdminPanelClient | calm frame + Kit.Calm |
| Leaderboard, Wardrobe, Clothing store, Offer, Come-back / Gym-buddy / Join-friend offers, Music volume, Coral trainers, Profile challenge, Tank Top, Rival card + win, Story card, Pump Shop afford, Arm wrestle, Pose name, Tour, skip pills, auto-roll stop | own scripts | Kit.Calm via CalmScreensClient + GlassClient calm |
| Big moments: Hall of Fame ceremony, Trainer roll, Launch cinematic + count, Posing round + judges, Celebration, Max-out rings, Forge moment, Growth/alter reveals | own scripts | **kept loud on purpose** (moments, not windows) |

## What the owner should test (phone + PC)
1. Open every window above once: frames charcoal with a thin warm edge, no glass shine, nothing see-through over the world, text readable.
2. Buttons: quiet buttons are slate (not blue); GO green, close red, active tab gold; no shine streak; words readable with the thinner edge.
3. Windows with a lone tab (Codes, Profile, Favourite, Emotes, Smoothie Bar, Updates): content still shows with the tab hidden.
4. Store and Starter Pack still feel tempting (product art and glows kept).
5. Selected cards (Store, Items, Trainers): gold outline + soft glow still clear with the thinner outline.
6. Leaderboard (Tab key / TOP tile) and Wardrobe look like the windows.

Not done here: per-window layout simplification of the biggest screens (Trainers, Pump Shop, Christmas) beyond the shared pass; that needs a Play look the owner rules don't allow workers to take.

## Fix v3772: "check your Growth Spurt goal" with no card on screen
Owner (screenshot, end of tutorial, TINY, 34 EXP): the band said "Check your Growth Spurt goal to see what to train next." but no Growth Spurt card was on the right.
- `TutorialClient`: the last step (GrowthSpurt1) now names what to train itself, read from the card's own "Needs ..." line ("Train CHEST, LEGS to fill your Growth Spurt!"); it says "(top right)" only when the card is really on screen. The earlier bench line "{LEAVE}, then check your Growth Spurt goal." is now "{LEAVE} to keep going." (the card isn't shown at that step).
- `RightColumn`: a window's screen hides the column only while that Kit window is really open (a screen left enabled after closing, or one being pre-drawn, no longer hides the Growth Spurt card).
- Root cause NOT confirmed (no Play allowed): by the code the card should show at this step. If it is still missing, the column was hidden by something else (menu flag, Genetics flag, a non-Kit cover screen left on); a Play check with this save would tell.
- Test: fresh save to the last tutorial step: band names the muscles; the GROWTH SPURT card is top right; open + close Physique and the card stays.

## Fix v3773: tutorial stuck after the bench (real cause of the missing card)
Owner playtest: after "leave the machine" the line said "Keep training to fill your Growth Spurt..." and the tutorial stayed stuck; no card on the right.
- Cause: `Onboarding.NextStep` jumps StopBench (4) straight to GrowthSpurt1 (14), but `PlayerData.SetTutorialStep` only accepted current+1, so the server refused and the save stayed at 4. The client showed step 14 while every HUD check (card from StripFromStep 14) read step 4.
- Fix: `PlayerData.SetTutorialStep` also accepts `Onboarding.NextStep(current, growthSpurts)` (4 -> 14, and 14 -> Done once Growth Spurt 1 is in).
- Calm-pass bugs from the same run, fixed in `Theme.SetPiece`: StatsClient:123 (Physique body card had no Sheen gradient on calm surfaces, script crashed) and AdventClient ("Enabled is not a valid member of Frame Day7.Sheen": a screen's own Frame named Sheen was taken for the gradient). Every surface now keeps a UIGradient Sheen (plain white on calm surfaces); only a UIGradient counts.
- Test: fresh save, bench, leave: the card shows top right, the line names the muscles, the tutorial finishes at Growth Spurt 1. Open MUSCLES (Physique) and the Christmas calendar: no errors.

## v3774-3775: height bar removed, tutorial says each thing once
- Owner: "remove this thing completely, its from an removed system" (the bottom-centre HEIGHT 4'0" / NEXT 4'4" / "38% to Growth Spurt 1" bar). `GrowthBarClient` moved, disabled, to `ServerStorage.Removed_GrowthBar14Dec`. The "1.12x strength 2.25x cash" text on top of it is in NO script (searched every container): if it still shows, it is not from our code (a plugin or a Studio overlay).
- Owner: "why does it keep repeating ... almost every line" (leave the bench, tap the card, back on the bench, then what the card means):
  - `TutorialClient.setLine`: each line shows in the band once; same words again (back on a machine) don't bring it back; the 10 s reminder (`lineAgain`) is off. GO button and arrow still lead.
  - GrowthSpurt1 line names the card "(top right)" only the first time and changes only when the needed muscles change. It also reads "NEEDS LEGS" now (the card writes it in capitals, so the old check fell to "Keep training...").
  - `GuideClient.free` and `TourClient` wait for the whole tutorial (`UIBus.TutorialRunning`), including the open last step, so no guide or window tour explains the card after the tutorial already did.
- Test: fresh save to the end of the tutorial: no bottom height bar; each line once; no guide or tour pop-up before Growth Spurt 1.

## v3776: plate stand-ins removed completely, FOV after Growth Spurt
Owner: "remove the plates becoming like this, because i found out that the muscles are the real problem of fps loss. remove that system completely, dont even leave a single bit" (far plates as blue discs) and "when i load the plates, all my plate stacks on my bar becomes white and merged, remove that system completely".
- `MobilePerfClient`: the far plate / tire swap to plain cylinders (MobilePlateProxy / MobileTireProxy, 30 / 44 studs) and the hidden starter-rack plate faces are deleted. The rest (shadows, sign distance, particles, lights, MobileMicroDetail) stays.
- `PlateClient`: the FAR / loading stand-in (one cylinder per side: "FarPlate" / "FarPlates") is deleted, with NEAR / NEAR_EXIT, the mesh-ready gate (meshReady / detailTemplates / detailReady) and the FarPlate pool. Every bar within 320 studs always draws its real plates. The starter plate meshes are still preloaded at join.
- `PlateLook`: the FarPlate rim exception and comment removed. No FarPlate / proxy parts were left in the map.
- Lesson: the FPS cost is the muscles, not plates (owner, 14 Dec). Don't bring back plate LOD.
- `FlexMoment` (the flex shot after a Growth Spurt / Body Alter): owner "my fov changed after i growth spurt". FOV was left at the shot's 55. It now restores a sane FOV (the saved one if 65-80, else 70), and once more next frame.
- Test: load plates on a bar and walk away: the stack stays real plates, never white or merged; far machines show real plates; grow a Growth Spurt: FOV is back to normal after the flex shot.

## v3777 + v3779: FOV for good, Coach Dex PLATES tab rebuilt, visible grey buttons
- FOV, owner: "the fov bug still happens". Live check: FOV 55 after Growth Spurt 1, nothing forcing it (set to 70, it stayed), so a one-time give-back of a wrong value. Shots save the FOV when they start and give it back at the end; one that starts under another shot (story shot after the grow flex) gave back 55. Fixed: `StoryClient` gives back only a normal FOV (65-80, else 70), and new `NormalFovClient` is the safety net: normal camera (Custom), no moment / window / cover / menu, FOV still off 70 for 1 s -> eases back to 70.
- Owner: "coach dex shop looks really bad" (PLATES tab: text-only cards, big empty card, orange italic title, invisible grey buttons).
  - `Theme`: Disabled button face #26292C -> #3A3E42 (it vanished on #24282B cards), text #B4AC9F. Every grey button in the game is readable again.
  - `PlateForgeUI` PLATES tab: hero card = the plate picture (the forge's white plate still tinted to its colour on its tinted ring of light) + gold NEXT PLATE UPGRADE line, white title, reach line, TO UNLOCK rows (coins row hidden when free), one wide button ("Keep lifting · 0%", "Get free", "Buy · 1,234"). YOUR BAR card with a rule and a NEXT BAR line and a full-width button; "All plates · n / 9 owned" link. ALL PLATES grid tiles show the plate picture (coloured when owned / next, grey silhouette when locked).
- Not looked at in Play by Claude (no screenshots allowed): check spacing at 844x390 and 1920x1080.

## v3780: Xmas cone trees + Sled Pull removed, real plate pictures in Coach Dex
- Owner: "remove this thing and sled pull" (the 3-tier green cone tree with a yellow star on a snow disc). `ServerStorage.SeasonDecor.Winter` emptied (4 cone trees + the Sled Pull model, 21 instances); `Config/Machines` SledPull entry deleted. Winter Lifts keeps its coin bonus and title; SeasonService just clones an empty folder. The "1.12x strength" text seen next to the tree is still not in any script (see v3774 note).
- Owner, on the new Plates tab: "what is this??" (a tiny flat disc inside a big orange ring). I had used the forge's anvil still, which is a plate lying flat. Now each plate shows its own front render (`PlateArt.Images`: lb45, tier1-8) in its real colours, 92% of the art box; locked = dark silhouette; same in the All plates grid.
- Not Play-tested by Claude.

## v3781: free-plate line
- Owner: "i thought there is only 45 and 100, not plates in between?" The shop sells 45 (free) then 100-240 only. The free STANDARD set also has 55/65/75 (used by itself once a side needs more than 13 x 45) and 35/25/10/5 change plates (PlateTiers.Main / Change / StandardStack). The 45 card text said "45, 25, 10 and 5 lb plates, and 75s"; now it lists them all. Nothing removed (owner did not ask).

## v3782: 45 then 100, no 55/65/75 anywhere
- Owner: "this is old one. i think we should keep it being 45 then 100" (the old lineup render with 55/65/75 main plates). `PlateTiers.Main = { 45 }`; `StandardStack` = 45s + change (35/25/10/5) only. `Config/Machines`: `Machines._No557565` turns every 55/65/75 in a tier row (bodyweight belts, cables, Pro / PL / Gem rows incl. 150+55 Gem rows) into 45s + change of the same weight; checked: 0 rows left with 55/65/75, weights add up. Barbells were already only 45s + change. Coach Dex 45 card: "45 lb plates, with 35, 25, 10 and 5 to make up the rest. Next: 100 LB." Not Play-tested.
