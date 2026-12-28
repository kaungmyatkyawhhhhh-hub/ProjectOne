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

## Lettering, 27 Dec 2026: old font rejected, the owner picks a new look (NOT uploaded)
Owner: "The texts and fonts are kinda throwing the thumbnail and icons off, because its the font and the exact one that every claude uses". Stamped LuckiestGuy words are out for thumbnails and the icon. None of the 11 rival games on our captured home page uses a slogan.
Looks on the Chupacabra picture (`art/store/final/look/`, all on `sheet.jpg`): **A** no words, **B** 5% as solid gold pieces flying out of the chest, **C** LEGENDARY in bone letters cut like his claws. Icon: Kappa hit by the sandal, no words.
Average place out of 12, 10 fresh strong judges each (1 = tapped first): old font 6.0, C 6.2, A 6.6, B 6.9; icon live 6.2, new 6.5, our plain 3D render without words 10.8 (again 10.5). The three new looks and the old font are too close to call, so dropping the font costs nothing we can measure.
Known faults: 5% alone reads as a sale or free money (B); on the new icon some judges took the sandal for a cannon, so it needs one more fix if picked.
Proposal: C for this thumbnail, the new icon after the sandal fix. Every other creature gets its own lettering or none. The live pictures stay until the Home test ends on 2 January.

**Owner picked C, "claw letters" (27 Dec).** The other live pictures now have letters made for their own character too. All in `art/store/final/look/`, old beside new on `set.jpg`. Nothing uploaded.

| Picture | Letters | Live now | New |
|---|---|---|---|
| `C claw letters.jpg` | LEGENDARY, bone claws | (new picture) | 6.2 (old font 6.0) |
| `C grandma knitted MAX.jpg` | LVL 1 and MAX knitted, wool arrow | 6.8 | 8.2 |
| `C el silbon felt BOSS.jpg` | BOSS 1 HP! in purple felt and gold | 7.5 | 7.0 |
| `C kappa ice BOSS.jpg` | BOSS 1 HP! in ice | 6.3 | 7.3 |
| `C kappa ice icon.png` | BOSS 1 HP! in ice, real sandal | 7.3 | 5.8 |

Average place of 12, 1 is best, 6 fresh strong judges per picture: too few to call any of these a real win or loss. The Kappa thumbnail was moved a few pixels after the test. First round without the story words (only MAX or BOSS): 11.4, 10.8, 8.2, so the words came back. The sandal on the icon: 4 of 4 said mallet, now 4 of 4 say slipper. Still weak: some judges see bread in the El Silbon sandal, and one calls the grandma babyish. `icon no words.png` is the spare without words (8.8).

## Three new ideas drawn by ChatGPT, 27 Dec 2026: NOT uploaded, the owner picks
Files in `art/store/final/gpt/`: `legendary5.jpg`, `team.jpg` (BOSS to MINE), `wave.jpg` (FINAL WAVE), one page for the owner: `sheet.jpg`. Prompts: `art/store/gpt/prompts 27 Dec.md`.
Same page and judges as below, average place of 12, 1 is best, 12 judges each. Only compare inside one round.

| Picture | Round 1, small / strong | Round 2 | Round 3, fresh rerun |
|---|---|---|---|
| **LEGENDARY 5%!** | | 2.1 / **4.6** | 3.5 / **4.6** |
| same picture, "ONLY 5%!" | 3.9 / 6.2 | 6.3 / 6.0 | |
| same picture, "5% CHANCE!" | | 4.3 / 4.8 | |
| BOSS to MINE! | 3.2 / 6.8 | 3.1 / 7.1 | |
| same picture, "MY TEAM!" | | 5.6 / 6.5 | |
| FINAL WAVE! | 5.2 / 7.1 | | |
| live: El Silbon 1 HP | 1.8 / 7.8 | | 1.3 / 7.0 |
| live: Kappa 1 HP | 1.8 / 6.6 | 2.2 / 6.8 | 2.0 / 6.3 |
| live: LVL 1 to MAX | 5.0 / 6.9 | | 6.9 / 7.0 |

