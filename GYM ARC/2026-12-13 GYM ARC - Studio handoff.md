# Gym Arc Studio handoff · 13 Dec 2026

Resume from Team Create save **3702** for GYM ARC, place **80031260599632**, experience **10769199336**. The updates were saved in Studio. The owner plans to publish the combined update.

## Changes in this save

- **All aura presets** — `StarterPlayer.StarterPlayerScripts.AuraClient` now compares named body-part sizes for aura rebuilds. Pose changes, accessories and effect geometry previously affected the character bounds and could trigger rebuilds. A Studio rig check confirmed that changing the pose and adding large effect geometry leaves the resize check stable, and that body growth changes it.
- **North Star** — `ReplicatedStorage.Shared.VFX.NorthStarFX` caps the floor-ring diameter at 4.5–9 studs and samples the floor every 0.08 seconds. Added local fill lighting to the stand mannequin in `Workspace.Gym.NorthStarStand`.
- **Starter Gym and plates** — `PlateClient` caches unchanged loads and displays simple plate geometry while detailed meshes fetch. It uses a 32/38-stud detail transition. Repeated seasonal decorations use lower mesh detail and fewer decorative shadow casters. `MobilePerfClient` also hides selected decorative wire and garland meshes on mobile.
- **Bench PR** — `NextGoalClient` shows the 65-to-95 lb bench goal, current best, chest-strength progress and the required plates when ready.
- **Loading** — `ReplicatedFirst.LoadingScreen` uses a barbell progress display with plates that light up. The larger button says **Skip to Play**. Studio logged that it appeared and loading completed.
- **Gem Mine** — Raised 32 low ceiling rocks by up to 3.5 studs. The entrance and floor are at their original elevations.
- **Growth and tutorial UI** — Removed `SpurtNeeds` from `GuiGuard`'s lifting hide list, raised its modal order, and close it before Growth Spurt or Alter starts. `ChapterTipsClient` switches the prompt from **Open Menu** to **Tap Genetics** when possible.

## Resume here

1. Playtest several ground-ring auras, including North Star, while walking, starting and stopping a lift, changing body size, and crossing floor transitions. Watch for flicker, size changes, or duplicate rings. Visual checks across presets and FPS impact are still unverified.
2. Reproduce the seated **Next Goal** tap with a loaded player. The prior Studio check did not open the modal. Confirm it opens while seated, and confirm the close button works after a Growth Spurt or Alter and leaving the machine. Check that **Tap Genetics** points at the actual drawer tile.
3. Check the Starter Gym on a phone and PC, especially graphics level 1. Confirm plates remain visible across distances and under cold asset loads. The initial matched Studio sample showed no frame-time improvement. Verify the bench PR card before and after unlocking 95 lb.
4. Check Gem Mine headroom from the entry and under the raised rocks. Check North Star preview lighting and the loading screen layout on a notched phone, including tapping Skip and reaching Play.

