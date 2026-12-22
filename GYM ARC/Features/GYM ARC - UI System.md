---
date: 2026-10-13
tags: [gymarc, feature]
status: in progress
---
# GYM ARC - UI System

Back to [[00 GYM ARC Home|GYM ARC Home]].

The owner's UI redesign: every screen rebuilt to mockups (from 13 Oct). Layouts come from the v2 (13 Oct) mockups; materials from the black + gold kit (14 Oct); fonts from the 5 Nov kit rule. All UI is built in code (StarterGui is empty).

> **This note stops at 5 Nov. The look below is history:** on 23 Dec 2026 the owner approved **look E** (calm dark glass) for new screens; it is in the game behind `Config/GlowUI` (off, not published at v4700). See [[Current State]] and [[Decisions]].

## Look: BLACK + GOLD kit (14 Oct)
Replaces every earlier look (grit, Gym League, premium). Layouts stay; only materials change. See [[2026-10-14 GYM ARC Final UI Black and Gold]].
- Panels: graphite gradient (#252226 -> #18161A -> #0D0C0E), 1px light line on top, 14px corners. Cards #232023 -> #141215, 11px.
- Gold gradient for the active tab, hero names, rewards, big numbers and rank plates. Red only for the main button. Teal only for progress / stamina.
- Windows: title + tabs in the header, coins + X on the right, 90% size, soft shade around them so the gym shows (the game blurs behind an open menu in v2).
- **Buttons:** **Gold / Red** = a screen's main button (PLAY, KEEP, BUY, a bonus CLAIM): gradient, glossy top, shine that sweeps once, a colored ring outside, can pulse. **Green** = the same gold without the ring, for buttons in rows (EQUIP, shop tiles, toggles, choices), never pulses. **Tab** = active, plain gold fill; **Flat** = inactive. Press and pulse share one scale from the button's centre. See [[GYM ARC - Bug - Ghost ring on gold and red buttons]].

## Fonts (5 Nov, current rule; [[2026-11-05 GYM ARC Fonts through the UI kit]])
Replaces every earlier font rule. Three roles in `Theme.Font`: **Display** = Montserrat Black Italic, all caps (titles, tabs, names, labels); **Text** = Builder Sans Bold (descriptions); **Number** = Builder Sans Bold, right-aligned (values, %, multipliers, prices, timers). Sizes by role (`Theme.FontSize`: Title 30, Tab 15, Label 14, Body 14, Small 13, BigNumber 34, Value 24), nothing under 13 px on a phone, secondary text #D0D0D0. Grades use one ladder (`Theme.GradeColors`: D grey, C green, B blue, A purple, S gold). Windows use `Kit.Title / Label / Body / Number` and never set font, size or colour themselves. No LuckiestGuy / Fredoka anywhere. Exceptions: logo images, Run Card / skin card faces (Merriweather), plate prints, side-menu tile words.

## HUD and layout rules
- **One thing at a time (14 Oct):** only the top bar, the left menu, ONE card on the right and the stamina bar at the bottom. The right card is picked by importance: TAP TO GROW, then posing, a ready coach quest, today's quest, legend, coach quest going, Growth Spurt progress.
- **Top bar = TopbarPlus** by ForeverHD (14 Oct, [[GYM ARC - Credits]]), on Roblox's own top bar, same height and line. Left: coins (gold coin), height ("7'0\" MAX" when you can't grow), level ("LVL 60", hover shows progress). Right: Daily, Quests (red number when ready), gear. On a narrow phone the height button folds away first.
- **Under the top bar (15 Oct):** the right-side cards, hints, toasts, left menu, weight card and arm wrestling / posing headers start 8 px under Roblox's top bar, worked out from the screen layout settings from the first frame. [[GYM ARC - Bug - Right cards over the top bar]].
- **Left menu (21 Oct, prompt 28; [[2026-10-21 GYM ARC UI cleanup]]):** exactly 8 buttons: Shop (gold, first), Stats, Muscles, Inventory, Genetics, Poses, Crew, Trainers. No new side buttons: new features go inside existing windows. The owner's OLD colored tiles; middle of the left side; a red number badge for news; a "<" tab folds them (remembered per player); they slide away while a window is open or you lift. Wardrobe stays hidden (feature off; tops refunded once).
- **Left menu size (23 Oct, prompt 65, [[2026-10-23 GYM ARC Left nav smaller]]):** drawn at 0.8 by one UIScale, never under 44 px a tile on phones.
- **Inventory:** tabs ITEMS / GEAR / LOOKS (LOOKS chips All / Alters / Auras / Titles); a tab shows once its feature is open for you; big tiles 5 a row; empty states say where to get things.
- No DRINK SHAKE button; the hotbar (`HotbarClient`) is pinned bottom centre and `HudBottom.SetLift` moves the stamina bar and boost timers above it.
- **Text in cards (14 Oct, owner's bug):** always inside, 8 px each side, the biggest size that fits (the 14 Oct floor was 10 px; the 5 Nov rule says nothing under 13 px on a phone). Names on one line, two only if they can't fit; how-to-unlock text in body font, normal case, up to two lines.
- **Bottom:** blue stamina bar ("82/100") with boost icons and timers above. **Right:** daily quest card and gold GROW tile (READY when you can grow). **Hints:** one at a time in a band at the top, gone after 4 s (Tutorial Hints turns them off); toasts stack under the top bar.
- **Machine HUD:** [[GYM ARC - Machine HUD]] (weight panel right, REP and PUMP bottom right, STOP TRAINING above the stamina bar).

## Tooltip (5 Nov; [[2026-11-05 GYM ARC MY BUILD tooltips and talent boost tiles]])
- `Shared/UI/Tooltip.Attach(card, content, opts)`: the one tooltip for cards and buttons. PC hover 0.2 s; phone first tap = info, second tap = the card's action (`opts.onActivate`), a tap elsewhere closes; `longPress` for buttons that must act on a tap (TALENT bar); `hoverOnly` for hold buttons.
- Kit card + thin outline in the accent (rarity) colour, 260 px wide, beside the card (flips to stay on screen, never over it), one at a time, refreshes every 0.5 s.
- Content: `{ title, accent, tags = { {text, color} }, lines = { {text, kind = "rule" | "small" | "label" | "title", color, icon} | {divider = true} } }`.
- Active boosts / talent effects keep the boost row's own info card (bottom left).
- Kit.Modal's panel is a silent button: taps inside a window never fall through to the backdrop (only X and taps outside close it).

## Screens (as built 13 Oct, v2; opened differently since)
Since the 21 Oct menu cleanup there is no Titles or Quests tile: Titles are in Inventory > LOOKS, Quests open from the top bar. The smoothie bar was removed 22 Oct.
- **Settings (mockup 10):** the gear in the top bar opens it; two columns of rows with a gold icon, the name and an ON / OFF button. Others' Sounds mutes other players' lift sounds, Low Graphics turns off shadows and glow effects on your device, Tutorial Hints turns the hints in the top band on or off.

- **Titles (mockup 08):** the Titles tile opens it; All / Owned tabs, a grid of cards with the rarity word in its color, EQUIP / EQUIPPED for owned titles, a lock for the rest (tap it to see how to earn it).

- **Quests (mockup 05):** the Quests tile, the Quests pill, the Daily Reward pill and the Daily quests card all open it. Daily tab: today's 3 quests with CLAIM / GO / DONE, the Complete all 3 bonus and the 7-day Daily Reward grid. Rewards tab: the login streak. Achievements tab: the Coach's quest chain. GO closes the window and shows where to go in the top band.

- **Stats (mockup 07):** the Muscles tile, the GROW tile and the machine body map open it. Muscles tab: your body card with size and physique, 8 cards with the genetics grade and the % to the Growth Spurt goal, and the Growth Spurt row with GROW!. Lifts tab: your best weight on every machine. Genetics tab: grades, frame, body type, overall and a button to the genetics screen. LABELS ON / OFF shows the stat labels around you (same as the Stats tile).

- **Shop (mockup 04):** the gold Shop tile (after the tutorial + 5 minutes, only when something is for sale) opens the Gym Store: cards with art and Robux price, the picked item big on the right with the green buy button (the only thing that opens a purchase). Test switch in Studio: Workspace attribute TestStore = true.

- **Trainers (mockup 06):** four picture tiles, no names: the perk and a coin price. Tap to hire (anywhere), TAP TO EQUIP once hired, green FOLLOWING when he follows you (tap again to stop). Not enough coins: the tile shakes. Bottom: Following 1/1 and the gold 2ND SLOT pass button.

- **Smoothie bar (mockup 09):** the stall's prompt opens it: one tile per drink with a colored icon, what it does and for how long, and the coin price. Drinks this stall doesn't sell are gray with where to get them (Beach only).

- **Tutorial (mockup 11):** the step's line in the top band, a green SKIP TUTORIAL under it (tap twice to skip), and the Coach's pages at the bottom with his portrait, Reward 50 coins and Tap to continue (1/2). No dialog while you are on a machine. Finishing the tutorial pays 50 coins.

- **Arm wrestling (mockup 13):** YOU and the opponent over a red / blue tug bar, the gold timer, a big round TAP! button. At the table: Easy / Medium / Hard opponents as green / gold / red buttons, and STAND UP.

- **Posing competition (mockup 12):** the pose's name big in gold, the Judges panel with everyone's last score, and a TIMING bar over a big red POSE! button (tap when the marker reaches the green).

- **Loading screen + main menu (mockups 00):** loading shows the art, logo, a tip and a red progress bar with the step (SKIP after 5 seconds). The menu has a green PLAY, a gold SHOP (after the tutorial), a blue UPDATES (update notes) and a coins / LVL / height pill.

- **Emotes and Crew (no mockup):** the Poses tile opens an Emotes window with a grid of pose cards; Crew has My Crew / Top Crews tabs.

Where windows open from: Quests also from the Quests / Daily Reward pills and the daily card (GO closes it and shows where to go). The mockup numbers above are the v2 set.

## Where it lives
- `Shared/UI/Theme` (colors, gradients, fonts, panels, buttons), `Shared/UI/Kit` (buttons, bars, tabs, menu window), `Shared/UI/Tooltip`, `SideMenu`, `TopBar`, `RightColumn`, `HudBottom`, `Notify`, `MachineHud` (all under `Shared/UI`); tile colors and icons in `Config/HudIcons`; images and loading tips in `Config/UI`; feature switches in `Config/Features`.
- Studio test attributes: `TestStore = true` (shop), `TestPhoneSize` (e.g. 844, 390).
- Images are in the Myanmar Builders Club group; they load in the game with no permission change (the place is the owner's).

## Known issues
- Phone layouts only checked in Studio, not on a real device (noted before 13 Oct).
- Small skin spots on the lower back under Wardrobe tops: [[GYM ARC - Bug - Small skin spots on the lower back under tops]] (13 Oct).

## Related
[[GYM ARC - Machine HUD]], [[GYM ARC - Settings]], [[GYM ARC - Stats and Muscles Panel]], [[2026-10-19 GYM ARC Owner changes]] (19 Oct check: no UI script, Theme, Kit or config changed since 15 Oct).

## Screenshots
![[GYM ARC/Screenshots/ui_v7_hud_pc.png]]
![[GYM ARC/Screenshots/ui_v7_phone_hud_fixed.png]]
![[GYM ARC/Screenshots/fonts_after_muscles.png]]
![[GYM ARC/Screenshots/ui_compare_00_foundation_login_streak.jpg]]
![[GYM ARC/Screenshots/ui_compare_01_main_hud_pc.jpg]]
![[GYM ARC/Screenshots/ui_compare_01_main_hud_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_02_machine_hud_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_01_main_hud_menu_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_02_machine_hud_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_10_settings_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_08_titles_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_05_quests_daily_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_05_quests_rewards_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_05_quests_achievements_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_07_stats_muscles_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_07_stats_lifts_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_07_stats_genetics_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_07_growth_spurt_moment_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_04_shop_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_06_trainers_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_06_trainers_following_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_06_trainer_follower_red_cap.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_09_smoothie_bar_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_11_tutorial_dialog_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_11_tutorial_skip_confirm.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_11_tutorial_skipped.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_13_arm_wrestle_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_13_arm_wrestle_pick_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_12_posing_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_12_posing_judges_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_00_loading_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_00_main_menu_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_00_main_menu_updates.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_emotes_window_phone.jpg]]
![[GYM ARC/Screenshots/ui_compare_v2_crew_window_phone.jpg]]
![[GYM ARC/Screenshots/declutter_topbarplus_phone.jpg]]
![[GYM ARC/Screenshots/declutter_hud_before_phone.jpg]]
![[GYM ARC/Screenshots/declutter_hud_after_phone.jpg]]

## History
- **Before 13 Oct (UI v7, the older "clean minimal" look):** one shared Theme; dark see-through panels (#0E0E10 at 55%), Oswald + Nunito (never Montserrat or Gotham), "color only means something", at least 14px text and 44px buttons, press shrinks to 0.95, small corner notifications, no pop-ups or emojis; files also `Shared/UI/UIFonts`, `Icons`, `UIBus`. Planned then: a HUD Shop button (Passes, Coins, Boosts, Auras) and a Quests button with boost timers.
- **13 Oct, first redesign (cancelled by the owner the same evening):** dark image pieces to 16 mockups at 844x390 (built in mockup pixels, scaled by the shorter side against 390, never wider than 844), 85 images (35 pieces, 37 icons, 13 shop icons) 9-sliced with live text on top, Oswald + Montserrat, main red #E4262F, gold #F5B62F. Pieces in `Shared/UI/Pieces`. Commits 4e795bf (foundation), 1df5e0d (main HUD), 4a42ef0 (machine panel). Prompt: [[2026-10-13 GYM ARC Prompt - UI redesign with image pieces]].
- **13 Oct evening, v2 "Gym League style":** FredokaOne white with black outline, Montserrat descriptions, glossy gradient buttons, dark rounded panels, tabs above, red X with white border. Old left menu kept (the 3D menu icons were not used). Fixed [[GYM ARC - Bug - Machine panel covered the player]], [[GYM ARC - Bug - Could not leave a machine]], [[GYM ARC - Bug - Too much floating text while lifting]], [[GYM ARC - Bug - Pro gym door teleport loop]] (commit 8d268f5) and [[GYM ARC - Bug - Wardrobe tops broken on the muscle body]] (commit 3039372). All 140 scripts byte-checked against src/. Prompts: [[2026-10-13 GYM ARC Prompt - Big UI and bug run]], [[2026-10-13 GYM ARC Prompt - Keep the old left menu]].
- **14 Oct** black + gold; **15 Oct** top-bar spacing; **21 Oct** cleanup; **23 Oct** smaller left nav; **5 Nov** fonts + tooltip.