- LEGENDARY 5%! is the best with the strong judge in both its rounds. The small judge still puts both BOSS 1 HP! pictures first. The strong judges also describe our game right: open a chest, get a rare creature, fight with it.
- True in the game: Chupacabra is Legendary and 5% of a chest. A chest costs gold, never Robux. Change the picture if the odds change.
- Watch out: some small judges thought they would spend money on it or called it a gacha advert. Keep "chests cost gold, never Robux" visible in the game.
- FINAL WAVE! is the weakest new one, and judges call the crowd "Mexican-hat guys". A mob of angry sombreros against two heroes can look unkind. Proposal: don't use it.
- Proposal: on 2 Jan add LEGENDARY 5%! to the Home test as the fourth picture and let Roblox's own numbers decide. AI judges are not kids.

## Quality bar, 27 Dec 2026 (owner: "i liked that icons quality")
**Overruled the same evening, owner: "for thumbnails, i dont think the realistic ones look good because it dont fit our art style".** Pictures now look like the game itself: its real models, flat solid colours, plain toy plastic, thin dark outline (`art/store/gpt/in18/cast_ads.jpg`). The fine surfaces below no longer count.
The slingshot picture `art/store/gpt/in10/owner_pick.png` is the finish every icon and thumbnail must reach: soft rounded edges, a fine surface on every material (felt hat, wood grain, cloth), light from the glowing thing falling on hands and face, a coloured rim light, clean toy plastic, few things in the picture, sharp. It is NOT the icon; the three heroes below stay. Next: redraw the three heroes icon and the thumbnails in that quality (ChatGPT).
**(Thumbnails replaced the same evening, see "Ad pictures"; the icon too, see "Icon in the toy look".) LIVE since 27 Dec 2026, afternoon (owner: "Now"): the new icon and three thumbnails, letters with the studs pack's gradients.** Icon `F icon.png`. Home page test (new; the old one had 0 views): boss 95497781139122, fight 82624400572724, LVL 1 to MAX 87414099957558; the five old ones are switched off, not deleted. Game page, in order: LVL 1 to MAX 128383101296706, fight 133146144534283, boss 122666127063708. The three old ones (132983237632426, 75416846164248, 109950891234983) were deleted there on 27 Dec (owner: "Yes, delete them"); files kept in `final/` and `final/idea/`. All approved; Roblox's public pictures match our files. Leave the Home set until 3 January 2027; under 1,000 daily players its numbers mean little (5 visits so far). Going back: tick the old ones on Home, upload `final/idea/icon_boss_kappa.png`.

**27 Dec, 7:00 (older note): icon and three thumbnails are finished in that quality: `art/store/final/look/F icon.png`, `F level 1 to MAX.jpg`, `F fight.jpg`, `F boss.jpg` (page: `F all four.jpg`). NOT UPLOADED: the owner's yes, and not before the Home test ends on 2 January 2027.** All four beat the live ones with judges (5.3, 5.6, 6.0, 6.3 against 6.7, 6.9, 7.3, 6.9).

Older: thumbnails so far: `E level 1 to MAX lightning.jpg` (4.9 of 12, 10 judges; live one 6.5) and `E fight lightning.jpg` (6.0). Numbers: `art/store/gpt/rounds of ten, thumbnails.md`.

## Icon in the toy look, 27 Dec 2026 (owner: "Yes, redraw it", then "Yes, upload it"): LIVE since 27 Dec 2026, evening
File: `art/store/final/look/G toy icon.png` (1024x1024), next to the live one: `art/store/final/look/G icon old and new.jpg`. Same three heroes, same pose, same CREATURE TD; smooth plain plastic, flat colours, thin navy outline. Uploaded on the start place's Icon page; Roblox's public picture was compared with our file: the same. Before it: `F icon.png` (kept, to go back).

| Test (fresh Claude judges) | New | Old (`F icon.png`) |
|---|---|---|
| side by side, without rivals | **first 8 of 8** | 0 of 8 |
| store page with 11 rivals, average place of 12 (1 best) | 4.9 (16 judges) | **4.3** (16 judges) |

