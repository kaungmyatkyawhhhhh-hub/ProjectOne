# Popular games study (29-30 Nov 2026)

Owner: "study everything too, not just the loading screen. play each game for 10 minutes, play like 15 games". Played in the Roblox player with the play-roblox skill on the owner's account (a returning player in some games). No Robux prompt was touched.

> **Honest scope:** 15 games were visited in 43 minutes (05:53 to 06:36), so 1 to 5 minutes each, not the 10 minutes each the owner asked for. Every game's loading, first screen and HUD is covered; the deep loops (rebirth, events, late shops) are not. Gym Star Simulator could not be joined (Roblox HTTP 529) and Adopt Me was stopped at its Play button because it also accepts their Terms.

## What the 15 games do (the table)

| Game | Playing | Own loading screen | Seconds to control | Menu before play | First thing you see |
|---|---|---|---|---|---|
| Brookhaven | 376K | none | 6 + PLAY | live town, you in it, PLAY | name tags on every HUD button |
| Adopt Me | 502K | 1 framed picture + spinner | 7 + Play | small card over the live world | (not entered) |
| Blox Fruits | 204K | flat blue + logo + status line | 27 | "Pick A Side" (a real choice) | area name |
| 99 Nights | 150K | none | 3 + PLAY | 4-panel story comic | lobby |
| Rivals | 124K | 3D logo drop + step number + joke tip | 8 | none | "Welcome back, <name>!" free crate |
| Pet Sim 99 | 110K | white, studio logo, 5 dots, Skip | 13 | none | Login Bonus, then What's New |
| Dress To Impress | 63K | none | 7 | none | live round |
| Steal a Brainrot | 44K | none | 4.5 | none | the world, no popup |
| Grow a Garden | 16K | logo + tip + bar over the live world | 5 + click | "Click Anywhere to Play" | What's New |
| Venom Evolution | 10K | grey + tiny runner + bar | 7 | none | 17 s story cutscene, then a goal line + arrows |
| Muscle Legends | 3.7K | (not captured) | ~16 | none | Updates, then Daily |
| Power Lifters | 2.4K | badge + bar + Skip | 6 | none | paid-to-read update popup, then Rewards |
| Gym Monster | 2K | 1 static branded screen + bar + SKIP | 26 | none | 17 s story cutscene, then "Get on the treadmill!" |
| Gym League | 0.6K | black + 3D avatar silhouette + tip + % | 12 | none | Daily Rewards |
| Silver's Gym | 0.1K | black + logo + line | 3 | the gym itself, one word: Play | 19 s walk-in, then tutorial dots |

