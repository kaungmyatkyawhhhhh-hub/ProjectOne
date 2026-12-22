---
date: 2026-10-22
tags: [gymarc, feature]
status: built
---
Back to [[00 GYM ARC Home|GYM ARC Home]]

# GYM ARC - Unlock Guides

Built 22 Oct (prompts [[2026-10-22 GYM ARC Prompt - 39 Unlock guides]] and [[2026-10-22 GYM ARC Prompt - 39b Unlock guides follow-up]]). Related: [[GYM ARC - Tutorial]], [[2026-10-20 GYM ARC Gameplay plan]] ("Introduce features slowly").

## Look (22 Oct, prompt 39b)
- Tiles: graphite + faint hex mesh (image in `Downloads\gym_arc_ui_hex`), thin gold inner outline, thick dark bottom edge, gold line icons (STATS dumbbell, MUSCLES flexed arm, POSES flexing stick figure), chunky white labels (style of left_nav_badges.png). Locked: darker, grey outline, grey padlock in place of the icon, grey label. One badge top-right: locked > gold NEW tag > red "!" (gentle pulse).
- Tabs (`Config/Guides.TabLocks`, `Kit.Tabs` tab.lock, `Kit.OpenTab`): Inventory GEAR (Spurt 2 or owning gear), AURAS (Spurt 3 or an aura / aura pass), Looks ALTERS (7'0"), Physique GENES (LVL 5 / Spurt 1). All tabs show from the start (Inventory ITEMS / GEAR / AURAS / LOOKS; LOOKS has ALTERS / TITLES; Physique MUSCLES / LIFTS / GENES). A locked tab is dimmed with a padlock; a tap shakes it and shows the teaser; never an empty page, a menu opens on its first open tab. The Store's tabs have no unlock condition.

## Locked menu tiles
- The side menu always shows all 8 tiles. A tile whose feature isn't open: dimmed, a small grey padlock (39b). A tap: a small shake, a click, and a toast "LOCKED · Unlocks at Growth Spurt 2" with a teaser line (+ "Growth Spurt 1 · 54% there" when it's the next spurt). Taps are logged (`Locked_Tap_<tile>`, value = LVL).
- Other ways in (the Shop links, the Agency desk, Inventory / Genetics links) show the same toast while locked.
- When it opens: the padlock pops off with a sparkle sound, and a gold NEW tag + pulsing gold border stay until the tile is tapped once (saved).
- Locks: POSES, CREW at Growth Spurt 1 (SHOP is never locked since 23 Oct); INVENTORY after ~60 reps (or Spurt 1); GENETICS at LVL 5 (or Spurt 1); TRAINERS at Growth Spurt 2. STATS and MUSCLES are open from the start.

## Guides
- Coach Dex's dialog (the tutorial's box, restyled 23 Oct) with 1-3 lines and "Reward (coin) 25", then:
  - a menu tile / the Growth Spurt card: a gold glow on it and a bouncing gold arrow, the rest of the screen dims a little; done when it's tapped;
  - a place (Beach Gym, Pro Gym, posing stage, Trainer Agency, arm wrestling, PUMP SHOP): the gold path, a gold marker with its name and a gold GO TO button that teleports; done when the player is there.
- A first-time guide done pays its reward (+25 coins, checked on the server, once) with the gold "+25" pill.
- Rules: never on a machine, in a menu / window, a posing show, a trainer roll, the READY TO GROW / alter popup or the tutorial (they wait); one at a time, 30 s apart, a big one (a place / a reward) at most once a minute; a SKIP pill; done by itself after 40 s; each once per player (saved in `data.guides`). Existing players: whatever is already open counts as seen (no spam after the update).
- Settings "Show Tips" (was "Tutorial Hints") Off = no guides (the locks stay).
- Analytics: `Guide_shown_<id>`, `Guide_done_<id>`, `Guide_skip_<id>`, `Guide_timeout_<id>`.

## Config/Guides (the owner edits lines here)
- Teaser lines use the owner's tone (no "legendary", no "...").
- `Locks`: tile, need, when, tease. `List`: id, need, lines, tile / place, label, reward, big, every / after (reminders).
- Today's guides: Growth Spurt ready (first time + a short reminder each spurt), Body Alter ready (first + each new tier), heavier weight (first), Beach Gym, Poses, posing stage, Crew, Inventory, Genetics, spotting tip, Pro Gym, Trainers, Trainer Agency, arm wrestling, auras, PUMP SHOP.