- Honest reading: next to rivals it is level or a hair behind, not better. The reason to swap is that it looks like the game and like the three new thumbnails.
- Letters: white straight down to a LIGHT grey (#DCDCDC). The pack's #B0B0B0 used on the live icon made this flat icon worse beside rivals (5.9, 16 judges; pure white 4.75).
- Tried and lost: giant MAX Chupacabra claw with cowboy and Kappa (4.4 on the page, but 0 of 8 side by side against the live icon: "a messy blob" at small size), cowboy in front with a fire slingshot (5.4), and eight rough ideas.
- Fresh checker: material pass, no blockers. Small differences from the models: Kappa's ice crown is thicker and has no white tips, no rubber band behind the ball, cowboy shouts instead of grinning. He saw it with the darker letters; only the letters changed after that (measured).

## New icon, 27 Dec 2026: three heroes. FINISHED, NOT UPLOADED (needs the owner's yes, not before 2 Jan 2027)
File: `art/store/final/look/D three heroes icon.png`, page for the owner: `art/store/final/look/icon rounds.jpg`. Cowboy, Chupacabra and Kappa charge at you, CREATURE TD in steel. It replaces `C kappa ice icon.png` as the icon of the new set.
How: four rounds of ten, 45 rough icons, all results and reasons in `art/store/gpt/rounds of ten.md`. Same store page as before, strong judge, 10 judges each, average place of 12 (1 best):

| Icon | Place | Among the 8 games with their own characters |
|---|---|---|
| **three heroes** | **5.2** (best 3, worst 6) | **1.4** |
| Kappa in ice (27 Dec) | 6.0 (20 judges) | 2.6 |
| live now (Kappa, old letters) | 7.0 (best 6, worst 9) | 3.2 |

- Still above us every time: Goku, Skibidi, two anime games, always because "I already know them". Drawing can't close that part.
- Alone next to our own other icons it only ties with the live one (2.1 each, 8 judges): that is one big funny face. Between the rivals the new one is clearly ahead. AI judges are not kids: Roblox's own numbers decide.
- What it does better: judges now say what the game is ("I collect creatures and put them down to fight the bad guys"); the live one says "an easy boss game", which is a wrong promise.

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
- **Live match, 27 Dec 2026: the owner says it worked** (asked: one full match from the Roblox page on your phone; answer: "It worked"). Not confirmed by numbers: Roblox showed 5 visits just before and just after, the counter may lag. Still open before ads: a match with a friend, one real purchase by the friend, the 8 screen fixes in `next/` put in and published.
- (older, 26 Dec) Live match not tested yet. The match the owner played on 26 Dec was in Studio (their words). Roblox shows 0 visits and no sessions. Needed before ads: join from the Roblox page, pick a map, land in Match, finish, come back to the lobby.
- **Opening the game to under 16** (Publish settings > Manage audience). Done: identity check, 2-Step Verification, game details. Open: (1) content rating questionnaire (the owner answers it), (2) 100 highly engaged players (0 now), (3) the Kids and Select fee, 1,000 Robux, refundable (the owner pays).

## Ad pictures, 27 Dec 2026 (owner: "and also we need ad creatives"): 8 finished, 1 to 3 are the LIVE THUMBNAILS
In `art/store/final/ads/` (all on one page: `All ads.jpg`), 1920x1080. The look is the game's own: real models, flat toy plastic, no realistic materials (owner's rule, same day). Made with the home page test (nebula.blx method): 24 roughs, 2 rounds, then finals. Place of 12 on a real Roblox home page among 11 rivals, 1 is best; judges are Claude, a filter and no proof.

| Ad | Idea, colour | Mean place | Judges | In the top 3 |
|---|---|---|---|---|
| 2 capybara level 1 to MAX | calm giant, burning oranges; orange | 2.8 | 10 | 5 |
| 1 chupacabra level 1 to MAX | giant claws; red | 3.1 | 10 | 6 |
| 3 cowboy level 1 to MAX | lightning slingshot; blue | 3.3 | 10 | 5 |
| 4 rooster level 1 to MAX | scream; gold | 3.9 | 10 | 4 |
| (live) level 1 to MAX, realistic look | same idea as 3 | 3.9 | 10 | 4 |
| 7 clash with the Kappa | red against ice blue | 5.4 | 5 | 0 |
| 5 cowboy and chupacabra | blue and red | 5.5 | 8 | 0 |
| 6 chest | creature jumps out; the Chupacabra really comes from the gold chest (5%) | 5.9 | 8 | 0 |
| 8 Kappa boss | green and orange | 6.2 (before his feet were fixed) | 4 | 0 |

