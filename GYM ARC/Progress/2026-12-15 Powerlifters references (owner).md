# Powerlifters references (the owner's 15 screenshots, 15 Dec)
Pictures: refs_2026-12-15_powerlifters/ (30–44).

## What they show
- **Plates (30, 31):** the bench bar carries a huge telescoping stack of plates, 20+ per side, as long as the lifter is wide, in one colour (blue, or black ribbed "POWER LIFTERS 500"), with glowing collars. The weight is shown by the stack length, with no cap.
- **Titles over heads (30, 31, 35):** a large ornate logo title ("ULTIMATE LIFEFORM" in green thorns, "BEHEMOTH" in fire gold) with a gene line under it ("ADRENAL FURY GENE"). In the player list each name has a coloured rank (THE APEX, BEHEMOTH, Elite, Champion, HERMES), and clubs show as a [TAG].
- **Inventory (32–38):** Items (Wrist Straps, Belt, Elbow Wraps as gear, each with HIDE / Unequip); Bars (8 bars with LV and "up to X kg", some with buffs); Ranks (a wordmark ladder Untrained > Novice > Amateur > Advanced > Elite > Master > Champion > SuperStar > World-Class > Olympian > Celestial Titan, each "Needs N total strength", plus about 10 "?? SECRET ??" titles with listed buffs, e.g. "+75% gains, +30 stamina...").
- **HUD (39–41):** left buttons (Clubs, Genetics, Rewards, Shop, Inventory, Stats), Stamina 131/131 with cash, 1.5x boost timers, an event countdown at the top ("SLED PUSH starts in 7:04"), QUESTS at the bottom right (Do 10 Forearms reps +$200...), and an in-game music player.
- **Map (39–42):** a warm, bright brick gym with spotlights; a goal pedestal ("REACH CELESTIAL TITAN TO EARN + TITAN BELT", 9% bar); an event poster ("600KG NEW WEIGHT, LIVE NOW"); a leaderboard wall; and a themed ARM WRESTLING room with a big gold sign, wood floor, mats and plants.
- **Arm wrestling (42–44):** NPC opponents in the room carry rank and star labels ("The Regular, 5 THE WARM-UP"). The LADDER has 50 named opponents in tiers (Noodle Arms, Couch Potato, Gym Tourist, Spaghetti Wrists, The Regular, Weekend Warrior, Protein Pete...); each one shows win chance, power vs power, rewards for every win and the first win, and WRESTLE. A PLAYERS tab offers challenges, FIND MATCH (any server, closest strength) and wins, losses and streak.

## What GYM ARC takes from it
1. Plate stacks grow long with the weight, uncapped, in one colour per tier.
2. A named rank ladder (with secret buff ranks), the equipped rank shown as a big logo wordmark over the head; no separate titles (see the correction below).
3. Wearable lifting gear (straps, belt, wraps) and bar upgrades.
4. Arm-wrestle ladder: many funny named opponents in tiers, plus PvP challenge / find match.
5. Timed events (sled push) with a top countdown, and a goal pedestal with a reward belt.
Our own UI style (liquid glass) stays; copy the systems, not their look.

## More shots (arm-wrestle room; 4 screenshots the owner sent in chat that weren't saved as files)
- The room's entrance has a huge glowing gold neon "ARM WRESTLING" sign, strong bloom close up, above a black marble wall with gold veins; locker rows and a wood floor inside.
- Each NPC opponent wrestles at a table with a name plate ("Weekend Warrior, ★6 THE WARM-UP"). Wrestling shows red hit sparks and a little dust at the grip.
- Wall leaderboards: "MOST WINS" (arm wrestling, PvP wins, all time, with a daily cash prize per rank, +$40K / +$30K / +$20K / +$10K) and "HIGHEST WIN STREAK", in black and gold.

