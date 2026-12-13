# Gym Arc Studio handoff · 13 Dec 2026

Resume from Team Create save **3733** for GYM ARC, place **80031260599632**, experience **10769199336**. The updates were saved in Studio. The owner plans to publish the combined update.

## Studio changes through version 3733

- **Navigation and HUD** — The side column is Shop, Items, Muscles, and More. Trainers, Genetics, Stats, and Poses are in More. The column and drawer hide on a machine, and the column returns on exit. Verified the drawer and seated hide/exit behavior in the iPhone simulator. The Genetics arrow targets the actual drawer tile. GuiGuard bypasses HUD fade for top-bar layers and RightColumn. SpurtNeeds can open while seated and closes before Growth Spurt or Alter, but still needs an end-to-end tap-and-close retest.
- **Bar geometry and capacity** — PlateLook uses 0.175 studs for 5–100 lb plates (including forged 100). Forged 120–240 lb thickness compounds by 1.05 per step. Standard plates now fit 8, 10, 12, 14, and 16 per side across the five bars. Sleeve space limits loading. Removed the old weight cutoff, its stale MachineService caller, and the unused eight-plate splitter. Floor-lift posing no longer scales the bar or plate parts, and simplified rendering keeps round plates and fixed sleeves. Verified thickness and capacity in a Studio server and sleeve length on the starter deadlift after load/distance changes.
- **Strength and fatigue** — Bench, squat, and deadlift use exact loaded weight, a fresh strength ceiling, and relative-load stamina costs. Near the ceiling, a max single costs about 65% of full stamina, preserves the remainder for lighter work, and requires at least four seconds before another max attempt for that lift (including Endless Stamina). Failed lifts stall without reaching lockout or recording a PR. Heavy reps slow at lift-specific sticking points. Best targets eight reps from full stamina and is labeled Working Set on bench. The old generic effort label no longer sets the true Too Heavy warning. Bodyweight stations now increase stamina cost with actual added plates even at a 0 lb working tier. Unweighted reps retain baseline cost.
- **Progression** — The optional 65 → 95 lb bench goal shows after Growth Spurt 1 when coaching is quiet. Verified the card, 25 lb per side instruction, server PR event, and best-record update on a temporary Growth Spurt 1 save in the iPhone simulator. Existing Next Goal can recommend one attainable lift that raises the three-lift total. Early rank totals now include 600 / 900 / 1,250 lb for Gym Rat / Heavy Hitter / Powerhouse, with previously earned ranks preserved. Alter 5/10/15/20 grant upgraded bars; 10/15/20 emphasize arms, legs, and shoulders/back. Forged 120–240 lb purchase gates rose 20–32%. The existing meet runs squat, bench, and deadlift rounds and scores successful best attempts in all three. Verified round one starts, with a full meet/payout still pending.
- **Loading** — One barbell indicator loads pairs as progress advances. After the menu camera is ready it reveals the live flyover, with the Starter Bench as the initial shot. Skip to Play stays available during loading; Play is below the bar. Verified the loading and ready layouts in the iPhone simulator.
- **Recovery panel (3733)** — Tap the recovering stamina bar to open the darker card. “Rest to refill for free” is the heading. Verified the Studio preview shows “Refill now · R$5” and “Unlimited stamina · R$49” with the instant-refill and 15-minute descriptions. Prices come from the product configuration. No automatic offer on recovery.

## Highest-priority checks

1. Start a real fresh session on a physical phone. Reach Growth Spurt 1 and try 95 lb without a seeded save. Check first-rep motion, PR feedback, Next Goal while seated, and whether the player understands what to lift next.
2. Compare same-machine bar-only, Working Set, near-max, and failed lifts. Check actual server stamina drain and repeat the warm-up and heavy sets on a weighted bodyweight station. Confirm a max single blocks a second attempt while removing plates permits a lighter rep. Check that the exact loaded weight, display, and server agree on the earlier 495/605/750 lb deadlift repro.
3. Profile graphics level 1 on real mobile and PC in empty and crowded Starter Gym. The Studio iPhone-sized sample was around 15 FPS and is not a physical-phone benchmark. Shadow toggling did not show a reliable steady-state gain. Check aura sizing and plate geometry under streaming.
4. Play a complete three-lift meet and verify the podium and payout. Check existing ranks and Alter bar grants on old saves, and review visual clipping on the longest bar sleeves.


## Earlier changes through version 3702

- **All aura presets** — `StarterPlayer.StarterPlayerScripts.AuraClient` now compares named body-part sizes for aura rebuilds. Pose changes, accessories and effect geometry previously affected the character bounds and could trigger rebuilds. A Studio rig check confirmed that changing the pose and adding large effect geometry leaves the resize check stable, and that body growth changes it.
- **North Star** — `ReplicatedStorage.Shared.VFX.NorthStarFX` caps the floor-ring diameter at 4.5–9 studs and samples the floor every 0.08 seconds. Added local fill lighting to the stand mannequin in `Workspace.Gym.NorthStarStand`.
- **Starter Gym and plates** — `PlateClient` caches unchanged loads and displays simple plate geometry while detailed meshes fetch. It uses a 32/38-stud detail transition. Repeated seasonal decorations use lower mesh detail and fewer decorative shadow casters. `MobilePerfClient` also hides selected decorative wire and garland meshes on mobile.
- **Bench PR** — `NextGoalClient` shows the 65-to-95 lb bench goal, current best, chest-strength progress and the required plates when ready.
- **Loading** — `ReplicatedFirst.LoadingScreen` uses a barbell progress display with plates that light up. The larger button says **Skip to Play**. Studio logged that it appeared and loading completed.
- **Gem Mine** — Raised 32 low ceiling rocks by up to 3.5 studs. The entrance and floor are at their original elevations.
- **Growth and tutorial UI** — Removed `SpurtNeeds` from `GuiGuard`'s lifting hide list, raised its modal order, and close it before Growth Spurt or Alter starts. `ChapterTipsClient` switches the prompt from **Open Menu** to **Tap Genetics** when possible.

## Additional checks from the earlier pass

1. Playtest several ground-ring auras, including North Star, while walking, starting and stopping a lift, changing body size, and crossing floor transitions. Watch for flicker, size changes, or duplicate rings. Visual checks across presets and FPS impact are still unverified.
2. Reproduce the seated **Next Goal** tap with a loaded player. The prior Studio check did not open the modal. Confirm it opens while seated, and confirm the close button works after a Growth Spurt or Alter and leaving the machine. Check that **Tap Genetics** points at the actual drawer tile.
3. Check the Starter Gym on a phone and PC, especially graphics level 1. Confirm plates remain visible across distances and under cold asset loads. The initial matched Studio sample showed no frame-time improvement. Verify the bench PR card before and after unlocking 95 lb.
4. Check Gem Mine headroom from the entry and under the raised rocks. Check North Star preview lighting and the loading screen layout on a notched phone, including tapping Skip and reaching Play.

