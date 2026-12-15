---
tags: [gymarc, progress]
---
# Silver's Gym items 5 + 7: muscle colour tiers, body glow, bosses gated by TOTAL (v4094)
Source: [[2026-12-15 Silver's Gym full study (1 hour)]] sections 3 and 8. Saved v4094, not published, not play-tested.

## 5. Per-muscle colour tiers + BODY GLOW
- `Shared.Config.MuscleTiers` (new): none <10, WHITE 10, GREEN 35, BLUE 70, PURPLE 130, GOLD 180, RED 260. Our muscle levels already sit on Silver's scale (GS10 goal 35, GS15 70, GS20 130, GS25 180).
- Body parts: TORSO (chest, shoulders, back, core), ARMS, LEGS. A part glows when the AVERAGE of its muscles reaches a colour.
- Physique window: new **GLOW** tab (between Muscles and Lifts):
  - three part cards: "glows GREEN · AVG 41", "lowest: TRAPS (28)";
  - Silver's rule in one line;
  - 18 muscle cards: the name in its colour, "LV 27", "NEXT: GREEN at 35 (+8)".
- BODY GLOW: `PlayerOutlineClient` now colours each player's outline with the best part's colour.
  - The attribute GlowTier is set every 3 s by the new `ServerScriptService.BossGateServer`.
  - Only the nearest 8 other players keep an outline (31-Highlight cap shared with the trainers' glows).
  - The Settings row "Body Glow" (settings.bodyGlow, local attribute BodyGlowOff) is owned by the simplify-inventory session. Off = the plain outline colours.

## 7. Bosses gated by powerlifting TOTAL (fits the story bosses)
- `Config.Story`:
  - `Story.GateTotals` gives need.total: Coral 300, Dante 1,200, Hank 2,000, Magnus 3,000, Onyx 4,000. Benny has none (the tutorial's first fight).
  - `Story.NeedMet` now needs the Growth Spurt AND the total. `Story.TotalOf(data)` = LiftRanks.Bests total (the rank's number).
  - `Story.GateLines` holds one taunt per boss.
  - The totals sit under the rank ladder's pacing at each boss's spurt. **Owner to check:** if a boss feels walled, lower his number.
- `StoryClient` boss tag:
  - shows the name, "N LB TOTAL", and a state line: BEATEN / READY / LOCKED · N LB TO GO plus a red LOADLINE bar / LOCKED · GROWTH SPURT N;
  - the old code-drawn GS pill is gone;
  - his taunt bubble shows when you walk within 14 studs while locked (once a minute).
- Rival **Noodle Ned** (`Workspace.NPCs.NoodleNed`, a pale, scaled Marcus clone, about 5'0" with hair 5'4", at (12, -22) facing the spawn):
  - tag: "ALWAYS WEAKER THAN YOU", then "LIFT-OFF [F] · FREE WIN" or "BEATEN · REMATCH?";
  - F = Lift-off, always a win;
  - first win: +250 coins, stat beatNed, server banner; rematches give a line only.
- Server-wide banner: `Remotes.BossBanner` shows "<NAME> BEAT <BOSS>!".
  - It fires on GameEvents StoryBeaten, RivalBeaten and Ned's first win.
  - BossGateClient shows it 3.5 s in the right column.
  - The "Posing Announcements" setting mutes it.

## Owner to test
Open the Physique GLOW tab. Walk near a locked boss and check his tag and taunt. Press F at Ned and check the banner. Turn Body Glow off in Settings.

Not done: the existing story bosses are 6.2-6.5 studs tall (Dante, Hank, Magnus, Onyx). I didn't rescale them: they're the boss session's models.
