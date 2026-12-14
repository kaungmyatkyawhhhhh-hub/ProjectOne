# Fix a Bot handoff

## Working preferences

Study the reference and existing scripts before changing the game. Then build, test through the normal interaction on PC and mobile, and record important findings in Obsidian. Use [[Minimalistic Modern]] for graphics, lighting, GUI, sound, animation, tutorial and simplicity. Prefer keeping momentum through reversible work. Ask when a design decision materially changes the scope.

## Current playable

| Stage | Built and tested |
|---|---|
| Garage battery job | Inspect idle and load, replace the battery, prove the lift, then send the loader for the first $420 delivery. |
| Wheel job | Reproduce the pull under load, compare both wheels, replace the left drive, and rerun the same lane for $300. |
| Part handling | First-person click or tap to float a part, smooth follow, clear-floor preview, 90-degree rotation, guided fitting with an actual seated ghost and a visible slide. Touch confirms preview before fitting or placing. |
| Fleet trials | Try two local drops and compare stock tires with the loaner rain kit on the same wet slope. |
| 2D terminal | Press T or tap Terminal after the wheel proof. Bot A handles local and Bot B handles rain. Assign or pause either route. See cash and session route earnings. The wet trial qualifies the $480 rain kit. Start calibration in the terminal and close it. |
| Background work | Local pays $9 per 30 seconds. Rain calibration takes 12 minutes and automatically dispatches the rain bot, which pays $11 per 30 seconds. Delivery and calibration can continue offline. Offline earnings are payable once and capped at 30 minutes per absence. |
| Small shop | Board near the garage door shows both repair requirements and the $450 price. The move brings the player and bots to the expanded property, preserves routes and calibration, and opens the second service dock. |
| Small shop sensor job | Run a parcel, see the beam miss, trim it onto the center mark, then rerun the same test. Both routes can earn during the job. It pays $210 once in the current build. |

Cash benchmark for the ordinary shop-first path is $420 + $300 − $450 + $210 = $480. The sensor job now funds the rain kit without waiting for either route to pay. The terminal points underfunded players to the sensor job. The previous $180 payout left the player $30 short. Older saves that already collected $180 still use the balance they earned.

## Design direction

The player's latest feedback is that a long session should be long because there is fun work to do. They found waiting for the rain kit boring. Treat the $480 gap fix as a specific pacing correction, then playtest what players actually do during the 12-minute calibration. Build an AI uses physical building and upgrading plus a 2D terminal that starts background work. Keep physical diagnosis and placement in 3D, and route assignment, timing, and revenue checks in the terminal. The next design decision is what distinct activity runs alongside calibration. Study that segment before adding more systems.

The garage and shop layout, dock props, and presentation are prototype art. Loader 01 is already a custom modeled asset. The game systems above work as the current playable. Use the free trial and clear unlock cues to explain new mechanics. The prototype uses one shared workshop per server with separate player progress.

## Technical resume

Roblox place ID 81447796850021. Studio saves may be unpublished. Authoritative files are in the Studio place and the working copies under the Codex workspace work directory. Start with loader01_controller.luau, loader01_aim_client.luau, fleet_trial.luau, fleet_terminal_client.luau, workshop_property.luau, dock_sensor_job.luau, and workshop_progress.luau. sensor_dock_studio.luau and small_shop_studio.luau author world geometry.

PC and Galaxy A06 simulator passed the sensor job and terminal flows. Both routes paid while the sensor job was open. A Studio save round trip restored the completed sensor job. The calibration tests used short timers and restored 12 minutes before saving. The $270 to $480 no-wait path and terminal purchase were verified on PC with both routes idle. Rejoin tests used isolated Studio records because live DataStore API access in Studio was disabled. Live cloud persistence awaits a published-session test.

Related notes: [[Robot Repair Shop - First playable]], [[Robot Repair Shop - Game design]], [[Robot Repair Shop - Psychology, design and marketing study]], [[Minimalistic Modern]].

## Stop point and save status

Version 29 is the confirmed Team Create save. The reopened Fix a Bot place already retained the $210 reward and terminal guidance. The temporary StudioProgressSeed was still present, so it was removed before saving version 29. Prior PC playtesting verified the $270 to $480 path. Storm Dispatch is a design proposal.

## Update 14 Dec: first fixes 1 and 2 (Claude)

