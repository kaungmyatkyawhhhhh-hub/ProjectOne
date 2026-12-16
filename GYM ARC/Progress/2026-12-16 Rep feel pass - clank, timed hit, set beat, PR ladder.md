---
tags: [gymarc, lifting, vfx, progress]
---
# Rep and set feel pass (16 Dec 2026), saved v4238, not published

Owner brief via Replan: polish the rep and set feel, no new features. Existing feedback was audited first and improved, not duplicated.

| Moment | How often | Already there | Added now |
|---|---|---|---|
| Each rep | every rep | rep tick, plate knock, bar clank deeper by tier and climbing through the set, pooled EXP pop, bar shake on heavy reps | Clank 2 -> 4 variants (two real gym plate clanks, cut to 0.9 s; ±5% pitch, never the same twice); the EXP pop in LOADLINE (ember, Montserrat Heavy Italic, square chip) |
| Timed lockout (ActiveRep) | when tapped on time | PERFECT: bell + word | GOOD: a clink + a small brass spark at the bar; PERFECT: a chalk spark too (LiftMoment.Hit) |
| Set done | every 10 reps | SetComplete / lift kit sting, chalk puff, steam, SET SUMMARY tally card | a soft bar-rack (PlateRack) 0.22 s after |
| New PR | at most one banner every 20 s | banner, PersonalRecord sound, a fixed gold burst | LiftMoment.PR, 4 bands by place on the weight list (plate colours green/yellow/blue/red): sparks 14-26, +floor chalk ring, +soft glow halo and light pulse, +second glint wave and a low bell |
| Heavier weight unlocked | rare | TierUnlocked clank | LiftMoment.TierUp at the bar, one step smaller |

- **Camera kick:** not added. MachineClient's fovPunch only runs with ReplicatedStorage LiftCamera = true (owner, 10 Dec: "no FOV punches"), and LiftCamera stays off.
- **Throttle:** one LiftMoment at a time (a 1.5 s gate, a PR wins); Emit-only particles, ≤ 26 per burst; Reduced Motion drops the halo's growth and the second wave; no shake anywhere.
- **Edit check:** all four scripts compile, and the halo was previewed (the stacked soft glow from Config.UI.SoftGlow; the first try with flat discs read as target rings, so it was replaced). Particles don't play in Edit, so the sparks still need a look in Play.
- **Backup:** ServerStorage.RepFeel_Before16Dec. Code: `GYM ARC/Code/RepFeel/LiftMoment.luau`.