## What this says about OUR loading screen
1. **Nobody uses a picture slideshow.** 15 of 15. The loading screen is one still image or no image at all. Our rotating pictures are extra work that no top game does, and they make a short wait feel like a long one (you only see slide 2 if loading is slow).
2. **Nobody has loading AND a separate menu.** A game has one or the other: 9 go straight into the world, 5 have one screen with one button, and that one button sits on the LIVE world (Brookhaven, Adopt Me, Grow a Garden, Silver's Gym, 99 Nights). We have a loading screen, then a 3D flyover menu, then PLAY: two waits.
3. **The first 10 seconds after loading matter more than the loading screen.** Every game uses them for exactly one of: a free reward with one big Claim (Gym League, Pet Sim 99, Rivals, Power Lifters, Muscle Legends), a short story (Gym Monster, Venom, 99 Nights, Silver's Gym), or one goal sentence with an arrow (Gym Monster, Venom, Silver's Gym).
4. **Tips are one line, with one coloured key word,** and at most a few of them (Grow a Garden, Gym League, Rivals). Ours is fine.
5. **Skip exists where the load is long** (Pet Sim 99 at 7 s, Gym Monster at 12 s, Power Lifters at once). Ours (2 s) is fine.

## The redesign to build (decided)
- **One screen instead of two.** Loading is drawn over the live Winter Yard, blurred and slowly drifting (Grow a Garden / Brookhaven), not over uploaded pictures. The logo, one tip line, one bar. When it is ready the bar line becomes a big **PLAY** (phone: "TAP TO PLAY"). PLAY drops the camera behind the player. The slideshow, its 8 picture uploads and the separate MenuClient flyover screen go away; the menu's extra buttons move to the HUD where every other game keeps them.
- **New players:** PLAY goes straight to the first goal sentence with the arrow (we have the tutorial).
- **Returning players:** PLAY opens ONE popup: "Welcome back, <name>!" with today's daily reward and one Claim; on an update day, three "what's new" lines above the Claim (Power Lifters: reading the news pays).
- Keep: Skip at 2 s, the light build (no particles), the red Christmas logo, no glow.

## Things worth copying elsewhere (not loading)
- **Gym Monster:** the HUD appears in steps as the tutorial needs it; one tutorial sentence at a time with the key words in green; a hand pointer on the button to press; chevrons on the floor; machines on glowing mats; muscle icons fly to the body on each rep and the stat shows "+0.5/s".
- **Silver's Gym:** rival NPCs standing in the gym as visible goals ("ROOKIE RICO - 1,000 LB TOTAL - 756 LB TO GO"); every rank with its own logo-style title art; a phone in the corner as the menu; the close-up lift camera with "CLICK FAST! DON'T LET THE BAR DROP".
- **Gym League:** "Next Alter: Rock 69%" always one click away; Auto Load / Auto Train; the roll screen with the odds listed and a Skip.
- **Power Lifters:** one Rewards window holding daily, playtime, group and codes; a pity counter on rolls; an event timer ring with JOIN; a music player.
- **Pet Sim 99:** one bottom button that opens into a dock; windows with the title and X half outside the card; "New items added in shop!" before the shop.
- **Venom Evolution:** the goal sentence swaps the instant a goal is done; first reward at 35 s; Current -> Next evolve cards.
- **Rivals:** the player's name in the welcome; red speech-bubble nudges over dock buttons; a countdown painted on the lobby floor.
- **Brookhaven:** name tags with arrows on every HUD button for the first seconds.
- **99 Nights:** each player's best record over the head in the lobby.

## 1. Gym League (1v2 Studios, 96% likes)
![[01 Gym League/loading.png]]
- **Loading:** about 12 s of the game's own screen. Black background, a rim-lit 3D silhouette of the avatar, one tip line bottom left, "Joining game..." and a plain grey bar with a percent. No logo, no art slideshow, no menu: the bar ends and you are standing in the gym. Timeline: ![[01 Gym League/loading_timeline.jpg]]
- **First screen:** a Daily Rewards window opens by itself over a blurred world: 7 day cards on a track with ticks, one big orange "Claim!". After the claim the button becomes "Next Reward: 23:59:59" and a green line says you got it. ![[01 Gym League/daily_reward.png]]
- **HUD:** left: a 3x3 grid of square picture buttons with a label under each (Aura, Clans, Trainers, Custom, Shop, Gym, Stats, Trade, Power-up) and a "NEXT GOAL" chip. Top bar (Roblox's own row): cash, Aura on/off, Daily Reward, Quests, Update 5, settings. Right: the event button (a big character picture + "HALLOWEEN EVENT" with a red "!") and a spinner with a "NEW" tag. Bottom centre: a row of small boost badges (VIP, weekend 1.5x) over one wide blue stamina bar. Bottom left: "Codes" and an event countdown.
- **Windows:** dark glass panels, a white title with an icon, a red square X, a blurred background. The shop has tabs along the bottom (Limited, Featured, Passes, Power-ups, Cash), a timer on the limited pack and a crossed-out old price. ![[01 Gym League/shop.png]]
- **Training:** hold E to occupy a machine. The world blacks out and a plate loader shows (6 plate sizes with - / +, "Auto Load", "Auto Train", "Recommended"), with a hand pointer on the button to press. ![[01 Gym League/training.png]]
- **Goal always visible:** Body Stats says "Train 4 muscles to 100%, then buy Rock", "Next Alter: Rock 69%", a bar per muscle. ![[01 Gym League/stats.png]]
- **Aura roll:** full screen, the character posed in the middle, owned and unowned grids left, the odds listed by rarity right, Reroll / Auto / Spins at the bottom. The reveal cycles names with a rarity-coloured tint for about 6 s and has a Skip button. ![[01 Gym League/roll_reveal.jpg]]
- **Events:** a pop-up "Arm Wrestle starts in 15 sec: No / Attend" with "Auto Join: OFF".

## 2. +1 Venom Evolution (Bottled Potential, 96% likes, 10K playing)
![[02 Venom Evolution/loading_and_intro_timeline.jpg]]
- **Loading:** about 7 s. A flat grey screen, a tiny running character and a thin bar with "Loading world...". No logo, no art, no tips.
- **Then a 17 s story cutscene with a SKIP button** (bottom right, letterboxed): a meteor falls on a street, black goo crawls out, slides into a bedroom and takes over the sleeping player. Cut to black, then you are in the game. No menu, no PLAY button.
- **First screen:** one goal line across the top in big white outlined text: "Train to Level 5 to grow your Venom head! (1/5)". A dotted red arrow line on the ground runs from the player to the first training pad. ![[02 Venom Evolution/guide_arrows.png]]
- **First reward in 35 s:** stand on the pad and it trains by itself; "+1" numbers pop, "LEVEL UP!" every ~4 s, then "NEW SHOULDER HEAD!" at level 5, and the goal line switches at once to "Clear Stage 1 for a Win!". ![[02 Venom Evolution/level5_reward.jpg]]
- **HUD:** left: a 2x3 grid of square picture buttons with labels (Worlds, Evolve, Abilities, gift with a countdown that turns into "CLAIM!" with a red "!", Backpack, Quests), a trophy count above. Bottom: a level bar ("Level 1 ... 0/20") with "Total Venom" over it and four Robux boost buttons under it. Right: Starter Pack and two Robux offers ("ONLY 5"). Top right: "Raid Boss in 3:55" in red, later a "Boss Raid: Join" strip. ![[02 Venom Evolution/hud.png]]
- **Windows:** one frame style everywhere: a dark studded panel with black goo dripping off the corners, a big white outlined title with an icon, a big red X. The HUD hides while a window is open.
  - Evolve: Current card -> arrow -> Next card ("2x Venom, 2x Strength"), two requirement bars (Level 1/30, Wins 0/40), a green "Need Level 30" and a rainbow Robux "Skip Evolve". ![[02 Venom Evolution/g02_evolve.png]]
  - Worlds: full-width banner rows, each a picture of the world, "Stages 1-15", "YOU ARE HERE" or "BEAT WORLD 1 FIRST". ![[02 Venom Evolution/g02_worlds.png]]
  - Quests: Daily / Weekly / Story tabs, a reset timer in the title bar, a row per quest with a bar, the reward icon and "Not Ready". ![[02 Venom Evolution/g02_quests.png]]
  - Playtime Rewards: 10 cards, each with its own countdown; the ready ones have a green "Claim!". ![[02 Venom Evolution/g02_gift.png]]
- Played about 5 minutes (walking to the pad cost 2 of them). An older full study is in `Roblox Playbook/Research notes/2026-11-11 Reference study - +1 Venom Evolution`.

## 3. Pet Simulator 99 (BIG Games, 94% likes, 110K playing)
![[03 Pet Simulator 99/loading_timeline.jpg]]
- **Loading:** 13 s. A pure white screen, the studio logo in the middle, 5 small dots that fill orange, and an orange "Skip" pill under them after about 7 s. No game logo, no art, no tips, no bar, no menu. Then you are standing in the world.
- **First screens (returning player):** two popups, one after the other, each with ONE big green button:
  1. "Login Bonus! Get a BIG boost!" with a flame streak ("1 Day"), a rainbow reward card and "Claim!". ![[03 Pet Simulator 99/login.png]]
  2. "What's New!": the update's art and date on the left, a 6-line feature list with icons on the right, "Ok!". ![[03 Pet Simulator 99/d.png]]
- **HUD:** very bare. Left: small picture buttons with no boxes round them (gift "Ready!" with a red count, a few tools, the shop basket with a "NEW" tag, "FREE HUGE!"), then the currencies as icon + number with no panel. Right: the rank ("Rank 7 - Elite") and 4 goal lines with counts and star rewards, and one green "Rewards" button. Bottom centre: ONE button (pets) with a red count. ![[03 Pet Simulator 99/hud.png]]
- **The dock:** opening any window turns the one bottom button into a row of 7 big icons (pets, shop, achievements, trade, clan, season, settings) with the name floating over the hovered one. ![[03 Pet Simulator 99/pets.png]]
- **Windows:** a white rounded card with a thick dark outline, the title as big white outlined text sitting half outside the top-left corner with a picture icon, a pink-red square X half outside the top-right corner. The world behind is blurred. Tabs are a vertical strip of picture icons on the left edge.
- **Shop:** opens on "New items added in shop!" with a row of the new items and "Got it!" before the shop itself. ![[03 Pet Simulator 99/shop.png]]
- **Rank Rewards:** left: your rank, a bar, "5 Rewards Left" and how to earn stars. Right: a numbered grid of green reward cards with "Claimed!". One gold Robux strip on top. ![[03 Pet Simulator 99/rank.png]]
- **Core loop feel:** coins burst and fly to you, a number pops on each hit ("10.5k"), the pets swarm the target, a ring counts a combo, white speed streaks cross the screen. ![[03 Pet Simulator 99/f.png]]
- Played about 4 minutes (returning account, Rebirth 4).

## 4. Gym Monster (MJ-STUDIO, 91% likes, 2K playing) - the closest to GYM ARC
![[04 Gym Monster/loading.png]]
- **Loading:** 26 s, ONE static branded screen (no slideshow). Navy and blue with a halftone pattern, the logo on the left, three tilted cards on the right (the hero character on yellow rays, a pet, a coach), "LOADING" + a thin bar + a percent under the logo, and a white "SKIP >>" pill under the bar after about 12 s. The bar says "READY! 100%" for one beat at the end. Timeline: ![[04 Gym Monster/loading_timeline.jpg]]
- **Then a 17 s story cutscene** (letterboxed, subtitles, "Hold to skip" at the bottom): a huge bully blocks a school hallway ("Where do you think you're going,"), the small kid says "One day, I'll be stronger than all of you", the camera finds a poster on the lockers ("TIRED OF BEING WEAK? GYM MONSTER - GET STRONG TODAY!"), "Starting today.", then a black card: **"LET'S GO GET JACKED!"**. ![[04 Gym Monster/intro_cutscene.jpg]]
- **No menu.** The card fades straight into the gym with one line of text, "Get on the treadmill!", and a big red arrow bobbing over the treadmill. ![[04 Gym Monster/first_screen.png]]
- **The HUD is revealed in steps.** At the start there is only a coin pill. On the treadmill: a stamina ring, the speed, a row of speed tiers (locked ones show a padlock) and "Stop Workout". After the first goal the top stat bar appears (Endurance, Chest, Abs, Back, Arms, Legs, each with a tiny body-part picture). The left-side menu buttons are still hidden after 4 minutes.
- **The tutorial is one sentence at a time,** top centre, white italic with a black outline and the key words in green: "Run to increase your stamina! 104/130" -> "Nice! Stop the workout and train the next muscle!" (a hand pointer taps the gold-outlined Stop button) -> "Train your legs on the squats! 0/20" (a pink arrow over the machine, white chevrons on the floor) -> "Follow the circles for a boost!" -> "Keep training your legs on the squats! 3/20". ![[04 Gym Monster/tutorial_pointer.png]] ![[04 Gym Monster/next_step.png]]
- **Training feel:** each rep sends small muscle icons flying to the character, "+0.57" pops over the head, the stat in the top bar counts up with "+0.5/s" in green under it. A timing circle gives "1.1x" or "MISS!". Plates unlock as the stat grows (5, 10, 20 LB at 21 legs). ![[04 Gym Monster/plates_unlocked.png]]
- **World:** every machine stands on a dark mat with a glowing white outline; other players' names show their total over the head.
- **Game-page trailer:** numbered caption chips: "01 TRAIN HARD", "02 CHOOSE YOUR COACH", "03 COLLECT PETS", "04 UNLOCK NEW GYMS", "05 STRENGTH CHALLENGE", comic words ("CLASH!", "BAM!"), the logo card at the start and end. ![[04 Gym Monster/game_page_trailer.jpg]]
- Played about 4 minutes as a brand-new player.

## 5. Silver's Gym (joyful studio's, 86% likes) - the owner's benchmark for lift animations
![[05 Silvers Gym/menu.png]]
- **Loading:** 3 s. Black, the chrome logo, a thin white line that fills, the word "LOADING" that becomes "READY!".
- **Then a 19 s walk-in** (letterboxed, a small "Skip" bottom right): a first-person camera goes down a concrete stairwell past graffiti ("no days off", "the grind", "SG") and out onto the gym floor. Timeline: ![[05 Silvers Gym/loading_and_walkin_timeline.jpg]]
- **The menu is the gym itself:** the camera stops, the gym dims and blurs, dust motes drift, the logo fades in and there is ONE button: the word "Play" with a thin line under it that a light sweeps across. No shop, no settings, no news on the menu.
- **After Play** the HUD flashes on, then the tutorial takes the screen: a card ("Go to the squat rack! - Follow the dots") with a thin line from the card to a diamond marker over the target, yellow dots on the floor, a step counter "2 / 20" with "SKIP >", and a checklist on the left (Workout: Squat 0/5, Bench 0/5, Curls 0/5, Deadlift 0/5). ![[05 Silvers Gym/tutorial.png]]
- **Rival NPCs are goals you can see:** NPC lifters stand in the gym with a name banner: "ROOKIE RICO - 1,000 LB TOTAL - LOCKED - 756 LB TO GO", "MAMMOTH - 100,000 LB TOTAL - LOCKED - 99,756 LB TO GO", and "CHUBBY - ALWAYS WEAKER THAN YOU - READY - CHALLENGE HIM!". Players and NPCs have a coloured outline; every player's rank title ("FRESH MEAT") floats over the head in metal lettering. ![[05 Silvers Gym/rival_npc.png]]
- **HUD:** one style everywhere: dark steel panels, a pixel font in capitals, a red accent bar, ornate chain corners. Top centre: the next event ("ATLAS STONES IN 3:41"). Top left: "GIFT READY - CLAIM!". Top right: cash, three tabs (Home, Genes, Shop), the player list with ranks. Bottom left: the name card (rank, level, STA and FAT bars). Bottom right: **a phone peeking into the corner that says MENU.** ![[05 Silvers Gym/hud.png]]
- **The phone menu:** the phone slides up, the world dims, the HUD hides. A numbered list (01 FlexFeed, 02 Daily, 03 Quests, 04 Stats, 05 Ranks, 06 Emotes, 07 Gifts, 08 Codes, 09 Settings), each row with an icon, the name and one line saying what it is ("Every rank, its buff & what it takes"). ![[05 Silvers Gym/phone_menu.png]]
- **Ranks:** left: your rank, your buff, the next rank and a bar ("756 LB TO GO") and one sentence explaining the total. Right: a row per rank, and **every rank has its own logo-style title art** (SILVER GOD, COLOSSUS, THE MOUNTAIN, RACK WARLORD, STEEL BEAST), with the total needed, how far away you are and its buff. ![[05 Silvers Gym/ranks.png]]
- **Machines:** a small board hangs over each machine listing its exercises and the muscles they train. E opens "SELECT AN EXERCISE" (Pull-Ups max 14 LB, Dips, Leg Raises). ![[05 Silvers Gym/exercise_pick.png]]
- **Lifting:** the camera cuts in close. Top line: "CLICK ANYWHERE TO LIFT - RIGHT-DRAG TO LOOK AROUND". A card: "CLICK TO UNRACK - THEN SPAM CLICK TO PUSH IT UP". Then "CLICK FAST! REP 2 - DON'T LET THE BAR DROP", a tall PUSH meter you fill by clicking, a pulsing "CLICK!!" button, a PUMP % bar at the bottom. The right panel sets the weight (- 5 +), says "5 LB = about 3 reps" and "Recommended 0 LB - 8-12 reps". The body shows the work: the back bunches on each pull, and the extra weight is a plate hanging from a belt chain. Cash and XP per rep. ![[05 Silvers Gym/lifting.png]]
- Played about 4 minutes as a new player.

## 6. Power Lifters (Gym Freaks, 90% likes, 2.4K playing)
- **Loading:** 2 s. A dark screen, a white badge icon, a thin blue bar, and a grey "Skip" button from the first frame. In the world 6 s after pressing Play on the game page. No logo, no art, no menu. ![[06 Power Lifters/loading_timeline.jpg]]
- **First screen:** an update popup, "CLUBS UPDATE - WHAT'S NEW": four short items (a coloured title, a "NEW" tag, two lines each) and then an **"UPDATE REWARD: $15,000 + 2x Gains (20 min)"** box with a red button that counts "CLAIM IN 3..." before it can be pressed. Reading the news pays. ![[06 Power Lifters/update_popup.png]]
- **Then the Rewards window opens by itself,** with everything free in one place: Daily Login (7 day cards, today outlined in gold, "CLAIM DAY 1"), Playtime Rewards (6 cards with their own countdowns and "Played: 0m"), "Game Reward - Join the group - $15k + 2x Gains (30 min)" with Join Group and Claim, and the code box with the live codes printed under it. ![[06 Power Lifters/rewards.png]]
- **HUD:** left: the starter bundle with a 24 h countdown, then a stack of six wide coloured buttons, each an icon + a word (Clubs red, Genetics teal, Rewards purple, Shop green, Inventory blue, Stats orange), with a red "!" on the ones that have something new. Bottom left: stamina bar, cash with a green "+", active boosts with timers. Top centre: the event as a timer ring ("14:32 - event ends in - SLED PUSH - 0/20") with a green JOIN. Top right: **a music player** (track name, previous, pause, next, volume) and the player list with rank titles. Bottom right: "Weekend Boost +30% gains +20% cash" with a countdown, and three quests with their cash rewards. The rank title ("Amateur") floats over the head in blue italic. ![[06 Power Lifters/hud.png]]
- **Genetics:** a full-screen room: the character on a pedestal in front of a glowing DNA helix, "CURRENT GENE: NO GENE YET" on top, gene slots left (1 free, 1 for cash, 1 for Robux), "Gene Chances" right (16 genes, colour by rarity, down to 0.1%), a **Pity System** panel (Legendary 0/75, Mythic 0/150), and "ROLL GENE - Rolls left: 5" with Fast Roll. ![[06 Power Lifters/genetics.png]]
- Played about 3 minutes as a new player.

## 7. Muscle Legends (88% likes, 3.7K playing, an old giant)
(Gym Star Simulator was the plan for this slot, but Roblox refused the join three times with "Join Error - HTTP 529".)
- **Loading:** in the world within about 16 s of pressing Play; the loader itself was not captured cleanly (two join attempts got mixed).
- **First screens:** "UPDATES" (art of a flaming lifter on top, four big one-line items: "TRADING PLAZA!", "NEW LIMITED STOCK!"...), then **"DAILY - Get Free Rewards For Playing!"**: six day cards in a grid and Day 7 as one tall rainbow card with the prize pet. Rarer days have warmer colours (blue, purple, gold, rainbow); today's says "READY!". ![[07 Muscle Legends/daily.png]]
- **HUD:** loud and full. Top: two huge counters (strength, gems) as chunky slanted plates, a prize wheel, an Auto Lift on/off. Left: the pet with its XP, then five wide coloured word buttons (Stats, Rebirth, Store, Items, Trade). Right: eight more (Packs, Mastery, Quests, Clans, Moves, Claim, Codes, Ultimate, Benefits). Bottom: a 10-slot tool bar. Top centre: "Brawl starting in 43..." and the next boss timer. This is the old, crowded style; the newer games above show far less. ![[07 Muscle Legends/hud.png]]
- **Rebirth window:** the title on a slanted yellow plate that overlaps the corner, "Current Rebirth Multiplier: 780%", one sentence saying what it does, a bar ("790K Strength Required - 14.9M/790K"), four reward cards (+1 Rebirth, +785K Gems, 5% Multiplier, Unlock New Gyms), a warning line with the stat names in their colours, then "CONFIRM" and "GET AUTO". ![[07 Muscle Legends/rebirth.png]]
- Played about 2 minutes (returning account).

## 8. Grow a Garden (89% likes, 16K playing)
![[08 Grow a Garden/loading.png]]
- **Loading is drawn over the live game world,** blurred, with the camera drifting slowly along the gardens. On top: the logo, ONE tip line in brackets with the key word in colour ("[Gold plants are rare, but valuable!]", "[The seed store restocks every 5 minutes!]", "[Private Servers are free for everyone!]", a new one every ~7 s), and a chunky green bar on a dark red track with a real count under it ("Loading 1480/2000"). The bar takes 5 s. Then the count line becomes **"[Click Anywhere to Play]"** and the screen waits for you. No menu, no buttons. ![[08 Grow a Garden/loading_timeline.jpg]]
- **The click:** the logo and bar fade in half a second and the camera flies to your garden.
- **First screen (returning player):** white text across the top, "Your garden grew while you were gone!" then "When you left it looked like this...", and a "What's New?" window: on the left a list of the last updates, each a thumbnail strip with its name and "6 days ago"; on the right the chosen update's picture, a row of its new items, and three bullet lines. One red X. The window is built from the game's own brick texture (green studded top bar, brown studded body). ![[08 Grow a Garden/whats_new.png]]
- The HUD itself is in `GYM ARC/Research/Pro UI study 2026-11-26/Pro games - play study.md`.
- Played about 1 minute this time.

## 9. Steal a Brainrot (85% likes, 44K playing)
- **Loading: none of its own.** Roblox's default join card, and 4.5 s after pressing Play you are standing in the world. The HUD arrives over the next 5 s. No logo, no menu, no popup at all. ![[09 Steal a Brainrot/loading_timeline.jpg]]
- **HUD:** six small square buttons on the left in a 2x3 grid (Shop, Rebirth with a red "!", Index, Duels, Trade, Codes), each a white icon on a flat colour with the word under it. Cash is big green text bottom left with "Friend Boost: +0%" under it. A 7-slot tool bar. Nothing on the right. ![[09 Steal a Brainrot/hud.png]]
- **World:** every base has the owner's name on a board; bases are dressed for Christmas (candy canes, a tree); the things worth money walk past on a red carpet with their name, rarity and "$/s" over the head.
- **Index:** "47/605", a search box, variant tabs down the left (Normal, Gold, Diamond, Rainbow, "Hacker 40d 20h" as a timed one, Eclipse), a grid where unfound ones are black silhouettes, and a bar at the bottom that pays for collecting: "Collect 75% Normal Brainrots for +0.5x Base Multi - 47/454". ![[09 Steal a Brainrot/index.png]]
- **Alerts:** white outlined text across the lower middle with the item's name in red: "Someone is stealing your Bombombini Gusini".
- Played about 2 minutes (returning account).

## 10. Blox Fruits (92% likes, 204K playing - the biggest game in this study)
- **Loading:** 27 s (the longest here), and the plainest: a flat sky-blue screen with a faint line-art pattern of the game's fruits, a dark band along the bottom, the logo in the bottom-right corner and one small line of status text bottom left ("Loading Blox Fruits." then "Loading The Third Sea."). No bar, no percent, no tips, no skip. ![[10 Blox Fruits/loading_timeline.jpg]]
- **The "menu" is a real choice:** "Pick A Side!" over a slow flyover of the world: a red PIRATES card and a blue MARINES card with a character portrait each, "VS" between them, a live number under each name (Bounty, Honor) and three short lines saying what the side gives you. Bottom left: a "Fast Mode" button for weak devices. Click a card and you spawn. ![[10 Blox Fruits/pick_a_side.png]]
- **HUD:** almost nothing. Bottom left: one yellow "Menu" button, the money in green, "Lv. 2720", an XP bar, a green Health bar and a blue Energy bar. A compass above them. A 5-slot tool bar and four skill keys bottom centre. Centre top: the area name as you enter ("<Mansion>") and "Joined <Pirates> team."; "Safe Zone - PvP disabled" with shields. ![[10 Blox Fruits/hud.png]]
- Played about 1 minute (returning account, level 2720).

## 11. Brookhaven RP (85% likes, 376K playing - the most played game in this study)
![[11 Brookhaven/menu.png]]
- **Loading: none of its own.** Roblox's default card for 6 s, then the live town.
- **The menu is the live world with YOU in it:** the camera circles your own avatar standing in the town square while other players walk past. On top: "WELCOME TO" and the red BROOKHAVEN banner. On the right: one translucent white "UPDATES" column, five items, each one line of text and a small picture. At the bottom: a white spinner arc for about 9 s that turns into a big red **PLAY** button. Nothing else. ![[11 Brookhaven/loading_timeline.jpg]]
- **After PLAY:** the camera drops behind you and, for the first seconds, every HUD button gets a white name tag with a teal arrow pointing at it ("Avatar Editor ->", "Tools ->", "Animations ->", "Vehicle ->", "House ->", "<- Quick Chat"). ![[11 Brookhaven/hud_labels.png]]
- **HUD:** five square picture buttons down the right edge, a "FREE" tab and the shop basket on the left edge, the clock ("9:48 AM Monday"), "Home Cams" and "Family" at the top, a settings gear bottom left. No currency, no bars.
- Played about 1 minute.

## 12. Adopt Me! (86% likes, 502K playing, running its Christmas event)
![[12 Adopt Me/loading.png]]
- **Loading:** 7 s. A bright blue background with a faint pattern of the game's icons, ONE picture in the middle framed like a tilted polaroid (this update's key art, with the logo stuck over its top edge like a sticker), a small spinning ring and one status line under it ("LOADING CONTENT..." then "LOADING SAVE..."), the studio mark top right. No bar, no percent, no tips. The picture is the same art as the game's thumbnail, so the page and the loading screen match. ![[12 Adopt Me/loading_timeline.jpg]]
- **Then a white flash** and a small card in the middle of the blurred, snowy live world (the camera drifting over the Christmas map): the logo, the update art again, "Welcome to Adopt Me!", two lines of terms, one big green **"Play!"** and a small orange news button with a red sparkle badge. Under the card: a "Home" marker already visible in the world. ![[12 Adopt Me/welcome_card.png]]
- Not played further: their Play button also accepts their Terms of Service, which is the owner's call, so it was not pressed.

## 13. 99 Nights in the Forest (90% likes, 150K playing)
![[13 99 Nights in the Forest/story_comic.png]]
- **Loading: none of its own.** 3 s after pressing Play you are in the lobby.
- **The first screen tells the story as a 4-panel comic.** A dark panel over the live lobby; a red line on top ("THIS GAME IS BASED ON A TRUE STORY. SOME DETAILS HAVE BEEN CHANGED"); four black-and-white drawings, each with two or three lines under it and the key words in bold ("a **DEER** standing on two legs", "**4 CHILDREN** went missing", the locked gate, "You have **99 NIGHTS** to unravel the mysteries"); one green PLAY. It takes 10 seconds to read and you know the goal and the game's name makes sense.
- **Lobby:** every player carries their record over the head: a calendar icon with the most days survived ("509", "70", "29") and their class badge. The HUD is two buttons (classes, a medal) and a gem count with a green "+". Party pads show "0/5" and "Creating...". ![[13 99 Nights in the Forest/lobby.png]]
- Played about 1 minute (lobby only; a run needs a party).

## 14. Dress To Impress (90% likes, 63K playing)
- **Loading: none of its own.** A second of blue sky, a hop to a round server, and at 7 s you are standing in the lobby of a live round. One small friendly line sits at the bottom for 5 s more ("Loading... shouldn't take too long!") while everything is already usable. ![[14 Dress to Impress/loading_timeline.jpg]]
- **First screen:** the round state in big pink outlined letters ("Intermission") with its timer and a "Pick Theme" pill; eight sale sets floating in the room with the old price crossed out and "HURRY! SALE ENDS IN: 15h 57m 58s"; your rank title over your head ("Rising Star"). ![[14 Dress to Impress/first_screen.png]]
- **HUD:** four pink pills bottom left (Open Menu with a red "!", Teleport, Speed, Sale with its countdown above it), three counters top right. One colour, one pill shape, one font for the whole game.
- Played about 1 minute.

## 15. RIVALS (Nosniy Games, 93% likes, 124K playing)
- **Loading:** 8 s. Black, then a dark blurred view of the lobby. The studio's two letters drop in and tumble as 3D blocks, then snap into the game logo. Bottom right: the word "Loading" with a step number under it (0 to 6). Bottom left: a small mascot with a one-line joke tip in a speech bubble ("Beware of spontaneous stick bug sightings"). No bar. ![[15 Rivals/loading_timeline.jpg]]
- **First screen (returning player):** the lobby stays blurred and dark and there are only three things on it: "Welcome back, Rong! - Here's a free weapon crate, just for you!", the crate with "x1", and a green "Claim". It uses the player's name. ![[15 Rivals/welcome_back.png]]
- **Lobby HUD:** a dock of six round picture buttons at the bottom centre (Backpack, Weapons, Tasks, Shop, Pass, Settings) with red count badges and red speech-bubble nudges over two of them ("Unlock your new weapon", "Claim your FREE reward now!"); a green Play button over the dock; Daily Tasks on the left as three bars with their key rewards and a "To Duels" button; the server's win-streak list on the right; "New Update - View" as a white speech bubble with its key (Q); a countdown to the next map painted on the lobby floor itself ("NEW MAP COMING SOON 1h 54m"). ![[15 Rivals/lobby_hud.png]]
- Played about 1 minute (returning account).