Saved as Team Create version 31 (StudioProgressSeed was in ServerStorage again, removed before saving; its value was smallShop, cash 480, stage 9).
- **Objective HUD:** `RepairWorkshopController.objective()` sets the Instruction text from state once both repairs are done. Garage: "Move to the small shop: $450" or "Earn $X more". Small shop: sensor job, then wet slope, then rain calibration ($480). It refreshes on cash, tier, WetTried, RainKitOwned and the dock Phase.
- **Cost warning:** in the garage, the terminal's rain row says "Leaves $N. Small shop needs $450" when buying the kit would put the move out of reach.
- **Wet slope waypoint:** the rain row button "Trial needed" became "Show me". It closes the terminal and pulses a mint highlight and a "Click/Tap here: wet slope" tag on `FleetTrials.WetControl`, cleared when WetTried flips true (FleetTerminal LocalScript).
- **Verified:** server Instruction text on the sensor-job state, terminal row text and button color. **Not verified:** the Show me click itself (the test tool can't click), and the other objective texts. Needs a real PC and touch pass.

## Update 14 Dec: Storm Dispatch built (Claude, first pass, needs playtest)

Offered once rain calibration has started (`FleetTrials.RainKitOwned`). Props are in `Workspace.RepairWorkshop.StormDispatch` (west half of the apron, moves with the workshop). Logic: `ServerScriptService.StormDispatch`; card: `FleetTerminal` LocalScript; lever target: AimInteraction (`storm_lever`).
- **Rules (deterministic, not dependent on how fast the player walks):** first lever flip starts the clock. Bypass trip 4 s, covered trip 8 s, return 2 s. Covered lane floods at 5 s. Medicine deadline 12 s. Medicine first: bypass, on time (+$60); Electronics second is forced onto the wet bypass (+$20). Electronics first: covered, dry (+$60); Medicine second is late (+$20). Skipping the second parcel is allowed. One-time, saved in `stormStage / stormFirst / stormSummary`.
- **Why that design:** every order costs the other parcel, so the card choice matters and the world shows why (flood puddle, lane colors, rain, lever lean, crate on the drop pad).
- **Verify next:** blind PC and touch playtest; check rain streak look, canopy and sign readability, card fit on a 360 px tall phone, rejoin mid-job (resumes at the right step).

**Decision (owner, 14 Dec):** placeholder art (garage, shop, dock, Storm Dispatch props, coded GUI, sounds) is fixed at the END of the game build. Until then keep building systems with plain blocks; don't spend time on art polish. Saved as Team Create version 33.

## Update 14 Dec: show, don't tell pass (owner: "just a text reading game of interactions")

Owner direction: use mechanics players already know from other games and everyday life, so they figure it out alone; tutorial super simple; no reading. Saved as Team Create version 37.
- **Follow the arrow:** `GuideArrow` LocalScript puts a bobbing mint chevron plus a 1-word verb (Test, Grab, Fit, Buy, Flip) over the next target. AimInteraction publishes `GuideTarget`/`GuideVerb`. Ground line only when the target is more than 22 studs away.
- **Broken looks broken:** `BrokenFX` makes the dead battery and the bad left wheel blink red with smoke and sparks; new parts pulse green. The tester shows a battery icon (full, then red LOW, then OK) instead of voltage numbers; the roller monitor shows speed bars.
- **Tycoon buy pad:** step on the green `ShopBuyPad` ("SMALL SHOP $450") in front of the board to buy the shop. It is grey with $X / $450 until ready, and the arrow points at it when ready.
- **HUD:** a small top-center pill with 2-4 words plus cash. All server goal lines were shortened ("Test the bot", "Dead battery! Swap it", "Buy the small shop!").
- **Five fixes:** spawn faces the tester; L/R letters on the rollers and the bot; bullseye on the dock stop mark; first-carry cue shows once for 3 s; "SHOP OPEN" pop on arrival.
- **Checked in Play:** start screen, the battery LOW icon, the green spare, the red bad wheel, the buy pad (bought, $720 to $270) and the arrow target. **Not seen:** the arrow itself (Studio screenshots don't draw BillboardGuis), the phone size, the dock bullseye, the SHOP OPEN pop.

**Wheel job simplified (14 Dec):** test drive (with parcel, veers left) → the bad left wheel smokes red → grab the glowing new wheel → fit → test drive again → +$300. The empty run and both roller comparisons were removed (`WheelRepair`). Old saves at stage 6 resume at the swap. Checked end to end in Play, no errors. The two rollers and their code were removed (version 39); the bay screen now says "FIXED!" after the retest.

**Terminal removed for routes (14 Dec, version 40):** Bot A starts earning right after the local trial and never pauses. The rain kit is a green tycoon pad (`RainKitPad`, $480) that appears in the small shop after the wet slope trial; the garage can no longer buy it (this removes the "spent the move money" trap). Calibration shows as a ⚡ charging bar over Bot B (`RouteFX`), and each route payout pops "+$9" / "+$11" over its bot. The terminal is now only the "Bonus job" button for an unfinished Storm Dispatch. Checked in Play: auto-run, arrow to the pad, the pad buy, the charging bar, the button appearing. Not seen: the +$ pop on screen.

**Payouts + dock picture (14 Dec, version 42):** every cash gain bumps the HUD cash counter; gains of $50+ (jobs) also show a big centred "+$X" with the DepotConfirm chime (HUD `LocalScript`). Route payouts stay as small pops over the bot. The dock readout (`DockFX`) is now a bullseye with a laser dot: red and off to the side until centred, mint when lined up, a big check when the job is done. The trim buttons show big ◀ ▶ arrows. The wheel bay screen says "FIXED!" after the retest. The terminal panel and button now start hidden so they can't flash while the world streams in. Checked in Play: trim → mint dot → test → +$210 with the pop; screenshot of the dock looks clear.

**Owner decision (14 Dec): stay 3D.** Borrow the idle loop (bots earn in the background) but keep actions in the world. Owner idea: any menu should be an in-game phone (like the GTA phone), not a plain menu button. First use: the "Bonus job" button becomes the shop phone, and Storm Dispatch arrives as a call or text.

**Owner idea (14 Dec): shop computer.** A real computer on a desk in the shop. Walk up and the screen fills the view. On it: a parts website (order a part → a box arrives at the door to carry in and unpack, like Build an AI deliveries) and hiring a builder to upgrade the property (an original builder NPC arrives and visibly builds over a few minutes, like the Build an AI electrician). Split: the computer is for things you go out and buy or hire; the phone is for things that come to you (calls, bonus jobs).

**Repair queue (14 Dec, from the kid sim):** `ServerScriptService.RepairQueue`. In the small shop, a repair pad sits in front of the back bench with 2 more bots waiting beside it. Each bot has a random fault (dead battery or bad left wheel) shown as a red glow plus smoke; the side hatch is hidden on battery bots so the battery shows. A spare battery and a spare wheel (green glow) sit on the bench. Grab the matching spare (shown in hand), click the bot, +$40 with the big pop. The fixed bot drives out the door and the line moves up, so a bot is always waiting. A wrong part makes the bot shake and the arrow points back to the right spare. The arrow guides the queue only when no other goal is open; the goal text says "Fix bots: $X to go" before the rain kit and "Fix the next bot" after. The queue isn't saved (it rebuilds on join). Checked in Play: the wrong part is refused, 3 bots fixed ($100 → $229 incl. a route pop), no errors. Rejected: legacy Sparkles on the broken part (filled the room). Next: more fault types, and something to spend on (shop computer).

**Shop computer (14 Dec, version 50):** everything you buy now goes through the computer on the desk (`ShopComputerDesk`, click it: "Use"). Server: `ServerScriptService.ShopComputer`, commands `computer_hire` / `computer_rainkit` / `computer_toolkit` through `FleetTerminalCommand`, box opening through `RepairInteraction` ("box_open"). Client: `StarterPlayerScripts.ComputerUI` (desktop with 2 app tiles, BotMart parts site, Hammer & Co builders site, a deliveries panel, one orange callout at a time pointing at the next thing to press, and a HUD delivery tracker under the cash).
- **Hire a builder ($450)** replaces the SMALL SHOP buy pad: a hard-hat builder walks in the front door to the right wall, hammers 6 times (the wall shakes), then the shop opens as before. Goal text: "Hire a builder!" → "The builder is working".
- **BotMart:** Rain kit $480 (needs the shop and the wet slope trial; replaces the RainKitPad, which stays hidden) and Pro toolkit $300 (repair queue pays $60 instead of $40). One delivery at a time: the box drops onto the DELIVERIES pad after 8 s with a bounce; click it ("Open") to fit the part. Goal: "Delivery on the way" → "Open the delivery".
- **Saved:** a paid builder finishes at once on rejoin; paid-but-unopened orders wait on the pad (`data.orders`); `data.toolkit`.
- **Checked in Play:** desktop callout → Builders page → hire → builder at the wall → shop opens; order rain kit → tracker counts 8 s → box on the pad → open → rain kit owned and charging; toolkit → pay $60. No errors. **Not checked:** rejoin with an unopened box, phone size of the computer screen, a real mouse click on the Hire/Order buttons (clicked the tiles by mouse, fired the buy commands directly).

**Kid-friendly pass (14 Dec, version 52), from the Build an AI study + kid sim:**
1. **Computer checked:** real mouse clicks work on Hire/Order; readable at landscape phone size (scale 0.68). Kid sim: the computer path kept fewer kids than the old pad (18% vs 24% at 10 min), so the computer now **opens straight on the page you need** (Builders when you can afford the shop, BotMart when the rain kit is next).
2. **Graded repairs** (`RepairQueue`): after each queue fix a card floats over the bot with FIXED ✓, FIRST TRY ✓/✗ (no wrong part), FAST ✓/✗ (under 12 s; the clock restarts when you come back after 20 s away), then ★★☆ and the pay. 3★ ×1.5 ($60), 2★ ×1.1 ($44), 1★ ×0.85 ($34); toolkit raises the base.
3. **Route breakdowns** (`FleetTrial`): after Bot A's 3rd route, each route has a 1 in 3 chance to stop halfway with a red glow and smoke, earning nothing until you click it ("Fix", +$25). Goal: "Bot A broke down! Fix it".
4. **Rival line** under the goal pill: "#5 in town · Rusty Repairs is $50 ahead" by lifetime earnings (`data.earned`, saved; spending doesn't count). Rivals: Rusty Repairs $900, Bolt Bros $2,500, Gearhead Garage $6,000, Mega Mechanics $15,000. Passing one pops "You passed Rusty Repairs!" with the chime. The input hint moved down under it.
5. **Shorter waits:** rain kit charge 12 → 4 min; Storm Dispatch times all halved (deadline 6 s, flood 2.5 s, bypass 2 s, covered 4 s, return 1 s).
- **Checked in Play:** 1★/2★/3★ pays, the card's text, the breakdown (red bot on the road, goal text, fix +$25), the rival line and pass pop. No errors. **Not seen on screen:** the grade card itself (my screenshots kept landing after it vanished; its contents were read live), the storm at the new speed.
- **Kid sim (10-min stay, median patience):** v50 18% → v52 29% (7 s patience 4% → 9%, 16 s 40% → 54%). The gain comes from the shorter storm and charge; the sim barely models the grade and rival, so their effect is unmeasured until a real playtest.

**First job, phone, things to buy (14 Dec, versions 55-56):**
1. **First job:** the send-off drive is 2.4 s instead of 6 s. While carrying the battery, its see-through outline now always pulses in the slot (the floor preview that followed the mouse is gone; touch players who tap the floor still see it).
2. **Phone** (`StarterPlayerScripts.Phone`, replaces the FleetTerminal text card, which is now disabled): Storm Dispatch rings the phone only when it is the current goal ("Answer the phone!"). Dispatch is calling → Answer → two big picture buttons (💊 MEDICINE "Super urgent! Fast road, gets wet" / 📺 TV "Must stay dry! Covered road, slower"), then "Go flip the lever". The second call: SEND IT / SKIP. Ignored for ~18 s it tucks into a phone button with a red badge; **P** opens it on PC (the mouse is locked in first person, so the button alone can't be clicked).
3. **After the rain kit** (BotMart, now 4 cards): Helper bot $900 (a drone by the shelf fixes the waiting bot for $20 when you've left the line alone 20 s) and Turbo routes $1,800 (routes pay double, offline too). Goal line names the target ("Helper bot: $700 to go"); the arrow points to the computer when affordable. Saved as `data.helper` / `data.turbo`.
4. **Blind-kid text fixes:** "Fix bots: $X to go" → "Rain kit: $X to go" / "Helper bot: $X to go"; the rival line says "Beat Bolt Bros: $1000 more".
- **Checked in Play:** the phone ring, Answer, both choice screens by real mouse click, P key, lever + ~3 s shuttle (+$60), helper order → box → drone fix (+$20), turbo order → $18 route, the 4-card BotMart page, the new goal and rival text. No errors.
- **Studio test note:** `user_mouse_input` coordinates are in GUI space (below the top bar) for ScreenGuis without IgnoreGuiInset; click at AbsolutePosition, not screenshot position.
- **Kid sim:** see [[2026-12-14 Fix a Bot - Impatient kid simulation]] (v55 section).

**New customers (14 Dec, version 57):** every 3 fixes (player or helper) a new customer kind unlocks: Pizza, Ice cream, Police, Mail, Farm, Taxi, Party, Chef, Fire, Music, Rocket, King bot. Each is the normal bot with a prop on the roof (`KINDS` in `RepairQueue`). On unlock: HUD pop "NEW CUSTOMER: Pizza bot!" (workshop attribute `NewCustomer`), and that bot joins the line next. After that, 60% of new bots are one of the unlocked kinds. Fixes are saved as `data.fixes`; `RepairQueue` attribute `NextCustomerIn`. Also fixed: the phone no longer pops "All delivered" on join for an old storm (only when a storm just finished). Checked in Play, no errors.

**Early quit spots (14 Dec, version 58):** the wheel job opens by itself 1.5 s after the first payout (`deliver()` calls `wheel.act(player, "wheel_ticket")`). Battery goal: "Dead battery! Grab the new one". Builder: 3 hammer hits, faster walk (~3.7 s). Dock: the goal follows the state ("Test the dock sensor" / "Move the dot onto the target" / "Test the sensor again"), and in Adjust the arrow points only at the trim button that helps (`Trim` attribute). Checked in Play.

**Computer moved (14 Dec, version 59):** `ShopComputerDesk` moved from the left wall (-15, 7.5) to the front-right corner (13.5, 12.6), facing into the room (old pivot saved in its `OldPivot` attribute). Nothing in code uses the desk's position. Checked in Play: the arrow points to it, the builder path is clear, and the shop opens in 3.8 s. `ShopBuyPad` stays put: `BuyPads` still makes it the old walk-on "SMALL SHOP $450" pad before the shop opens (a second way to buy the shop, skipping the builder).

**Big job timer (14 Dec, version 61; plan: "2026-12-14 Fix a Bot - Plan - Big job timer"):** new ModuleScript `ServerScriptService.BigJob`. After the small shop opens, a giant bot (BotA ×2 + a ×2 customer prop) sits on a lift by the main room's left wall (where the computer used to be), with two orange robot arms and a wall screen above it. Click it to start; it runs 2/4/6/10/15 min (pays $300/600/900/1500/2250, then +$250 each). At 45% left a hose pops off: the timer runs at half speed until clicked. It keeps running while away (offline time counts at full speed, no hiccup offline). Done: the phone buzzes "Big job done!", click it to collect, the giant rolls out the front door and the next one rolls in. HUD line under the rival line ("Big job: m:ss · keeps going while you're away" for the first 20 s). Saved in `data.bigJob`. Checked in Play: start, hiccup + fix, done while offline, collect, phone, pop; no console errors.

**Invisible queue bots fixed (14 Dec, version 64; owner screenshot):** the waiting bots in the repair line (and the giant bot) are clones of `FleetTrials.BotA`. FleetTrial makes BotA see-through while the fleet scene is hidden, so bots cloned at that moment came out invisible: only a hatch and a sign floated there. Every BotA part now has a `BaseTransparency` attribute (its real look, set in Edit), and `RepairQueue.newBot` and `BigJob.makeBot` reset each part to it. Checked in Play with the template hidden on purpose. Rule: never clone a scene object that another script may be hiding; reset the clone's look from a stored value.

**Locked giant teaser + "Big job done" notification (14 Dec, version 67):**
- Before the small shop, the first giant bot sits on its lift by the left wall (not clickable, no timer), with "GIANT BOT JOBS / OPEN WITH THE SMALL SHOP" on the wall screen (`BigJob.tease()`). When the shop opens it becomes the real Big job. The kid sim (`Fix a Bot - Calc/teasersim.py`) calls this about neutral (+1-2 points for impatient kids, -1-3 for patient ones). It can't measure the pull of a goal you can see.
- `SpawnLocation` shrunk from 12x12 at (-6, 2) to 6x6 at (-4, 0), because new players spawned inside the giant bot. The old size and position are in its `OldSize`/`OldPosition` attributes. Kids now spawn by the bench (the first job).
- New Script `ServerScriptService.BigJobNotify`, plus Roblox's official **OpenCloud** package (asset 16584168800) in ServerScriptService. When the kid leaves mid-job, the finish time goes into a MemoryStore sorted map (`BigJobDoneV1`). Every running server checks it each minute, claims the due ones and sends them. Rejoining removes the entry. When a Big job starts, the client shows Roblox's opt-in prompt (13+ only, at most once per 30 days).
- **Off until the owner sets it up:** in the Creator Dashboard (Engagement > Notifications), create the string `Your {botName} is fixed! Come collect your ${pay}.` and paste its Asset ID into `MESSAGE_ID` at the top of `BigJobNotify`.
- **On since version 68:** `MESSAGE_ID` = `a7af89bd-1085-3a40-9f3a-4b4b8e0170d3` (owner, 14 Dec). A test send from Studio reached Roblox and came back with 400 FAILED_PRECONDITION, "not opted in" (the owner's account never turned notifications on), so the API path works.
- Roblox limits: only opted-in players aged 13+, 1 per day per player, 100+ visits, delivery not guaranteed, and a game server must be running when the job finishes. The claim/queue logic was tested in Play with a test map; the real send can't be tested in Studio.

**First 2 minutes fix (14 Dec, version 70; sim `Fix a Bot - Calc/first2min.py` + `wherequit.py`):**
- Before: no single big hole. Each step before the rain kit lost 3-5% of kids, the worst being the walk to the computer, the delivery wait, the first test, the wet slope and the send-out. Kids who reached the rain kit stayed.
- Built:
  1. Walking within 9 studs of the computer while the goal is on it ("Hire a builder!" / "Order the …") opens it (`ComputerUI.autoOpen`). Closing it only re-arms after walking 12+ studs away.
  2. Delivery 8 s → 3 s (`ShopComputer.DELIVERY_SECONDS`). This also speeds up the later computer buys.
  3. Wet-slope slip 5.7 s → 3.2 s (`FleetTrial.wetTrial`).
  4. The "Start the big job!" goal now comes after the rain kit. It had been jumping ahead of the dock, the wet slope and the rain kit as soon as the shop opened.
- Tried and dropped (no gain in the sim): landing the box next to the computer, and moving the dock job after the rain kit.
- Sim, typical kid (patience 11 s): still playing at 1 min 67% → 70%, at 2 min 45% → 52%, at 10 min 44% → 51%. Very impatient (7 s): at 2 min 18% → 26%.
- Checked in Play: the computer opens by walking up (1 s), the wet slope takes 3.3 s, the box lands in 3.1 s. No console errors from our code.

**Placeholder list for the art pass (14 Dec):** the giant bot, lift, robot arms and big-job wall screen, the 12 customer roof props (plain parts), the phone (emoji, plain frames), the helper drone (a teal ball), the grade card, the computer screen (emoji icons, plain cards), the block builder, the cardboard box, the guide arrow (verb label + chevron bars, `GuideArrow`), the thin mint target outlines (`RepairTargetOutline` Highlights), the green spare glows, the ⚡ charging bar, the +$ pop text, the dock bullseye rings, the buy-pad SurfaceGui text, and the repair-queue bots (recoloured BotA clones).

**Owner observation (14 Dec):** since Claude started influencing Roblox devs, lots of new games look like 2D mobile idle simulators (menus instead of a world). Fix a Bot should stay a 3D hands-on game: do things in the world, keep 2D screens rare.

## Next prototype: Storm Dispatch (original proposal)

Design proposal. Prototype this before adding more jobs or lengthening any timer.

When rain calibration starts, the terminal offers an optional Storm Dispatch job. A short shower cuts off the front pickup lane and two parcels are waiting. The sealed medicine parcel is urgent and can take the fast exposed bypass. The electronics parcel must stay dry and can take the slower covered detour. The temporary junction can open one lane at a time. Running medicine first meets its deadline. Running electronics first guarantees it stays dry while the roofed lane is still clear. Show those tradeoffs before the choice, then explain the outcome on arrival. Put the two parcel tags and the two paths on a single terminal card. Players choose which parcel to send first, then walk to the apron and flip one marked junction lever to open the path they picked. They can watch the dock shuttle follow their decision and see why the result happened. Use the dock shuttle for the job. Leave both fleet bots on their normal schedules.

Aim for a first run of 3–5 active minutes with one route decision and one meaningful physical interaction. Offer the remaining parcel as an optional second delivery, using the changed lane so the player applies what they just learned. Let players leave early, return later, or skip the job outright. Aim for a distinct first rain-route delivery once calibration finishes: show the real route crossing the slope and the first payout. Keep the job reward modest and one-time in the first prototype. Set it after an economy run.

The terminal can offer one card under the calibration countdown: Storm Dispatch, a one-line reason to act, and a Start button. The map is a small two-route diagram with clear blocked/open states. The road carries the same two route labels and the junction glows only when it is the next meaningful action. Support touch with full-size choices and report the parcel outcome on the same card. The screen makes the decision legible; the world shows its consequence.

Playtest without coaching. Ask players what choice they made, what changed because of it, and what they did when the job ended. Watch for misclicks, time spent waiting with nothing wanted to do, and whether the route decision is obvious from the first screen. If players take the interesting actions and still wait around, shorten calibration based on that playtest instead of adding filler.

## Creativity and UI guidance for Claude

Use [[Minimalistic Modern]] and treat each screen as a tool the player uses at a specific moment. Start from the decision and the emotion. Sketch three different ways to express it before choosing a layout. For Storm Dispatch, consider a dispatch ticket, a tiny route card, and a map over the full screen. Prefer the small route card if a newcomer can explain the tradeoff in one glance.

Give each screen one visual focal point and one primary action. Show a consequence beside the choice that creates it. Reuse the workshop's dark surfaces and mint action color, and reserve amber for a real obstruction. Animate a thing only when something changes, such as a lane reopening or a parcel arriving. For loading, provide one honest progress cue and an immediate handoff into a scene with a visible first action. For mobile, try the smallest supported landscape viewport first and test with touch input. Remove any element that fails to help the player decide, act, or understand the result.




## Visual references

### Actual game — Garage screenshot

Captured from the playable Fix a Bot build in Roblox Studio.

![[Fix a Bot - Garage reference.jpg]]

### Storm Dispatch — GUI mockup

Concept for the proposed terminal screen.

![[Fix a Bot - Storm Dispatch concept.png]]

## Familiar mechanics, new decisions

Start with interactions players already understand from widely played games or everyday life. Reuse conventions such as aim and click, tap to select, ghost previews, marked sockets, and levers that visibly open gates. Teach the first use through one visible cue and an immediate response. Put the originality in the decision and what happens afterward. In Storm Dispatch, opening a lane with a lever is familiar. Deciding which parcel gets the first trip is the new challenge. Test with a newcomer and watch where they click before offering help.

## First-time player simulation

Desk simulation of the current Studio scripts and the proposed Storm Dispatch flow. These are predicted confusion points, not observed player results. The entries below are design changes for Claude to prototype.

| Moment | What could confuse a new player | Use a familiar cue or interaction |
|---|---|---|
| First look and lift test | The player sees a bot, bench, tester and parcel but may click the bot first. The voltage reading may look like the objective is already complete. | Spawn facing the marked tester. Start with one verb, Test lift. After the stutter, show a healthy idle bar and a load bar under the minimum. Point the next marker at the spare battery. |
| Battery pickup and fit | A mouse player may hold the button. A touch player may think the first tap on the slot failed. The floor ghost and slot ghost can look like competing targets. | On first pickup, briefly say Click once to carry or Tap once to carry. At the slot, show only the seated silhouette and rails. On touch, change Preview to Tap again to fit as soon as the ghost appears. Keep the first lift retest on the same marked tester. |
| First paid delivery | The player may follow the bot and miss the new wheel ticket, or think they have to click the depot again. | Let the arrival sound and the +$420 receipt confirm payment, then give the wheel ticket a New job marker that remains until accepted. |
| Wheel job and proof | Left is ambiguous when viewed from the front. Two RPM values alone can feel like a math problem. | Mark each roller and its matching wheel with L or R, then pair the readings with Slow and Normal. After fitting, point back to the same lane control and say Retest under load. |
| Both repairs done | Three new destinations compete for attention: property board, fleet controls and terminal. Starting the rain kit in the garage can spend the money intended for the move. | Give the main objective a quest-style checklist: two repairs checked, $450 ready, then Move to small shop. Make the terminal a secondary option. Before a garage rain purchase, show the post-purchase balance and what remains for the move. |
| Small shop arrival | The player lands in a bigger room with little evidence that their fleet transferred. The dock may look decorative. | On arrival, show a brief delivery-style receipt: Shop open, fleet moved, new dock job. Put one persistent work-order marker at the dock. Keep route status visible in the terminal. |
| Sensor job | Trim can read as adjust randomly until green. It may be unclear what the beam should hit. | Put a visible bullseye on the stop mark. After the miss, hold the beam in place and label it Beam is right of center. The left/right controls behave like familiar arrow nudges. When centered, point to the same Parcel test button. |
| Rain kit prerequisite | The player can have $480 yet still see Trial needed, with no obvious way to find the trial. They may also think closing the terminal stops calibration. | Make Try wet slope a single actionable waypoint that closes the terminal and marks the physical test. After the test, return the focus to Start calibration. Once started, show Runs in background and an optional Storm Dispatch card in the same panel. |
| Storm Dispatch choice and lever | If the evidence only says fast versus slow, the player may not understand what each parcel risks. After choosing, they may expect dispatch to happen automatically. | Label the parcels Urgent and Keep dry with icon plus text. Show a one-line consequence per choice. The chosen route becomes a familiar waypoint. Mark exactly one lever with Open bypass or Open covered lane, then make the gate move and the shuttle follow that route. |
| Storm Dispatch result | The outcome may feel arbitrary, or the player may finish early and wait out the timer. | Show the promised consequence in an arrival receipt, then offer the other delivery only if it changes the decision. Let players leave and return freely. If an unprompted playtest shows idle time after the job, measure it and shorten the 12-minute calibration before adding filler. |

### Branches to simulate and playtest

- Shop first, no passive payouts. The two repairs yield $720. The $450 move leaves $270 and the $210 sensor proof reaches $480. Confirm the route stays clear even with zero earned passive cash. If the wet trial is incomplete, the terminal should explain the prerequisite and point directly to it.
- Rain first in the garage. Spending $480 leaves $240, which is $210 short of the move. Local alone needs 24 deliveries at $9 every 30 seconds to cover the gap. Warn before committing; keep that branch available for players who deliberately want it.
- Touch-first and returning. Tap once to preview and check that the next tap has clear feedback. Return during calibration and check that claiming offline earnings leads directly to one current objective. If calibration finished while away, treat Storm Dispatch as optional, with no loss for skipping it.

### First fixes to prototype

1. Give the wheel-proof-to-small-shop handoff one primary objective and make the purchase tradeoff visible.
2. Replace the rain trial dead-end label with a waypoint to the physical slope.
3. Carry the Storm Dispatch choice from the 2D card to one labeled lever, then show its consequence in the world.

Use a blind PC and touch playtest. For each step record the first click, whether the player found the next action without coaching, and what they thought would happen. Watch for pauses spent searching or doing nothing. Long play should come from making decisions and seeing results.

## Update 14 Dec: Big Garage chapter step 1, v72 (Claude)
Plan: [[2026-12-14 Fix a Bot - Next chapter plan (Big Garage)]]. Three new BotMart items after the rain kit (ShopComputer ITEMS fastlift/paint/helper2, saved as data.fastlift/paint/helper2; RepairQueue.setUpgrades):
- Fast lift $1,200: the line moves 2x faster, fixes +20%; a yellow lift plate with black edges appears under the pad.
- Paint booth $2,600: fixes +25%; a blue arch with paint lamps on the exit path, and bots driving through come out with a colour shine + sparkles.
- Second helper $3,600 (needs the helper): an orange second drone, the drones take turns, help comes after 10 s idle instead of 20; fixes +20%.
- Buy order (goal line, guide arrow, orange callout): helper, fast lift, turbo, paint, second helper. BotMart is now a scrolling 2-wide list of 7 cards and jumps to the next card. The "8 s" delivery text was fixed to 3 s.
- Play test: all three ordered and opened; pay per fix $60 → $108; a real 2-star fix paid $119 and the bot was painted 1.2 s later; the helper drones fixed 12 bots while idle; no new errors. Seed removed, saved v72. Not published.
- Placeholders (art pass): lift plate, paint arch, drone 2. The arch stands over the edge of the Service 02 floor (no collision).

## Update 14 Dec: Big Garage chapter step 2, v74 (Claude)
- **Big Garage $5,500** on the computer's Builders page (shown after the small shop, needs the rain kit). The builder walks to the small shop's side wall, hammers 3 times, the wall disappears and the new room opens. The shop sign says "FIX A BOT / BIG GARAGE".
- New model `RepairWorkshop.BigGarageAnnex` (20 x 32 room right of the small shop, Edit x 33-53; hidden with Layout* attributes like SmallShopAnnex). WorkshopProperty.applyBig / isBig; workshop attribute BigGarage; saved as data.bigGarage (also bigBuilderHired while the builder works).
- **Drone line** in the new room: a second RepairQueue in auto mode (`RepairQueue2`, opts {worktop, name, auto}). Its own two drones fix a bot every 15 s and pay half a fix (with all step 1 items: $54 per bot = about $216/min). Lift plate and paint arch appear there too. Customer kinds follow the main line.
- Goal line: after the second helper it says "Fix bots · Big garage $X", then "Hire a builder!" (the computer opens on walk-up, on the Builders page).
- Play test: hire → room open in 4.5 s, 3 bots waiting, 2 fixes in 32 s, pay $108 on both lines; the save holds bigGarage and a rejoin restores the room and line; no new errors. Seed removed, saved v74. Not published.
- The big empty front half of the room is for step 3 (stuck-arms job). Placeholders: the room itself (copied annex parts), the sign.

## Update 14 Dec: Big Garage chapter step 3, v75 (Claude)
- **Stuck-arms job** (new ModuleScript `ServerScriptService.ArmJob`, folder `RepairWorkshop.ArmJob`) in the front half of the Big Garage, right side (Edit x 47, z 7; gear rack by the side wall).
- A bot rolls in with a yellow arm stuck straight up, glowing red and smoking, with a red gear at the shoulder. 1) Click the arm (`arm_pull`): it swings down and the broken gear pops out onto the floor. 2) Grab a gear from the green rack (`arm_grab`): carried in hand, a green ghost gear shows at the shoulder. 3) Click the shoulder (`arm_fit`): the arm waves twice, "+$X" pops up, the bot drives out the front, the next one rolls in. No text to read.
- Pay = 2 line fixes (2 x RepairQueue Pay; $216 with all step 1 items). About the same per minute as the line: it's a new thing to do, not a better one.
- Controller: allowed/target/matches/act for arm_*, `armJob` forward-declared. Goal "Fix the stuck arm!" until the first arm job is done. Aim: within 18 studs of the bay (or holding a gear) the arrow points at the arm job; the first time it also sends the kid there from anywhere.
- Play test: pull → grab → fit worked, paid $216, the next bot came in Stuck; no errors. Saved v75. Not published.
- Placeholders: arm, claw, gears, rack.

## Update 14 Dec: Big Garage chapter step 4, v78 (Claude) — chapter 2 plan built
- **Buy list:** `ReplicatedStorage.Ladder` (shared by server and computer screen) has 10 items that unlock with the Big Garage: gear press $5k, bigger lift $6.5k, charging wall $8k, arm bench $9.5k, pro paint $11.5k, drone boost $14k, crane $17k, neon sign $20k, night shift $24k, robot washer $28k. Effects multiply: `line` (pay per fix, both lines + arm job), `big` (giant jobs, BigJob.setPayMult), `routes` (FleetTrial.setRouteMult), `offline` (WorkshopProgress.settle). Drone boost halves helper/drone-line wait.
- **Room props** (`ServerScriptService.LadderProps`, rebuilt on each purchase): press, arm bench, chargers on the back wall, striped base under the giant lift, crane over the giant bot, flames on the paint booths, moon lamp over the Big Garage door, wash arch on the drone line exit, neon sign with the player's name ("RONGSHOP'S BIG GARAGE").
- **Factory teaser:** a closed building right of the Big Garage (shutter, red lock light, smokestacks, "🔒 FACTORY" sign). Builders page shows "Factory $60,000 · Coming in the next update", button "🔒 Coming soon". Not buyable.
- **Rivals:** Cog City $25k, Titan Tech $45k, Robo Kings $75k, Omega Works $120k (lifetime earnings).
- Computer: 17 cards in the BotMart list; goal line, auto-open and arrow follow the list in order.
- Play test: all 10 bought and opened; pay per fix $108 → $235; giant job $300 → $635; offline routes 20 runs → $1,244 + $1,521 (2x night shift etc., matches the math); rejoin restores all props; no errors. Fixed in test: the giant job screen kept the old price (BigJob.refresh), the Factory sign faced the wall. Saved v78. Not published.
- Placeholders: all new props and the Factory (art pass).

## Update 14 Dec: chapter 2 kid sims, v79 (Claude)
- Pacing: a buy, rival or giant job every 5-8 min until the last buy (~min 93-108). The gap after the robot washer is for the Factory (next update).
- Busy screen: passive and already-shown pay no longer makes a HUD "+$" pop (player attribute `QuietCash`). Overload for 7-year-olds went from 78 s to 4 s per 10 min, missed key messages from 14% to 1%. See "2026-12-14 Fix a Bot - Chapter 2 kid sims". Saved v79, not published.

## Update 14 Dec: busy screen v3, v80 (Claude)
- The rival "You passed X!" pop now waits while the phone or computer is up (max 12 s). The phone's "Big job done" text waits for a centre pop to finish (player attribute `CentrePopUntil`). Sim: key messages missed by 7-year-olds 0.9% → 0.3%; overload 3.5 s per 10 min. Play test: the rival pop held while the phone was up and showed 0.1 s after it closed. Saved v80, not published.
- Next: the Factory update plan, see "2026-12-14 Fix a Bot - Factory update plan".

## Update 14 Dec: Factory update step 1, v82 (Claude)
- **Factory:** $40,000 on the Builders page, after the Big Garage (`Ladder.FACTORY_PRICE`, was the $60k teaser).
  - Hire: `computer_hirefactory` (ShopComputer.hireFactory). The builder walks to the Factory shutter and hammers it. After ~4 s the shutter is gone and the hall has a bright floor, yellow walkway lines and roof lamps.
  - The sign turns green ("🏭 FACTORY"), and the red lock light becomes a green one.
- **Save:** `data.factory`, with `factoryBuilderHired` finishing on rejoin. Workshop attribute `Factory`, ShopComputer folder attribute `Factory`.
- **+50%:** `Ladder.mult` adds `FACTORY_BOOST` (1.5) to "line" and "big". In the Play test, pay per fix went $235 → $352 on both lines (and the arm job) and giant jobs $635 → $953.
- **Goal line and arrow:** after the robot washer, "Fix bots · Factory $X", then "Hire a builder!". The computer callout points at the hire button.
- **Play test:** hire → open in 3.6 s; rejoin with a paid builder restores it; no errors. Saved v82, not published.
- **Not done yet:** the hall is empty until step 2 (the assembly belt). Don't publish step 1 alone. All placeholders (art pass).

## Update 14 Dec: Factory step 2, v84 (Claude): assembly belt + one big factory
- **Owner idea, built:** the Factory replaces the whole garage. With `data.factory`, LadderProps:
  - hides the old roofs, the inside walls, the front beams and lintels, and the shop / Big Garage marquees;
  - saves each part's look first and puts it back if the Factory is ever reset;
  - builds one tall building (x -17.7..84.7 from the main floor, 22 high): back wall, side walls, roof, a front band with a yellow stripe, pillars, roof lamps, three smokestacks, and a 40-stud sign ("FIX A BOT FACTORY" / "<NAME>'S FACTORY" with neon).
  - The Big Garage and the belt hall are one open floor now. The Big Garage neon marquee name moved to the factory sign.
- **Belt job** (`ServerScriptService.BeltJob`, folder `BeltJob`):
  - A belt runs along the hall's back half, with tunnels at both ends, chevrons showing the way, and 3 bins in front (arm, wheel, head).
  - One bot at a time rides at 1.3 studs/s, with one part missing: its empty spot is red + smoke. The matching bin glows green.
  - `belt_grab` puts the part in the kid's hand, and the spot on the bot turns green. `belt_fit` snaps it on: the light turns green, it pays 3 × line pay (quiet cash, "+$" billboard), and the bot zooms off as the next one rolls in.
  - A missed bot loops through the tunnels.
- **Goal line and arrow:** "Fix the belt bot!" once, then normal. The arrow works the same way as the arm job (near the belt first; the first time, anywhere).
- **Play test:** 3 belt bots fixed at $1,056 each (line pay $352 × 3); a missed bot looped (x 159 → 137); no errors. Saved v84, not published.
- **Fixed in test:** the belt chevrons pointed backwards.
- **Next:** step 3 (Factory buy list + props + 4 rivals), then step 4 (sims). All placeholders (art pass).

## Update 14 Dec: Factory step 3, v86 (Claude): Factory buy list, props, rivals
- **Buy list:** `Ladder.FACTORY_ITEMS` has 12 items that unlock with the Factory: belt speed $30k, part sorter $33.5k, welding arm $37.5k, big conveyor $42k, paint robot $47k, mega crane $53k, second belt $59k, spare-part shop $66.5k, boss office $74.5k, rocket test pad $83k, factory lights $93k, golden factory $104.5k.
  - New effect `belt` (belt pay, `BeltJob.setUpgrades`). The others use `line` / `big` / `routes`.
  - `Ladder.mult` covers both lists.
  - ShopComputer orders them with `afterFactory`, and nextBuy continues through them after the Factory.
- **Belt items in BeltJob:**
  - belt speed: 1.7 studs/s, and the chevrons glow yellow;
  - welding arm: sparks over the belt;
  - paint robot: a pink arch, and fixed bots leave a random colour;
  - second belt: a decorative belt behind the first, with 3 bots riding on looping tweens.
- **Hall props in LadderProps** (factory branch):
  - a sorter with a chute to the bins;
  - a sky conveyor along the whole factory with tweening crates;
  - a gantry crane over the giant lift;
  - part shelves on the hall's right wall;
  - a glass boss office up on the back wall ("BOSS: NAME");
  - a rocket pad front-right, with smoke;
  - party lights across the roof;
  - gold trim: stripe, edge, sign frame, pillars, stack bands, and the sign text turns gold.
  - New props use `fpart(name, size, colour, cf)`, because LadderProps' own `part` takes the CFrame first. That mix-up broke the first test.
- **Computer:** 29 cards (15 rows). The factory cards need the "Factory" attribute ("Unlocks with the factory"). The arrow and goal line follow the list.
- **Rivals:** Mech Empire $180k, Gigabolt $260k, Steel Giants $360k, Bot Lord $500k.
- **Play test:**
  - All 12 bought and opened.
  - Pay per fix $352 → $840, giant job $953 → $1,498, belt bot $1,056 → $5,267, all matching the math. No errors.
  - Saved v86, not published.
- **Next:** step 4, re-run the kid sims on the Factory chapter. All placeholders (art pass).

## Update 14 Dec: click-to-walk + held parts, v89 (Claude)
- **Owner's report:** "it says fix but idk how to fix", and you couldn't tell a battery or wheel was being held.
- **Clicking from far away:**
  - Cause: a click on the arrow's target from more than 9 studs away did nothing.
  - Fix in `AimInteraction`: `resolve(..., allowFar)` + `activate` walk the character there with `Humanoid:MoveTo`, then do the action after `MoveToFinished`.
  - The action has to wait for the walk to end, because a grab fired mid-run was rejected by the server's 9-stud check.
- **Holding parts:**
  - Tutorial battery and spare drive: they now sit at `root * (0, 0.6, -2.1)` with a green Highlight `HeldGlow`. Before, they floated at the mouse pointer.
  - RepairQueue spares, ArmJob gear and BeltJob parts: now welded to the UpperTorso 1.3-1.4 studs in front, with a green glow. Before, they hung off the right hand.
- **Play test:**
  - Clicking the battery from 15 studs: the character walks over and picks it up. The battery is clearly in front of you, and fitting still works.
  - Shelf wheel: held 1.4 studs in front, glowing.
  - No errors. Saved v89, not published.

## Update 14 Dec: two-handed carry pose, v91 (Claude)
- **Owner's ask:** "the roblox character hand holds the item and not just floating item".
- **New `StarterPlayerScripts.CarryPose` (LocalScript):**
  - Who it poses: any character with a `CarriedSpare` / `CarriedGear` / `CarriedPart` child, or the local tutorial carry (phase carrying / wheel_carry).
  - Each frame (Stepped) it overrides the arm joints' `Transform`: shoulders raised 88° and turned inward, elbows bent 12°, eased in and out. Legs keep walking.
  - It runs on every client for every character, so other players see the pose too.
  - The rigs use **AnimationConstraint** joints (avatar joint upgrade), not Motor6D. The script accepts both.
  - The inward turn is nudged every frame until the hands touch the part's sides (it measures the part's width across the shoulders).
  - The camera is LockFirstPerson, which hides your own body, so the arms get `LocalTransparencyModifier = 0` while you hold something (bound right after the camera's render step).
- **Where the part sits:**
  - Server parts (RepairQueue, ArmJob, BeltJob): welded at `UpperTorso * (0, 1.05, -1.55)`, which is between the hands.
  - Thin parts are turned 90° so the hands grip their wide side.
  - Tutorial battery / drive: they follow the midpoint of the two hands.
- **Play test:**
  - Tutorial battery: both hands grip it in the first-person view.
  - Shelf battery and wheel: the hands close in on the part.
  - Putting a part back: the arms drop and hide again.
  - No errors. Saved v91, not published.

## Update 14 Dec: body bends with the camera, v93 (Claude)
- **Owner's ask:** "my character bends when i move my camera up and down so that my hands also move together".
- **`CarryPose` now also bends the body with the camera's up/down angle (pitch, max ±70°):**
  - It turns the **Waist** and **Neck** joints all the time.
  - While holding, the arms take an extra share, so the hands and the part follow your look.
- **Bend shares**, tuned in Play by measuring where the held part sits in the view. Each is a fraction of the camera angle; script attributes with the same names override them live:

  | Joint | Looking down | Looking up |
  |---|---|---|
  | Waist | 0.65 | 0.1 |
  | Arms | 1.15 | 0.6 |
  | Neck | 0.35 | 0.35 |

  - Looking down, the part stays about 10-15° below the view centre.
  - Looking up, it sinks to the bottom of the view. Following fully filled the screen with the battery.
- **Other players see the bend:**
  - New `ServerScriptService.LookPitch` makes the `ReplicatedStorage.LookPitch` RemoteEvent.
  - The client sends its pitch at most about every 0.12 s, only when it changed by more than 2°.
  - The server checks it and sets the player attribute `LookPitch`, and every client bends that character.
- **Tutorial battery:** it now takes the UpperTorso's rotation, so it tilts with the bend.
- **Test notes:**
  - The real first-person camera sits at root + (0, 1.5, 0.5).
  - Hiding the upper arms in first person made the forearms look like stumps, so the full arms stay visible.
- Saved v93, not published.

## Update 14 Dec: hands hold the part, not the forearms, v95 (Claude)
- **Owner's report:** "it looks like we are holding item with the side of our fore arms and not our hand".
- **Forearms:**
  - `CarryPose` now turns the elbows back out: `ElbowOut` = 0.8 × the shoulder's inward turn.
  - The forearms run almost straight ahead: 9° inward, before about 40°.
- **New `ReplicatedStorage.HoldSpot`:**
  - It puts the wide side of a part across, and places the part forward so its back half sits in the hands. The hands are at UpperTorso (0, 1.05, -1.6) and the part's back face goes 0.15 behind the hand centre.
  - RepairQueue, ArmJob and BeltJob all use `HoldSpot.cframe(part, torso)`.
  - The tutorial battery / drive in `AimInteraction` uses the same rule.
- **Bug found while testing:** in first person, Roblox hides everything inside your own character, so the welded shelf spares, gears and belt parts were **invisible to the person holding them**. `CarryPose` now un-hides them (LTM 0), like the arms.
- **Play test:**
  - Shelf battery: both hands hold its ends and the battery icon is visible.
  - Shelf wheel: face-on, with a hand on each side.
  - Tutorial battery: its back half is in the hands.
- Saved v95, not published.

## Update 14 Dec: no floating arms looking down + one job at a time, v99 (Claude)
- **Owner's report 1:** "my arms look like theyre floating when i look down".
  - Cause: the first-person eye sits behind the shoulders, so looking down you saw the tops of your upper arms with no body.
  - Fix: while carrying, `CarryPose` slides the camera forward with `Humanoid.CameraOffset`. The new knob `LookDownCamForward` = 0.8 studs is full at 40° down and zero looking straight ahead. Now the arms come in from the bottom corners of the screen.
  - `MyArmDown` = 1.6 (your own arms, looking down). Held parts follow the posed hands every frame (`HoldWeld` + `HoldSpot.inHands`).
- **Owner's report 2:** "i got teleported to the robot fixing place after i deliver first order and i didnt even get to deliver 2nd order ... phone is ringing at same time".
  - Cause: during the storm delivery, Bot A could break down between parcel 1 and parcel 2. The goal line put "Bot A broke down! Fix it" ahead of the storm, so the arrow and click-to-walk pulled you to the repair spot while the phone rang for parcel 2.
  - Fixes:
    - `objective()`: once a storm job has started (Lever / Running / Between), it owns the goal until both parcels are done.
    - `FleetTrial`: Bot A never breaks down while a storm job is running.
    - `Phone`: the "Big job done" text never buzzes during a storm job.
  - Test: forced a breakdown in the middle of the storm, and the goal stayed on "Answer the phone!".
  - The early tutorial (battery → delivery → wheel) was replayed and checked: one step at a time, no jumps, no phone.
- Saved v99, not published.

## Update 14 Dec: hands-on repairs, Tester clips, wire kit from a sheet, v101-v111 (Claude)
- **Tester art (v101):** Blender Tester from its own sheets (`Fix a Bot - Art/Tester/`, asset 121647826828906). The old Part is an invisible hitbox, the meshes sit in `Tester.Art`. Old copy: `ServerStorage.RemodelBackup.TesterOld`.
- **Clip the cables first (v103, owner: "it connects to nothing and it still runs?"):** `ServerScriptService.TesterClamps`. Grab the red clip, clip it on the red post on the loader, same for black; the Test only runs with both on. The clips go back on their hooks after the test.
- **Real cable physics (owner: "realistic physics"):** `StarterPlayerScripts.CableRope` draws every Beam tagged `RopeCable` as a client verlet rope. Beam attributes: RopeLength, RopeWidth, and ClampKey (Tester only). Rope pieces use the `WireKit.CableSeg` mesh.
- **Three new hands-on repairs (owner: "wheels and battery is so boring", "use mechanics from popular games"):** `ServerScriptService.RepairRigs`, used by `RepairQueue` (`NEW_FAULTS`).
  - **Bolts** (from fix 1): tap each sticking-out bolt to spin it in.
  - **Wires** (from fix 4): plug each colour into its jack (Among Us wiring). A wrong jack zaps.
  - **Wash** (from fix 7): hold the click and sweep the jet over the mud (PowerWash).
  - All three were played to the end in Play: paid, graded, and the bot drives out.
- **Wire kit v2 (owner: "always use the skill roblox-3d-model-from-sheet, so redo ur wire model"):**
  - Made from the ChatGPT exploded sheet `WireKit/sheet_exploded_v1.png` (Gemini's image limit was used up).
  - Pipeline: `trace.py` → `trace.json`, then `build_spec.json`, then `build_wirekit_v2.py` (lathes straight from the traced outlines), then `gate_v2.py`.
  - Gate (`gate/`):
    - Silhouettes: boot 0.957, relief 0.916, pin 0.941, jack top 0.951, grommet 0.938.
    - Red collar region: 0.864.
    - Backfaces: none.
    - 1,518 triangles in all.
  - Asset 125241125557889 is in `ReplicatedStorage.WireKit`. v1 is in `ServerStorage.RemodelBackup.WireKitV1`.
- **Wash click bug found and fixed (AimInteraction `uiTookClick`):** once the Dispatch phone screen had shown, every mouse click came back "processed", so world clicks did nothing.
  - Now a click only belongs to the UI when a button, text box or active frame is under the cursor (the camera is LockFirstPerson).
  - Tested with a real held click: the jet sprays and the mud washes off.
- Also fixed: CableRope crashed on a cable whose ends were gone.
- Seed removed. Saved v111, not published.
- **Not done:** the bolts rig and the Tester clamps are still code-built parts. They should get the sheet pipeline next, like the wire kit.

## Update 14 Dec: realism, real wheel and battery procedures, v113 (Claude)
- Owner: "make our game has the highest realism" (like Build a REAL House / Ground UP! / Fix It Up!). Plan and next steps: [[2026-12-14 Fix a Bot - Realism plan]].
- The repair queue's wheel and battery jobs are now real step-by-step procedures (`RepairRigs` Wheel / Battery):
  - Wheel: lug nuts loosened on the ground, then the jack, the nuts into a tray, the wheel swap, lowering, and star-pattern tightening.
  - Battery: black off first, strap, swap, red on first.
  - Out-of-order clicks spark and cost the FIRST TRY tick.
  - The Fast lift upgrade replaces the jack (fewer steps).
- Both were played to the end in Play through the real remote (wrong-order tries included). Wheel: 2 stars after one wrong nut. Battery: paid, next bot rolled in. No errors.
- Not verified: real mouse clicks on these two (the remote path was used), the phone view, and the helper-drone abort path.
- Seed removed, saved v113, not published.

## Update 14 Dec: impact wrench + helpers do the real procedure, v115 (Claude)
- **Impact wrench** (`ShopComputer` ITEMS.impact, $600, no rain kit needed; BotMart card 3, the other cards moved down one slot):
  - Wheel job: loosen, unscrew and tighten are one click each for all 4 nuts. The gun goes nut to nut, tightening in star order.
  - Bolts job: every bolt in one click.
  - Saved as `data.impact`; reaches the rigs through `RepairQueue` up.impact.
- **Helpers do the real procedure** (`RepairQueue.helperFix`): the drone flies to each next part (`Rigs.next`) and does the same step a player does (`Rigs.act` with no click point). It picks up a half-done job where the player left it. A step that fails falls back to `Rigs.abort`.
- **Play test** (seed: impact + helper):
  - The helper finished bolts, wash, wheel and battery jobs on its own.
  - On the wheel, Loosen went straight to Jack up in one step (the impact wrench worked).
  - Screenshot: the drone over the new battery, with the old one on the floor and the clamps hanging.
  - No errors.
- Not checked: the BotMart card on screen and buying it through the box, and the phone view.
- Seed removed, saved v115, not published.

## Update 14 Dec: harder bots, brakes and motor rebuild, v118 (Claude)
- Two new queue jobs in `RepairRigs`. They unlock in `RepairQueue.NEW_FAULTS`: brakes at 10 fixes, motor at 14.
- **Brakes** (pays 2.6x, FAST under 75 s):
  1. Wheel off (the same steps as the wheel job).
  2. Caliper bolts out into a second tray.
  3. Hang the caliper on a hook (its hose is a real rope).
  4. Worn pads out.
  5. Push the piston back (new pads are thicker).
  6. New pads in, caliper on, bolts in.
  7. The SAME wheel back on, lower, star-tighten.
  8. Pump the brake lever 3x.
  - The red caliper shows through the wheel (Highlight AlwaysOnTop) with smoke, so kids see what's broken.
- **Motor rebuild** (pays 2.3x, FAST under 60 s), on the back panel:
  1. Drain the oil into a pan (oil stream, the pan fills), then the drain plug back in.
  2. Unbolt the cover (bolts into the tray), cover off.
  3. Worn bearing out (glows red), new bearing pressed on.
  4. Scrape the old gasket, lay the new one.
  5. Cover on, bolts in a STAR pattern (a wrong order sparks).
  6. Fill new oil from the can.
- The impact wrench and the Fast lift shorten both jobs, and the helper drone does both step by step.
- Fix: the floor tools and spares only show for the bot on the pad (`Rigs.showFloor`). The waiting bots used to drag them along.
- **Play test:**
  - Both jobs were run to the end through the real remote: motor 2 stars (a wrong bolt was caught), brakes 3 stars.
  - The floor kit is hidden on waiting bots. No errors.
  - The temporary test-only line (brakes and motor only) was removed before saving.
- Placeholder art: the disc, caliper, pads, hook, lever, housing, cover, pan, oil can. They need the sheet pass.
- Seed removed, saved v118, not published.

## Update 14 Dec: bot parts art pass (sheet pipeline), v121 (Claude)
- Owner: "only the robot base looks good rn, the parts of it dont look good, for example the battery pack, the wheels and more".
- Rebuilt with the roblox-3d-model-from-sheet skill: wheel (L and R), battery pack, service hatch, cargo carriage. Files are in `Fix a Bot - Art/ShopKit/`:
  - `sheet_botparts_v1.png`: ChatGPT exploded sheet (Gemini was at its limit).
  - `build_spec_botparts.json`: ChatGPT's numeric spec.
  - `build_botparts.py` (Blender, headless) → `botparts.glb`.
  - `gate_botparts.py` → `gate/`.
- **Each part is ONE textured MeshPart** (a flat colour palette texture). It is swapped onto the old part with `ApplyMesh` + `TextureID` + the old Size/CFrame, so every script (rigs, clone, fade, the red FaultGlow) keeps working.
  - Applied to every copy in the game: 4 bots, the loaders, ServiceBot, the spare wheel and the replacement battery.
  - The originals are in `ServerStorage.RemodelBackup.BotPartsV0`. The import is in `RemodelBackup.BotPartsV1Meshes` (asset 134191451665462).
  - `ServerStorage.Loader01GreyboxBackup` was left as it was.
- **On purpose, unlike the sheet (the game decides):**
  - The battery posts are on the hatch-side face, because the battery job clips the cables on sideways. The black − is at -Z and the red + at +Z, the same as the rig.
  - The battery handle folds flat, so the part keeps its 0.6 height.
  - The hatch hinges are on the -Z end, where it swings.
  - The small sheet hub won over the spec's big hub.
- **Gate:**
  - Wheel front IoU 0.903, wheel side 0.847.
  - The battery, hatch and carriage scored 0.71-0.85. That's because the game fixes their proportions (the hatch is 1.68 x 0.67, not the sheet's shape), so they were judged by eye in Studio.
  - No backface problems. 4,460 triangles in all.
- **Gotchas:**
  - Studio's glb import turns the model 180° about Y (build with blender = (-x, z, y)).
  - `screen_capture` returned a stale frame right after ApplyMesh: take a second angle.
- **Play:** the wheel job runs with the new meshes (old wheel on the floor, new wheel glowing green, the next bot's broken wheel red). No errors. Seed removed. Saved v121, not published.
- **Next:** the repair tools (jack, brake disc, caliper, pads, hook, lever, motor parts, oil pan, oil can, tray). The sheet `sheet_tools_v1.png` and spec `build_spec_tools.json` are ready.
