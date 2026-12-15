---
tags: [gymarc, ui, inventory]
---
# Simplify inventory and menus (15 Dec)

Owner, 15 Dec: "their inventory is simple too, they dont have so many things like our one" (Powerlifters, refs `refs_2026-12-15_powerlifters/inv_59-62`). Earlier: "their shop is so simple too" (the shop is the money session's job).

Target (Powerlifters): one "Your Inventory" window, 3 tabs (Items / Ranks / Bars). Items = owned gear only. Each card: name, the item picture, Equip/Unequip, HIDE/SHOW. Hovering a card shows a small tooltip, "<Item> · Lvl II", with 2 stat bars. Nothing else.

## 1. Audit: our inventory today (Studio v3944, `StarterPlayerScripts.TitlesClient`, 831 lines)

One window (`Kit.Modal "Inventory"`, 840 x 290-380) with **4 tabs: ITEMS / AURAS / ALTERS / SKINS**.

| Tab | What it shows | Buttons, filters, numbers | Problem |
|---|---|---|---|
| ITEMS (BoostsPanel) | 10+ empty dark slots; boost items you hold (19 kinds, "x3"); DNA Tokens; every boost running now (2x EXP pass, 2x Coins, VIP, Endless Stamina, Shake, Server Boost, Top 3 boost, 12 timed items, every Meal) with timers; then a **GEAR section** (GearPanel) under it | Detail panel on the right: big icon, name, gold "YOU HAVE n" pill, text, duration, time left, USE, EQUIP/UNEQUIP; DNA = GENETICS button; gear cards: WEAR / TAKE OFF / GET AT COACH DEX / SHOW switch / LIMITED + year / EXCLUSIVE #serial / effect line | Three lists in one tab (items, running boosts, gear). Running boosts repeat the HUD boost row. DNA tokens repeat the Genetics screen. Empty placeholder slots. Gear is below the fold. |
| AURAS | header "AURAS x / y DISCOVERED", ROLL AURAS button, a grid of **every** aura (owned, "teased" with price/how-to, "???" undiscovered, a gold flip reveal), a 196 px detail panel (moving backdrop, orb, glow, benefit, "RARE · AURA", how to get, STYLE colour swatches, EQUIP / price / VIP / Aura Pack / Roll / LOCKED, SHOW EFFECT switch + "Boost stays active when hidden.") | rarity colours, discovery dots, style chips, try-on preview on your character | A shop and a collection book inside the inventory. Most tiles are things you don't own. |
| ALTERS (AltersPanel) | the Body Alter skins | | **Dead**: alters are off since the 14 Dec replan (`Config.Alters.Enabled = false`). |
| SKINS (SkinsPanel) | skins worn over an alter, "x / y OWNED" | | **Dead on screen**: skins only draw on the old stage / MuscleRig bodies (`Config.Body.StageOverlay = false`; players are Blocky R15 + muscle shells now). |

Also in the script: the old TITLES grid (built every join, never shown since 7 Dec), the `_oldTitlesRefresh` function, the LOOKS frame, red-dot discovery logic for 3 tabs, a count label, a 0.5 s refresh loop for timers.

**Redundant / dead:** ALTERS tab, SKINS tab, hidden TITLES grid, running-boost tiles (HUD shows them), DNA tile (Genetics shows it), "DISCOVERED" counters and "???" tiles, empty slots, aura prices / pass buttons (the Store sells them), STYLE colour swatches (off sale; what you wear stays worn).

**Missing vs Powerlifters:** no BARS tab (your bar is only seen in the shop), no RANKS tab (a separate RANKS window), no stat tooltip, no HIDE/SHOW on most cards (only a switch on the worn belt/wraps).

## 1b. Audit: the other menus

Left column: SHOP, INVENTORY, MUSCLES + a MENU drawer with STATS, GENETICS, POSES, CREW, QUESTS, TRAINERS, RANKS (+ WARDROBE, hidden) and footer rows INVITE / CODES / ADMIN / ROLL / FREE / PLUS. Top bar: Settings.

| Menu | Today | Clutter |
|---|---|---|
| PHYSIQUE (StatsClient, MUSCLES tile) | tabs MUSCLES / LIFTS / GENES; a stats-labels eye button | GENES repeats the Genetics screen (which has the roll) |
| STATS tile (drawer) | only toggles the floating stat labels around you | the same switch is the eye button inside Physique |
| RANKS tile + window (LiftRankClient) | your TOTAL and the rank ladder | becomes the inventory's RANKS tab (Powerlifters) |
| GENETICS (own screen) | gene spin, pity bars, odds, ROLL | fine (one job) |
| QUESTS (DailyClient) | DAILY / STREAK / GOALS | being changed by the money session (quests pay cash): not touched |
| TRAINERS | AGENCY / MY TRAINERS | fine |
| SETTINGS | 2 columns, ~15 rows (Music, Sounds, Others' Sounds, Low Graphics, Show Tips, Gain Numbers, Rep Flash, EXP Popups, Spot Requests, Others' Auras, Lifting Voices, Trainers Near You, Height, Codes, Profile) | long, but each row is a real switch players use; Codes / Profile are links |
| SHOP | money session (one 4-tab shop) | not touched |

## 2. What was built (v3953, saved, not published)

One INVENTORY window, 4 tabs, simple cards (name, picture, one main button, a HIDE/SHOW chip where it applies). Hover (PC) or tap (phone) a card for a tooltip: "<Item> · Lvl N" + at most 3 stat bars. No filters, no counters, no empty slots.

| Tab | Cards | Main button | Chip | Tooltip bars |
|---|---|---|---|---|
| ITEMS | owned gear (belt, wraps: best level), limited gear, seasonal wearables, supplements you hold, apparel | Equip / Unequip (gear), Use (supplements), Hide / Show (limiteds) | HIDE/SHOW (gear), EQUIP (hotbar, supplements) | gear bonus vs max level; supplement effects |
| AURAS | owned + limited auras, an AURA ROLL card (free rolls shown) | Equip / Unequip | HIDE/SHOW (aura look; boost stays) | the aura's perk rows |
| BARS | Steel + the 4 shop bars (+ Legend at 1 Hall of Fame star): In use / Owned / Shop / Locked | Use / Shop (opens the shop's Bars tab) | | rep speed, plate room |
| RANKS | your total + next rank bar, all 16 ranks in their own rank wordmark font; current gold, higher dim | | | EXP, coins |

Scripts: new `StarterPlayerScripts.InventoryClient` + `ReplicatedStorage.Shared.UI.InvCards` (card + tooltip, reusable). `TitlesClient` removed (backup: `ServerStorage.Backup_InventorySimple15Dec`, with PlayerData, StatsClient, SideMenu, SettingsClient, HudIcons). `PlayerData` accepts the saved tab names Bars / Ranks. Old tab names (Boosts, Gear, Titles, Looks, Alters, Skins) open ITEMS, so old buttons and saves still land somewhere. Same remotes as before (EquipCosmetic, SetSettings show<id>/myAura, UseItem/DrinkShake, EquipItem, AuraEquip, Advent): no save change. Bar pictures: `Art/UIKit/inventory_15dec/` (ids.md).

## 3. What moved where

| Was | Now |
|---|---|
| Running boosts list inside ITEMS | HUD boost row only (it already showed them) |
| DNA tokens tile | Genetics screen |
| Aura shop tiles, prices, "???" tiles, DISCOVERED counter | Store / Aura Roll (the AURA ROLL card opens it) |
| Aura STYLE colour swatches | dropped from the inventory (off sale; the worn colour stays worn) |
| ALTERS tab, SKINS tab | removed (alters off, skins don't draw on the R15 body); data untouched |
| Hidden TITLES grid, LOOKS frame | removed |
| Physique GENES tab | removed; asking for Genes/Genetics opens the Genetics screen |
| RANKS window only | also the inventory's RANKS tab (the overhead-rank session owns LiftRankClient; suggested pointing its tile here) |
| Your bar (shop only) | new BARS tab |
| Settings | left as is: every row is a switch players use; Codes/Profile are 2 short links |
| STATS drawer tile | kept: the onboarding step "OpenStats" points at it |

## Owner: test in Play
1. Each tab opens; reopening remembers the last tab.
2. Belt/wraps Equip ↔ Unequip, HIDE ↔ SHOW (boost stays).
3. Supplement Use (count drops), its EQUIP chip puts it on the hotbar.
4. Aura Equip/Unequip, HIDE/SHOW; AURA ROLL card opens the roll.
5. BARS: Use switches the bar on the machine; Shop opens the shop on its Bars tab.
6. Tooltip: hover on PC, tap on phone (tap again or another card hides it).
7. Physique: only MUSCLES / LIFTS; Genetics still opens from the drawer.

## 4. Silver's UI style + one HUD size rule (v3956, saved, not published)
Owner, 15 Dec: "this UI style doesnt fit our game anymore" and "in my laptop resolution, my leaderstats are so small".

- **New `Shared.UI.Silver`.** One style module for every screen: sharp brushed-metal panels with corner brackets, Titillium Web in caps, flat bar buttons with an accent line, grey/white text, gold only for highlights. It provides Panel, Button, Tabs, Bar, Tile, Section, Close and SkinModal (a Kit.Modal in Silver's dress). The API is in the shared notes and in the module header.
- **Inventory in Silver's style.** InvCards and InventoryClient are rebuilt on Silver.
  - The two owner complaints are fixed: every card now has a picture (a drawn icon, or a monogram when there is none), and a small button never stands alone (it sits beside the main one).
  - BARS: the next bar's button reads PLATE SHOP and sends you to Coach Dex (PumpShop "GoForge", like GO TO PLATE SHOP). Owned bars are never equipped: the best one is used.
  - RANKS uses the rank wordmark art when it has loaded (Wordmark.Apply).
- **HUD rule `Kit.HudScale(ref, smallestTextSize)`.** One UIScale per HUD piece = Kit.Scale × ref, never letting its smallest word go under 13 px on PC/tablet or 10 px on a phone. LeaderboardClient now uses it.
  - Before, it shrank twice (×0.44), so laptop names were 12 px and rank words 10 px.
  - Now they are 15.6 / 13 px at 1280×720 to 1920×1080, unchanged on phones and at 2560×1440.
- **Backups:** ServerStorage.Backup_Silver15Dec (InvCards, Kit, InventoryClient, LeaderboardClient).
- **Checked:** an Edit preview at PC and phone proportion, then removed. Not Play-tested.
- **Not done yet:**
  - the HUD restyle to Silver's layout (cash and Shop top-right, BOOSTS list on the left, level and stamina bottom-left, players list with rank names);
  - the Stats screen rebuild (Silver's profile tiles, rank bar, muscle grid, rep maxes, boosts, arm ladder);
  - the other menus.

## 5. Old style removed at the source (v3961, saved, not published)
Owner, 15 Dec: "remove the old styles because sometimes it just uses the old one".

**Why Theme and Kit stay:** about 130 scripts require Theme and about 86 require Kit. Deleting them would break every screen. Instead, their look functions now draw Silver's style, so no code path can make the old look any more.

**What changed:**
- **Theme:** SILVER_LEVER at the end of the module.
  - `SetPiece`: every panel, card and hud_box is grey brushed metal, near-solid, square corners, a faint white edge and corner brackets. The old gloss, rim, hex mesh, gold line and glow layers are hidden.
  - `SetButtonStyle`: every button is one flat dark bar. Its kind shows only in the text colour and an accent line (gold = main action, muted red = danger, grey = quiet, dim = disabled).
  - `Overlay`: the painted 9-slice art is always empty. Even if a script sets the image back, it is cleared.
  - `Theme.Colors`: navy is now Silver's greys.
- **UIFonts:** every role is Titillium Web.
- **Kit.Bar and Kit.IconTile:** flat and sharp.
- **Loud failure:** if Silver fails to load, Theme and Kit warn instead of falling back in silence. Silver warns on an unknown tone.
- **UIBus.SetHudShown(id, shown):** a per-button show/hide hook for the unlock owner, covering the left-menu and top-right tiles. A hidden tile leaves no gap.
- **RANKS tab:** the text stays until the wordmark image has loaded (Wordmark.Ready / OnReady).

**Other details:**
- **Backups:** `ServerStorage.OldUI_Backup_15Dec` holds Theme, Kit, UIFonts, InvCards, Silver, UIBus, SideMenu and TopBar.
- **Templates:** there were no UI templates in StarterGui or ReplicatedStorage to remove.
- **Not covered:**
  - PremiumKit (the store's own look, 4 scripts, money session);
  - code that draws its own frames without Theme or Kit;
  - the phone limit of 5 HUD buttons (HUD layout pass).
- **Owner to check in Play:** every window and the HUD. Look for any rounded navy or glossy piece that is left, and tell me where it is.

## 6. LOADLINE replaces Silver's look (v3993, saved, not published)
Owner, 15 Dec: "this is too close to silver's gym one, it will look like we are copycat". This builds the spec in [[2026-12-15 Original UI identity - LOADLINE (ChatGPT)]].

**New module `Shared.UI.Loadline`:**
- **Surfaces and type:** matte graphite surfaces with dark 1 px seams; one cut bottom-right corner on main windows and the main button only (9-slice art in `Art/UIKit/loadline_15dec/`, ids.md); a vertical ID strip beside headings; Montserrat for headings and numbers, Builder Sans for body text; sentence case.
- **Buttons, tabs, cards:** an ember slab for the main action, raised charcoal for secondary buttons; the selected tab is a solid chalk slab; a worn or selected card gets a tinted surface and a chalk strip.
- **Bars and gauge:** bars fill one segment at a time, and the ARC Gauge is 9 plates on a semicircle (`Loadline.Gauge`).
- **Layering:** the cut-corner layer places itself under the content in both Sibling and Global ScreenGuis.

**Every screen switches at once:** Theme, Kit and UIFonts now draw LOADLINE (the LOADLINE_LEVER, LOADLINE_KIT and LOADLINE_FONTS blocks, replacing the SILVER_* ones). They warn if Loadline fails to load. Kit.Bar returns all three values again (track, set, fill): v3961 dropped the fill and crashed HudBottom in Play.

**Inventory:** InvCards and InventoryClient are on Loadline. Card buttons are secondary; only Plate shop is ember.

**Silver:** `Shared.UI.Silver` is now a retired stand-in. It draws LOADLINE and warns with the name of the calling script. The only caller left is ArmLadderClient (arm-ladder session). Delete the stand-in once nothing calls it.

**Backups:** in `ServerStorage.OldUI_Backup_15Dec`, the `*_Silver15Dec` copies.

**Preview:** `Art/UIKit/loadline_15dec/loadline_preview_v3993.jpg`.

## 7. IRON CULTURE: the ChatGPT paintover built in (v4000, saved, not published)
Owner, 15 Dec: "this GUI looks good but it has no creativity in it". Built to the paintover in `Art/UIKit/loadline_15dec/chatgpt_paintover_iron.jpg`; the Studio result is `iron_built_v4000.jpg`.

**New in Loadline:**
- `Loadline.Well` (a plate-ring art well), `PlateTag` (a mini plate and a word), `Tape` (athletic tape), `Knurl`, `TabPin` and `PlateColor`.
- **Tier colours (IPF plates):** tier 1 white, 2 green, 3 yellow, 4 blue, 5 red.
- **Every Loadline window:**
  - `Strip` (the ID strip) is now a knurled grip;
  - tabs are slabs (charcoal, chalk when open), with a weight-stack pin rail that slides with a click;
  - `SkinModal` adds a big cropped italic ARC mark in the header.

**Inventory cards (InvCards):**
- **Layout:** the picture sits in a carbon well on a plate ring in its tier or item colour; a tier plate and word (top-left), then the item name in capitals under the well; worn items get athletic tape plus the tinted card and strip.
- **Tiers:** gear and bars show `InvCards.Tier(level)`; limited items show their rarity plate.
- **Tape words:** "Worn" for gear, "In use" for bars, "On" for auras, "Shown" for limited items.

**Silver:** deleted. No live references are left; the backup is `OldUI_Backup_15Dec.Silver_Silver15Dec`. The pre-IRON backups are the `*_Before_Iron` copies in the same folder.

**Not done:**
- the "Locker 07 · 12 items" subtitle;
- the chalk puff on equip;
- plate-clink sounds;
- the gauge beside the buttons (the inventory has no bottom row).

**Note:** Studio's `ShowDevelopmentGui` was found off and left off, as found.

## 8. Inventory polish: the Locker line, chalk puff, plate clinks (v4007, saved, not published)
- **Locker line** under the title: "Locker 07 · 5 items". The number comes from the player's UserId (1–99, fixed per player); the count is what they own on the open tab. Built as `Loadline.Subtitle(modal, text)`.
- **Chalk puff** (`Loadline.ChalkPuff(gui)`): 7 soft chalk sprites burst out of the item's picture and fade in about 0.6 s. Skipped with reduced motion. Art: `Art/UIKit/loadline_15dec/chalk_puff.png` (rbxassetid://101754638594552), made by `make_chalk.py`.
- **Sounds** (Config.Sounds):
  - `PlateClink`: a metal plate knock, pitched up; plays when something is put on.
  - `InvChalk`: the existing powder sound, short.
  - `PlateRack`: the same knock, lower and softer; plays when something is taken off.
- **Which buttons:** InvCards picks by the button's word. Wear / Equip / Use / Show / On = clink + puff; Take off / Hide / Unequip / Off = rack; anything else = the normal click. A button can override it with `equip = true/false`.
- **Not tested in Play:** the sounds and the moving puff were not heard or seen moving. Only a still frame of the puff was checked (`polish_v4007.jpg`).
- **Owner to check:** wear an item, take it off, flip through the tabs.

## 9. Motion: ChatGPT's IRON CULTURE motion spec built (v4013, saved, not published)
Owner, 15 Dec: "make sure theres motion effects too, ask chatgpt for help in making the best motion effects like interactionables and interactions and more". The spec (with timings and reasons) is in `Art/UIKit/loadline_15dec/motion_spec_chatgpt.md`. The rule: heavy iron, not candy. Input answers in 50–80 ms, moves take 120–220 ms, overshoot is 1–2 %, and there's no Elastic or Bounce.

**Cards:**
- **Structure:** each card is now a grid cell (never moved) plus an inner `Lift` frame that does the moving.
- **Hover and press:** hover lifts the card 3 px and 1.8 % and brightens its ring; a press sinks it 2 px to 98 %.
- **Cards load in:** on open, cards rise 12 px in turn (0.035 s apart, capped at 0.14 s). On a tab switch the new tab's content slides 14 px in from the side you moved towards, its cards rise 8 px in turn, and the ARC mark nudges 4 px.
- **Equip:** the card seats (98.5 %, 2 px). If the item will get tape, the rebuilt card slaps the tape on (from above-right, tilted, 114 %), and the clink, the chalk (smaller now: 4 sprites, 0.3–0.42 s) and a ring flash all land on that one beat. If the card doesn't come back within 0.6 s, the effects play anyway. "Use" plays them straight away.
- **Take off:** a copy of the tape peels and flies off with the rack clink, and the ring dims. If the server says no, the tape comes back after 1.5 s.
- **Idle:** only the worn item's ring breathes (2.4 s, Sine), plus a glint across the knurl on open and every 12 s while the window is open.
- **Counter:** a number change (x3 → x2) rolls over like a mechanical counter.
- **Tooltip:** comes up after a 0.32 s hover on PC, 98 % → 100 % and 5 px into place.

**Buttons and tabs:**
- **Buttons:** hover 101.5 %, press 97 %, release locks back at 101.2 % then settles.
- **Locked tab:** three small knocks sideways plus a faint red flash.
- **Tab pin:** squashes to 90 % while it slides, seats at 108 %, then settles.

**Reduced motion:** every move is skipped, or becomes a short fade (tape), or keeps only the flash (denied). Sounds stay.

**Not tested in Play:** checked in Edit only. Every motion was called once with no errors and the tweens move (entry 12 → 2 → 0 px; the slap hit its contact beat once). Hover, press and tooltip input weren't fired for real.

**Owner to check:**
- open the inventory;
- hover the cards;
- wear and take off an item;
- switch tabs both ways;
- tap the locked Auras tab.


## 10. Store in 4 tabs (v4020, money session's request from the owner-approved monetization review)
- Tabs: Passes / Cosmetics / Boosts / Bundles. StoreClient keeps its internal ids: Skins and Auras entries go to "Auras" (shown as COSMETICS), Coins to "Boosts", Starter + Premium Pack to "Bundles".
- Boosts sections: Coins / Boosts (DNA, Server Boost) / Aura Rolls. Two link cards with no product of their own: **Aura Rolls** (opens AuraRollClient, so the odds ladder shows before any buy; hidden where paid random items are restricted) and **Supplements** (opens the PUMP SHOP boost window; supplements are store=false products). Their buy button says "See odds" / "Open shelf".
- Bundles: Christmas Premium = the XPass_Premium product (art: the CHRISTMAS CROWN, Config.UI.ShopIcons.xpass_premium), shown only while XmasPass.Live() and you don't have premium / the Holiday Pass. Config price is 399; the card shows Roblox's real price (GetProductInfo). The money note says 299: check the product's price on the dashboard.
- Gift: the Gift12 tiles on cards and the feature card are hidden; the product page (hero) gift stays.
- Failure pop-ups: the only one left was OfferClient's TOO HEAVY pass card (after a failed lift): its connect is commented out. Stamina-out shows only when the player taps for stamina options (UIBus.StaminaOptions); nothing fires on a lost arm wrestle or can't-afford.
- Off-sale products have no id on the client and never reach the Store.
- StoreClient is 231k chars: write it with ScriptEditorService:UpdateSourceAsync (the Source property caps at 200k).
- To check in Play (owner): each tab, the two link cards, Christmas Premium buy, OpenShop from the coin + button (should land on Boosts) and the aura stand (Cosmetics).


## 11. HOME menu + settings from Silver's study (v4095, items 12 and 14)
- **HOME (HomeClient, new):** a HOME pill on the top bar. The camera swings (0.45 s) to frame you in a FrontDoubleBiceps pose beside a board in the world (a client-only Part + SurfaceGui, 9.6 x 5.6 studs, scaled to your body). The board goes on the side with room. Name + rank card top-left, X top-right, "Move to close". Moving, jumping, Esc or the X closes it. It never opens on a machine, in the tutorial, a cutscene or the menu.
  - Tabs HOME / GENES / STYLE / SHOP: the last three close it and open Genetics / Inventory / Store.
  - UPDATES + PATCH NOTES: `Config.UI.PatchNotes` (7 lines, NEW green / FIXED ember). Edit it there for each update.
  - LIMITED OFFERS: slides every 4.5 s; only what is on sale for you (Christmas Premium while live and not owned, Starter Pack while open, 2X EXP if not owned, Aura Rolls unless restricted), SEE IT opens the right store tab or the roll window.
  - CAREER: growth spurt, rank, height, total; See your stats. CODES: like goal + ENTER A CODE.
  - Lighting: a warm key light on the board and a cool fill in front of you (client-only), so dark corners still show you lit. No ViewportFrame (owner, 26 Nov).
  - The board was checked flat in an Edit preview (screenshot), not in the world: check the camera framing, the side choice by walls, and text size on a phone in Play.
- **Settings:** Graphics now reads High / Low (same lowGraphics setting); Show Tips is now Gym Tips; new Units (LB / KG), Body Glow, Watch Intro (plays the intro film again), Replay Tutorial (tap twice; the server sets the tutorial back to step 1 with onboarding.replay so no step gifts or analytics repeat, then rejoins the player; in Studio it only resets the step); "Your settings are saved." under the rows. Music on/off, now playing and skip were already there.
- **LB / KG:** `Shared.UI.Units` + `UnitsClient` rewrite every "N LB" text in PlayerGui to KG while KG is on, and put them back when you switch to LB. World plate prints stay LB.
- **Body Glow:** agreed with the ranks session: settings.bodyGlow On/Off (whitelisted in PlayerData), mirrored to the LocalPlayer attribute `BodyGlowOff`; their PlayerOutlineClient hides glows while it is true.
- Backups: ServerStorage.OldUI_Backup_15Dec.*_Before_Home (SettingsClient, PlayerData, ActionService, UI).
