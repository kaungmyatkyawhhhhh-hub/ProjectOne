# Creature Tower Defense: the store page

Every claim was checked against `src/Config.luau` on 25 Dec 2026. Change this file when the game changes.

## Description (paste this)

```
Beat the legend, then own the legend!

Place your team, stop the waves and fight giant creatures from old folk tales. Every win can bring that creature to your side, and the 3rd win always does.

BOSSES
- El Silbón, the Whistler of the Plains
- Baba Yaga, the Witch of the Walking Hut
- Kappa, the Spirit of the River

YOUR TEAM
- 8 units: a grandma with flying slippers, a capybara with oranges, a Chupacabra and more
- 4 levels each, and every level looks different

HOW TO PLAY
1. Pick a map in the lobby, alone or in a team of up to 4
2. Vote for a boss: easy, normal, wild, hard or endless
3. Place units, level them up, protect your base

3 maps: The Plains, Snow Forest, Spirit River.
Crates cost gold you earn by playing. All odds are shown in the game.

Like the game and tell us which legend should come next!
```

## Words for the ad campaign name (only you see it)
`CTD launch - all plays - Dec 2026`

## Pictures (`art/store/final/`)
Our own Blender renders, finished by Gemini (light, materials, background). Old set in `final/old/`, set aside in `final/spare/`.

| File | Where | Old -> new, same page (2 blind judges) | Final page |
|---|---|---|---|
| `icon.png` (El Silbón, purple hat) | game icon | 6.0 -> 7.1, 6.2 -> 7.5 | - |
| `thumbnail 1 - level 1 to max.jpg` | Home, Detail, ad | 6.4 -> 6.9, 6.2 -> 7.0 | 7.6, 7.5 (5th of 16 both times) |
| `thumbnail 2 - el silbon.jpg` | Home, Detail, ad | 6.1 -> 7.1, 6.6 -> 7.4 | 7.3, 7.1 (6th of 16 both times) |
| `thumbnail 3 - kappa wave.jpg` | Home, Detail, ad | 5.4 -> 6.3, 6.1 -> 7.2 | 6.8, 6.1 |

Set aside: slipper throw (6.6, 6.4: both judges read the slipper as a pizza), team against El Silbón (6.1, 4.6), Baba Yaga (4.8, 5.2). The best live rival got 8.6 to 8.8 from the same judges, so ours are good, not top. These judges were stricter than the first ones (7.5 to 8.6 for the old set): only compare numbers from the same page. Judges are Claude playing a 9 and a 17 year old: a hint, not click data. The ad results are the real test.
Gemini's small changes: the eye shapes became fire, the boss's mouth a hollow ring.
Make again: `art/store/run.sh "icon_boss t_gpt_silbon" full`, then Gemini (recipe in the roblox-chatgpt-art-pipeline skill), `gemini/take.py`, words with `overlay.py`, test page with `mix.py`.

**LIVE 25 to 26 Dec 2026 (the icon and two thumbnails were replaced on 26 Dec, see the next section).** Icon, the 3 thumbnails on the Detail page (LVL 1 -> MAX first) and the same 3 active on Home (personalization on) all passed Roblox's review within minutes. The description was already live. Wait 7 days before changing the Home set; under 1,000 daily players its numbers mean little. The public page says "Maturity: Content May Vary, Ages 16+". Match (130359859365412) was published later that evening (version 6). Genre is not chosen yet (can only be changed every 3 months).

## New idea, 26 Dec 2026: BOSS 1 HP! LIVE since 26 Dec 2026 (owner: "Yes, upload them")
**Live now:** icon = `icon_boss_kappa.png`. Home page test (new, started 26 Dec, the old one had 0 views): LVL 1 to MAX, boss_silbon, boss_kappa; the old two are switched off, not deleted. Game page, in order: LVL 1 to MAX, boss_silbon, boss_kappa. The old Kappa wave and El Silbon were deleted there on 26 Dec (owner: "Yes, delete them"); the files are in `final/`. Checked on Roblox's public picture service: icon and all three game page pictures match our files.
Don't change the Home set before 2 Jan 2027; under 1,000 daily players its numbers mean little. Going back: tick the old ones on Home, upload `final/icon.png`.
Files: `art/store/final/idea/` (`icon_boss_kappa.png`, `icon_boss_silbon.png`, `boss_silbon.jpg`, `boss_kappa.jpg`, one page for the owner: `sheet.jpg`). Scenes: `art/store/shots3.py`, words: `words.py`, test: `judge.py`, sheet: `idea_sheet.py`.
Test: same 11 rivals, one of ours per page, tile 7 of 12. Average place, 1 is best. Small judge = Claude Haiku (12 per picture), strong judge = Claude Sonnet (5 to 13).

