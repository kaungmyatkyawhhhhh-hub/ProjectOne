---
date: 2026-12-22
tags: [design-doc, tower-defense, folklore, draft]
status: draft v1, partly superseded by the free-roam build of 22 Dec. Name is a placeholder.
---
# NIGHTKEEPERS (working title): Design doc v1

> **Superseded in part (22 Dec 2026).** The game that is built is in `Games/Nightkeepers/` (ROAM.md is the blueprint). It is a free-roam tower defense where monsters hide and the player runs in and finds them ("it shakes, so touch it"). Where this paper design differs, the build wins:
> - No separate day phase, no fixed screen, no clue hunt before the night.
> - No Nightmare setting, and no codes for likes or group joins. Early private tests: 10 children at most (see the rules check note).
> - 300K Robux a month needs far more new players than first said: about 14,400 a day at typical spending, about 3,000 if the game is very strong (UNVERIFIED sim).

Built from: three blind review rounds (scores ~5.5-6.2 / 10 on paper), the real Roblox TD data pull and the TD study of 22 Dec. Research and sources: [[2026-11-09 Research - Dead game method (shut-down multiplayer games as an idea library)]] section 8.

## 0. Honest status
- Paper score: about 6-7 / 10 across reviewers. No category earned 8. Discovery, retention, monetization, core-loop fun and feasibility can ONLY be settled by tests (section 12).
- Biggest risks: scope for 1-3 people, discovery in a crowded genre, the day-phase being a "99 Nights copy" in kids' eyes, boss puzzles getting solved.
- Everything marked (U) is unverified.

## 1. One line
"Investigate the night. Defend the dawn." A kid-safe tower defense where each run is one night: scout clues about a folklore creature, place collectible Hunters, and beat the boss at 3AM.

## 2. Changes since the reviews (v4 -> v5)
| Change | Why (evidence) |
|---|---|
| Day survival phase replaced by a 45-60 s **Investigation** (clues only, no hunger/campfire/resource crafting) | Avoid looking like a 99 Nights clone; ties day play to the Field Guide |
| Launch modes: **Night + Dawn Tower (endless) + Boss Raid** (3 thin modes on 1 map) | Winners launch with 3+ modes; endless is nearly free to build |
| Weekly named updates for 8 weeks | Top TD games updated every 1-3 days |
| 2x Speed 99 R$; 2x Coins 299 R$ | Real pass prices of Reverse TD, Pixel Legends |
| Banners + visible pity with live odds + PolicyService check | Roblox paid-random-items rules |
| Boss roster rebuilt (La Llorona, Wendigo, kitsune dropped) | Child death / living-belief sensitivity |
| Original boss rules, never legend-accurate claims | Sources disagree on legend details |
| Nightmare scare setting gated to Select (9+) | Content label limits |

## 3. Run structure (about 8 minutes)
1. **Investigation (45-60 s):** walk a small area of the haunted motel, tap 2-3 clue objects (footprint, recording, torn note). Each clue reveals part of tonight's creature: its tell, its weak spot, a decoy. Clues are saved to the Field Guide. Co-op: clues are shared. No resources, no hunger, no base. Skippable after the first win.
2. **Night (5-7 min):** 8 waves on one path, minions each hour; place and upgrade Hunters; boss arrives at wave 8 ("3AM").
3. **Dawn (30 s):** results, free summon ticket for tomorrow, "tomorrow's boss" teaser, Field Guide card unlock.
Short Night (4 min, 5 waves) is the first-time mode.

## 4. First 60 seconds (script)
0-5 s boss peek (silhouette + roar) -> 5-10 s one free Hunter placed with one tap -> ~15 s first minion dies (juicy hit effect) -> ~25 s first upgrade -> ~45 s guaranteed rare summon with a reveal -> ~90 s three waves done -> ~2 min mini-boss. One new button per beat; the Field Guide stays hidden until the boss arrives.

## 5. Hunters (units)
- Launch: **6** Hunters. Roles: damage, slow, support, income; side-grades, not just bigger numbers.
- 3 upgrade levels + 1 evolution each; persistent levels between runs.
- **Gear Link:** adjacent Hunters link automatically with a visible effect (no chart). Same bonuses for solo and co-op.
- Rarity tiers with rotating **banners** and a **visible pity counter** (odds update with any boost).

## 6. Flare (the signature action)
Tap Flare (cooldown) to expose a boss weak spot for a few seconds; Hunters deal bonus damage inside the window. Clues from the Investigation widen the window (skill + knowledge, visible on camera). Phone-first: big tap target, no precision aiming.