- One batch of 5 differs from the next by up to 2.6 places (rooster 2.6, then 5.2), so under about one place is luck: 1, 2 and 3 are a tie, and none is proven better than the live one.
- Checked by a fresh Claude against the model sheets: no realistic materials, no blockers. Small faults left in: 1 the MAX has bare feet and simpler gold shoulders; 3 both bands sit on the right prong; 4 the wheat fan can read as wings; 7 crown tips cut by the edge; 8 no hand pulls the slingshot.
- Plan: start the campaign with 1 to 4, then swap the weakest each week for 5 to 8. Real clicks decide.
- **LIVE since 27 Dec 2026, evening (owner: "Yes, swap them"): ads 1, 2, 3 are the thumbnails.** Home test (new; the old one had 0 views): 1 = 81650923716534, 2 = 85726756943965, 3 = 97644653057180; the eight older ones are switched off, not deleted. Game page, in order: 1 = 124323621666672, 2 = 116060907856798, 3 = 79713443681065, nothing else: the three realistic ones (128383101296706, 133146144534283, 122666127063708) were deleted there the same evening (owner: "Yes, delete them"); files kept in `final/look/`. All approved, public pictures match our files. Leave the Home set until 3 January 2027. The icon still has the realistic finish.
- Copies of all eight for the owner: `Downloads/CTD_Ads`.

## Ads: what Roblox says (docs read 25 Dec 2026, pages updated 18 Dec 2026)
- The game reaches **16+ and trusted friends only**. Under 16 needs: ID-checked group owner, 2-Step Verification, the whole content questionnaire, a refundable fee or 2 months of Plus/Premium, and **100 plays by highly engaged 16+ players within 60 days** (then a safety review). Progress: Creator Hub > game > Publish Settings > Manage Audience.
- Ads Manager has a goal for exactly that: **Qualify for > Roblox Kids and Select**. It stops by itself when the game qualifies. Dearer per play, takes several days.
- **All plays** = most players for the money, tests pictures. **Only longer plays** does not count towards the 100. **Earnings** later.
- The goal, audience, budget type and payment cannot be changed after publishing. Up to 25 pictures. A review takes up to 24 hours. Players from ads are left out of the Home ranking signals.
- **Budget suggested to the owner, 27 Dec 2026 (their decision, nothing spent):** 0 until the friend match, the real purchase and the 8 screen fixes are done. Then 50 USD: goal Qualify for Kids and Select, 10 a day, 5 days, all three thumbnails, auto-reload off. No progress towards the 100 after 3 to 5 days: stop and fix the first minutes. After under 16 is open: 30 a day for 3 days on All plays. More only if players come back.
- Docs read again 27 Dec: no cost per play and no minimum budget are given; no change of goal, audience, budget type or payment after publishing, but amount, dates and pictures can change; card needs 18+, otherwise ad credits from Robux (13+), which can't be turned back.
- Sources: https://create.roblox.com/docs/production/promotion/ads-manager and https://create.roblox.com/docs/production/publishing/kids-and-select

## Icon changed, 28 Dec 2026 (owner: "if u need to put better icons and thumbnails, do it rn")
File: `art/store/final/look/H big heads icon.png`. Same three heroes, much bigger heads, no boot in front. Old one to go back to: `G toy icon.png`.

| Icon | Place of 12 (strong judge, each row = one batch) |
|---|---|
| **new, bigger heads** | **3.3 (10 judges), 3.1 (12, letters cleaned)**; no rival with its own characters stayed above it on average (1.0 of 8) |
| old `G toy icon.png` in the same two batches | 4.0, 4.8 |
| the new one redrawn "tidier" with free space all round | 6.2 against 4.5 for the old one (16) |
| the tidy one cropped tight | 5.0 against 4.8 (12) |
| cowboy + Chupacabra / cowboy before Kappa / Chupacabra with rider | 4.0 / 4.2 / 4.4 (10) |
| our ads cut square: rooster, capybara, chupacabra, cowboy | 7.5, 8.2, 9.7, 9.8 (6): MAX says nothing without LVL 1 |

Side by side at 200 and 60 px: new first with 8 of 8 judges. Lesson: size of the faces beats a tidy layout; test the finished redraw again, it can lose what won. AI judges are not kids: Roblox's own numbers decide.
Thumbnails stay: ads 1 to 3 rank 2.8, 2.8 and 3.8 of 12, and the Home test runs until 3 January 2027.