| Slot | Live, small / strong | New, small / strong |
|---|---|---|
| Icon | 9.1 / 11.0 | **Kappa 4.8 / 7.0**; El Silbon 2.2 / 8.8 |
| LVL 1 to MAX | 6.0 / 6.8 | stays |
| El Silbon | 7.2 / 8.8 | **1.8 / 7.6** |
| Kappa | 8.8 / 9.5 | **1.8 / 6.9** |

Proposal: Kappa icon, keep LVL 1 to MAX, swap the El Silbon and Kappa thumbnails. Both judges prefer the new ones to the pictures they replace. The strong judge puts them level with LVL 1 to MAX, not above it. AI judges are not kids: Roblox's own Home test decides.
Watch out: "BOSS 1 HP!" makes kids expect an easy win. If they leave early after the change, that is the first thing to look at.
Dropped because it isn't true in the game: the boss on a leash, grandma riding him, him washing dishes, him running away scared, playing through your own eyes. True and tried: riding her hut and wearing his hat (both are win scenes), bowing to Kappa, his bag bursting, owning beaten bosses.
Dropped because it misleads: him reaching out with the bone flute (kids saw a cannon; without it the same picture fell from 7 to 11), "CATCH HIM!" (kids expect a chase), "1 HP!" alone (kids think they have one life).

## Set before that, 26 Dec 2026: NOT uploaded, replaced by the one above
Files in `art/store/final/new/`, one page for the owner: `sheet.jpg` (`old_new_sheet.py`).
Test: the same 11 live rivals, ours always tile 7 of 12, ONE of ours per page, a fresh Claude Haiku judge each time ("9 years old, phone, 2 seconds"). Average place, 1 is best (number of judges):

| Slot | Live | Gemini finish | 3D guide look (smoother, thin black outline) |
|---|---|---|---|
| Icon | 9 (2) | **6.5 blue `icon_storm.png` (2)**, 11 orange (1) | 11 (2) |
| El Silbon slot | 10 (1) | **5.5 `smack.jpg` (2)** | 7 (2) |
| Kappa wave | 7 (2) | 7 (1) | 7 (2) |
| LVL 1 to MAX | **1 (1)** | 6 (1) | not made |

Proposal: change the icon to `icon_storm.png` and thumbnail 2 to `smack.jpg`; keep the other two. None of the new ones reached the top 3 on average (the vault's pass mark), and the same picture got places 5 apart from two judges, so this is a weak hint. Three rounds are done: next time change the idea, not the finish. Roblox's own Home test decides.

## Before ads: where it stands (Creator Hub read 26 Dec 2026)
- **Live match:** the owner says a full match worked (26 Dec). Roblox shows no trace of it yet: 0 visits, no sessions, no errors, no Roblox player run on this PC since 23 Dec. So either a phone and the counters are late, or it was in Studio. Not confirmed until a visit shows up.
- **Opening the game to under 16** (Publish settings > Manage audience). Done: identity check, 2-Step Verification, game details. Open: (1) content rating questionnaire (the owner answers it), (2) 100 highly engaged players (0 now), (3) the Kids and Select fee, 1,000 Robux, refundable (the owner pays).

## Ads: what Roblox says (docs read 25 Dec 2026, pages updated 18 Dec 2026)
- The game reaches **16+ and trusted friends only**. Under 16 needs: ID-checked group owner, 2-Step Verification, the whole content questionnaire, a refundable fee or 2 months of Plus/Premium, and **100 plays by highly engaged 16+ players within 60 days** (then a safety review). Progress: Creator Hub > game > Publish Settings > Manage Audience.
- Ads Manager has a goal for exactly that: **Qualify for > Roblox Kids and Select**. It stops by itself when the game qualifies. Dearer per play, takes several days.
- **All plays** = most players for the money, tests pictures. **Only longer plays** does not count towards the 100. **Earnings** later.
- The goal, audience, budget type and payment cannot be changed after publishing. Up to 25 pictures. A review takes up to 24 hours. Players from ads are left out of the Home ranking signals.
- Sources: https://create.roblox.com/docs/production/promotion/ads-manager and https://create.roblox.com/docs/production/publishing/kids-and-select