## Correction (owner, 15 Dec): "there is no title, its rank displayed on the players head"
Powerlifters has no separate titles. The big logo over a player's head IS their rank wordmark (Elite, BEHEMOTH, ULTIMATE LIFEFORM...), with their gene line under it. The "?? SECRET ??" entries are secret ranks that give buffs. So for GYM ARC: one rank ladder, the equipped rank shown as a big styled wordmark over the head, the gene line under it, and no separate title system.

## Owner (15 Dec): Powerlifters looks cashgrab; Silver's is premium
"u see how everything is so clean, it feels more like cashgrab btw. and silver's gym is the actual premium feeling game". Take Powerlifters' systems only. Every look decision (UI, map, plates, ranks) follows Silver's: dark, restrained, premium.

## BUILT: long plate stacks (15 Dec, saved v3932, not published)
Lock holder: lift-stacks. Backups: `ServerStorage.LiftStacks_Before15Dec` (PlateClient, PlateLook).
- **Each plate is drawn 1.5× thicker along the bar, and the sleeve 1.5× longer to fit** (`PlateLook.VisualStretch = 1.5`, `PlateClient` build). The plates are the same uploaded meshes, scaled; there is no LOD and nothing new was uploaded.
  - Drawing only: `PlateLook.Lay / Fits / FitList`, the server's Loadout, BAR FULL and the bar upgrades' sleeve room are unchanged, so nobody's max load changes.
  - A full free bar (8 × 45 lb a side) now reads as one long dark stack, about as long as the lifter is wide on each side.
  - The stack grows with every plate, and the bar upgrades (+0.4 sleeve each) make it longer still (up to 16 × 45 a side).
- **Colour:** free plates are one colour (#2B2E35, from the earlier lift-heavy pass). Forged plates keep their tier colour, so a stack of one tier is one colour.
- **Glowing collar:** a forged stack's outer clamp is neon in the tier colour; free stacks keep the dark chrome clamp.
- **The slow press stays** (1.4 s rep, from lift-heavy).
- **Play-tested on PC:**
  - full 8 × 45 lb bar; 6 × Ruby 180 lb bar (neon #C8102E clamp);
  - a live rep with the server's own load drew and moved correctly;
  - 0 console errors.

![[refs_2026-12-15_powerlifters/ours_stack_8x45.jpg]]
![[refs_2026-12-15_powerlifters/ours_stack_ruby.jpg]]

**Not done / follow-ups:**
- Powerlifters has **no cap**: 20+ plates a side. Ours still stops at the sleeve-fit rule (8 × 45 a side on the free bar). Lifting that cap is a gameplay and economy change, for the planner.
- Mixed loads (forged + free) still show two colours; that is a true picture of the load.
- Phone not re-checked; there is no layout change.

## CHANGED: Silver's look, not Powerlifters' (15 Dec, saved v3935)
Owner: Powerlifters looks "cashgrab"; Silver's is the premium game. From Powerlifters we keep only the idea that the stack grows long with the weight.
- **No glowing collars:** every stack ends in a plain dark steel spring collar.
- **Forged plates on bars** are deep, dark metal with only a hint of the tier hue (`PlateLook.WorldTone`), slightly glossy:
  - Bronze #3E2214, Silver #5E646D, Gold #5E4714, Platinum #151D2C,
  - Ruby #3A0D15, Diamond #0F232B, Onyx #1B1426, Titan #21291A.
- **No neon:** the Ruby and Diamond neon insets are now a steel hub (#8E959F).
- **UI unchanged:** forge screen, rack icons and plate art keep the bright `V6Color`, so tiers are still easy to tell apart in menus.
- **Free plates** stay #2B2E35.
- **Long stacks (1.5× drawn length) and the slow press** both stay.
- Backups of v3932 (the glowing version): `ServerStorage.LiftStacks_Before15Dec/*_v3932`.
- Play-tested on PC: 6 × Diamond stack, 0 errors.

![[refs_2026-12-15_powerlifters/ours_stack_dark_diamond.jpg]]

Watch: rarer plates now stand out by their deep hue and gloss, not by brightness. If the owner wants more tier pop, raise `WorldTone` brightness a little rather than bringing back neon.
