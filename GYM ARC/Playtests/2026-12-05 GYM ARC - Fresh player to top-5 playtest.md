---
tags: [gymarc, playtest]
date: 2026-12-05
---
# GYM ARC: playtest from a fresh player to a top-5 player (5 Dec, Studio)

Owner: "test the game from a fresh player to a maxed out top 5 leaderboard player. change/remove/add things that are needed", then "test everything in detail too, because even the smallest details are the things players might see or not like".

How: Studio Play with test attributes. FreshPlayer for the start. Then TestExisting + TestHallOfFame + TestStars 12 + admin `best` / `alter 25` for the top player (201M EXP, alter 15, ★12). Every fix was re-run in Play; 0 script errors at the end. All test attributes are cleared.

## Fresh player (earlier the same day; details in [[Decisions]])
Fixed:
- the tutorial uses the plate rack;
- the loose re-rack plates and the intro barbell use the new plates;
- machine signs hide in cutscenes;
- the crunch-bench plate no longer sinks into the floor;
- the starter card no longer shows next to READY TO GROW;
- a trainer reveal no longer stamps over GROW;
- Benny's prompt no longer fires through GROW;
- Benny's camera works at a big body size;
- the roll's landing shot no longer goes through Dex's desk;
- smaller toasts, glossy plates, one intro subtitle.

## Top player: what was wrong, what changed
| Seen | Fix |
|---|---|
| A hard dark rounded box behind every window (the shade faded only left-right) ![[2026-12-05 fresh to top-5/01_before_hard_shade_box.jpg]] | The Kit shade is a CanvasGroup that fades on all 4 sides ![[2026-12-05 fresh to top-5/02_after_soft_shade.jpg]] |
| STARTER PACK card beside the CHRISTMAS window; beside the RUNWAY invite; DAILY claim + STARTER PACK + Coach Dex all at once ![[2026-12-05 fresh to top-5/03_before_three_cards_at_once.jpg]] | An open Kit window counts as a moment (`UIBus.MomentOn`); the starter card also waits for any top card (`TopBusy`) and for Dex talking |
| The off-screen goal arrow floated beside an open window | Hidden during any moment (`GuidePath`) |
| SKATE button beside open windows | Hidden during any moment (`SkateClient`) |
| The HALL OF FAME AGENCY window opened under Dex's tour line ![[2026-12-05 fresh to top-5/05_before_dex_box_over_window.jpg]] | Dex talking in a tour is a moment: automatic popups wait for the tap |
| **Bug:** blurred, dimmed screen with no window (the window was a 0.01-scale dot) ![[2026-12-05 fresh to top-5/06_bug_blur_no_window.jpg]] | The loading-screen prewarm shrank each window's own UIScale to 0.01 and checked `== 0.01` to restore it. A UIScale is a float, so the check never matched. Now: `< 0.05`, one prewarm pass at a time, and every window resets a shrunk root when it opens |
| "Strongest lifters" muscle wall behind Coach Dex: #1 and #2 showed "0 exp" above #3 with 2.7B; tiny text; the COACH DEX sign and a lamp covered it ![[2026-12-05 fresh to top-5/04_stale_muscle_wall_behind_dex.jpg]] | Retired to `ServerStorage.Retired`: its spurts*10000 + level score broke once groups counted EXP. The server no longer writes 6 store keys per player for it |
| Weight card said "Tier 2/12" | "WEIGHT 2/12" |
| LIFT-OFF card + call right after the tutorial | No LIFT-OFF card or calls in the tutorial or Chapter 1 |
| Crunch-bench plate (re-check) | On the floor ![[2026-12-05 fresh to top-5/07_crunch_plate_on_floor.jpg]] |

