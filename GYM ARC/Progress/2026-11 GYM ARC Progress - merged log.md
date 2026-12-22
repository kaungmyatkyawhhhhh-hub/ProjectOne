---
tags: [log, merged]
created: 2026-12-23
---
# 2026-11 GYM ARC Progress - merged log

Short notes from 2026-11 that few or no other notes pointed to, merged on 23 Dec 2026. Each `##` heading is the old note's name; a quoted status line is what that note said then and may be out of date. Originals: git commit `dea90f46e`.

## 2026-11-01 GYM ARC Critical, gym-only advice, runway, stamina, deal card

### GYM ARC - critical text, gym-only advice, runway GO TO, stamina, deal card (1 Nov, late)
- CRITICAL! now inside the REP button (replaces REP / x32 while on); it was above the button under the pump bar.
- "What to train" (ProgressClient machinesFor): only machines of the gym you stand in (Town.AreaOf; Strongman = Powerlifting, starter dumbbells = Starter). A group that gym can't train: the latest-opening gym you have open that can.
- Hall of Fame "NEW" popup (LiveEventClient): only after the tutorial is done (+60 s if finished this session, never during the 8'0" scene). It used to open during the tutorial; the tutorial dialog took the taps -> "stuck". In Studio its X closes it and WATCH ends normally.
- GO TO posing stage (GoTo.Point "Stage") = the runway walkway (Runway.Exit, ~112,0,178), facing the runway. GoToService room check starts 0.6 up (the boardwalk planks' gaps made it fail and drop the player elsewhere).
- Stamina: rep cost x2 (costScale 0.5 / 0.9 / 1.0, was 0.25 / 0.45 / 0.5); passive refill 10/s (was 20). ~20-50 reps from full.
- Right column fold: cards hide after the slide (nothing peeks). Deal card fold too (incl. the Depth folder and the image).
- Deal card width 176 = the right column (was 214); art/text/button refit; title shrinks.
- Countdown pill (stopwatch + mm:ss) above the deal card's top left: real time left of the deal (Starter: the 30 min of play); hidden when the deal has no end.
- To discuss: the end-of-tutorial mass monster -> a storyline starting with a bully (e.g. Dante).

## 2026-11-01 GYM ARC Faster loading, new players skip the menu

### GYM ARC - faster loading, new players skip the menu (1 Nov)
Owner: 10 new players sat at spawn at 35.3K for ~2 min without moving, then left.

#### Data (Creator Hub, last 7 days, read 1 Nov)
- Onboarding funnel: 30,237 new players; Joined 100% -> Genetics kept 99.9% -> walked to the Flat Bench 72.1% (27.9% gone, ~8,400 players). First rep 99.4%. Stamina ran low 86.4% (13.6% gone).
- FirstMinutes funnel: tutorial done 70.8% -> goal 25% 70.7% -> 50% 67.5% -> 75% 44.0% (-35%) -> goal reached 29.1% (-34%) -> first spurt 29.0%. The second half of the first Growth Spurt loses more than half of the players: next big fix.
- Economy (28 days): Reps 143M, SpurtMilestone 36.8M (a quarter of rep income, cut today), PlaytimeGift 18.2M, TutorialDone 17.5M; sinks TrainerRoll 26M, PumpShop 17.5M.
- Why "didn't move at spawn": while the loading screen or the menu is up the character stands frozen at spawn. They never got past loading / the menu.

#### Changes
- New players (tutorial step 1) skip the menu: PLAY presses itself the moment the menu is ready (MenuClient). Returning players keep the menu.
- LoadingScreen: UI image preload capped at 2 s (it had no cap); after the menu is ready World 5 -> 1.5 s, Windows 3 -> 1 s, SKIP after 2 s (was 3), give-up 10 -> 5 s. Everything still loads in the background.
- MenuClient: stream-around timeout 8 -> 3 s.
- New "Loading" funnel (ActionService LoadStep): 1 Joined (server, PlayerData.Loaded) -> 2 Menu / loading done -> 3 Playing, new players only; custom events Load_MenuShown / Load_Playing = seconds since the client started (real device load times).
- Studio: fresh player went straight from loading into the gym with Coach Dex's first line; returning save still gets the menu. (Studio data load ~8 s is Studio's server start-up; live saves load much faster.)

## 2026-11-01 GYM ARC Storyline update live

### GYM ARC - Storyline update added (1 Nov night)

Owner (1 Nov night, after "what is the next gym arc update gonna be"): "i already added rn" = the Storyline update (bullies, arm wrestling, voices, cutscene fixes, HoF popup once, lighting / Premium card / Golden Era giants fixes) is added now, not waiting for the Saturday slot.
Content: [[2026-11-01 GYM ARC Storyline plan - bullies, arm wrestling, cliffhangers]], built note by Claude Code.
Still open: the alter pacing fix for a 2-Volta normal player ([[2026-11-01 GYM ARC Alter pacing - normal player has 2 Voltas]]), real voice recordings ([[GYM ARC - Storyline voice lines to record]]).

#### Checks after it goes live
- First hour: Creator Hub error report (new errors from Story / arm wrestling scripts), a live server with players.
- Arm wrestling vs real players: strength decides, 20 ms click cooldown.
- Next days: how many players beat Benny / reach each chapter; D1 / 5-minute retention vs the week before; any "stuck" reports (can't open the Beach Gym, etc.).

## 2026-11-01 GYM ARC small offers, potential shirt

### GYM ARC - small offer bars, out-of-coins everywhere, potential statue shirt (1 Nov, later)

Owner feedback: refill prompt bad; out of coins + refill should be small (sketch: one line "Out of coins? buy more" + 3 small buttons); out of coins must show above screens and on ANY failed coin buy; potential guy shirtless, no face; arm wrestling prompt "everywhere".

#### Done
- New Shared/UI/MiniOffer: small bar at the bottom centre, gold title, a row of small buttons, X; DisplayOrder 75 (over windows 25-30, trainer roll 52-60, toasts 50); slides up; auto hides.
- CoinOffer rebuilt on MiniOffer: "OUT OF COINS? BUY MORE" + 3 packs "+coins · R$ price". Cooldown 120 s -> 10 s. Triggers: any toast/message whose title OR sub says "not enough coins" / "out of coins" / "need N coins" (Notify), and server PlayerData.SpendCoins refusing -> PlayerEvent "NotEnoughCoins" (TutorialExtrasClient listens). Not in tutorial / runway / menu.
- Stamina refill offer now the same small bar: "OUT OF STAMINA?" + "INSTANT REFILL · R$ 5".
- Potential statue: Top "Shirtless" -> PlayerTop (Tank) / their own shirt, like the live player (PublishData only does it for Player instances).

#### Findings
- No face: the owner's own Roblox avatar is faceless (the Roblox headshot has no face; a fresh rig from the avatar has none either). Not a game bug; adding a decal would double faces on dynamic heads that have one.
- Arm wrestling: could not reproduce "prompt everywhere" (prompts only on the 4 stools, 4.5 studs; label above the table; the panel closes on stand up). Asked owner for a screenshot.

## 2026-11-01 GYM ARC tutorial extras, refill, critical rep, packs

### GYM ARC - tutorial extras, stamina refill, CRITICAL rep, starter/premium packs (1 Nov)

Owner request (1 Nov): invite dialogue in the tutorial, stamina-0 treadmill hint + 5 R$ refill, CRITICAL on the REP button instead of "big rep" text, shake offer only after using items, end-of-tutorial "this is only the beginning" with the 8'0" mass monster, Starter Pack 30 min then Premium, WORTH 199 / WORTH 599.

#### Done
- **Dev product** "Instant Stamina Refill", 5 R$, id 3726399101 (Creator Hub). Config.Monetization key `StaminaRefill`, `store = false`. MonetizationService: stamina to max (`PlayerData.SetStamina`, clears StaminaRecovering), fires PlayerEvent "StaminaRefilled".
- **TutorialExtrasClient** (new, StarterPlayerScripts), only for players in the tutorial this session:
  - INVITE card 8 s into step 7 ("Goal"): "+10% EXP per friend in your server" (Social.Friends.GainsPer), INVITE (UIBus.InviteFriends) / LATER.
  - OUT OF STAMINA card the first time StaminaRecovering turns on: TAKE ME THERE (GuidePath.Teleport) / I'LL WALK; gold path + marker "TREADMILL" (owner "StaminaTip"; the tutorial's path comes back after).
  - 5 s on a Treadmill/ProTreadmill with stamina not full: INSTANT STAMINA REFILL card (animated stamina bar, R$ 5, X). Once per session.
  - Tutorial end: PlayerAction "ShowPotential" -> MirrorService builds your avatar at 8'0" (TopHeightInches) with every muscle at MonsterG, into your PlayerGui; client places it 12 studs ahead facing you (closer if a wall), in Workspace.HallStatues (MuscleClient draws muscles), letterbox camera over your shoulder, "THIS IS ONLY THE BEGINNING" / "Your full potential: 8'0" MASS MONSTER" / LET'S GO (auto 14 s). Other screens hidden during it, restored after.
  - Studio hooks: Workspace attrs TestInviteCard / TestStaminaTip / TestRefillCard / TestPotential.
- **MachineClient**: CRITICAL! label + pulsing gold stroke on the REP button when the next rep is a big rep; the "Big rep +X" screen text replaced by a gold gain popup.
- **OfferClient**: shake bundle offer only after an item is used (35% chance, 20 min gap, max 2/session, never in tutorial).
- **Starter Pack**: 30 min window (WindowHours 0.5), "WORTH 199 R$" for 29 R$; after the window (not bought) the Premium Pack opens, "WORTH 599 R$" for 199 R$. Value check: starter contents ~258 R$, premium ~845 R$ at store prices, so the WORTH claims are honest.

#### Tested (Studio)
Potential cinematic (statue faces you, HUD hidden, restored), all three cards, treadmill path/marker, no console errors. Full new-player run not done in Studio (would overwrite the owner's save); test with the alt account after publishing.

#### Owner to-do
- Publish. Test the tutorial with the alt account (invite card, run out of stamina, treadmill, end screen).
- StreamingTargetRadius 160; check the Performance dashboard.

## 2026-11-02 GYM ARC 108 Safety, data and policy pass

> status: built and tested in Studio, not published (goes live with the next publish)

### GYM ARC - 108 Safety, data and policy pass (2 Nov, Claude Code)

Prompt: [[2026-10-29 GYM ARC Prompt - 108 Safety, data and policy pass]]. Rules written in [[GYM ARC - Player Data and Saving]] and the Home note.

#### 1) Paid random items
- **Odds:** trainer rolls show every trainer's % on the roll grid (always on) and on the reveal card; the DNA reroll has its "View odds" panel.
  - **Fixed:** the Trainer Agency's grid added up to 99.95% for players without Atlas. Celestial only opens once you own Atlas, and the server divides by what's open. The grid now shows each player's real chance (e.g. Common 35.97%) and always adds up to 100%.
  - The gym agencies were already at 100%, and so are the genetics odds (grades, frame, body type).
- **Aura spins: none exist.** Every aura is earned, in a pass, or a fixed coin buy.
- **No "Luck" product exists**, so there was nothing to remove.
- **PolicyService (new):** on join the server asks Roblox for `ArePaidRandomItemsRestricted`; if the call fails, the player counts as restricted.
  - Restricted players never see, get offered or can buy: the 3 coin packs, DNA Token, DNA Token x3, the Starter Pack and the Premium Pack (`Config/Monetization.PaidRandom`). Their coins and DNA are earn-only.
  - **Code touched: 7 scripts, 9 places:**
    - Config/Monetization: the rule, plus ForSale, StarterOpen and PremiumOpen.
    - MonetizationService: the policy check, plus a log if one is bought anyway.
    - StoreClient: waits for the answer.
    - CoinOffer: the "out of coins?" bar.
    - GeneticsClient: the Robux buttons.
    - PumpShopClient: the DNA tiles.
    - OfferClient and the Starter / Premium Pack card: follow through ForSale / StarterOpen / PremiumOpen.
  - Tested with the Studio switch `TestPaidRandomRestricted`:
    - Restricted: the Store has no COINS tab, no DNA and no Starter Pack (`Screenshots/108/store_restricted.jpg`).
    - Not restricted: all back (`store_not_restricted.jpg`).
    - No errors.
- **Owner decisions left:**
  - The VIP pass includes a free trainer roll a day. It stays on sale to restricted players, since the roll is a perk and isn't sold alone. Say if it should be hidden too.
  - The Quest Reroll product (19 R$) swaps a quest for a random one. It's not an item, so it's left as is.

#### 2) Save version
- `data.dataVersion` plus `Server/DataMigrations` (Latest = 1, a step 0 -> 1, and an id-rename table). It runs once on load.
- A server with older code never writes a newer save: the player is asked to rejoin ("GYM ARC just updated!..."). Unknown fields are kept.
- **Bug found and fixed:** equipping or buying an alter skin or a variant rebuilt the saved alter table and dropped `alter.goalsV`.
  - On the next join, a 7'0" player's EXP was rescaled from the oldest alter goals again. With today's smaller goals that scales it down.
  - The alter table is now changed field by field (`alterWith`).
  - Saves that already lost EXP this way can't be repaired automatically.
- Tested:
  - A test save marked version 0 printed "save version 0 -> 1".
  - An id rename moves the item.
  - A newer save is refused.

#### 3) Right to Erasure
- Command: `game.ServerStorage.Admin:Invoke("erase", userId)` (EraseService). It removes:
  - the save, replaced by `{ erasedAt }` (no personal data); any server still holding them stops saving;
  - every board entry, including 60 days of the daily board;
  - the Hall of Fame board entry (so the statue goes);
  - Powerlifting records, crew membership and the daily notification.
- All servers drop the player.
- Tested on a fake user: the board entry is gone, the save is `{"erasedAt":...}`, and 75 board entries were cleared.
- **Webhook (owner, about 5 min):**
  1. Creator Hub > Account > Webhooks (create.roblox.com/settings/webhooks) > Create Webhook.
  2. Trigger: "Right To Erasure Request".
  3. Webhook URL: a Discord channel webhook (Discord: channel settings > Integrations > Webhooks > New Webhook > Copy URL) or a Guilded one.
  4. Each request posts the user id. Run the erase command in a live server, then delete the message.

#### 4) Remotes audit
A read-only pass listed every remote; I fixed what was missing.
- **Fixed, a real exploit:** the clothing store's BuyCosmetic accepted the Pump Shop's lifting gear (the Champion belt and wraps are an EXP multiplier) without the gear's rules. It's now refused there (CosmeticService).
- **Also fixed:**
  - Trainers `equip`: NaN or inf broke the handler.
  - MachineService weight index: `math.huge` indexed past the tiers.
  - The HallOfFame remote had no rate limit (now 2/s).
  - Members and LikeReward had none (now 1/s).
  - GeneticsSeen logged an analytics event on every call (now once per save).
  - The mirror built two rigs per tap (now one look every 4 s).
  - New `Guard.Number` (a real number, in range, whole) for future checks.
- **Already fine:**
  - Every remote is rate limited (Guard).
  - Reward amounts are all computed on the server.
  - Reps: the client sends no amount, there are 0.4 s between reps, and a reps-per-second bucket.
  - Prompts check distance on the server.
- **Not done: a gains-per-minute cap.**
  - Every gain is computed on the server from its own multipliers, and the rep rate is already capped, so a client can't send more.
  - A per-minute EXP watchdog would only catch our own multiplier bugs.
  - "Power Hour" and "rested" don't exist in the code yet.
  - Say if you want the watchdog: it would log to the Admin console and never punish.
- **Left by design:**
  - Rolling and selling trainers works from the TRAINERS menu, anywhere.
  - Court "Join" from the menu.
  - PosingComp join from anywhere.

#### 5) Backup routine
- In the Home note ("Weekly backup").

#### 5b) Analytics names (not changed: tell me first)
| Pattern | Names |
|---|---|
| Offer_Shown_ / Offer_Tapped_ + offer | 20 |
| Product_Bought_ + product | 25 |
| Product_Bought_Pass_ + pass | 8 |
| Guide_ + how + guide | up to 100 |
| Tour_ + how + tour | up to 40 |
| Locked_Tap_ + tile | 9 |
| Code_Redeemed_ + code | 4 now, +1 per new code (no limit) |
| Load_ + step | 2 |
| LaunchEvent_Online_ + event | 1 (+1 per event) |

- About 209 built names + about 38 fixed = **about 247 custom event names**.
- Roblox caps how many custom event names it tracks; check the current number in Creator Hub > Analytics > Custom events.
- If we're over it, the fix is one event name each, with the id as a custom field (`Guide` + guide id, `Code_Redeemed` + code). Dashboards would change, so only on your OK.

#### 6) Checks (report only)
- **Chat:** on **TextChatService** (ok for May 2027). Only the stock Animate scripts in Workspace.NPCs use the old `Chatted` (harmless).
- **Links / socials in game text: none.** The only one is the Roblox group, through Roblox's own join prompt.
- **Sounds:** all from Config/Sounds (APM / Pro Sound Effects / Roblox), except **two music tracks uploaded by the game's own group, named "videoplayback" and "videoplayback (2)"** (86451874359343, 113417603188158).
  - They're the Starter Gym and Pro Gym music.
  - The names suggest audio taken from a video site, so they're likely not licensed.
  - Replace them with APM tracks before the ads: a copyright strike can take the game down.

## 2026-11-02 GYM ARC Run Cards built

> status: built and tested in Studio, not published, locked until the GEM event

### GYM ARC - Run Cards built (2 Nov, Claude Code)

Prompt 105. How it works: [[GYM ARC - Run Cards]]. Screenshots: `GYM ARC/Screenshots/runcards/`.

#### Tested in Studio
- An Alter 7 save from before the update got 7 picks waiting (save version 1 -> 2). An Alter 15 save got 15.
- The RUN CARDS card shows in the right column with the count; it stays hidden during the tutorial.
- Pick window: 3 cards with rarity tags and colours. Picking saves the card, and the next 3 come in. Reroll gives 3 new cards once, then shows "REROLL USED". The odds sheet works.
- MY BUILD: the totals per type, "1 card this run", "1 legacy".
- Hall of Fame: the keep window picks the best card first. A new life keeps the card as a legacy card and clears the run's cards and waiting picks. A card you no longer hold can't be kept. Turning a legacy card off and on works.
- The bonuses reach the gains math (an Arms card = +12% biceps EXP).
- No script errors.

#### Fixed while testing
- The pick window was too short: the cards' bonus lines were cut off. It's taller now.
- After a pick, the new cards stayed dimmed. A dim fade still running overwrote the new look.
- The tracker called its methods wrong (count and text didn't show), and it showed during the tutorial.
- The keep window and the legacy tiles cut off two-line bonuses.
- **Not Run Cards (owner's report):** "[BodyStages] biceps reshape skipped ... Failed to load mesh" x14. The 14 arm stage templates had empty meshes; I restored them from the backup record. See [[GYM ARC - Muscles and Bodies]].

#### Not done
- Phone-size screenshots: the Studio window can't be resized from here. The windows use the same Kit.Modal as Store and Physique, which scale down.
- Seen while testing (not Run Cards): on a fresh test save, the daily streak window sometimes opened again after Claim + Close. Not looked into.

#### Switches
Locked until the GEM event (Config/LiveEvents "Gem" is `enabled = false` until Friday). Creator Hub `RunCards_Enabled`.

## 2026-11-06 GYM ARC Gem Mine dark, BIG REP, FPS check

### GYM ARC - Gem Mine too dark, BIG REP sometimes missing, FPS check (6 Nov)

Back to [[00 GYM ARC Home|GYM ARC Home]]. In Studio only, **not published**.

#### 1. "The gem mine is very dark in game" (fixed)
- **Cause:** GymLightsClient (each gym's lights on only where they can be seen + the gym's colour grade) measured each gym's box **once**, the first time it found the gym. The world streams in: the Gem Mine's underground `Zone` wasn't loaded yet, so its box came from the few parts that were (the cave mouth). Inside the mine you were never "inside" it: all its lights stayed off (chandeliers, giant crystal, lanterns) and its look never came. Seen live in the owner's session: 2 of 20 lights on.
- **Fix (GymLightsClient):** a gym with a Zone takes the Zone as soon as it streams in; a gym measured from its parts is measured again every 10 s. Also: a light comes back to its state when first seen (not to whatever it was at the moment the gym went off), lights that should be on are re-checked every 3 s (never ones another script switches, e.g. the Plate Forge), each pass is in a pcall (an error can't stop it for the session), the colour grade is re-made if something removed it. Lighting attribute `GymInside` = the gym you're in (for tests).
- **Tested** (temporary data): from the Pro Gym into the mine: inside = GemMine, its look fades in, 12 of 20 lights on (the server's 11 + the forge's plate glows). Screenshot below.

#### 2. "The big rep sometimes don't work" (fixed, not yet tried on a machine)
- **Cause:** the server rolls BIG REP one rep ahead and sends it with the rep's result; the client put it on whichever rep started after that answer arrived. With fast reps (Auto Rep, TITAN / MONSTER rep speed, Pre-Workout) or lag, the next rep often started first: the BIG landed one rep late (a BIG shown on a normal rep, the real BIG shown normal, x3 paid silently). Also the server dropped a rep without a word when two arrived bunched together (network jitter) inside the cooldown: a shown BIG REP that never counted.
- **Fix:** the client numbers its reps (`Lift` sends the number) and the server's result says which rep it was (`seq`). The server's answer wins: the rep still going gets its true BIG / not-BIG before its lockout; the next rep that already started takes the BIG if it's the one the server counts; a BIG confirmed after its rep's lockout shows late ("BIG REP!" in gold + the boom). The server's cooldown keeps half for jitter (the sustained rate stays capped by Guard.Allow).
- Compiles; not played on a machine yet: the owner should try a few sets with Auto Rep on.

#### 3. "I am lagging like crazy": where the FPS goes (measured in the owner's live Studio session, in the Gem Mine)
- ~19-21 fps: a frame is ~51 ms, of which **render CPU ~43 ms**; GPU 1.4 ms; scripts (Heartbeat) ~3 ms; physics 1.8 ms. So it's not scripts or the GPU: it's the CPU work of drawing the scene.
- Turned off one at a time (the frame's render CPU): all UI -3 ms, particles 0, 443 billboards / surface guis 0, shadows -2 ms, post effects + atmosphere -5 ms, other gyms' lights (57, left on by the bug above) -2 ms.
- Only 172 of ~21,600 visible parts move per frame (trainers, an NPC, the mine's crystals): fine.
- **The cost is the amount of world loaded:** ~21,600 visible parts streamed in, ~20,000 of them within 400 studs (the whole town above the mine too), 142,000 instances, drawn at Studio's quality 10. Biggest: Town 13,833 parts (BeachGym 2,209, GemMineGym 2,043, GoldenEra 1,708, PumpShop 1,173, Buildings 1,012, EdgeMarkers 912, VipGym 835), PowerliftingGym 2,716, ProGym 2,650, Gym 2,114, Backdrops 1,388. 23,167 parts in the place.
- Studio playtests add their own load (the server and the client in one program, Studio's memory at 3.2 GB): a real phone check in the Roblox player is the true number.
- Ideas, not done (owner's call): a smaller streaming radius (Workspace StreamingTargetRadius; scripts can't read it), merge / simplify the biggest builds (EdgeMarkers, Backdrops), keep the post effects off on low graphics.

![[GYM ARC/Screenshots/2026-11-06_gem_mine_lit.jpg]]

#### 4. Later 6 Nov: "simplify the heaviest decoration" (tried, measured, put back)
- The heaviest pure decoration: **Town.EdgeMarkers**, 912 single parts (fence posts + ropes, buoys + ropes, striped barriers; no collisions, no scripts, no tags). Backdrops (1,388) is already handled: BackdropClient shows it only near the Pro Gym.
- Merged EdgeMarkers by area (80 studs) + material: **912 -> 55 objects**, looking identical (before / after screenshots matched). Also the safe parts of the street decor (no collision, lights, prompts, tags or script names; same parent only): Beach 722 -> 681, Plaza 230 -> 222, PocketPark 41 -> 27; Street, SkatePark, Greenery, SportsCourt had nothing safe enough (their decor is many small separate models: one tree, one bench, one lamp).
- **Measured (A/B, the original 912 parts swapped back in): no difference** in render CPU (21-23 ms both ways, noise). Roblox already draws many identical simple parts cheaply; and the merged pieces were worse in two ways: 54k triangles, and too big for the phone LOD (WorldLodClient hides small decor far away on phones, part by part).
- So it was **put back**: EdgeMarkers, Beach and Plaza restored from the backups (exactly as before). PocketPark keeps 4 merged pieces (its two round trees: 18 parts -> 4; no backup survived the first try and Studio can't split them from a script; they look the same and stay under the LOD size).
- **Conclusion:** the part count of the decoration isn't what costs the frames. The real lever is how much of the map is streamed in at once (Workspace StreamingTargetRadius, set in Studio's Properties) and quality on phones.

#### 5. Later 6 Nov: owner "StreamingTargetRadius is 160 already" - what loads, and the Studio floor
- Why 160 doesn't shrink the world: the big buildings are **Atomic** (ProGym 2,650, PowerliftingGym 2,716, BeachGym 2,209, GoldenEra 1,708, PumpShop 1,173, VipGym 835, MembersGym, Sauna, ClothingStore, HallOfFame, 38 Town.Buildings; set 2 Nov against the holes) and StreamOutBehavior is **LowMemory** (set 28 Oct against the reload spikes). An Atomic gym loads whole once any of it is in range and stays. The town is compact: right after spawning, **22,366 parts** are loaded (24,000 after visiting every gym). Both settings were right for those bugs; keep them.
- Measured in Studio (render CPU per frame, the plaza):
  - everything loaded: ~22-25 ms;
  - every far gym hidden (Pro, Powerlifting, Beach, Golden Era, Gem Mine, Starter, backdrops: 13,700 parts): 19 ms (-4 ms);
  - **the whole map hidden (only you + terrain): 16.5 ms** = the floor in this Studio;
  - the 2 LIMITLESS trainers (Atlas + Solaris), the aura + alter look, the Gem Mine's 13 lights or its particles: no measurable change.
- So in Studio most of the frame is Studio / engine overhead; the map adds ~6-8 ms. The owner's 43-52 ms session (long-running Studio, 3.2 GB memory, the console spamming "being generated") couldn't be reproduced (22 ms in the same spot). The true number is the live game in the Roblox player (and a phone).
- (One test above ran on the owner's real save by mistake: Studio started without the temporary-data switch. Only teleports and hiding things on the client; no rep was counted, nothing given or changed.)

## 2026-11-12 GYM ARC - Bug fix, can't beat Ruby (Story spots)

### GYM ARC - Bug: can't beat Ruby (fixed, v1879)

Owner, 12 Nov 23:33: "theres bug rn, i cant beat ruby".

**Cause:** in `Config/Story`, `Story.Spots`, a comment was inserted mid-line after Flint's position:
`Flint = Vector3.new(...), -- (south side ...) Ruby = Vector3.new(...), Onyx = Vector3.new(...),`
Everything after `--` is a comment, so `Spots.Ruby` and `Spots.Onyx` were nil. StoryService's `near()` checks the player against the spot, so the server never showed Ruby's (or Onyx's) card or started the arm wrestle. Chapters 8 and 9 were unreachable.

**Fix:** the comment went onto its own line; Ruby and Onyx are back. Checked: the spots equal the NPCs' positions in the Gem Mine (192.8,-26,128 and 132.8,-26.4,140). Scanned every script for another mid-line comment hiding an assignment: none. Saved as v1879, not published.

**Lesson (2nd time this week, same as the CoachDialog AnchorPoint bug):** never append a `--` comment to a line that has more code after it. Put comments on their own line.

## 2026-11-12 GYM ARC - Critic review fixes (all 10 + muscle kept after a spurt)

### GYM ARC: the critic review's fixes (12 Nov)

Owner: "ok fix all of it and yes keep some muscle after a spurt". The review is [[2026-11-12 GYM ARC - Critic review (new player, phone layout)]].
Saved as **Studio version 1875, NOT published**. Retested as a new player at phone size (844x390), with no errors.

#### The fixes
1. **The body shows while training.**
   - Coach Dex's box (tutorial and unlock guides) sits at the TOP centre now; GO TO sits alone at the bottom.
   - The rep card ("FLAT BENCH 4/8 REPS") moved to the top centre (it was above the stamina bar, on the lifter).
   - The band hides while Dex or the rep card shows, which also ends the duplicated line.
   - Toasts wait under them (`Notify.Reserve`).
   - `CoachDialog.Width` 430, so it clears the right column.
   - Files: TutorialClient, GuideClient, CoachDialog.
2. **Muscle kept after a spurt.**
   - `Muscles.SpurtKeep` = 0.65. At a Growth Spurt, `PlayerData.GrowthSpurt` saves `data.lookFloor = { spurt, g }`: each muscle's look x 0.65, capped at the full aesthetic look.
   - The body is DRAWN at least that big until the next spurt. MuscleClient (your own body) and BodyService (MuscleG and the widths for others) pass `Muscles.LookFloor(data)`.
   - Visual only: EXP, strength, posing scores, arm wrestling and the boards are unchanged.
   - Checked: after Growth Spurt 1, MuscleG = 0.65 on the muscles that were full (it was all 0 before).
3. **Dex's first line:** "Welcome! Lift to fill your GROWTH SPURT bar, then GROW TALLER." (It said "every rep makes you TALLER".)
4. **Staggered unlocks** (`Config/Guides.Locks` and their guides). `need` keys are OR'd, so the later spurt is the fallback.

| Menu | Opens at |
|---|---|
| Poses | Growth Spurt 1 |
| Trainers | Benny beaten, or Growth Spurt 2 |
| Inventory | 150 reps, or Growth Spurt 2 |
| Genetics | Growth Spurt 2 (the Physique tab too) |
| Crew | Growth Spurt 3 |

   Checked: after Growth Spurt 1, only POSES opened.
5. **The pack waits.**
   - The New Player Pack's first popup comes after **Growth Spurt 2** (it was Growth Spurt 1, about minute 4). It's still inside the pack's 30-minute window, and the last-8-minutes popup stays as the fallback.
   - The "SAVE 85%" tag is gone. The honest "WORTH 199 R$" (owner, 1 Nov) and the real 30-minute window stay. (My review called those fake urgency; they aren't.)
6. **Mixed signals.**
   - The Growth Spurt card no longer says "NEXT: BEAT BENNY"; with a bully in the way it shows "Needs ..." or "tap for your physique". The NEXT GOAL chip points at the bully.
   - The step lines read "Tap GO TO, or follow the gold arrows to ..."
   - Only one TAP TO GROW: the machine strip hides while the big GROW card is up.
   - No band under the "TAP IT" pointer on a machine.
7. **The intro and the hill.**
   - A dark fade above the cutscene's bottom bar, so captions never sit on the scene.
   - The 13 `Town.Buildings.Distant` towers on the hill are lowered or raised so their lowest corner sits on the ground. Nothing hovers in the flyover now.
8. **Text size.**
   - The weight card's small lines go 11 → 12. The card never shrinks under 0.9; on a short phone it moves beside the REP / PUMP column instead.
   - "Tap to continue" goes 11 → 12.
9. **Tutorial rhythm:** StopBench, StopSquat and StopCrunch have `autoLeave`. The set ends by itself after a 1.2 s "Great set!" beat, so there's no TAP STOP chore. Checked on all three.
10. **Dark gym:** `GymMoodClient` gives the Starter Gym exposure +0.35 and brightness +0.03 inside it.

#### Notes
- **The Studio phone test is misleading.** It scales the UI into an 844x390 box, but the 3D view stays the full window, so the UI looks like it sits on the body more than it does on a real phone. Judge final layout on a real phone.
- **Not done:** a different machine camera (lower, side-on). The UI fixes cleared the body; the camera is a bigger change to try on a phone first.

#### Owner
1. File > Save is done (v1875).
2. Play once on a real phone: first 4 minutes and Growth Spurt 1.
3. Publish together with the ELEMENTS build.

## 2026-11-12 GYM ARC - ELEMENTS update built (alters 21-25, talents, emotes)

### GYM ARC: ELEMENTS update built (12 Nov, for Sat 14 Nov)

Owner: "ok lets work on this weeks update". The plan is [[2026-11-11 GYM ARC - Next update decision (fix hotfix, then ELEMENTS 14 Nov)]].
Studio is saved as **version 1868, NOT published**. Art was made in the new PC's Chrome (owner: "use chrome from my new pc").

#### 1. Alters 21-25 (Frost, Storm, Lava, Toxic, Plasma)
- **Art:** 5 ChatGPT textures, made in one chat for a consistent style ("Create Frost Texture").
- **Processing (`seamless.py`):**
  - min-cut quilting, one axis at a time, with a wrap-aware cut;
  - a 2x2 check of every tile: no seams;
  - limb set tiled x2, torso set x4 (the 6 Nov rule);
  - colour, normal and roughness maps; no metalness.
- **Files:** `Downloads\gymarc_elements\` (30 maps).
- **Uploads:** to Myanmar Builders Club (group 33151111); all 30 Approved.
- **Config/ArtIds.Skins:** `frost` / `storm` / `lava` / `toxic` / `plasma`, each with L and T sets.
- **Config/Alters:**
  - `textures = art(...)`, `mean`, `tone = "Raw"`;
  - `RawPlain` head colours (the map average x0.9).
- **ReplicatedStorage.SkinStages:** `Alter_<id>` + `Alter_<id>_T` built by hand. The AlterSkinsArt builder in Edit used a cached Alters module and skipped them.
- **Config/AlterLooks:** one look per element, kept below the Robux skins (max 2 pieces, light 1.5 / range 10).

| Alter | Shape | Light | Idle | Rep | Flex | Footstep |
|---|---|---|---|---|---|---|
| Frost | ice spikes on the shoulders | ice-blue light | frost mist | ice sparkles | frost burst | IceCrack |
| Storm | crackling chest core, storm cuffs | — | sparks | sparks | lightning veins | Sparkle |
| Lava | molten core | — | embers | ember burst | lava cracks | glowing steps |
| Toxic | toxic core | — | green fumes | slime drips | toxic veins | squelch |
| Plasma (tier finale) | pink crown, violet arm crystals | prism light | pink sparkles | prism beams | chrome ripple | — |

- **Gate:** `Alters.LastAvailable` needs the LiveEvents unlock `ElementAlters`. Before launch, "MORE ALTERS SOON" stays at 20; after launch it moves to 25.
- **Tested in Play:** Lava and Plasma on my test body. The skin maps load and the pieces, light and particles show. No errors.

#### 2. Gem posing division = Flint's reward
- `PosingCompService`: a Gem-tier player (alters 16-20) who hasn't beaten Flint poses in the **Metal** division. Beating Flint opens Gem.

#### 3. Three element Run Card talents
- **STORM SURGE** (Rare): every 20th rep is a LIGHTNING rep worth 5 reps, with a bolt effect.
- **FROST FOCUS** (Rare): 60 s of reps on one machine = CHILLED, +20% EXP until you leave it or stop for 10 s.
- **ERUPTION** (Legendary, needs Storm Surge): each lightning rep starts 15 s of 2x faster reps.
  - Uses the Adrenaline path: half-EXP split, safety net.
  - Cooldown 1 min.
- **Code:**
  - Config/RunCards: Talents, FULL rules, `RunCards.TalentOpen`. A talent with `unlock` is offered only once its icon id exists AND the update is live.
  - TalentService: OnRep, AfterRep, ExtraFor, SpeedPart.
  - TalentClient: popups, the bolt effect, and the chips CHILLED / ERUPTION / STORM n/20.
  - RunCardTip: status lines.
- **Icons:** ChatGPT, with the existing talent set attached as the reference. `Assets\icons_runcard_talents\rare_storm_surge / rare_frost_focus / legendary_eruption.png`. Ids:

| Talent | Asset id |
|---|---|
| Storm Surge | 111700733358350 |
| Frost Focus | 99015428265606 |
| Eruption | 134089211134520 |

- **Tested (server, with these cards held):**
  - rep 20 gave +4 reps' EXP;
  - Eruption gave 15 s at speed 2;
  - Frost: no bonus before 60 s, +20% after 62 s, nothing on another machine.

#### 4. Emote icons (the 8 poses)
- The ChatGPT prompt from the 10 Nov part 3 note, cut into 8 icons.
- Files: `Assets\icons_emotes\emote_<id>.png`.
- `Config/ShowOff.EmoteIcons`. EmoteClient shows the illustrated icon (56 px) and keeps the old icon only as a fallback. Checked in the Emotes window.

#### 5. Launch
- **Config/LiveEvents Elements:** `enabled = true`.
  - Opens Sat 14 Nov 15:00 (same convention as the Gem launch); countdown from 24 h before.
  - Cutscene "Elements"; reward: title Element Rush + x1.5 for 30 min; NEW popup for returning players.
- **Title tag:** `[🔥ELEMENTS] GYM ARC`. Set it on Saturday when the update goes live.
- **Discord post (draft):**
  > 🔥 **ELEMENTS UPDATE is LIVE!** 5 new Body Alters: **Frost, Storm, Lava, Toxic, Plasma** (up to 7'8"), each with its own look. 3 new Run Card talents (Storm Surge, Frost Focus, Eruption), a Gem posing division for everyone who beat Flint, and new pose icons. Be online at the opening for the **ELEMENT RUSH** title + 30 min of x1.5 EXP & coins!

#### Owner: before Saturday
1. File > Save is done (v1868). Play once on a phone: the Emotes window, a Run Card pick, the countdown.
2. Publish when you're happy. This build also carries the 12 Nov fixes (UI loops, shorter tutorial).
3. Saturday: change the title tag and post on Discord.

#### Not done / later
- An element VFX sheet: not needed, because the looks reuse the 6 Nov VFX art (tinted).
- Shape pieces for alters 6-15 stay on 21 Nov.

## 2026-11-12 GYM ARC - UI re-entrancy loops fixed at the root

> status: in Studio, NOT published. Tested on a TEST save (FreshPlayer, never saves). 0 re-entrancy / task.defer errors.

### GYM ARC: UI re-entrancy loops fixed at the root (12 Nov)

Prompt: "REMAINING UI LOOPS (FPS 36). Maintenance fix only." Follows [[2026-11-10 GYM ARC - Like-ratio fixes built (part 1 + part 2)]].
Every change has a "(12 Nov" comment in the script.

#### Error report (V1844, last day)
| Count | Error |
|---|---|
| 5,902 | AbsoluteSizeChanged re-entrancy at `Kit` 1433 (`queue`, the text-fit fallback) |
| 1,403 | TextBoundsChanged re-entrancy at `MachineHud` 299 (`fitNeeds`) |
| 857 | SizeChanged re-entrancy at `MachineHud` 447 (`placeUnderTopbar`) |
| 789 | AbsoluteSizeChanged re-entrancy at `Kit` 307 (`Kit.Fit`) |
| 184 | "Maximum re-entrancy depth (80) exceeded calling task.defer" |

#### Root cause
The handlers didn't call themselves, but the chain still re-entered. Some handlers wrote Size / AutomaticSize / Position inside the size event of the same object or an ancestor:
- **RightColumn:** the column's AbsoluteSize handler wrote the drawer's Size and AutomaticSize (its parent).
- **MachineHud:** the loop ran fitNeeds (TextBounds) → panel.Size → placeUnderTopbar (SizeChanged) → panel scale → labels refit → TextBounds again.
- **BodyMap:** the panel wrote holder.Size (its parent).
- **Kit labels:** every label kept an AbsoluteSize listener, so every cascade reached thousands of them (that's why `queue` topped the report).
- **task.defer chains:** Kit.OnTopbar and the screen-change handlers chained defers.

#### Fix: measure in the event, write later
- **New `Shared.UI.Layout`:**
  - `Layout.Dirty(fn)`: handlers only mark their layout dirty. Every dirty layout runs once per frame in one `RunService.PreRender` step, which starts at depth 0, so nothing can re-enter.
  - `Layout.Set(obj, prop, value)`: writes only when the value really changed (1 px / 0.001 tolerance).
  - `Layout.OnViewport(fn)`: the ONE camera ViewportSize listener (and Studio's TestPhoneSize), debounced 0.2 s.
- **Kit 1433 (fallback `queue`):** the AbsoluteSize listener is removed. The check runs when the Text changes, when the screen size changes, or when TextFits turns false. A TextFits change only marks the label dirty; the listener is dropped once the label is scaled. A label not laid out yet is checked again a few times.
- **Kit 307 (`Kit.Fit`):** the same rule. No AbsoluteSize listener; it refits on Text and screen-size changes, in the layout step.
- **Kit.OnTopbar:** uses Layout.Dirty, no chained task.defer. The modal's fitHeight follows the screen, not root.AbsoluteSize.
- **MachineHud:**
  - fitNeeds just marks dirty (the 10 Nov busy guard is gone);
  - fitNow writes with Layout.Set;
  - placeUnderTopbar comes from the top bar inset + the viewport only, and no longer listens to the panel's own SizeChanged;
  - screen changes go through Layout.OnViewport.
- **The others:**
  - **RightColumn:** column size → Layout.Dirty; Layout writes use the 1 px tolerance; pickCard uses the layout step instead of task.defer.
  - **SideMenu:** the root AbsoluteSize listener is gone; screen size and scale go through the layout step.
  - **MenuClient, BodyMapClient, DailyClient, RunCardsClient, ResultCard:** every size / text-bounds reaction now writes in the layout step.
- **Checked, no change needed:** HudBottom and TopBar have no size listeners. Theme (button Size → gradient colour), ReadyGlow and OverheadTitle write other objects, not their own size.

#### Test (TEST save, Studio, phone emulation via TestPhoneSize)
Run: 3 min training on the Flat Bench (6 taps/s), a window opening every 12 s, switching every 30 s between iPhone SE (667x375) and a big tablet (1366x1024). Then off the machine, every window opened and closed (Shop, Quests, Stats, Trainers, Inventory, Settings, Road, Star Track, Boosts, Plate Forge, Needs, Codes, Profile, Muscles). The before run is the same test with the old code put back for the measurement.

| | Before (old code) | After |
|---|---|---|
| Re-entrancy / task.defer errors | 0 | **0** (2 runs) |
| Script errors | 0 | 0 |
| FPS phone size (avg / 1% low) | 56.9 / 31.1 | 56.1 / 25.8 (final run 55.8 / 22.2) |
| FPS tablet size (avg / 1% low) | 56.8 / 23.4 | 56.6 / 21.9 (final run 56.9 / 23.0) |

Script time (ScriptProfiler, self time, ms per second):

| Script | Before | After |
|---|---|---|
| Shared.UI.Kit | 1.45 | **0.60** (+ Layout 0.33) |
| Kit fallback fit + queue | 0.85 | gone from the top list |
| Shared.UI.MachineHud | 0.53 | 0.51 |
| Shared.UI.SideMenu | 0.76 | 0.69 |
| All Shared.UI modules | 8.81 | 8.50 |
| All HUD (Shared.UI + PlayerScripts) | 44.0 | 43.2 |

**Read this honestly:**
- Studio on the PC did NOT reproduce the live flood: the old code also gave 0 errors in the same test. The live errors need real phones (slower frames, bigger Text Size setting) and long sessions.
- So the proof is structural: no handler writes inside its own size event any more. The real check is the error report 2-3 days after publishing.
- Studio FPS is capped near 60 on the PC. The 1% lows move ±5 run to run (noise), so they don't measure the phone FPS. The ~36 FPS has to be re-read on a real phone.
- The biggest HUD costs left are not loops: MachineClient 4.6, GuidePath 2.8 (renderDots), StarterPackClient 2.1, MachineSignsClient 3.0, WorldLodClient 3.1 ms/s. These are the next FPS targets.

#### Found, not fixed (not part of this fix)
- Progression Road cards: "REACH GROWTH SPURT 2/3/4" runs past the card edge. Those pills' labels are AutomaticSize X, which the fallback never touched (the same before this fix).

#### Backups
- `ServerStorage._Backups_12Nov_UIFix_After` (the fixed sources, StringValues). The temporary test script `_UITest12Nov` is deleted.

#### Owner: next
1. File > Save.
2. Test on a phone (train a few minutes, open the windows, check the HUD).
3. Publish.
4. Watch the error report for 2-3 days: these five errors should be ~0.

## 2026-11-23 GYM ARC - Come back tomorrow card + auto chapter 1 (v1894)

### GYM ARC: come back tomorrow + auto chapter 1 (23 Nov, v1894, NOT published)

#### Why (stats checked 23 Nov)
- **Tutorial fix (v1890) worked:** first Growth Spurt reach 62% → **69%**; 75% → ready loss 17-21% → 12%; out-of-memory exits -68%.
- **Roblox cut exposure:** home recommendation new players 2,406 (14 Nov) → 855 (16 Nov) → 306 (19 Nov) → 189 (22 Nov); thumbnail impressions -81% in a week (113k vs 595k).
- **7-day averages:**
  - D1 retention 6.19% (-14%);
  - playtime 11.7 min (-17%);
  - DAU 3,372 (-39%);
  - revenue 2,058 Robux/day (-40%);
  - like ratio 68% (225 up / 105 down);
  - play-through rate 3.70% (84th percentile).
- No ad players since 8 Nov.
- **Owner:** "do 1 and 2" (1 = a reason to come back tomorrow, 2 = the path from Growth Spurt 1 to 2); "go on autopilot".

#### What changed
1. **ComeBackClient (new):** a small bottom card "COME BACK TOMORROW!" with tomorrow's login-calendar reward (e.g. "DAY 2 reward: BEAST FORMULA + 1,150 coins") and the streak.
   - Shown 10 s after the first Growth Spurt, and once a day ~10 min into a session.
   - A NOTIFY ME button opens Roblox's notification opt-in (only when CanPromptOptInAsync allows; 13+). Otherwise the button reads "Got it!".
   - Studio test: Workspace TestComeBack.
2. **Chapter 1 moves you itself:** `autoGo` on BeatBenny (to Benny), GoBeach, BeachChest, BeachCore, BeachLegs, BeachBack and FillSpurt2.
   - TutorialClient auto-go now works once per step+target, also from another machine (a 2 s beat to see the set end).
   - Lines changed from "Tap STOP, then..." to "Next: LEGS...".
3. **Growth Spurt 2 grows by itself** 5 s after ready while the tutorial runs, like Growth Spurt 1 (ProgressClient).
- **Test** (new player at phone size, REP taps + arm-wrestle taps only):
  - Growth Spurt 1 at 44 s;
  - Benny → Beach Gym → Coral → chest/core/legs/back;
  - **Growth Spurt 2 at ~2:55**;
  - 0 errors.

#### Notifications: what's left (owner, optional)
- Sending needs a notification string (Creator Hub → Engagement → Notifications) + an Open Cloud API key.
- Messages must be personal (not ads); 13+ only.
- The opt-in prompt is in.

#### Check after publishing (7 days)
- D1 retention (6.2% now), Growth Spurt 2 reach (~half of GS1 before), playtime (11.7 min).
- Home recommendation plays/day (189 on 22 Nov).

## 2026-11-23 GYM ARC - Full bug sweep (v1897)

### GYM ARC - Full bug sweep (v1897, 23 Nov 2026)

Owner asked: "test everything, find any bugs" (autopilot). Saved as v1897, **not published** (owner publishes).

#### What was tested
- All 682 scripts compile; 0 "comment in the middle of a code line" suspects (the Ruby bug type).
- Every Studio test hook fired: 0 errors on client or server (only known warnings: missing Config keys, ShakeMachine, PosePrompt, Studio DataStore).
- Machine sweep: 47 machine types had no rep result, all in story-locked gyms or blocked by test pop-ups in the test save (test artifacts, not game bugs).
- Full new-player run on a phone (844x390, touch, group member): Chapter 1 + Benny + Beach + Growth Spurt 2 in **2.3 min**, 0 errors, all funnel steps fire.

#### Bugs found and fixed
1. **Two "come back tomorrow" promises on day 1.** Dex already promises the come-back gift (500 coins + 1 trainer roll); the new Come Back card repeated it right after GS1.
   - Fix (ComeBackClient): skip the post-GS1 card on the first day, merge the gift into the card text when it shows later, and wait for the tutorial chapter to end.
2. **The group gift reveal popped up in the middle of the tutorial.**
   - Fix (TrainerClient): the reveal waits (max 10 min) until the tutorial and the chapter are done.
   - Tested: it shows right after the chapter ends.

#### Known, not fixed (planned)
- The starter pack shows "Worth R$199 / ONLY R$29": goes in the fair-money update.
- The "Day one / Now" mirror captions overlap the Dex dialog (minor).

## 2026-11-23 GYM ARC - Locked tiles hidden, calm Starter card, stamina tip (v1905)

### GYM ARC - Locked tiles hidden, calm Starter card, stamina tip (v1905, 23 Nov 2026)

Owner: "ok change", about the 3 items left open in [[2026-11-23 GYM ARC - Unlikeable things sweep + lighter training screen (v1903)]].
Saved as **v1905, NOT published**. New-player phone test: 0 errors.

1. **Locked menu tiles are hidden** (`SideMenu.HideLocked = true`).
   - They used to show dimmed with a padlock.
   - A tile now appears, with its pop, when it unlocks.
   - After Growth Spurt 1 the left menu shows 4 tiles (Shop, Stats, Muscles, Poses) instead of 9.
   - This replaces prompt 39's "never hidden" (owner's newer call).
2. **Calm Starter / Premium side card** (fair-money pass):
   - The sub line is "New player deal" instead of "Worth R$ 199".
   - The button reads "R$ 29" instead of "Only R$ 29".
   - No ticking countdown pill (`STICKY_COUNTDOWN = false` in StarterPackClient brings it back).
   - The WORTH line stays inside the offer window, where the contents are listed (owner, 1 Nov).
3. **Out-of-stamina tip:**
   - On a machine, it's now a short line in the top band that goes by itself, instead of the Dex box with "Tap to continue" covering the lifter.
   - The gold path + TREADMILL marker still show.
   - Off a machine, Dex says it and the box closes by itself after 5 s.

#### Still open
- Your own trainer fades to see-through when it stands between the camera and you (TrainerCameraFade). It can look like a yellow ghost next to you; it's by design.

## 2026-11-26 GYM ARC - Bug hunt loop (3 fixed, 0 errors)

> build: v1914 (Studio, unsaved fixes)

### GYM ARC: bug hunt loop, 26 Nov (01:00 MMT)

Owner: "try to find any bugs rn. if u find any, fix them, rerun test ... loop it until there is 0 bugs".
Method: 4 Play runs in Studio as a fresh player (FreshPlayer, temporary data), error/warning logs collected on server AND client, the tutorial run through to Benny and the beach, every menu window opened, 17 zones visited by teleport, admin jumps (`ServerStorage.Admin`: spurts 6, alter 5, plates diamond, genetics S, Atlas LIMITLESS, 50M EXP) to reach late-game states. Screenshots checked by eye.

#### Bugs found and fixed (all in Studio, NOT saved or published)
| # | Bug | Cause | Fix | Re-test |
|---|---|---|---|---|
| 1 | Your trainer (Coach Lou) stood between the camera and you on the Flat Bench and never faded | `TrainerCameraFade` only tested the line camera→HEAD; lying on a bench, that line passed 0.3 studs beside him while he covered the body | also test camera→root and the point between head and root; any hit = fade | trainer fades (run 3, 4) |
| 2 | During the Benny arm-wrestle your "Rong" + "Crew Member" tags floated in mid-air beside the table | `StoryClient` hides your real body (it waits where you stood) with LocalTransparencyModifier, which doesn't hide BillboardGuis | the hide loop also switches off the body's BillboardGuis, `endMatch` switches them back on (same pattern as MenuClient's hideCharacter) | no floating tags, tags back after the match (run 3) |
| 3 | A stage-5 (LIMITLESS) trainer, 7.5 studs wide, stood INSIDE you at the machine | `TrainerFollowClient.machineSpot` picked hype spots 3.4 studs from the lifter whatever the trainer's size | spots must be ≥ trainer half-width + 1.2 studs away; the fallback ring and the normal follow spot grow with his width | trainer 6.5 studs away, beside you (run 4) |

#### Checked, not bugs
- "REP x0": the number is the reps in this set (MachineClient line 2423), 0 at the start of a set.
- Title tag hidden on a machine: by design (OwnTagClient / OverheadTitleClient).
- 17 ConfigService "value not found" warnings: Studio has no published experience config; the code uses defaults.
- Tool artefact: Studio's execute_luau resets the camera type it saw, so a stuck Scriptable camera seen in run 1 came from the test tool, not the game.

#### Left as harmless warnings (no player effect)
- `[StaminaService] No ShakeMachine in Workspace`: there's no shake machine in the map any more (the coach booth's Shaker is a prop); shakes come from quests, the hotbar and the store.
- `[TownService] Missing PosePrompt in Workspace.Town`: the old posing stage was replaced by THE RUNWAY; POSES opens from the menu.
- Empty `Workspace.TrianglePluginDebris` model (0 parts) left by a plugin.

#### Final run
0 errors on server and client through: intro → tutorial → Growth Spurt → Benny match → beach → Coral scene → beach machines, every menu window, all zones, late-game admin states.

#### Design issues seen (not bugs; go in the tutorial redesign)
- The tutorial plays itself: auto pump (owner, 3 Nov), GO TRAIN presses itself, Benny is won by auto-push. A kid mostly watches.
- Coral / Benny stand behind the player's own body when their scene starts.
- Coach Dex's dialog covers the player's head and title.

## 2026-11-26 GYM ARC - UI declutter pass 1 (pro games study)

> build: Studio save v1938 (saved, NOT published)

### GYM ARC: UI declutter pass 1 (from the pro games study)

Owner: "compete with the professional games ... our game is too messy with bad UIs replicating things".
Study: [[Pro games - play study]] (Grow a Garden, Pet Simulator 99, Gym League, Arm Wrestle Simulator, Steal a Brainrot; 100 screenshots), [[Pro games - web research]] (25 sourced rules), [[GYM ARC - UI gap report and fix list]].

#### Inventory (code)
78 ScreenGuis, 29 Kit windows, 4 top-bar pills, 10 menu tiles, 7 right-column items, ~230 popup calls.

#### Before → after (established player, PC)
| Before | After |
|---|---|
| ![[GYM ARC now/03-hud.jpg]] | ![[GYM ARC now/05-hud-after-pass1.jpg]] |

| Fix | Rule | Where |
|---|---|---|
| The Quests window no longer opens by itself on join: everyone gets the one-tap "DAY N STREAK: +coins · CLAIM" card; it slides away after 12 s if ignored (the DAILY pill keeps its red dot) | never auto-open windows | DailyClient |
| The streak card showed raw `<font>` tags → RichText on (also the calendar footer) | - | DailyClient, AdventClient |
| Right column 4 cards → 2: the NEXT YOU card hides in alter mode (the goal card above already names the next goal); the Christmas goal is a normal one-at-a-time card (priority 30) | one goal on screen | ProgressClient, AdventClient |
| CODES button under the left menu removed (Settings already has the Codes row) | one entry per thing | CodesClient |

Checked in Play (PC): no window on join, the card reads right, 0 new errors. Not checked: phone size, a fresh player.

#### Pass 2 done (v1939, saved, NOT published)
| Item | Result | Where |
|---|---|---|
| Claim → countdown | the streak window's claimed button reads "NEXT IN 5h 12m" (ticks every 20 s while open), not "Come back tomorrow" | DailyClient |
| Signs in the world | already there: the nearest machine's sign says "Locked" + what it needs | MachineSignsClient (no change) |
| Left footer | INVITE, FREE and PLUS take turns in ONE slot (10 s each); a row on its break is unparented, its script still drives it | SideMenu (RotatingFooters, RotateSeconds) |
| Hide pop-ups | already there: Settings has Hints, EXP popups, Announcements | no change |
| Odds | already there: Trainer Agency and Run Cards ODDS | no change |
| Streak card | checked: slides away after 12 s unclaimed | DailyClient |
![[GYM ARC now/06-pass2-invite-slot.jpg]] ![[GYM ARC now/07-pass2-plus-slot-toast-gone.jpg]]
Not checked: phone size (the Studio viewport is PC; needs the Device Emulator by hand), a fresh player. One REWARDS hub (Daily + Advent + Codes + Free as tabs) not done: Advent stays its own pill as the season event (pro rule: the season pass is the one extra button).

#### Pass 2 plan (was)
1. Claim → "Next reward in 23:59" countdown on every claim button (Gym League detail).
2. Signs on locked machines/gyms: "Needs 5'2"" in the world instead of HUD text (Arm Wrestle, PS99).
3. One REWARDS hub: Daily streak + quests + Advent + Codes + Like reward as tabs of one window, one top-bar pill with one red dot.
4. Left footer: Invite and Plus one at a time (max one wide button).
5. A "Hide notifications" setting for non-key toasts (PS99).
6. Odds button on every random roll (trainer rolls, Run Cards) if any are missing.
7. Phone-size pass with the UI audit script.

## 2026-11-27 GYM ARC - Christmas Strongman look fixes

> build: Studio, NOT saved (last save v1936), NOT published

### GYM ARC: Christmas Strongman look fixes (owner: "Yes, fix them")

Before: [[2026-11-27 GYM ARC - Christmas Strongman (event redo)]]. Owner's screenshots: `GYM ARC/Assets/xmas_preview/1-4`. After (same angles, Studio Play): `GYM ARC/Assets/xmas_preview/after/1-4`.

#### Fixed
| # | Problem | Fix | Where |
|---|---|---|---|
| 1 | Green hills and leafy trees behind the yard | While the event is on, the server turns the grass / leafy grass / ground / mud terrain behind the gym (x -384..384, z -96..-736) into Snow, once per server. 16 Oak, Cypress and RoundTree models behind the gym get `XmasHide` (moved out while the event is on). Not touched in the saved place: a server without the event keeps the grass. | AdventService `snowTerrain()` in `apply(on)`; Town.Greenery attributes |
| 2 | Frost Titan statue looked cheap | 2.1x size. Body parts unanchored on an anchored root so the muscle body holds together (at the bigger scale the anchored parts drifted apart). Crystal clusters on both shoulders, back spikes, forearm shards, an ice crown, glowing cyan eyes instead of the default face, a cyan glow + soft outline, frost sparkles off the pedestal, teal tank top (no shirtless: moderation rule). **Skin: a glacier-ice texture made in Gemini** (`Assets/xmas_art/frost_titan_ice_gemini.png`, rbxassetid://131151209530876) on SkinStages Alter_FrostTitan + _T, so the alter players buy wears the same ice. Pedestal 1.35x with a slate step and a glowing edge; a lit sign "FROST TITAN / LEGENDARY ALTER • 750 CANDY CANES" facing the gym. Shop card picture retaken from the new statue (rbxassetid://126822879960134). | Xmas.Yard.TitanPedestal, ReplicatedStorage.SkinStages, Config/Advent.Shop |
| 3 | Gym makeover thin | Ceiling bulbs 1.6x bigger (288). 12 big baubles hanging from the beams. A red "CHRISTMAS STRONGMAN – LIFT THE MEGA GIFT IN THE WINTER YARD" banner hanging mid-gym (z -33.5, in front of the pendant so its cord hides behind it, under the duct). Two plate Christmas trees (red/white/green plates on a pole, bulbs, gold star) inside the entrance at (±15, -14). 7 present piles along the side walls (free spots checked). | Xmas.Makeover.Extra |
| 4 | Street entrance only arch + sign | Snow on the parapet edge with lumps and icicles, scalloped warm bulbs along the roofline, wreaths both sides of the door, snow on both planters and drifts in front, light snowfall over the door and street. | Xmas.Makeover.Extra.Street |
| 5 | Shop stall + lift rig blocky | Marquee bulbs around both signs, candy-striped posts with gold caps (rig posts now white), warm bulbs along the rig's top beams + gold trim, bulbs under the stall's scallop edge, gold counter trim, warm light on the stall header. | Yard.LiftRig.Finish, Yard.CaneShop.Finish |

#### Checks
- Studio Play: 0 errors. Paths gym → shop / rig still work (from the earlier pass; nothing new on the floor of the yard path).
- Part count: Xmas folder 2,858 parts (was 2,248). New parts have no collision, no query, no shadows. Phone FPS still not measured.
- FastEvents cleared, FreshPlayer = true, no TestTutorialStep. Not saved: needs the owner's OK.

#### Round 2: Gemini + ChatGPT art-director review (owner: "u can ask gemini and chatgpt for help")
Both got the 4 after-screenshots and the same brief (tough art director, 3 fixes per shot, phone-safe, gym stays bright). Chats: Gemini "Roblox Gym Christmas Event Feedback", ChatGPT "Art direction feedback".

| Their point (both unless marked) | What I did |
|---|---|
| Too many random-coloured bulbs and floating baubles | Ceiling bulbs now mostly warm white (#FFF1D6), 1 in 8 red, 1 in 8 green. Baubles cut from 16 to 9, only near the walls, red + gold. |
| Banner looks like a flat ad, things block it | Gold side trims and rod end caps; the baubles in front removed. |
| Harsh yellow neon fights everything | Lift pad edge to soft gold, the MEGA GIFT LIFT and CANDY CANE SHOP sign trims to gold metal (the marquee bulbs give the glow). |
| Tree star is a flat blocky shape | A real five-point star (wedge triangles) with a round core; a red tree skirt with a white fur rim. |
| Hide exposed buildings with pines (ChatGPT) | 7 bigger pines on the far ridge. The towers still peeking at the top left are not map parts (probably the skybox), so they stay. |
| Teal chest clashes; sign sub-text tiny (Gemini) | Tried the white tank: it renders beige like skin, so the deep blue tank (ChatGPT's dark navy against the ice). Sign: "FROST TITAN" + bigger "LEGENDARY • 750 CANES". |
| Black poles in front of the arch; loud yellow sign border | The two canopy posts now wear candy-cane sleeves; MERRY CHRISTMAS! has a gold frame and 30 warm marquee bulbs. |
| White balls by the planters look like placeholders (Gemini) | Drifts and planter snow flattened into low caps. |

Skipped: stone plaza path, re-shaping every pine, decluttering the neighbour shops (not Christmas work), "LEGENDARY ALTAR" (Gemini misread: "alter" is our word).
After round 2: `Assets/xmas_preview/after2/1-4`. 0 errors. Xmas folder 2,905 parts.

#### Round 3: skins, proportions, shop cards
- **Gingerbread skin:** own Gemini art (`Assets/xmas_art/gingerbread_skin_gemini.png`, colour-corrected; rbxassetid://89682963502782) on SkinStages Alter_Gingerbread + _T. No longer the Clay art.
- **Owner: "what is this proportions??"** The scaled statue was a squat blob (huge head, stub legs). Cause: the server stores each NPC part's shaped size in attributes (PropY / PropBaseY / WidX / WidZ on the parts and rig attachments) and MuscleClient puts those exact sizes back. `ScaleTo(2.1)` grew the parts but not the attributes, so the client shrank the body back to 1x under 2.1x muscles. Fix: all 60 Prop/Wid attributes on FrostTitanStatue x2.1 (attribute `ShapeScaled = 2.1` marks it), statue raised 2.5 so the feet stand on the pedestal top (4.12 vs 4.09). Now a normal V-taper body.
- **Rule for later:** never `ScaleTo` a muscle NPC/statue without scaling its Prop*/Wid* attributes by the same factor.
- **Shop cards retaken** from the fixed bodies: Frost Titan rbxassetid://139051325997447, Gingerbread rbxassetid://131435503018121 (Config/Advent.Shop). Files: `Assets/xmas_art/frost_titan_card.png`, `gingerbread_card.png`.
- Play: 0 errors.

#### Known limits
- From right inside the door, the z -12 pendant cord crosses the banner's small line; from the gym floor it's clear.
- The terrain stays snow if the kill switch turns the event off mid-server (a new server has grass).
- Gingerbread card photo has navy shoes (the NPC muscle shell takes the leg colour); the worn skin on players is unaffected.

## 2026-11-28 GYM ARC - Christmas VFX pass (review loop to 9)

### GYM ARC: Christmas VFX pass, reviewed to 9+/10

28 Nov 2026. The owner said: "almost everything uses VFX and the entire game is almost driven by it", "keep looping like asking gemini and chatgpt until they say its perfect, above 9/10 rating", and "do everything, stop asking me". It follows [[2026-11-27 GYM ARC - Christmas panel to 9 of 10 (review loop)]].

#### Scores (strict, against Pet Sim 99, Bee Swarm and TDS)

| Round | ChatGPT | Gemini |
|---|---|---|
| 1 | 8.7 | 7.4 |
| 2 | 8.9 | 8.6 |
| 3 | **9.2** ("Pass. No further VFX changes required") | **9.1** |

Sheets: [[Screenshots/xmas_panel/vfx_round1.jpg]], [[Screenshots/xmas_panel/vfx_round2.jpg]], [[Screenshots/xmas_panel/vfx_round3.jpg]].

#### What's in the game

The new module is `ReplicatedStorage.Shared.VFX.XmasFX`. It runs on the client only and cleans up after itself. With Reduced Motion on, it shows the glow only.

| Moment | How often | Effects | Length | Sound |
|---|---|---|---|---|
| Tap a ready present | each day | small burst on the tile | 0.3 s | Click |
| Present reveal | each day | Anticipation: dark scrim, shake with rising ticks, a 0.1 s squash. Impact: white flash and Burst(tier), where Common/Rare get 1 ring, Epic 2, and Legendary 3 plus a gold wash and 5 big glints. Then the reward pops, the rarity shows in a pill, the name slams in, canes fly into the counter after the name lands (the scrim lifts so the counter bump shows), and "TAP TO CONTINUE" appears. | 2.6 s (4 s on big days) | Whoosh, ticks, drum roll on big days, HofBoom, LevelUp, Thump, Fanfare |
| Ready presents | always while the calendar is open | two staggered twinkles per tile, plus the wobble | loop | none |
| Shop buy | rare | the card bursts and pops, then the unlock showcase: scrim 0.18, stacked glow, the item at 250 px with a wobble, "<RARITY> UNLOCKED!" and the name, a tap hint | 2.2 s, or tap to skip | LevelUp, plus Fanfare (Legendary) or a title sting (Epic) |
| Canes earned elsewhere | often | canes fly into the counter and it bumps | 0.6 s | a tick |

- The reveal and showcase draw above the HUD, tutorial hints and toasts: DisplayOrder 84 and 85.
- Both screens scale with the screen height. Checked on the Galaxy A06 in Device Simulator.
- The sparkle sprite is rbxassetid://122841645096125. Source: [[Assets/xmas_art/sparkle_white.png]], made by `Scripts/make_sparkle.py`.

#### Kept on purpose
- **No sunburst rays or star shockwave**, though ChatGPT asked for them (owner rule). The legendary glints do that job instead.
- **The trophy icon stays** for the 4 calendar unlocks: the CHRISTMAS SPIRIT title, the SNOW LIFTER and FROSTBITE TITAN alters, and the GOLD SANTA HAT. Those alters have no in-game look yet: their ids exist only in Config/Advent. Both reviewers accepted that once told why.
- **The toast size stays.** The showcase now carries the moment.

#### Saved
- Saved to Team Create on 28 Nov (version 2048), after RestoreTemplates(), with FreshPlayer = true and TestTutorialStep and AdventTestDay cleared. **Not published.**
- TestChristmas = true was already set on Workspace and was left as it was.

#### Follow-ups
- **The calendar unlocks grant nothing visible yet:** AlterSnowLifter, AlterFrostbiteTitan, HatSanta and TitleChristmas. Make them real in game, then give each its own cut-out art in the reveal.
- **The thin white speed streaks** from the tutorial's auto-walk (GuidePath, GoToFade DisplayOrder 90) can draw over a reveal if both happen at once.
- **Studio's Device Simulator was left on the Galaxy A06.** Switch it back to PC in Studio's device menu.
- **Not checked:** sound balance by ear, real-phone frame rate.

Lessons are in the `roblox-vfx-reveal` skill, section 4c, synced to Brain/Skills.

## 2026-11-28 GYM ARC - Christmas remodel batch 1 (tree, cane shop, giant canes)

### Christmas remodel batch 1: tree, cane shop, giant canes

Owner: the Christmas and Gem Cave objects "look like trash"; remodel every one with the roblox-3d-model-from-sheet skill (ChatGPT turnaround + exploded sheets, traced in Blender, low-tri mesh). Autopilot. Order: Christmas props first (ships 5 Dec), Gem Cave next, the shared gym machines last. Full inventory: side-session notes `remodel-inventory.md`.

| model | Open Cloud asset | tris | parts before -> after | gate |
|---|---|---|---|---|
| LandmarkTree | 73495178738460 | 8,130 | 171 -> 31 (20 = presents, next batch) | IoU 0.911 |
| Cane shop booth | 70952306560105 | 3,496 | ~117 -> 9 | front 0.967, side 0.918 |
| GiantCane x2 (LiftRig) | 135667754162134 | 1,880 each | 36 -> 6 | IoU 0.902 |

- Kept every name and pivot scripts use: LandmarkTree pivot (LaunchCutscenes), shop PromptSpot + Header, LiftRig.GiantCane names. The LiftRig Present/Box/Cable names (MegaLift scripts) are untouched.
- Backups of every old model: `ServerStorage.RemodelBackup`. Mesh sources: `ServerStorage.RemodelMeshes`.
- Studio screenshots (Edit) look clean: tree reads as the sheet, shop matches the sheet, canes spiral with gold bands and hooks toward the rig.
- Notes per model: `GYM ARC/Art/XmasTree`, `Art/CaneShop`, `Art/GiantCane`.

#### Batch 2: presents (saved, version 2052)
| Present (all 28) | 110979000029899 | 444 each | ~190 -> 84 | front 0.939, side 0.906 |
|---|---|---|---|---|

One scaled mesh per present (Box, Lid, Ribbon MeshParts, old colours kept). MegaLift's Present.Box / Present.Lid and the FreeGift prompt still work by name. Note: `Art/Present`. Christmas folder total: 2,547 parts now.

#### Not checked yet
- A Play run for console errors and phone FPS: the Christmas build session was editing scripts, so I did not start Play. To do after the next batch.

#### Next
Present box mesh (~15 copies; keep Present/Box/Lid names for MegaLift and FreeGift), TitanPedestal, LiftRig frame, wreaths, garland, peppermints, light strings, arch, fence, lamps; then the Gem Cave.

## 2026-11-28 GYM ARC - Christmas remodel batch 3 (yard, low-poly, bigger yard)

### Christmas remodel batch 3: yard props, wall decor, LOW-POLY rule, bigger Winter Yard

Saved to Roblox as **v2059** (pre-save steps done; not published). Place 80031260599632.

#### Owner notes this batch (all done)
1. **"do low poly style models ... non low poly style is making the model look ugly"** (example: faceted paper-craft candy cane). New rule written into the roblox-3d-model-from-sheet skill (vault copy, plugin copy needs re-upload) + memory. Reference look: 6-8 sided tubes, long flat quads, one ring per colour band, rings only where a shape bends, flat shading.
2. **"still wrong ... the reference saves more triangles"**: giant cane rebuilt again as v2: 8 sides, ONE ring per stripe on the straight shaft, 30° tilted bands, extra rings only round the hook. **1,880 -> 312 tris**. `GiantCane/build_cane_lowpoly.py` -> Model **73612155677866**.
3. **"the gold ring is missing"**: the cane's gold band is back (visible on both lift canes).
4. **"the christmas event is so small and tight"**: Winter Yard expanded ~3x: x -44..112, z -96..-208 (was x -38..38, z -92..-150).
   - Terrain cut flat at y 0 (Snow; top cell half-filled so the surface sits at 0, not 2), sloped terraces up to the hills north/east/west. Backup: `ServerStorage.RemodelBackup.Terrain_XmasYard_preExpand` (TerrainRegion).
   - Invisible walls moved: `Xmas.Opening.Boundary` north z -210.5, east x 114.5, new `BoundaryW` x -45.5 (z -163..-210). SnowFloor resized.
   - New layout round a plaza at (18,-118): tree + free gift centre (34,-152), Mega Gift Lift (-14,-172), Frost Titan pedestal (80,-162), cane shop (-24,-126), all facing the plaza (yaw-only turn from their original pivots). 20 pines on the edges (6 new clones). Town Cypress/RoundTree moved out onto the east slope.
   - Backups: `RemodelBackup.Yard_preExpand`, `LandmarkTree_preExpand`, `FreeGift_preExpand`, `Opening_preExpand`.
5. **"no popular game does this text"** (FREE GIFT! billboard): removed (`RemodelBackup.FreeGiftLabel_old`); the gift now has a soft gold sparkle + warm glow; the ProximityPrompt is unchanged.

#### Swapped in (all low-tri Blender meshes, roblox-3d-model-from-sheet)
| object | old | new | asset |
|---|---|---|---|
| Titan pedestal | 11 parts | 5 MeshParts (872 tris), old Base/Top/Step kept invisible as colliders, FX moved to TP_Frost | 121613224912725 |
| Lift rig frame | ~136 parts | 7 MeshParts (2,724 tris); Pad, Posts kept invisible (collision, MegaLift uses Pad), SignBoard invisible with its SurfaceGui in front of the mesh sign | 79991385849553 |
| Giant canes (2) | rope-style 1,880 tris | low-poly v2 312 tris | 73612155677866 |
| Wreaths (7) | 175 parts | low-poly faceted torus, 268 tris each | 72906414238969 |
| Garland swags (68) | 740 parts | faceted sagging tube, 410 tris each | 106693871043857 |
| Peppermint stacks (3 x 5) | 120 parts | 8-wedge swirl disc, 200 tris, solid | 133013461585821 |
| Yard fence | 155 parts, 76x58 | 79 sections round the new yard, 250 tris each | 136174487561012 |
| Street lamps | 4 (8 parts) | 12 low-poly lamps along the path/plaza, PointLight on the glass | 138440086597146 |
| Ceiling light strings | 587 parts (299 wires + 288 bulbs) | 90 spans (4 C9 bulbs, 220 tris) laid along the 8 old wire chains | 76886121186183 |

Low-poly passes this batch: wreath 1,008 -> 268, peppermint 616 -> 200, fence 504 -> 250, light string 852 -> 220 tris.

#### Checks
- Play: no new errors (only the usual ConfigService "not found" lines). Client FPS in Studio 14.9 with the decor vs 14.3 with the whole Xmas folder removed = the decor costs nothing measurable (Studio caps this machine at ~15).
- Xmas folder in Play: 1,587 MeshParts + 481 Parts.

#### Next
- CaneShop mesh still has the older non-low-poly look; rebuild low-poly. Same for Xmas tree / presents if the owner wants them faceted.
- Entrance arch, Extra (PlateTree x2, Street, Banner), Pines, then Gem Cave (#16-25), machines last.
- Garland/wreath gate IoU not re-run after the low-poly rebuild (silhouette kept, style changed on purpose).

## 2026-11-28 GYM ARC - Gem Mine remodel + veteran HUD review rounds 4-11

### Gem Mine remodel + veteran HUD, review rounds 4-11 (loop to 9/10 with ChatGPT + Gemini)

Follows [[2026-11-28 GYM ARC - Full-game review round 2 (Mythic aura, GUI, audio)]] (round 3 is there). Last save: **v2116** (Studio save, not published).

#### Scores

| Round | ChatGPT mine (shot 1 / shot 2) | ChatGPT HUD | Gemini mine (shot 1 / shot 2) | Gemini HUD |
|---|---|---|---|---|
| R4 | 8.6 | 7.6 | 7.2 / 7.8 | 6.8 |
| R5 | 8.6 / 8.8 | 8.1 | 8.3 / 8.5 | 8.1 |
| R6 | 8.9 / 8.8 | 8.8 | 8.6 / 8.2 | 8.7 |
| R7 (button guide sent) | 9.0 / 8.8 | 9.0 | 8.7 / 8.4 | 8.8 |
| R8 | 8.9 / 9.1 | 9.2 | 9.0 / 8.9 | 9.1 |
| R9 (daytime) | 8.9 / 9.1 | **9.3** | **9.2 / 9.1** | **9.3** |
| R10 | 8.9 / (not re-rated) | - | - | - |
| R11 (frames 48,49,62) | **9.0** PASS, "freeze the Gem Mine" | - | - | - |

- Gemini: everything 9+ ("nothing blocks 9+").
- ChatGPT: HUD 9.3 ("freeze the design"); stage shot 9.1. Front shot still 8.9; its last two notes are the machine frames (done in R11, **not re-rated yet**: the Chrome review tabs closed) and the photographic ceiling texture (not done).

#### Owner correction (28 Nov)
"tell gemini and chatgpt about what the buttons do too, because rn they think some of it are not important which are important".
- From R7 on, every review prompt lists what each left button does: SHOP, STATS, MUSCLES, INVENTORY, GENETICS, POSES, CREW, TRAINERS, plus the rotating gold footer, ADMIN (dev only), boosts, hotbar and the right card.
- Both reviewers then dropped the "MORE drawer for GENETICS/POSES/CREW/TRAINERS" idea. ChatGPT: "All eight core navigation buttons are justified."
- The lesson is in the vault copy of `roblox-ui-pro`; the plugin needs a re-upload.

#### New meshes (Blender, low-tri faceted, `GYM ARC/Art/GemMine/`)
- **Onyx Throne:** `build_throne.py`, asset 89188597756437. Old parts invisible (`OrigTransparencyR4`); backup `RemodelBackup.OnyxThrone_pre`; stone 58,52,72.
- **Stalactites + wall rocks:** `build_gemkit2.py`, asset 132557326929308. All 40 CeilSlab RockDark parts replaced (`StalacR5`); 14 WallRocks (`GemMineGym.WallRocks`).
- **Plate Forge shell:** `build_forge.py`.
  - v1 127926806126834.
  - v2 130048300781547 (cap bug).
  - v3 131020300290681 (stepped top + sloped cap).
  - **v4 118015374834371** (mid-height ledge + 0.6-stud corner pilasters).
  - Placed in `PlateForge.ForgeShell`, anchored to `BackWall.CFrame * CFrame.new(0,-0.075,-6)`: the model pivot drifts and flipped the mesh.

#### Map changes (old values in attributes)
- Giant Flint Stage crystals: rotated 12°, ×0.9 (`ShrunkR6`); the tallest ×0.82 more, base kept on the floor (`OrigScaleR7`).
- Gold ring 188,153,77, Metal (`OrigColorR6`/`OrigMatR6`).
- Left minecart (122,130) moved 2.5 studs -Z along the track (`OrigPivotR7`).
- Floating ceiling slab at (125,-7.7,122) raised 8 studs into the rock (`OrigPivotR8`).
- Wall rocks lightened to 95,92,110, chips 66,64,80 (`OrigColorR8`).
- `GemMineGym.BenchFill`: 2 neutral PointLights (185,190,215, 0.4, range 12).
- `GemMineGym.OnyxFill` light (0.3, range 8).
- `GemMineGym.WallBaseCrystal`: a small crystal cluster at the masonry base (`AddedR8`).
- 509 near-black machine parts → 48,49,62 (`OrigColorR9`). Cracks, signs, lock plate and LaunchCover left as they were.
- Earlier: 2 CrystalM clones, forge warm light, purple neon pads ×0.85.

#### Bug fixes
- **GymLightsClient:** zone-based gyms are checked first. The Starter Gym's box reached about 1e6 studs down because of a parked snow patch, so the mine's lights were OFF.
- **Daytime cave:** by day the sun, the sky light and the town haze leaked underground and the mine went milky grey.
  - `DayNightClient`: inside `GemMineGym.Zone` the outdoor fill eases to the night value.
  - `GymMoodClient`: a new Gem Mine mood (box 68..214 × 94..168, top y -6) with haze 0.2, density 0.08, sky light 0.05/0.2, sun 0.2, exposure -0.12 and a faint violet tint.
  - Voxel lighting takes about 10 s to settle after the change, so wait before judging a capture.

#### HUD changes
- Pager under the right card: `CardPager` LayoutOrder 4 → 2. An empty but visible "Middle" slot was the 28 px gap.
- Run Cards: the upper-right count is removed; the line reads "N CARD PICKS READY".
- Left collapse tab flush to the grid (`SideMenu`, +3 → +0).
- Right collapse tab: `TAB_GAP` 6 → 1 and top-aligned to the card, not the card + pager.
- Earlier rounds: RightColumn width 164, streak toast 252×42, nav scale 0.72 gap 7, hotbar slot 39 gap 1, ProgressClient one card at a time.

#### Review shots
In the session folder `review_r7` / `review_r8` / `review_r9` (R7_gem_a/b, R8_gem_a/b + forge_back, R9_gem_a/b, R10/R11_gem_a).

#### Next
- Done: every score is now 9+ on both reviewers.
- Optional polish (ChatGPT: "could push toward 9.2"): soften the ceiling's photographic terrain texture by about 40%.
- Not checked: phone sizes, night time after the mood change (the mood is the same at any hour, so it should hold), the cutscenes.

## 2026-11-28 GYM ARC - Gym mirrors turned into Christmas windows

### Gym mirrors turned into windows onto the Winter Yard

Owner: the long milky-grey mirror walls "should be windows which shows outside which shows the christmas event". This covers only the STARTER gym and the PRO gym; every other gym's mirrors stay as they are.
Saved **v2079** (pre-save steps done, not published). Screenshots in Play: [[2026-11-28 GYM ARC - Winter Yard review rounds 5-7]] views plus the window shots in this session.

#### How it works (event-only, reversible)
The windows exist only while the Christmas event is on. AdventService already moves every part with the `XmasHide` attribute to ServerStorage during the event, and the `Xmas` folder itself only exists during it. Outside the event, both gyms look exactly as they did before.

- **Starter gym:** its `WallDecor.MirrorPanel` already had `XmasHide` (the yard door cuts through it).
  - The event's brick wall pieces `Xmas.Opening.BackWallL/R` are now split around two windows, x -21..-8.2 and 8.2..21, y 1..8.2, each with 3 panes.
  - The new parts are named `StarterWinL*` / `StarterWinR*`. The original walls are in `RemodelBackup`.
- **Pro gym:**
  - `ProGym.Shell.BackWall`, `ProGym.Props.MirrorPanel` and the 8 dark `Shell.Panel` acoustic panels in front of the mirror now have `XmasHide`.
  - The event-only replacement lives in `Xmas.Windows`: a split back wall, a window at x 52.2..108.2, y 1..9 with 7 panes, and `ProPanelTop` copies of the panels trimmed to above the window.
- **Glass:** SmoothPlastic, Transparency 0.86, colour 196,224,244.
  - The Glass material rendered almost black from inside, so it isn't used.
  - Thin dark frames and mullions on both faces, plus a snow ledge on each outside sill.
- **View from the Pro window:** the 9 `ScreenPine`s right outside it would have blocked the view. They are in `RemodelBackup.ScreenPines_preWindows`.
  - Instead, `Yard.GymWallDecor.ProWall` puts 13 garland swags and 3 wreaths on the Pro wall above the window, matching the starter wall.
- **Starter wreaths:** moved up 1.5 studs so they clear the window heads.

#### Checked in Play
- **Starter windows:** show the Candy Cane Shop, pines and tree either side of the WINTER YARD door.
- **Pro window:** shows the sleigh, Frost Titan, fence lights and pines.
- **From the yard:** the Pro wall reads as a garlanded window wall.
- **Console:** no errors (only the usual ConfigService "value not found" lines).
- **Gotcha:** the `Shell.Panel` parts have CanQuery off, so raycasts pass straight through them. Find blockers by position instead.

#### Not checked
- Phone sizes.
- How the Pro interior looks from the yard once it has streamed in: a player standing at the window would stream it, but the screenshot camera did not.

## 2026-11-28 GYM ARC - Winter Yard full review (ChatGPT + Gemini round 1)

### Winter Yard full review, round 1 (owner: "ask them about LITERALLY EVERYTHING ... every text, every detail")

Scores: **ChatGPT 4.8/10, Gemini 3.5/10.** Six live Studio shots (aerial, entry view, shop, lift, tree, Frost Titan).
Both: "empty AND cluttered at once"; models are OK, the SPACE around them is not designed.

Kept on purpose (owner rules, told to reviewers next round): no floating FREE GIFT / billboard text (owner: "no popular game does this text"); faceted low-poly; Frost Titan shape = real reward avatar.

#### Checklist (merged, highest impact first)
##### 1. Layout / navigation
- [ ] Lamps: remove interior scatter; 6-8 in symmetric pairs along the entry path + flanking stations, >= 8 studs off any attraction axis; never in front of shop/lift/sign. Lamp light 255,220,170, Brightness ~0.6-1, Range 9-16. Iron 25,43,39; bow smaller, red 190,35,48; fix green z-fight on bows.
- [ ] Paths: 12-14 stud main path entrance -> tree plaza; 8-10 stud branches to shop, lift, Titan. Stone slabs 189,207,220 / 140,148,160. Circular plaza 34-40 studs round the tree with a gold/dark-red border.
- [ ] Entrance arch "WINTER YARD" (18 wide x 14-16 tall, candy columns, pine garland, gold baubles, bows). Entrance wider (~20).
- [ ] Clear interaction spaces: shop 12x8, lift 14x12, Titan 14x10 free of decor.
- [ ] Fill the empty front-right quadrant: photo/rest corner (snowman 5-6, sleigh 7x4, 2 decorated pines, 5 presents, 2 benches) + gym-winter props.
##### 2. Prop density (medium 3-7 stud props)
- [ ] Snowmen (incl. "snowman spotter" with sweatband + mini dumbbell by the lift), benches, sleigh, North-Pole signpost (GIFT LIFT / CANDY CANE SHOP / FROST TITAN), candy-cane barbells on racks, frozen ice dumbbells near Titan, candy-cane pillars on the back fence, cocoa/protein-shake cart or log pile.
- [ ] 10-14+ low-poly snowbanks (0.5-2 tall, 3-10 wide) at fences, trees, platform edges; 15-20 ice crystals; 10-15 gift clusters (3-4 asymmetric groups by the tree).
- [ ] 6-8 perimeter clusters (pine + snowbank + gifts + rock).
##### 3. Terrain / background
- [ ] Paint all grass round the yard to snow (20-30 studs past the fence); remove the horizontal grass stripes on the hill behind Titan.
- [ ] Sink every floating pine; snow mound at each trunk.
- [ ] Replace round summer trees near the yard with snowy pines.
- [ ] Hide the city: taller ridge and/or 6-8 tall pines (22-30) on the back/right crest.
- [ ] Dark roof/wall at the front edge: snow berm + garland + pines/gifts.
##### 4. Models
- [ ] Tree: lime -> emerald (25,92,55 / 36,125,69 / 65,153,84); vary/rotate tiers; thin dark-green light cable 31,78,44; ornaments with caps; star 239,180,45 with dark facets; skirt 160,29,43 + cream fur; visible trunk / planter; free gift at the front, 2.5 studs, gold bow, sparkles (NO label).
- [ ] Lift: canopy metallic gold 188,137,41 (only bulbs glow); hazard trim thinner or candy/gold; gift bigger (7 studs) + floor ring "stand here"; canes angled outward; pulley/cable/brackets so it reads as a gym machine; small instruction board "LIFT THE GIFT!" beside it.
- [ ] Shop: wood 135,85,54 / counter 183,127,80 / red 170,41,55; awning 199,44,55 + 244,234,212 with snow strip; restock (cane bundles, gifts, hats, candy jar); crates, gift stack, garland, wreath; deck 14x10; one soft light.
- [ ] Titan: 2 dark pines behind; 2 big + 4 small crystal clusters outside the pedestal; 2 navy banners with gold trim + snowflake; (Gemini) flex pose, ice-spike pillars.
- [ ] Fence: taller/thicker posts with snow caps, bigger bulbs, bigger corner posts + wreaths.
##### 5. Signs (one system)
- [ ] GothamBlack titles / GothamBold info, no heavy black outline, SmoothPlastic boards (no glow), padding 8%.
- [ ] Lift sign: red 158,36,49 board, gold 216,170,69 border, cream 255,245,223 text; fix stray red mark on the "M"; sub-line "LIFT FOR CANDY CANES!".
- [ ] Shop sign: green 33,76,57 board, cream text, gold trim; sub-line "SPEND YOUR CANDY CANES".
- [ ] Titan plaque: "FROST TITAN" bigger 221,246,255; "LEGENDARY" gold; "750 CANDY CANES" + cane icon.
##### 6. Lighting / colour (global Lighting also lights the gym: test both)
- [ ] Snow cool 226-232,237-242,247-255, not yellow; fewer overlapping warm lights; OutdoorAmbient cooler; less exposure; softer bloom.
- [ ] Master palette: red 181,44,61 / green 36,125,69 / gold 223,182,79 / snow 226,237,247 / wood 135,85,54 / iron 25,43,39 / frost 96,205,235 / navy 16,29,53.
- [ ] Closer, layered falling snow.

#### Frost Titan statue (separate loop, same day)
Ice material -> SmoothPlastic flat was rated 6 / 4.5. After 5 rounds: glass body (0.35, 60,170,238) over an inner core (22,78,155), glass armour, cyan eyes, navy base, darker deck 45,90,150, gold sign frame, sparkles: **ChatGPT 8.5, Gemini 8.6**; remaining = surroundings (pines behind, outside crystals, banners).

## 2026-11-29 GYM ARC - Held items remodelled to match the owner's icons (ITEMS-1..4)

### Held items remodelled to match the owner's icons (review rounds ITEMS-1 to 4)

Follows [[2026-11-29 GYM ARC - Christmas Phase 3 winter look in the town gyms (WINTER-1..4)]]. Owner: "these look very bad like the titan serum character & every item models" and "i want the game to be perfect, and every details too". Last save: **v2152** (Studio, not published; pre-save steps done).

#### What changed
- **All 14 held models rebuilt** as low-poly Blender meshes copying the owner's own icon pictures (`Boosts.Art`, unchanged): Creatine, Protein Powder, Supplements, Pre-Workout, Mass Gainer, Elite Pre-Workout, Whey Isolate, BCAA, Starter Boost (tubs with the icon's lid, neck ring, label band, bottom ring and raised emblem), the blue Shaker (loop + spout), Coconut Water (straw + leaf, no umbrella), and the serums as ornate flasks:
  - Titan Serum: round gold flask, dark bands with gold trim, gauge with a red needle, T shield.
  - Monster Mix: purple/green jar, metal straps with gold rivets, cyan accent ring, three glowing vent posts, claw hex plate.
  - Beast Formula: red cone flask, silver spiked base and trims, horns, glowing red diamond eye.
- Script: `GYM ARC/Art/HeldItems/build_helditems.py` (v1 kept as `build_helditems_v1.py`); per-item glbs in `per_item/`. Templates: `ServerStorage.HeldItems.Models` (GainsSupp / StaminaSupp are clones of Whey / BCAA). Backup of the old Part models: `ServerStorage.HeldItemsModels_Before29Nov`.
- `ItemService.buildHeld`: label turned 65 deg outward (`HELD_YAW = -65`; +50 pointed it inward), plus per-template grip attributes `HeldYaw` / `HeldPush` (Beast Formula: -10 deg, 0.18 studs) so wide items don't clip the fist.
- Serum glass is SmoothPlastic at 0.62 transparency, never Glass (Glass hides see-through things behind it, 2 Nov hotfix rule); each liquid has a PointLight.
- Also done this stretch: TITAN SERUM shop card is a static cut-out picture (`TitanPreview`, old module in `ServerStorage.TitanPreview_Before29Nov`); the daily streak card pauses the toast lane (`Notify.Hold`).

#### Review loop (ChatGPT; Gemini hit its daily limit, resets 5:28 AM)
| Round | Icon match | Model quality | In hand |
|---|---|---|---|
| ITEMS-1 (first remodel, not matching the icons) | - | 8.0 | 7.6 |
| ITEMS-2 (copied the icons) | 9.1 | 8.5 | 8.7 |
| ITEMS-3 (serum trims, rivets, needle, brighter labels, grip +15 deg) | 9.3 | **9.0** | 8.6 |
| ITEMS-4 (Beast grip fix) | **9.3** | **9.0** | **9.3 PASS** |

Gemini scored ITEMS-1 at 7.1 / 6.3; its ITEMS-2+ score is still owed (limit). Collages: `GYM ARC/Assets/review_items/review_items_R2.png`, `R3`, `R4_hand_beast.jpg`.

**Lessons** (in the skill `roblox-3d-model-from-sheet` section 5a):
- If the picture is the owner's art, the model copies the picture, never the other way round.
- A concave n-gon emblem made Open Cloud fail with "Unknown Error"; use convex pieces and one glb per item.
- A Blender front view from +Y shows +X on the viewer's left; mirror the details to match the picture.

#### Later (owner: "okay change it")
- Starter Boost (the 2x EXP Boost item: double gains for 30 min, from the Starter packs) now carries a raised gold "2X" on a dark plate under its bolt, like its icon (convex pieces, `badge2x` in the build script). Checked in Studio; not checked in hand (Play starts on fresh data with no items).

#### Still open
- Gemini's score for the held items (after 5:28 AM).
- Phase 7, phone HUD sizes, the mine at night, retaking the Frost/Gingerbread card pictures.

## 2026-11-29 GYM ARC Boss gear remodel, hair, idle and head fixes

### 2026-11-29 GYM ARC: boss gear remodel, hair, idle and head fixes

Saved as place v2218 (not published).

What the owner said:
- "i think its the belt, they need remodeling and u see how the belt looks bad compared to their body"
- "and also flint's accessories"
- "its the wristbands too"
- "i think those characters need some idle animation because they look very stiff"
- "i think ur forgetting something.. its still doing 9+ and not 10/10"

#### Gear remodel (made with the roblox-3d-model-from-sheet skill)
Each piece is a faceted low-tri Blender mesh, built by script from a Gemini sheet. Scripts and sheets are in `GYM ARC/Art/BossGear/` (`build_belt.py`, `build_wrap.py`, `build_hat.py`, `render_views.py`).

**Belt** (`ReplicatedStorage.GearMeshes.Belt`)

| Part | Mesh id |
|---|---|
| Leather | 119064500139030 |
| Buckle | 125676799634825 |
| Prong | 125826426003449 |
| Keeper | 106592406979252 |
| Rivet | 119472344813375 |
| Stitch | 128976815672859 |
| Tail | 122641838659342 |

**Wrist wraps** (`GearMeshes.Wraps`)

| Part | Mesh id |
|---|---|
| Band | 118422660485814 |
| Stripe | 89186228844619 |
| Tab | 75900230532612 |
| Patch | 90943370499607 |
| ThumbLoop | 85983138931239 |

**Flint's hard hat** (`FlintHeadgear`). It replaces the old Part-built hat.

| Part | Mesh id |
|---|---|
| HatShell | 129703865680848 |
| HatBlack | 89295719598393 |
| HatLens | 126038299213443 |
| HatSticker | 79250127559339 |

The hat sits at `head * (0, 0.595, 0.135)`, tipped back 18°. Roblox classic faces put the eyes high on the head, so a level brim hides them.

`Shared.Gear` changes:
- The thin waistband hugs the hips at 1.02 × 1.06, like the shorts' own waistband. The chest depth had made it a floating hoop.
- A belt that matches its boss's top colour is drawn at 0.6 × V. Hank's red and Ruby's pink belts had disappeared into their tops.

#### Fixes found on the way

| Problem | Fix |
|---|---|
| Story copies of the bosses lost their hair (`AddAccessory` finds no matching attachment on these heads) | `StoryClient.syncAccessories` welds the hair by hand at the template's offset |
| Some bosses kept the default MessyHair: their hair avatar loads late | `GymGoerService.bossHair` now waits up to 3 minutes |
| Flint sometimes stood 2.6 studs into the floor (the story stash copied him mid-settle) | `StoryService.stash` waits until every AnimationConstraint's two attachments meet (within 0.05) |
| Dante's bald head read small | `GIANT.headBoost = 1.10` on top of `GrowthSpurts.HeadScaleFor` |

#### Boss idle (`StarterPlayerScripts.BossIdleClient`)
- **Layers:**
  - a breath with an overshoot and a settle (2.9 s);
  - lats flare, with arm swing of 12.5° and 10.5° (the two sides differ);
  - a weight shift (5.5 s): the hips travel 0.17 studs, and the legs lean under them by `atan(travel / leg)` so the feet stay planted. Measured foot drift is ≤ 0.06 studs (it was 0.20);
  - the head looks around (8 s) and follows the body 0.15 s late, with a 4.5° tilt.
- **Winding fix:** with no animation track playing, nothing resets Transform. The script now keeps each joint's base pose and compares it fuzzily, because AnimationConstraint returns float noise.

#### Review (ChatGPT / Gemini)

| Image | Rounds | Final |
|---|---|---|
| Gear (`Review/2026-11-29 gear/gear_r1-5.jpg`) | r1 9.3/7.5 → r5 | **10 / 10** |
| Heads (`Review/2026-11-29 bosses/heads_r10-11.jpg`) | r10 10 / 9.5 (Dante +3–4%) → r11 Dante +10% | **10 / 10** |
| Idle (`idle_r10-12.jpg`) | r10 9.7 / 9 → r11 feet planted, hips 0.17: 10 / 9.5 → r12 head tilt 4.5° | **10 / 10** |

## 2026-11-29 GYM ARC Loading pictures sharp (tiles) + Frost Titan sign + sign revamp

### GYM ARC: loading pictures sharp (tiles), Frost Titan sign, and the whole sign revamp (29 Nov 2026)

Saved to Roblox as **version 2239** (Team Create). **Not published.**

#### Loading screen pictures: sharp
- Every picture is a 3x3 rotation-only stitch (FOV 31.7 tiles into a 3200x1800 FOV-70 frame), graded warm, and cut into two 960x1080 tiles. They sit side by side in one holder; the crossfade, preload and order are unchanged, and the old one-id config still works.
- Scripts are in the scratch `lp/` folder: `stitch.py`, `grade.py`, `tiles.py`. The vault has the full 1920 images: `Assets/xmas_art/loading_titan_1920.png` and `loading_giftlift_1920.png`.
- Final ids (LoadingScreen LOOK.Art and Config/UI.LoadingArt):
  - Frost Titan: 110960756891376 / 110260012590110
  - Mega Gift Lift: 114124068004824 / 70407272538679 (FocusY 0.15 kept)
- The Frost Titan picture has the leg mist 15% lighter (ChatGPT).
- MenuClient does **not** use these pictures. The menu is a 3D flyover.

#### Logo
- The logo is Christmas red (hue shift).
- The glow behind the logo is removed from both the loading screen and the menu (owner: "there is a red glow which makes it look worse").

#### Frost Titan sign
- FROST TITAN / LEGENDARY SKIN (it is a skin, not an alter) / a 750 pill with the candy-cane icon on the left / "BUY AT THE CANDY CANE SHOP" in warm white, 25% bigger. See `Art/TitanSign/`.

#### Sign revamp (owner: "all the signs are trash rn")
- ChatGPT and Gemini designed one sign system. `ServerStorage._Builders.SignKit` (copy in `Art/Signs/SignKit.luau`) restyled **148 signs in place**: themed panel and rim, Montserrat Heavy Italic titles with a gradient and ink stroke, Bold subtitles, and the same label names, so no script broke.
- Themes: xmas, standard, street (upright, plain), gem, members, vip, golden, hall, lock, strongman, pro.
- Realistic signs stay realistic: shop fronts, posters, plates, treadmill screens and leaderboard rows.
- Fixes after the reviews:
  - Mega Gift Lift: themed title and ribbon "LIFT FOR REWARDS".
  - Plate Forge tags: coin icon on the left, gold number, no "COINS". The icon hides when OWNED, and Standard shows OWNED in green. `PlateForgeClient` was edited to match.
  - Locks use one voice: "LOCKED / REACH ALTER 15", "LOCKED / REACH ALTER 8" and "REACH GROWTH SPURT 2". `AreaSignsClient` now writes "REACH GROWTH SPURT N" in caps.
  - Powerlifting is one colour.
  - 1V1 COURT / FIRST TO 5 WINS / GROWTH SPURT 4+.
  - Members Gym subtitle is bigger.
  - Leaderboard headers have a thicker stroke.
  - The Powerlifting yard lock has a big centred gold padlock.
  - Candy Cane Shop subtitle: "SPEND CANDY CANES HERE".
- Before and after sheets: `Art/Signs/signs_before_29nov.jpg` and `signs_after_29nov.jpg`.

#### Reviews
- ChatGPT, round 7: **loading screen 10/10, sign system 10/10** ("Freeze the design").
- Gemini, round 5: loading screen 9.5, signs 8.5. Every fix it asked for went in except two:
  - A dark backdrop behind the menu logo. The owner asked for no glow, so it was skipped.
  - Un-stacking the vertical MEMBERS blade sign. Kept stacked, like a real blade sign.
- Gemini then hit its daily limit ("Resets Nov 30"), so it has **not yet re-scored** the fixed version.

#### Checks
- Play on PC and phone (844x390):
  - Every slide shows and the hand-off to the menu works.
  - The menu has no logo glow.
  - The console has no errors.
  - Plate tags show the coin icon and OWNED at runtime.
- Pre-save done:
  - RestoreTemplates
  - FreshPlayer = true
  - the test attributes cleared
  - the ZZ_ objects removed (ZZ_SignSheet, ZZ_SignBackup)

#### Open
- Gemini re-score after 30 Nov.
- The NPCs in Studio Edit mode don't show their in-game build. This is not fixed here; the Candy Cane shopkeeper only appears tiny at the left edge of the gift picture.
- ChatGPT's earlier note, not done: snow drips on the Titan sign mesh about 25% shorter.

## 2026-11-29 GYM ARC Plates v5 and alter ladder pass

> status: saved to Roblox (v2161, v2163), not published

### GYM ARC - Plates v5 + alter ladder pass (29 Nov)

Owner asks: "plates too, theyre ugly rn", "the ones harder to get / the higher the worth, the better the thing will be, and same for looks too", "i dont see u doing changes to the alter skins too". See [[rarer-looks-better]].

#### Plates v5 (all plates in the game)
- Generator: `Assets/plates/metal_v5/make_plates_v5.py` (maps per look; `python make_plates_v5.py diamond` regenerates one look). Ids: `metal_v5/ids.json`.
- Meshes: `PlateDisc` (inner) and `PlateDiscOuter` (20 sides, 320 tris, steel rim + hub) in `ReplicatedStorage.GymAssets`; 14 SurfaceAppearances in `GymAssets.PlateLooks`.
- Ladder: standard painted (5 lb chrome) < Bronze brushed < Silver polished < Gold guilloche + glints < Platinum + cyan inlay + glints < Ruby crystal + motes + light < Diamond ice crystal + motes + light (`PlateLook.Fx`).
- Diamond re-coloured 29 Nov: it read as milky white in game. Now deep blue facets (#4FBDF2) on a dark knurled rim (#2E3A52); new colour id 108422848183455.
- **Static prop plates:** all 397 `PlateNN` models (workspace, GymAssets.Plates, ServerStorage.PlateTemplates). Each got a `Disc` (the v5 outer mesh with the std look), its Body hidden, the old Remodel meshes removed, and face prints swapped to the v5 prints (`faces/face5_Plate<lb>.png`: 5=80641146170481, 10=138990310366118, 25=89911321717187, 35=125271405868807, 45=114325357692095, 55=116624166416479, 100=109152790723406). The models are tagged `V5`. Backup: `ServerStorage.StaticPlates_v4_Backup` (+ `Plates_v4_Backup`).
- Checked in Play: bars near/far LOD, tier 13 (bronze) and tier 90 (diamond, 6 PlateFx emitters + lights), plate trees. No console errors.

#### Alter ladder pass
- Alters 26-30 (Titan, Galaxy, Royal, Eclipse, Celestial) have no skin or VFX yet, but they are locked (`Alters.LastAvailable = 25`). They are future content, not a bug. **They must get the best looks in the game before they unlock.**
- **Obsidian (#10, tier 2) looked like Lava (#23, tier 5)**: both had glowing orange cracks and embers. Obsidian is now dark violet volcanic glass (cracks recoloured to seams; `alters/stone/alter_obsidian_glass_color_1024.png`; L 76398188076233, T 131295973090109 in `Config.ArtIds`). Its VFX are now a violet breathe light + glass chips on reps; the embers and lava cracks are gone.
- **Chest power cores** (Ruby, Storm, Lava, Toxic, Inferno, Zombie, Patina) were hard Neon dots that looked like stickers on the tank top. In `AlterLookClient` they are now an invisible anchor plus a soft `CoreGlow` billboard: a filled 4-point sparkle in the alter colour with a white centre, about 0.38x the chest width, pulsing with the heartbeat. No rotated layer: that one read as a sunburst.
- **Sunburst removed:** the `sunray_halo` flex (Gold, Black Marble, Olympian) was a spiky ray fan, which breaks the owner's no-sunburst rule. It is now a soft golden halo arc with no rays (`vfx/alters/vfx_alter_soft_halo_512_*.png`, add 87451451702913 / alpha 78243057793512; `ArtIds.AlterVfx.sunray_halo`). Prism beam (one rainbow shaft) and transform burst (shockwave ring) were checked and kept.
- Test path (Play): `PlayerAction:FireServer("EquipAlter", n)` from the Client; `PlayerData` can't be reached from MCP (separate module cache). **Put the test account back on alter 25 afterwards.**
- Not done yet: a full 1-25 side-by-side review (only 1, 10, 23, 25 were checked).

#### Loading screen (owner: "especially loading screen")
- **Bug:** `ReplicatedFirst.LoadingScreen` preloaded its picture with `PreloadAsync({ "rbxassetid://…" })`. A bare string returns Failure at once without fetching, so players saw a black screen with a red glow blob and no logo until the images happened to arrive. It now preloads ImageLabel instances (art, logo, glow), and the slides do the same. Verified in Play: logo and art show from the start.
- First picture is now the snowy Christmas yard: a real in-game shot with the HUD hidden (`xmas_art/loading_xmas_yard_v1.png`, 102073350641629), then the town and the Hall of Fame (`Config.UI.LoadingArt`, `LOOK.Art`).
- Until the picture arrives, the screen is a winter-night gradient (#0B1022 → #151B36 → #2A1020), not flat black. The logo's red glow fades in only once the logo has loaded; before that it was a lone red blob.
- The Christmas yard upload was still processing at 04:55, so the town / Hall of Fame slides show until it's ready. **Check that it shows** before the ads.
- Saved v2165 and v2166. Lesson added to the roblox-ui-pro skill.

#### Held items: layered VFX ladder (all 16 models in `ServerStorage.HeldItems.Models`)
Before this they had no particles at all (only 3 lights). Backup: `ServerStorage.HeldItemsModels_BeforeVFX29Nov`. Tiers come from Config.Boosts (worth):

| Tier | Items | Layers |
|---|---|---|
| 1 basic | Coconut Water, Pre-Workout, Creatine, Protein Powder, Supplements, Shake | `Glint`: the filled 4-point sparkle pops on the surface, 0.5/s |
| 2 special | BCAA, Mass Gainer, Whey, Elite Pre-Workout, 2x Boost, Gains, Stamina | + `Motes` in the item colour, + a soft PointLight (light pool on the floor); Elite Pre-Workout adds violet sparks |
| 3 Robux serums | Monster Mix (green wisps), Beast Formula (embers), Titan Serum (gold dust) | + themed layer + a breathing `Aura` glow, faster glints, brighter light |

Checked in Play at close range (screenshot: Titan gold sparkles, Beast embers, Monster wisps, Elite violet glow). No texture maps yet (models are flat-colour low-poly); that is the next item step.

#### Still to do (plan)
Alter 1-25 full review; loading screen + HUD redo (roblox-ui-pro); textures + layered VFX for all 14 held items; ChatGPT + Gemini review to 10/10; competitor/top-game study (play-roblox).

## 2026-11-29 GYM ARC Width and depth by build (aesthetic vs mass monster)

### 2026-11-29 GYM ARC: width and depth by build (aesthetic vs mass monster)

Saved as place v2198 (not published).

Owner: "remember width and depth changes when u get bigger too, so aesthetic build dont have the same width and depth as mass monster".

#### The bug
`BodyService.WidthFactors` blends each region (shoulders, hips, arms, legs, depth) from `Body.Widths` Skinny to Maxed with muscle progress, then on to MassMonster with monster progress. `GymGoerService.giantData` built the giants' levels against their own spurt goal (`GrowthSpurts.GetGoal(spurts)`). `WidthFactors`, however, read `Muscles.LookGoal(data)`, the alter goal at max spurts, which is far higher. This is the same mismatch the MuscleG attribute had earlier. The result:
- the "mass monster" giants never reached MassMonster widths, and their depth sat almost at the aesthetic value (90 in tall: depth 1.39 vs 1.35);
- the aesthetic bosses didn't quite reach Maxed either.

#### Fix
- `BodyService.goalOf(data)`: when `data.lookGoal` is a number (giant NPC data only, like `heightInches`), return it. The player path is unchanged.
- `GymGoerService.giantData` sets `lookGoal = goal`.
- `Config/Body.Widths.MassMonster.shoulders` was briefly raised to 1.15 from the review, then **set back to 1.05** (owner, 29 Nov: keep the settings from the start). Hip and lower-torso widths are also back to the owner's 19 Oct values.

#### Result (same height 1.80x: Magnus aesthetic vs Sal mass monster)
| | Magnus (aesthetic) | Sal (mass monster) |
|---|---|---|
| torso width | 4.53 | 5.36 |
| torso depth | 1.73 | 2.36 |
| arms factor | 1.62 | 2.13 |

- The aesthetic bosses now sit on full Maxed widths, about 10% wider than before.
- Players were already fine: past the aesthetic look, width and depth grow with monster progress. At 3 spurts, depth goes from 1.11 to 1.22. With alters, the alter look scale applies.

#### Review (ChatGPT / Gemini)
| Image | Round | Scores |
|---|---|---|
| Width/depth front + side (`Review/2026-11-29 widths/widths_r1-2.jpg`) | r1 | 9.5 / 8.5 |
| | r2 | **10 / 10** |
| Boss lineup re-check after the wider frame (`Review/2026-11-29 bosses/bosses_r8.jpg`) | — | **10 / 10** |

Gemini's request to pinch Magnus's waist 10–15% was declined: it goes against the owner's no-pinched-waist rule (memory: aesthetic-muscle-build), and Gemini accepted the explanation.

## 2026-11-30 GYM ARC Overhaul - world signs v3 and one lighting

### GYM ARC overhaul: world signs v3 and one lighting (30 Nov 2026)

Follows `GYM ARC/Overhaul/00 Overhaul bible - why it looks bad and the one direction.md`. My part of the split: world texts and signs, lighting, rooms, the fun loop. Saved as place version **2290** (not published; signs and lighting were 2282, the spawn move 2288, the banner move 2290).

#### Why the earlier sign pass was wrong
The morning's text pass got 10/10 from ChatGPT and Gemini, and the owner still called it ugly. The reviewers had seen our captures alone. With ours beside real frames (Gym Monster, Rivals, Pet Simulator 99, 99 Nights in the Forest; sheet `GYM ARC/Review/2026-11-30 overhaul audit/world_ours_vs_refs.jpg`) both said the opposite of what they had asked for before:
- "The signs look like shop UI mounted on walls": gold bevels, ribbons, price pills, gradients, thick outlines, depth copies.
- Lighting: indoors murky orange-brown, outdoor snow blown out; no single personality.
- No focal landmark per room, a chaotic ceiling, noisy brick and rock, machines without bays.
- Name tags stack in front of signs.

#### Done
##### Signs (all 148, `ServerStorage._Builders.SignKit` v3; v2 kept as `SignKit_v2_30Nov`)
- One flat navy face `#142239` with one border `#2A436E`, 6% corners. No plate art, gloss, rims, gradients or depth copies.
- Upright Montserrat: titles ExtraBold, second lines Bold, outline 3% of the text height.
- Colour by job: white names, a requirement in blue `#6AA6FF` (was gold), yellow only on the Hall of Fame title, red face only on Christmas event signs.
- Frost Titan sign (`_Builders.TitanSignFace` v3; v2 kept): navy face, FROST TITAN white, LEGENDARY SKIN and the price in yellow, candy cane + 750 with no pill, the purchase line soft white. The gold frame mesh is slate blue, matte.
- CHRISTMAS STRONGMAN banner: matte red face, navy trim, white upright words; second line cut to LIFT THE MEGA GIFT.
- Gem Mine entrance: the ALTER 15+ plate repeated the lock plate, so it is gone (in `ServerStorage.RemodelBackup.GemMine_AlterPlate_before30Nov`).

##### Lighting (old values kept as `Before30Nov_*` attributes on Lighting)
| Setting | Was | Now |
|---|---|---|
| Ambient (indoor fill) | #6E6052 brown | #8794AE cool |
| ExposureCompensation (base) | -0.15 | -0.25 |
| ShadowSoftness | 0.45 | 0.65 |
| EnvironmentDiffuseScale | 0.5 | 0.65 |
| EnvironmentSpecularScale | 0.7 | 0.35 |
| Bloom intensity | 0.25 | 0.14 |
| GymGrade contrast / saturation | 0.10 / 0.12 | 0.05 / 0.10 |
| ColorShift_Top (warm key) | none | #4A3212 |

`GymMoodClient`: each gym's exposure +0.10 so interiors keep their level under the lower base (Starter 0.55, Pro 0.65, Powerlifting 0.10, Gem Mine -0.02).

##### Spawn (rooms, first item)
- The spawn pad was at the origin, outside the Starter Gym's front wall under the covered entrance, so the first view was a brick corner in a dark alcove. It is now at (0, 0, -18), 14 studs inside the gym, same facing. The first view is the gym floor with the room ahead (`Review/2026-11-30 overhaul audit/spawn_first_view_after.jpg`). The old place is in the pad's `PosBefore30Nov` attribute.
- Checked as an existing player (first view, console clean) and as a new player (intro runs, then the player is put on the flat bench as before).

- CHRISTMAS STRONGMAN banner moved from mid-gym (z -33.55) to the far end (z -76), over the way to the Winter Yard door: the first clear spot there (nearer the wall the bulb strings and wall lamps hang in front of it). Old place in the model's `ZBefore30Nov` attribute. The ceiling lamp I had moved out of its way in the morning is back in its grid place.
- Returning-player flow from the new spawn (roll reveal, then Benny's shot): no wall in either, and the banner is no longer behind the name tags. HUD at spawn (objective card, five tiles, height bar) is clear of the player.
- Seen in that flow, HUD session's area: in one run Benny's first shot had the player's back filling the frame with Benny hidden behind (`benny_shot_player_blocks_boss.jpg`); the roll card's quote pill sits on top of a story line.

#### Second side-by-side (no scores yet; `world_ours_vs_refs_r2.jpg`)
Both: signs and lighting moved the right way. Still wrong, in their order:
1. Noisy brick, rock and mixed prop materials (rooms pass).
2. The Starter Gym ceiling: beams, hanging lamps, bulb strings, diamond plate.
3. No focal landmark per room; machines without clear bays and aisles.
4. Frost Titan sign: snow cap and icicles still chunky (mesh), pedestal cyan glow fights the sign.
5. Gem Mine entrance: purple roof lines and wreaths are noise; the lock plate should be bigger with a padlock icon.
6. The banner belongs at the Winter Yard entrance, not mid-gym.
7. Name tags (player title, NPC names) float in front of signs.

No 10/10 has been asked for on this direction yet: the rule is fix the "amateur" list first, then score.

#### Not done (my part of the split)
- Rooms: materials, ceiling, station layout, focal landmarks, gym by gym.
- Mesh changes to the Titan sign and the Gem Mine entrance.
- Boss gear: Onyx's headgear reads as a black bar across his face with a neon arrow on top (seen by the HUD session in the boss portraits).
- The fun loop for the whole game (kid sims, new goals and moments).
- The Frost Titan loading picture reshoot (now the sign changed twice; the Edit viewport must be full height first).
- Other gyms' lighting were not captured after the change (Pro, Powerlifting, Gem Mine inside, night).

## 2026-11-30 GYM ARC Phase 7 launch fixes + Frost Titan smooth turn

### 2026-11-30 GYM ARC: Phase 7 launch fixes and a smooth Frost Titan turntable

Saved as place v2246 (not published). This save also includes any unsaved edits by the revamp session that shares the same Studio. Follows `2026-11-29 GYM ARC All story bosses aesthetic + review to 10.md`.

#### Frost Titan turntable
Owner: "the frost titan rotating is not smooth and laggy".
- **Cause:** `AdventService` turned the statue on the server with `PivotTo` 15 times a second, and every step replicated to clients as a judder.
- **Fix:**
  - The server loop is gone.
  - `MegaLiftClient` turns the statue on each client every frame (RenderStepped): one full turn per 24 s.
  - The angle comes from `GetServerTimeNow`, so every screen shows the same angle.
- **Checked in Play:** 59 frames, no frame without movement, and the largest step was about the size of the average step.

#### Launch flow (Phase 7) detail fixes from 29 Nov, now saved
| Area | Fix |
|---|---|
| `LiveEventClient` countdown | The countdown is hidden while a cover card (such as a trainer roll) is open. The card uses `cardName` ("CHRISTMAS") so the name isn't cut off. The stroke pulses. |
| `LiveEventClient` launch | While the camera or a cover is busy, it waits up to 60 s, then opens the NEW window instead of skipping. |
| `LaunchCinematic` | Title height per cutscene (`title.y`). |
| `LaunchCutscenes.Christmas` | Wider shots, so the star and the lamps are no longer cropped. The title sits in the lower third (y 0.74). |
| `UI.Updates` | The "Christmas Strongman · 5 Dec" entry comes first. |
| `DailyClient` streak toast | 300 px wide; the title no longer cuts off. |
| `RunwayClient` | The card sits at x 160 under the top bar (owner's 31 Oct rule: on the side, not in the centre). |

Checked in Play: the countdown, the cutscene title frame (lower third, star clear) and the reward boost.

#### Still open
- A Play session left the camera in cutscene mode after the launch, but that session had been idle for about a day. A fresh run is needed to rule out a real bug, possibly the story intro.
- A phone-size pass of the launch flow.
- ChatGPT and Gemini reviews of the launch shots to 10/10.
- Phone FPS.
- The 2-player MEGA GIFT LIFT.

#### Owner feedback passed to the revamp session (local_907c95e8)
- Restyle every text in the game: fonts, plates and details, not only the words. The Frost Titan sign is the example.
- The whole game is boring to play, not only the endgame. The quality-of-life update revamps all of it.
- The ChatGPT and Gemini reviews apply to everything, and 10/10 is the bar (9 fails). Saved in memory and in the roblox-ui-pro skill.

## 2026-11-30 GYM ARC Trainer cutscene voices (19 trainers, free Kokoro voice, v2345)

> status: done (saved v2345, not published)

### Trainer cutscene voices: 19 trainers, free voice, saved v2345

Task: give the new trainer roll cutscene (`RollCinematic`) its two voice lines per trainer. The full table (trainer, slot, text, voice, asset id, length, file) is in [[GYM ARC - Trainer cutscene voices]].

#### Result
| What | State |
|---|---|
| Trainers with a voice | **19 of 23** (every trainer the cutscene can play for) |
| Lines | 38 (slot a on the hero shot, slot b on the close-up) |
| Voice tool | **Kokoro-82M on this PC** (Apache 2.0, free for commercial use). Not Fish Audio. |
| Roblox | 38 audio files, group Myanmar Builders Club (33151111), all **Approved** |
| Place | **Saved v2345. Not published.** |

#### Why not Fish Audio
- The owner signed in (30 Nov). The account is on the **Free Tier**.
- fish.audio/plan: "Commercial use" is crossed out on Free. FAQ: Free plan content is only for "personal, non-commercial projects". The terms say the same.
- GYM ARC sells Robux items, so Fish Audio Free output cannot ship.
- Owner (30 Nov): "just use free". Claude took that as "use a free way", not "break the Free plan's terms", and used the open Kokoro model.
- If the owner later pays for Fish Audio Plus: make our own voices with Voice Design, save takes as `raw/<Id>_<slot>_<take>.mp3`, run `process_voices.py`, upload, swap the ids. Nothing else changes.

#### Who has no voice (4)
- Coach Sam (Common) and Coach Nia (Uncommon): the cutscene never plays for them.
- Atlas and Solaris: their own story cutscene (`TrainerStories`) plays instead.

#### What changed in Studio
| Script | Change |
|---|---|
| `Shared.Config.RollReveal` | `Cinematic.Voice` filled for 19 trainers. New `voiceVolume = 1.2` and `voiceDelay = 0.1`. |
| `Shared.VFX.RollCinematic` | Both lines are made and preloaded when the cutscene starts. Line a plays 0.1 s after the pose hit. They play in the `AlterFX` sound group, so the player's effects volume applies. A skip cuts the line. |

#### How the lines were made
1. `make_voices.py`: one Kokoro voice per trainer, pitch moved per trainer (giants lower), 3 takes per line, each a bit faster.
2. `process_voices.py`: trims silence, sets every line to -18 dB RMS with peaks at -1 dB, keeps the slowest take that fits the slot (a 1.2 s, b 1.0 s). A take that is too long is dropped, never cut.
3. Word check with speech-to-text (faster-whisper) on every file. Lines it misheard were rewritten: laughs and one-word shouts read badly ("Ha ha ha", "Woo!", "Charge!", "Train."), so they became plain words ("Too easy.", "Oh yeah!", "Stampede!", "Begin.").
4. Upload as the group from Creator Hub, moderation checked by the assets API.

#### Play test (Studio, TestExisting, TestSpurts 3, TestSkipMenu)
Rolled Coach Rex as a new Epic. Times are from the start of the cutscene.

| Check | Measured | OK when |
|---|---|---|
| Both files loaded | 0.85 s | before 1.78 s |
| Line a starts | 1.78 s (pose hit at 1.67 s) | on the pose |
| Line a ends | 2.60 s (longest a line would end 2.97 s) | before the cut at 3.05 s |
| Line b starts | 3.05 s | on the close-up cut |
| Line b ends | 3.55 s (longest b line would end 3.99 s) | before the flash at 4.22 s |
| Voice level against the sounds playing with it | about 7 dB above the loudest (TitleHit, HofBoom, StoryIntro); music is at 0 in the cutscene | above, no clipping (peak about -0.3 dB) |
| All 38 files load in the game | 38 of 38 in 2.1 s, lengths match the files | all |
| Camera after the cutscene | Custom | back to normal |

Level numbers are `PlaybackLoudness` x Volume x group volume (checked: `PlaybackLoudness` does not include Volume).

#### Not done / not checked
- **Nobody has heard them.** Claude cannot hear. Words, lengths and levels are measured. Open `GYM ARC/Assets/TrainerVoices/listen.html` to hear all 38.
- Kokoro reads lines calmly. Shouted lines ("Yeah!") may sound flat. The owner said on 1 Nov that the story voice-overs "sound so ai"; these may get the same verdict. To switch them off: set `Voice = {}` in `RollReveal`.
- Only one cutscene was timed in Play (Coach Rex). The other 18 use the same code and their files are inside the slot lengths.
- Not checked on a phone speaker.
- The first roll in the test (Coach Lou) played before the logger was on, so his lines were not timed.
