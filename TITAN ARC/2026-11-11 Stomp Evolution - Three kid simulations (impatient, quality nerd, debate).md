---
date: 2026-11-11
tags: [stomp-evolution, titan, kid-sims, impatient-kid, quality-nerd, debate-kids, design]
status: re-run on the live Studio build 13 Nov (v2). Models on estimated scores.
---
# Stomp Evolution: the three kid simulations

Owner (11 Nov): "ok what will the game be about use quality-nerd-kid-sim and impatient-kid-sim and debate-kids-sim".
Game: [[2026-11-11 TITAN ARC - Design doc v0 (draft)]] (now named Stomp Evolution; the vault folder is still TITAN ARC). Methods: [[Impatient kid simulation]], [[Quality-nerd kid simulation]], [[Debate kids simulation]].
Code and raw results in `TITAN ARC/Calc/`: 11 Nov `impatientkid.py`, `nerdkid.py`, `debatekids.py`; 13 Nov `kid_1311.py` + `livekid2.py`, `nerd_city_v2.py`, `debate_1311.py`; plus the `*_results.txt` files.
These are models built on estimated scores. The real check is a friends test (ask each kid what he would play instead and why), then the onboarding funnel and likes after launch.

## What the game is about (the answer the sims gave)
**You are a small creature in a toy city. Stomp to grow, and every half minute you EVOLVE into something bigger with a new look and a new move, until you step over towers. Everyone sees how big you are. The biggest wears the crown, and the whole server fights a Rampage together.**

## What to build next (first list of 13 Nov, before v127)
**Mostly built since:** Sumo, Rogue Alert, 90 s events, the smash index, golden 1/80 and district music were live by v127 (13 Nov). Sims v3 on v127: 99% stay, 3.5 tells, 59% agree. See [[2026-11 TITAN ARC - merged log]].
1. **PvP: Sumo Ring with size brackets + Rampage.** The only design objection left.
2. **City event every ~90 s.** Biggest gain in the impatient sim (+10 points at 5 min).
3. **Smash index + golden prop 1 in 80.**
4. **Full servers / NPC stompers.**
5. **Per-district music** (the last piece).

## Live build, 13 Nov (after city v2, landmarks, giant fixes, 1 s evolve, phone UI, upgrades on screen)

### Impatient kid (2,000 kids, median patience 11 s)
| version | 5 min stay | @7 s | @16 s | 1st evo | longest dead gap |
|---|---|---|---|---|---|
| A 12 Nov evening (3.2 s evolve) | 78% | 47% | 94% | 18.1 s | 61 s |
| **B LIVE** (1 s evolve + landmarks as goals) | **87%** | 56% | 97% | 16.1 s | 59 s |
| C + "NEW!" smash index | 91% | 63% | 99% | | 54 s |
| D + playtime gifts at 1/3/5 min | 90% | 63% | 98% | | 52 s |
| E + golden props 1 in 80 | 92% | 69% | 98% | | 49 s |
| F + city event every ~90 s | **97%** | 81% | 100% | | 44 s |
- Every kid stays 100% through minute 3. Losses come in minutes 3-5: nothing new happens between the School (~150 s) and the Mall (~270 s).
- Playtime gifts alone don't help. Keep them for retention, not the first minutes.

### Quality nerd (2,000 kids, 10-minute walk)
- Live build (L5): **2.0 tells per 10 min**, 99% likes, 30 wows: under the goal of 3.
- Only tell left: districts that look the same. The district tint, haze and name sticker are live (SE_Districts); with them L6 scores 0.0 tells. Per-district music is the last piece.

### Debate kids (3,000 friend groups)
Rivals: Escape Tsunami For Brainrots, Grow a Garden 2, Brookhaven, Steal a Brainrot, Animal Hospital, Fish It!, 99 Nights, Blox Fruits and genre games. They calibrate at 16-35% "everyone agrees"; a dying game lands at 1%.
| version | agree | 1st pick | top objection |
|---|---|---|---|
| **L0, live then (before v127)** | **34%** | 48% | "nobody plays it, it's dead" (1239), "there's no real fighting" (1160) |
| L1 + Sumo Ring (size brackets) + Rampage | 59% | 62% | "it's dead" |
| L2 + full servers (fill fullest first, NPC stompers) | 100% | 85% | none |
| L3 + smash index, golden 1/80, event 90 s | 100% | 89% | none |
| L4 + silly squeaky props, ragdoll pedestrians | 100% | 90% | none |
| L5 + visible weekly updates | 100% | 92% | none |
| L6 + launch push (marketing) | 100% | 94% | none |
- Robust to every score ±1: 100% agree. With a launch crowd of only 2-3/10 agreement drops to 59%: "it's dead" is a marketing and server-fill problem, not design.
- Looks, first minute and phone support are no longer objections (they were the top three on 11 Nov).

