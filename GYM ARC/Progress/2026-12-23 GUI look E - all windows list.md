---
tags: [gymarc, gui]
---
# GUI look E: every window (list and batches)

Made 22 Dec 19:55 UTC from the scripts in the place (v4690): every `Kit.Modal` window and every `ScreenGui`, so nothing is missed. Rules: "All windows" in [[2026-12-23 GUI look E - build sheet]]. Builder: gui-modern. Rater: the coordinator, after each batch.

Status: `done` = built and rated, `fixing` = rated, fixes in work, `todo`, `check` = first look in Play if players can still open it.

**23 Dec, v4715, step 1 done (shared kit):** every window below has the new frame, close button, buttons, tabs and bars, behind the switch. `todo` now means "not laid out by hand yet". Pictures: `Art/UIKit/gui_22dec/glow/shots_v4715`.

**Left for the hand batches (seen in Play):**
- Christmas: lime "CANDY CANES" plate, an empty navy box, tiny "+8% EXP".
- Trainers: the roll and reveal card are old; "TOTAL +12%..." is cut on PC.
- Coach Dex: the description runs under the buy buttons.
- Genetics: "Done" is green while "Roll" is glass; the Slot buttons are green too.
- Aura Roll: "75 R$" as text, three green buttons.
- Your Road: "Reach Growth Spurt 12" is wider than its pill; "65% THERE" touches "What to train".
- Record banner is a plain box; on a phone the story caption covers the edge of the Daily and boost row.
- Many titles are still ALL CAPS.

**The lever:** almost every window gets its frame, title, close button and buttons from `Kit.Modal`, `Kit.Button` and `Theme`. The shared look E window kit goes there first (behind the switch), then each window is laid out by hand: one star, one strong glow, one next button.

| Batch | Window (script) | Status |
|---|---|---|
| 0 | My Body (StatsClient), walking HUD, lifting HUD | done (v4700) |
| 0 | Plate list (PlateRack), weight row (IntensityClient), item bar (HotbarClient), goal card (NextGoalClient), "you can afford" (PumpShopClient) | done (v4700) |
| 1 | Store (StoreClient) | built by hand (v4731), waiting for the rating and the new pictures |
| 1 | Pump Shop, gear (PumpShopClient) | todo |
| 1 | Limited shop (LimitedShop) | todo |
| 1 | Starter Pack and offers (StarterPackClient, OfferClient) | todo |
| 2 | Items (InventoryClient) | todo |
| 2 | Locker and clothing store (WardrobeClient), tank top (TankTopClient) | todo |
| 2 | Emotes (EmoteClient), lift glow (LiftVibeClient), meals (MealClient) | todo |
| 3 | Daily quests (DailyClient) | todo |
| 3 | Christmas (AdventClient, AdventReveal, GoldenCane), Holiday Pass (XmasPassClient) | todo |
| 3 | Winter lifts (WinterLiftsClient), Star Track (StarTrackClient), like reward (LikeRewardClient) | todo |
| 4 | Dumbbell picker (DumbbellPicker), gift picker (GiftPicker), Plate Shop (PlateForgeUI) | todo |
| 5 | Growth Spurt: needs, ready, result (ProgressClient, GrowthFX words, ResultCard, FlexMoment) | todo |
| 5 | Alter (AlterFX words), Road (RoadClient) | todo |
| 6 | Trainers, roll, evolve, auto roll stop, rare pull banner (TrainerClient, TrainersPanel, RollCinematic, TrainerStories) | todo |
| 6 | Aura roll (AuraRollClient), Genetics (GeneticsClient), Coral trainers (CoralTrainersClient) | todo |
| 7 | Arm wrestle (SocialClient, ArmFX result, WinMoment), ladder (ArmLadderClient), bosses and story cards (StoryClient), rival (RivalClient) | todo |
| 7 | Mega lift (MegaLiftClient), powerlifting (PowerliftingClient), court (CourtClient), runway and posing (RunwayClient, PosingCompClient, ShowResultCard) | todo |
| 8 | Ranks (LiftRankClient), leaderboards (LeaderboardClient), profile (ProfileClient), Hall of Fame (HallOfFameClient) | todo |
| 9 | Settings (SettingsClient), codes (CodesClient), crew (CrewClient), partner (PartnerClient), updates (MenuClient), photo mode (PhotoModeClient), home (HomeClient) | todo |
| 10 | Pop-ups and prompts: notes (Notify), tooltip (Tooltip), world prompt (WorldPrompt), unlock banner (UnlockGateClient), next challenge and next step, live event (LiveEventClient), blizzard, golden plate, gym banner, personal record banner, skate button, tour, guide, tutorial and tap hints, Coach Dex talk (CoachDialog) | todo |
| 11 | Loading and PLAY screen (LoadingScreen, MenuClient, intro words) | todo |
| none | Admin panel, number labels over plates, 3D or full-screen effects without words | not a player window |

Not changed by this work: prices, odds, words of offers, what a button does, and what is saved.
