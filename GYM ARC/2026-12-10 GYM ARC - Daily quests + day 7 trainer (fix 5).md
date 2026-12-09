---
date: 2026-12-10
tags: [gymarc, retention, quests, founder]
status: patch ready offline, not applied (waits for the Founder's batch order)
---
# Daily quests + day 7 trainer (Boredom study fix #5)

Source: [[2026-12-10 Boredom + 1k CCU study]] fix #5.

## What already existed (so no second system)
- **3 daily quests** a UTC day (`Config.DailyQuests`, `DailyService`, `DailyClient` Daily tab):
  - an ALL 3 bonus;
  - 1 free reroll a day, then R$ 19;
  - a right-column tracker card on the HUD.
- **7-day login streak** (`Economy.Login`, `DailyClient` Streak tab):
  - day 7 = 5,000 coins + a DNA token + a Titan Serum;
  - a one-tap streak card on join.
- **Kid goals** are already short ("Do 50 back reps", "Win an arm wrestle", "Do 90 reps").

## The patch (6 scripts)
File: `Research/daily_quests_2026-12-10/patch_daily_quests_v1.lua`. Set `DRY = true` to check the anchors and compile without writing.

| Script | Change |
|---|---|
| `Config.DailyQuests` | New quest **"Lift N LB total"** (type `liftLb`: the weight of every rep added up). The target follows the Ranks TOTAL × 13, 2 significant digits, at least **500 LB**, about 40-80 reps at any stage. Saved per entry (`entry.target`). Helpers `TargetFor`, `CountOf`, `TextOf`. |
| `Config.Economy` | `Economy.WeekTrainers` = the 4 Epics (Coach Rex, Carla Chalk, Sunny Marino, Champ Marcus), in turn by `stats.loginWeeks`, so each week brings a new one. |
| `DailyService` | Counts `liftLb` from Rep `info.weight`. Puts the target on pick and reroll. **Day 7 gives the week's trainer** through `TrainerService.Gift(..., "Streak")`, read before loginWeeks goes up. |
| `TrainerService` | `Gift` takes an optional `source`. |
| `TrainerClient` | A Streak gift shows "DAY 7 TRAINER!", not "WELCOME, CREW MEMBER!". |
| `DailyClient` | Rows and the tracker use the per-entry target. The day 7 tile shows the week's trainer portrait. The rules line reads "DAY 7: A NEW EPIC TRAINER EVERY WEEK!". The tomorrow line names the trainer. |

**Owner UI rule** (no code-drawn pills or badges), also in `DailyClient`:
- the DNA "+1" pill becomes outlined gold text;
- the TODAY plate becomes outlined text;
- the green check circle becomes the check icon alone.

**Checked offline (10 Dec, Studio read-only):**
- Every anchor matches exactly once on the live sources.
- All 6 scripts compile after the patch.
- No Play test, per the owner rule.

## Not in this patch (left on purpose)
- A HUD countdown chip: the right-column quest tracker card already shows the next quest and its progress.
- The red "!" chip on the DAILY REWARD card is still code-drawn. It should get a kit piece in a later UI pass.