## Plan stage, 11 Nov (no build existed)
All three methods say "read the live game"; these ran on the plan's numbers. Good for choosing between designs, not proof kids will stay.
Takeaways: (1) evolution is the game: 8 forms before the first boss, the first at about 28 s, each with its own kit, move and cutscene (with 3 forms a quarter of kids were gone by minute 5); (2) the city has to look hand-made (one copied house, one crumble and popping-back buildings = 115 cheap tells in 10 minutes); (3) friends need a reason to pick it: fighting was missing; (4) design cannot fix "nobody plays it": with a small launch crowd 4 in 10 friend groups still say no.

### Impatient kid (walks the street, stomps the next prop, buys upgrades; 1.25-1.7x slower than the pacing bot)
| version | 5 min | 5 min @7 s | 1st evolve | no-NEW gap min 1 / 5 min |
|---|---|---|---|---|
| A plan v0 (first evolve at 2.2 m) | 74% | 32% | 97.0 s | 23.8 / 87.8 s |
| B evolution-first (7 evolves before boss, first 1.9 m) | 92% | 60% | 39.8 s | 23.7 / 59.5 s |
| C + 3 prop kinds on first street | 96% | 72% | 39.5 s | 19.7 / 59.4 s |
| D + step-on upgrade pads (no detour) | 100% | 98% | 36.6 s | 22.0 / 53.5 s |
| E + golden prop at ~25 s, Ground Pound at stomp 6 | 100% | 98% | 27.9 s | 28.4 / 47.5 s |
| F + 3 growth stages per form | 100% | 99% | 27.9 s | 28.2 / 40.2 s |
| G + street event every ~70 s after 2.5 min | 100% | 99% | 27.9 s | 28.3 / 40.0 s |
| H + bikes at 2.05 m, second evolve 2.4 m | 100% | 99% | 27.8 s | 14.4 / 34.2 s |
- D was the biggest single change. F (kept: cuts the longest quiet stretch) and G (not needed at launch) changed nothing at median patience. Boss barely moved: 9.9 -> 9.5 min (bot). Evolves by 5 min: 1 -> 6.
- **Winning first minute:** 0 s gift, 2 s first upgrade, 8 s second prop kind, 12 s a giant player walks past, 15 s first Ground Pound, 17 s third prop kind, 26 s golden prop, **28 s EVOLVE**, 28 s bikes, 45 s growth stage, **48 s second EVOLVE**.

### Quality nerd (tells per 10 min)
115.2 (plan: 6 prop kinds, one crumble, props pop back; same prop again 65.5) -> +3 look-alike variants per prop 50.3 -> +12-mesh dressing kit 49.8 (no real effect, low priority) -> +hand-made set piece every ~250 studs breaking in 3 stages 56.0 (wows 10.7 -> 23.9, but pop-in until streaming is tuned: build together) -> +moving life 40.4 -> +5 crumbles by material, rubble stays, visible rebuild 16.3 -> +district identity, natural borders (sea, cliffs, train line), streaming tuned 1.5 -> +8 forms with own kit and cutscene 0.0 (wows 33.9).

### Debate kids
Rivals (top live 11 Nov): Steal An Egg 613K, Murder Mystery 2 603K, Brookhaven 349K, Blox Fruits 267K, Throw Food For Animals 184K, Steal a Brainrot 114K, 99 Nights 103K, +1 Venom Evolution 24K, Depth Incremental 21K, Bug Evolution 14K, Muscle Legends 2.5K, Grow And Build Giants 2.5K, +1 Titan Evolution 1.7K (scores 4%, so the model is harsh), Titanus Simulator 2.
- Agreement: plan v0 9% -> first-minute fixes 18% -> hand-made look 34% -> Sumo Ring at launch + Rampage as crown holder vs server 59% -> funny + cute 59% (kept as safety) -> full servers 100% (1st pick 82%) -> S6-S9 (difference up front, depth, weekly updates, launch push) 1st pick 93%. Robust over 60 random ±1 tries. Launch crowd 2-3/10: agree 59%.
- Objections in the kids' words: "it's boring at the start", "nobody plays it, it's dead", "it looks like AI slop", "there's no real fighting".

## Plan changes from 11 Nov (all in the design doc)
1. 8 forms before the first boss at 1.9 / 2.4 / 3.0 / 4.5 / 8 / 13 / 21 / 28 m, each with its own kit, move and cutscene.
2. 3 prop kinds on the first street; bikes unlock at 2.05 m.
3. Upgrade pads are step-on pads along the street, one per block.
4. A golden prop near every new player at ~25 s; first Ground Pound at stomp 6.
5. 3 visible growth stages inside each form.
6. 3 variants of every breakable prop; 5 crumbles by material; rubble stays; a visible rebuild.
7. Moving life; a set piece every ~250 studs that breaks in 3 stages; streaming tuned.
8. District identity (palette, light, music) and natural borders.
9. Sumo Ring at LAUNCH (size brackets); the Rampage is the crown holder against the server.
10. Funny + cute: squeaky toy city, silly props, a pet-size first form.
11. 10-slot servers filled fullest first, NPC stompers so the city is never empty.
12. The difference in minute 1 and on the icon: the city, the crown, the Rampage.
13. A weekly-update board with a countdown in the plaza.

## Open (11 Nov)
Phone screenshots against the K06 rules must follow the nerd model.