## 7. Bosses
Rules: original designs, original mechanics, no origin stories, no deaths shown, culture credited in the Field Guide, a native reader checks lore text (U: not yet arranged), USPTO/WIPO check per name before use (U: not done).
| Order | Boss | Original mechanic idea | Notes |
|---|---|---|---|
| Launch 1 | **Bigfoot-style** | Hides among trees; clues show which tree; Flare reveals it | Very high recognition; living Salish tradition, so keep it respectful |
| Launch 2 | **The Whistler (El Silbon-inspired)** | Its whistle drifts around the map and silences wards in range; lure it with a decoy found in the Investigation | Drop the parricide backstory; sources disagree on whistle meaning, so never claim legend accuracy |
| Next | Chupacabra, Loch Ness, El Cadejo (no devil framing), Headless Horseman, Baba Yaga (softened), Mothman | | Avoid: *Species* look (Chupacabra), Disney/Burton looks (Horseman), NHL logo (Jersey Devil) |
| Skip | La Llorona, Wendigo, Krampus (seasonal only), Siguanaba, Tunche | | child death, living belief, adultery trope |
Each boss: 3 difficulty tiers + 2-3 random modifiers per night so a solved boss stays fresh.

## 8. Modes at launch
- **Night:** the core run (section 3).
- **Dawn Tower:** endless waves on the same map with leaderboards (cheap: same code, scaling).
- **Boss Raid:** the boss fight at higher tiers with bigger rewards (reuses the boss).

## 9. Meta and retention
Field Guide (collection + lore cards), banners with pity, Daily Hunt (rotating boss, forgiving streak that never punishes a missed day), 30-day Battle Pass (from day 14), codes tied to like/favorite/group join, weekly named updates (section 11). Never ship a "successor": update in place.

## 10. Money (all fixed prices, every random item shows odds, every boss beatable free)
| Item | Price (R$) | Note |
|---|---|---|
| 2x Speed | 99 | market price |
| Auto-Skip | 149 | |
| Extra Hunter slot | 149 | |
| 2x Coins | 299 | sim best price; confirm with a price test |
| Starter Bundle | 149 | biggest earner in the benchmark sim; must not skip progression |
| VIP | 399 | cosmetic + chat tag + small coin bonus |
| Battle Pass Premium | 399 | free track also |
| Luck pack (random) | 99 | regulated: odds + PolicyService |
| Hunter skins, summon effects | 49-149 | |
Rules: `ArePaidRandomItemsRestricted` check on the server with a compliant alternative; odds screen with an Info button summing to 100%; no random skins for unowned Hunters; no paid-only stronger Hunters; no trading at launch; show a free-player win rate to prove "beatable free".
Benchmark sim only (not calibrated): about 60k players / $865 USD per 30 days at 2,000 new players a day (p10-p90 $762-1,011). Replace with real dashboard numbers.

## 11. Live ops: first 8 weeks
W1 codes + hotfixes + skin | W2 new minion + modifier | W3 new Hunter | W4 boss #3 | W5 limited event unit | W6 second Investigation spot | W7 Hunter + banner | W8 boss #4 + Battle Pass season 2. Rule: never a gap over 3 weeks.

## 12. Safety and labels
Default scare setting: Cute for under-13 or unverified accounts; Spooky stays within Mild fear; Nightmare (up to Moderate) only for Select 9+. Cartoon death only. Content-label questionnaire before build and for each new boss. Read Roblox Community Standards in a browser (could not be fetched) (U).

## 13. Co-op
Up to 6 players on one map, own Hunters each, shared clues and win; solo fully supported; one-tap invite. No trading, no open chat dependence.

## 14. Tests (the only way to earn 8s)
1. Search the Roblox site yourself for folklore / day-night / scavenge tower defense games, in English and Spanish (API checks mostly failed) (U).
2. 6-clip test from a grey box: pass = 2 of 6 clips reach 10k views or share rate over 2%; 3 s hold at least ~40%.
3. Grey-box slice (Investigation + Flare + one Short Night): 10 kids on phones; Flare should be the most replayed moment; if the slice takes over 6 weeks for 1-2 people, cut scope again.
4. Phone performance test on a cheap Android.
5. Name: coin an ownable word, check Roblox search + USPTO, put "Tower Defense" in the title/tagline.
6. Soft launch: real D1/D7/D30, conversion, ARPPU, then re-run the revenue sim calibrated.

## 15. Open questions
- Does the Investigation add fun or just delay the fight? (cut it if kids say it is a delay)
- Is "kids call it a 99 Nights copy" a real problem? Test in the slice.
- Who checks the lore (native readers) and when?
- Bigfoot vs folklore-first launch order for discovery.