## Top player, second pass (owner: "u are basically replacing me": test everything myself, don't list it)
| Seen | Fix |
|---|---|
| Join for a high player: NEW: ALTERS, then the AGENCY card a few seconds later | One-time news windows keep a 2-minute gap (`UIBus.NewsGap`, HallChoiceClient, AgencyClient, LiveEventClient) |
| Item hotbar showed through THE RUNWAY's rating stars | Hidden while on the runway, and while the show screen is up (spectators who vote too) |
| Two judges' name tags overlapped | NpcService lifts a tag that would sit on another one (1.7 → 2.35 studs) |
| The old posing stage's prompt still opened emotes | Removed (THE RUNWAY replaced it) |
| HALL OF FAME window: the KEEPS line sat on the window's bottom edge ![[2026-12-05 fresh to top-5/08_before_keeps_line_on_border.jpg]] | Window 352 → 376 tall |
| **STAR TRACK could not be reached**: its only button was on the old Hall screen, which now opens only when you enter | A STAR TRACK kit button top-left in the Hall window ![[2026-12-05 fresh to top-5/12_after_hall_window_star_track_button.jpg]] |
| **A player who could ENTER the Hall had no Hall card**: the 24 h Christmas countdown card (priority 90) took the one right-column slot | Ready to enter = TAP TO GROW priority (100) |
| BODY ALTER READY opened over THE RUNWAY invite ![[2026-12-05 fresh to top-5/09_before_alter_window_over_runway_invite.jpg]] | AlterReady (its own ScreenGui, not a Kit window) + HallCeremony, IntroCutscene, StoryScene are moments (`UIBus.MomentGuis`); the invite no longer flashes for one tick |
| A Coach Dex story line drawn on the open Hall window's title ![[2026-12-05 fresh to top-5/10_before_story_line_over_hall.jpg]] | Story captions hide while a window is open |
| Dex's "Come back tomorrow" line slipped in between two windows (news closed → Hall opened) ![[2026-12-05 fresh to top-5/11_before_dex_line_over_hall.jpg]] | It waits 2 s after any window change; a window opening over it hides it and it plays later |
| KEEP GOING at 100% still said "Train in the Gem Mine" | "Alter 16 is ready: alter to keep going." |
| STAR TRACK: "DIAMOND STAR"s were olive green (gold star art tinted cyan) ![[2026-12-05 fresh to top-5/13_before_star_track_green_stars.jpg]] | A ★ glyph in the tier colour with a lit gradient and dark edge ![[2026-12-05 fresh to top-5/14_after_star_track_cyan_stars.jpg]] |
| STAR TRACK said "Keep 1 Run Card (legacy)", the Hall says "Keep 1 Legacy card" | One wording: "Keep 1 Legacy card" |
| STAR TRACK tile names 1.6x too small on a phone (some runs) | **Kit fix for every window:** the text-fit fallback capped size in screen px and ignored the window's UIScale; now scaled, and never measured while a window is still shrunk |
| "Busy gym: go TITAN?" card covered the height bar's HEIGHT / NEXT, and came up with a toast as a window closed ![[2026-12-05 fresh to top-5/15_before_titan_card_over_height_bar.jpg]] | It clears the height bar too (and follows it while showing: the bar hides in a match and comes back), and waits for moments and top cards |
| **NEW: ALTERS opened in the middle of an arm-wrestling match, over the TAP button** ![[2026-12-05 fresh to top-5/16_before_news_over_arm_wrestle_match.jpg]]; Dex's line also opened over the opponent picker | The arm-wrestling screen is a moment (`UIBus.MomentGuis`); the news, the Agency card and Dex's line all respect `UIBus.MomentOn()`. Checked: 40 s seated at the table, nothing else opened |
| Arm wrestling with a big body: your own back filled the view, the opponent hidden; your own name tag sat on the match timer ![[2026-12-05 fresh to top-5/17_before_arm_wrestle_camera_own_tag.jpg]] | While seated: the camera keeps back by your body size, your own name tag is hidden; both return when you stand up ![[2026-12-05 fresh to top-5/18_after_arm_wrestle_camera.jpg]] |
| A time loss said "Big Lou pinned you." above "Time! Ahead on points." ![[2026-12-05 fresh to top-5/19_before_lose_card_contradiction.jpg]] | "Big Lou was ahead at the end. Tap fast to push!" (wins on points say so too); the confusing row is gone |
| Opponent lines ("Hard · 250 coins") 11 px coloured text on blue | 13 px light text, only the difficulty word in a bright tint ![[2026-12-05 fresh to top-5/20_after_opponent_picker_readable.jpg]] |

Console after all patches: 0 script errors.

## Checked and fine
- TOP LIFTERS panel.
- Most Reps and Arm Wrestling boards (live names).
- Hall of Fame board (#1 276T EXP · ALTER 25 ★208).
- Trainer roll card.
- The window shade after the fix.

## Left as they are
- **"TINY" on a 201M-EXP test player:** the lift rank is best squat + bench + deadlift, and the admin-made player never lifted. Real top players have a high rank.
- **The see-through golden figure near the camera:** your own follower trainer, faded because it is close to the camera (on purpose).
- **"MEMBERS GYM" faint text on the loading screen:** a world sign seen through the see-through loading screen.
- **Join queue for a high player:** alter question → trainer roll → Benny's scene → Dex's line → NEWS. Now strictly one at a time, news 2 minutes apart.
- **Benny's scene and Dex's "come back tomorrow" on every Studio join:** the test save is temporary, so story progress resets.

## Also checked in this pass
- THE RUNWAY: invite, walk, POSE, rating, NEW TITLE Stage Debut, +70 coins.
- Phone layout 844x390 on every screen above.
- The TITAN card placement (maths against the live card: card bottom 463 px, height bar top 476 px). The card itself would not show in the test save after the first time.

- Arm wrestling at the top level: a 5B-EXP player beats Tess with a dozen taps (+100 coins). Matches are TAP only: holding the button pushes nothing (a loss on time if you only hold).

## Not checked (needs the owner)
- A real phone in hand, two real players.