## Where it lives
- `Config/Guides`, `StarterPlayerScripts/GuideClient`, `Shared/UI/CoachDialog` (moved out of TutorialClient), `Shared/UI/SideMenu` (SetLocked / SetNew / Button), `Shared/GoTo` (places), `ActionService` (Guide, LockedTap), `PlayerData` (SetGuideSeen, MarkOpenGuidesSeen), `Analytics.GuideEvent`.

## SHOP is never locked (owner, 23 Oct; [[2026-10-23 GYM ARC Tutorial restyle and screen cleanup]])
- SHOP is out of `Guides.Locks` and the guide list: open from the first join, no padlock, no NEW badge, no unlock guide. Every Store tab is usable; if a single item ever needs a level, only that item locks.
- The guides got the tutorial's new pieces: the restyled Coach Dex dialog, the small SKIP pill (one tap here), the Spotlight on their tile and the new gold marker.
![[GYM ARC/Screenshots/ui_v3/tutorial/desktop_04_unlock_guide_dialog.jpg]]
![[GYM ARC/Screenshots/ui_v3/tutorial/desktop_05_unlock_guide_spotlight.jpg]]

## Tested (22 Oct, Studio 844x390, temporary saves)
- New player: 6 tiles locked, Stats / Muscles open. Growth Spurt 1: Shop (locked then), Poses, Crew, Inventory, Genetics open with NEW tags; Trainers locked. Locked tabs and teasers work.
- Guides: spurt-ready guide (times out after 40 s), Beach Gym GO TO teleport + 25 coins, Shop pointer, then at Growth Spurt 2 Pro Gym, Trainers, Trainer Agency, arm wrestling one after another; first-alter guide at 7'0" after the BODY ALTER READY popup.
- Existing player (hook `TestExisting`): no guides, no NEW tags; 13 guides marked seen at join.
- Fixed in testing: pointer one top-bar height too high; arrow covering the next tile; first-alter guide starting under the BODY ALTER READY popup; an offer card and a guide showing together; agency teleport landing behind the desk.

## Open (as of 22 Oct)
- Not tested on a real phone.
- Once, TAP TO GROW ignored a tap (the server grew fine when asked); couldn't reproduce. A later real tap worked.

## Screenshots
![[GYM ARC/Screenshots/guides39/locked_tiles_new_player.jpg]]
![[GYM ARC/Screenshots/guides39/locked_trainers_toast.jpg]]
![[GYM ARC/Screenshots/guides39/guide_spurt_ready_dialog.jpg]]
![[GYM ARC/Screenshots/guides39/world_guide_beach_dialog.jpg]]
![[GYM ARC/Screenshots/guides39/world_guide_beach_go_to.jpg]]
![[GYM ARC/Screenshots/guides39/world_guide_beach_arrived_reward.jpg]]
![[GYM ARC/Screenshots/guides39/ui_guide_shop_pointer.jpg]] (before the arrow moved off the Stats tile)
![[GYM ARC/Screenshots/guides39/ui_guide_shop_done_reward.jpg]]
![[GYM ARC/Screenshots/guides39b/tiles_new_locked.jpg]]
![[GYM ARC/Screenshots/guides39b/inventory_locked_tabs.jpg]]
![[GYM ARC/Screenshots/guides39b/inventory_gear_locked_toast.jpg]]
![[GYM ARC/Screenshots/guides39b/looks_alters_locked_opens_titles.jpg]]
![[GYM ARC/Screenshots/guides39b/existing_player_no_guides.jpg]]
![[GYM ARC/Screenshots/guides39b/spurt2_ready_reminder.jpg]]
![[GYM ARC/Screenshots/guides39b/pro_gym_guide.jpg]]
![[GYM ARC/Screenshots/guides39b/pro_gym_arrived_reward.jpg]]
![[GYM ARC/Screenshots/guides39b/trainers_tile_guide.jpg]]
![[GYM ARC/Screenshots/guides39b/arm_wrestling_go_to.jpg]]
![[GYM ARC/Screenshots/guides39b/arm_wrestling_arrived.jpg]]
![[GYM ARC/Screenshots/guides39b/agency_teleport_fixed.jpg]]
![[GYM ARC/Screenshots/guides39b/first_alter_guide.jpg]]
![[GYM ARC/Screenshots/guides39b/looks_alters_open_at_7ft.jpg]]
