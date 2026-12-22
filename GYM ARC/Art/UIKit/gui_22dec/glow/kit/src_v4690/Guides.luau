-- Unlock guides and locked menu buttons (prompt 39, 22 Oct; the gameplay plan's "Introduce features slowly"). Every line
-- (15 Dec part 3, ChatGPT review 2 "first 15 min = a mini whole game": supplements + Pump Shop at GS1, trainers at GS2,
-- genetics + auras at GS3 (were GS7 / GS3 / GS7); events GS3 since part 2. Old saves keep their legacy gates.)
-- the players read is here, so the owner can edit it.
--  * Locks: the side menu tiles that open later. They always show; locked = dimmed, grey, a small gold padlock. A tap
--    shakes it and says WHEN it opens and teases WHAT's inside (a toast). When it opens: the padlock pops off, the tile
--    gets the gold NEW glow until it's tapped once, and its guide plays.
--  * Guides: Coach Dex's dialog (the tutorial's box) with 1-3 short lines, then it points at the thing: a menu tile
--    (`tile`: a gold glow + bouncing arrow on it, the rest of the screen dims a little; done when tapped) or a place
--    (`place`: the gold path, a gold marker with its name, and a gold GO TO button that teleports; done when there).
--    A first-time guide finished pays `reward` coins. Each plays once per player (saved); `every` = once per Growth Spurt /
--    per alter instead (a short reminder), only after the guide named in `after` has played.
--  * Rules (GuideClient): never while on a machine, in a posing show, rolling trainers, in a menu or the tutorial; one at a
--    time, the rest queued, at least Gap seconds apart (Big ones BigGap); a SKIP pill; done by itself after Timeout s.
--    Settings "Show Tips" Off = no guides (the locks stay).
-- Conditions (`need`, any ONE of them is enough): spurts = n (Growth Spurts done), level = n (LVL: the average muscle
-- level, the top bar's), reps = n (total reps: the clock for the "a few minutes in" unlocks), heavier = true (a heavier
-- weight unlocked on any machine), ready = "spurt" | "alter" (a Growth Spurt / Body Alter ready now), alterTier = true
-- (the next alter starts a new tier).
-- Places: "Gym:Beach" / "Gym:Pro" / "Gym:Powerlifting" (the gym: its nearest machine), "Tag:<tag>" (the nearest model with that tag:
-- TrainerDesk = the Trainer Agency, ArmWrestleTable, PumpShopCounter), "Stage" (the posing stage), "Coach".
local Guides = {}

Guides.Gap = 120 -- (7 Dec playtime push: minute 5-6 tour pile-up; was 45)     -- seconds between two guides (4 Dec, early-game rework #14: was 30)
Guides.BigGap = 150 -- (7 Dec playtime push: was 60)  -- a big unlock guide (a place or a reward) at most once a minute
Guides.Timeout = 40  -- a guide finishes by itself after this
Guides.StartDelay = 8 -- seconds of play before the first guide (after the menu / a respawn)

-- the side menu tiles that open later (SideMenu ids). `when` is the condition in words; `progress` = show "54% there"
-- toward that Growth Spurt.
-- (prompt 39b, owner: plain, short, like a gym friend talking to a kid; no slogans, no "legend" / "secret", no "...")
-- (owner, 23 Oct: SHOP is never locked: open from the first join, no padlock, no NEW badge, no unlock guide. Inside the
-- Store only a single item may need a level, never a whole tab.)
-- (owner, 12 Nov critic review: "six menus unlock at once after Growth Spurt 1") ONE menu per goal, in Chapter 1's order:
-- POSES at Growth Spurt 1 (the posing show opens), TRAINERS when Benny is beaten (the NEXT GOAL's free roll), INVENTORY after
-- 150 reps (the first items), GENETICS at Growth Spurt 2 (its tip, ChapterTipsClient), CREW at Growth Spurt 3. (`need`
-- keys are OR'd: the later spurt is the fallback for a player who skips the story.)
-- (15 Dec, unlock pacing: ChatGPT simplify plan, owner OK "ok sure do it all except for cutting genes") ONE thing at a
-- time over the first ~70 minutes, by Growth Spurt (~2.5 / 5 / 9.5 / 14 / 17 / 21 / 33 / 70 min with normal lifting):
-- GS1 poses + arm wrestling, GS2 items + gear, GS3 trainers, GS4 daily quests, GS5 crew, GS6 events, GS7 genetics + auras
-- + supplements, GS9 PvP + advanced gear. Locked = hidden (SideMenu.HideLocked, TopBar pills, UnlockGateClient for world
-- prompts); one NEW banner when it opens (UnlockGateClient). `legacy` = the rule for saves from before NewRulesFrom
-- (players who already had a feature keep it). Locks with a `label` and no tile are features (UIBus.FeatureLocked(key)).
-- `silent` = no NEW banner (it opens with another one).
Guides.Locks = {
	{ tile = "Emotes", need = { spurts = 1 }, when = "Growth Spurt 1", progress = 1, tease = "Get on stage and flex in front of everyone." },
	{ tile = "ArmWrestle", label = "Arm wrestling", need = { spurts = 1 }, when = "Growth Spurt 1", progress = 1, tease = "Beat the gym's arm wrestlers one by one." },
	-- (26 Oct: retention) trainers, the strongest hook (15 Dec: GS3, ~9.5 min, the 10-15 min slot)
	{ tile = "Trainers", need = { spurts = 2, legacy = { beaten = "Benny", spurts = 2 } }, when = "Growth Spurt 2", progress = 2, tease = "Hire a coach who lifts with you. Some are really rare." },
	{ tile = "Inventory", need = { reps = 150, spurts = 2 }, when = "a few minutes", tease = "Your shakes and boosts go here." },
	{ tile = "Gear", label = "Gear", silent = true, need = { reps = 150, spurts = 2 }, when = "a few minutes", tease = "Belts, wraps and straps." },
	{ tile = "Daily", label = "Daily workout", need = { spurts = 4, legacy = { always = true } }, when = "Growth Spurt 4", progress = 4, tease = "A new workout every day, a strength goal every week." }, -- (15 Dec: mechanics review 2 words)
	{ tile = "Crew", need = { spurts = 5, legacy = { spurts = 3 } }, when = "Growth Spurt 5", progress = 5, tease = "Join a crew with your friends and win shows together." },
	{ tile = "Events", label = "Events", need = { spurts = 3, legacy = { always = true } }, when = "Growth Spurt 3", progress = 3, tease = "Limited events with their own prizes." }, -- (15 Dec part 2: GS3 ~9.5 min, the Christmas reward at 7-10 min; was GS6)
	-- genetics stays (owner: "except for cutting genes"), only later
	{ tile = "Genetics", need = { spurts = 3, legacy = { spurts = 2 } }, when = "Growth Spurt 3", progress = 3, tease = "See which muscles grow fastest for you." },
	{ tile = "Supplements", label = "Supplements", need = { spurts = 1, legacy = { spurts = 3 } }, when = "Growth Spurt 1", progress = 1, tease = "Shakes and boosts for coins." },
	{ tile = "PvP", label = "Arm wrestle players", need = { spurts = 9, legacy = { always = true } }, when = "Growth Spurt 9", progress = 9, tease = "Challenge real players." },
	{ tile = "AdvancedGear", label = "Advanced gear", need = { spurts = 9, legacy = { always = true } }, when = "Growth Spurt 9", progress = 9, tease = "Better belts and wraps." },
}
-- saves that started before this (16 Dec 2026 00:00 UTC) keep the old rules (`legacy`)
Guides.NewRulesFrom = 1797379200
function Guides.Grandfathered(data): boolean
	local first = type(data) == "table" and type(data.meta) == "table" and tonumber(data.meta.firstJoin) or 0
	return first > 0 and first < Guides.NewRulesFrom
end
-- (prompt 39b) tabs inside menus: always there, locked ones dimmed with a padlock, a tap shows the teaser and never opens
-- an empty page; a menu opens on its first open tab. `key` = "<menu>/<tab>" (the tab's id in that menu's Kit.Tabs).
Guides.TabLocks = {
	{ key = "Inventory/Gear", silent = true, need = { spurts = 2, gear = true }, when = "Growth Spurt 2", progress = 2, tease = "Belts, wraps and straps. Each one makes a lift stronger." },
	{ key = "Inventory/Auras", label = "Auras", need = { spurts = 3, auras = true, legacy = { spurts = 3 } }, when = "Growth Spurt 3", progress = 3, tease = "A glow around your body. Each aura gives a small bonus." },
	{ key = "Inventory/Alters", silent = true, need = { alter = 1 }, when = "Growth Spurt 7", tease = "New skins unlock as you grow. Reach Growth Spurt 7!" },
	{ key = "Physique/Genetics", silent = true, need = { spurts = 3, legacy = { spurts = 2 } }, when = "Growth Spurt 3", tease = "See which muscles grow fastest for you." }, -- (12 Nov: with the GENETICS tile; 15 Dec: GS7)
	{ key = "ArmWrestle/PvP", silent = true, need = { spurts = 9, legacy = { always = true } }, when = "Growth Spurt 9", tease = "Challenge real players." }, -- (15 Dec: with the PvP lock)
}
Guides.TabLockByKey = {}
for _, lock in ipairs(Guides.TabLocks) do Guides.TabLockByKey[lock.key] = lock end
Guides.LockByTile = {}
for _, lock in ipairs(Guides.Locks) do Guides.LockByTile[lock.tile] = lock end
-- a tile's or a tab's lock by its key (a tile id, or "<menu>/<tab>")
function Guides.LockOf(key: string)
	return Guides.LockByTile[key] or Guides.TabLockByKey[key]
end

-- The guides, in the order they're checked. `lines` = Coach Dex's pages (1-3); `tile` / `place` = what it points at;
-- `label` = the name over a place; `reward` = coins for finishing a first-time guide; `big` = counts as a big unlock.
-- (10 Nov, fix prompt part 3: "~20 dialogs in the first 16 minutes. Cut each tutorial/tour step to ONE short line")
-- every guide and tour step is one short line now
Guides.List = {
	-- events
	{ id = "SpurtReady", need = { ready = "spurt" }, big = true, reward = 25, tile = "GrowthSpurt",
		lines = { "You can GROWTH SPURT! Tap TAP TO GROW." } },
	{ id = "SpurtReadyAgain", need = { ready = "spurt" }, every = "spurt", after = "SpurtReady", tile = "GrowthSpurt",
		lines = { "Growth Spurt ready! Tap TAP TO GROW." } },
	{ id = "AlterReady", need = { ready = "alter" }, big = true, reward = 25, tile = "GrowthSpurt",
		lines = { "6'0\"! Tap ALTER NOW: new skin, bigger gains." } }, -- (14 Dec replan: never shown, alters are off)
	{ id = "AlterTier", need = { alterTier = true }, every = "alter", after = "AlterReady", tile = "GrowthSpurt",
		lines = { "New alter tier! Tap ALTER NOW." } },
	-- (29 Oct) the first thing after Growth Spurt 1: the next goal (before the weight tip that waited during the quiet start)
	-- (storyline, 1 Nov) the gym guides play when the gym really opens: Growth Spurt AND its bully beaten (gym = key)
	{ id = "BeachGym", need = { gym = "Beach" }, big = true, reward = 25, place = "Gym:Beach", label = "BEACH GYM",
		lines = { "The BEACH GYM is open! Let's go." } },
	-- (26 Nov bug: the line showed off a machine) machineOnly: never an off-machine guide; on a machine the + glows and
	-- MachineClient's "heavier weight" popup says it (GuideClient saves it as seen)
	{ id = "HeavierWeight", need = { heavier = true }, reward = 25, machineOnly = true,
		lines = { "Heavier weight open! Add a PLATE on the machine." } }, -- (8 Dec: the plate rack, no +)
	-- Growth Spurt 1 (29 Oct, playtest: the next goal first, the BEACH GYM, then the rest one at a time)
	{ id = "Trainers", need = { beaten = "Benny", spurts = 2 }, tile = "Trainers", reward = 25, -- (12 Nov: with its tile's lock)
		lines = { "TRAINERS are open! First roll is free." } },
	{ id = "TrainerAgency", need = { spurts = 1 }, big = true, place = "Tag:TrainerDesk", label = "TRAINER AGENCY",
		lines = { "Roll trainers at the Agency desk." } },
	{ id = "Emotes", need = { spurts = 1 }, tile = "Emotes", reward = 25,
		lines = { "POSES are open! Tap one to flex." } },
	-- (owner, 3 Nov: "remove the posing show coach dex introduction") the POSING STAGE guide is gone
	{ id = "Crew", need = { spurts = 5, legacy = { spurts = 3 } }, tile = "Crew", reward = 25,
		lines = { "CREWS are open! Team up with friends." } },
	-- a few minutes in
	{ id = "Inventory", need = { reps = 150, spurts = 2 }, tile = "Inventory", reward = 25,
		lines = { "ITEMS is open: your boosts and gear." } },
	{ id = "Genetics", need = { spurts = 3, legacy = { spurts = 2 } }, tile = "Genetics", reward = 25,
		lines = { "GENETICS are open: what your body is built for." } },
	{ id = "Spotting", need = { reps = 400 }, reward = 25,
		lines = { "Tip: tap SPOT on someone lifting. You both lift harder." } },
	-- Growth Spurt 2 (prompt 58: no new gym here). (owner, 1 Nov: "remove coach dex introducing the arm wrestling because
	-- its already overlapping the introduction with the cutscenes") no ARM WRESTLING guide: the storyline's bullies
	-- introduce it (Benny at Growth Spurt 1)
	-- Growth Spurt 3 (prompt 58: the Pro Gym moved here from 2)
	-- (owner, 3 Nov: "after beating coral, show directions to the pro gym with an arrow and also a teleport button") urgent:
	-- first in the queue and no gap wait, so it comes right after Coral's defeat and cliffhanger (StoryBusy holds it till then)
	-- (owner, 3 Nov: "before showing directions to pro gym, show them directions to the starter gym trainer agency first
	-- ... roll 10 times ... open the trainers button ... best equip") Coach Dex's trainer lesson after Coral
	-- (CoralTrainersClient runs it; `manual` = GuideClient never starts it, it's only saved here). The Pro Gym waits for it.
	{ id = "CoralTrainers", need = { beaten = "Coral" }, manual = true },
	-- (14 Dec replan) the Pro Gym guide is gone: Starter + Pro are one main gym
	-- Growth Spurt 5 (prompt 58)
	{ id = "PowerliftingGym", need = { gym = "Powerlifting" }, big = true, reward = 50, place = "Gym:Powerlifting", label = "POWERLIFTING GYM",
		lines = { "The POWERLIFTING GYM is open! Heaviest bars in town." } },
	-- (prompt 63) the Strongman Yard behind it (the yard's floor spot, tag StrongmanYard); (prompt 66 part 4) at ALTER 2
	{ id = "StrongmanYard", need = { yard = true }, big = true, reward = 25, place = "Tag:StrongmanYard", label = "STRONGMAN YARD",
		lines = { "STRONGMAN YARD open! Win a SHOWDOWN to be YARD KING." } },
	-- (1 Nov, owner: "my friend is not getting the arrows that lead to the new gym and coach dex dialogue that says a new gym
	-- has opened", he was past Alter 8 when the update came) the Golden Era Gym at ALTER 8: Dex's reveal + the path + GO TO,
	-- for anyone at Alter 8 or past it (or after the Hall of Fame: Config/GoldenEra.Unlocked)
	{ id = "GoldenEraGym", need = { goldenEra = true }, big = true, reward = 50, place = "GoldenEra", label = "GOLDEN ERA GYM",
		lines = { "The GOLDEN ERA GYM is open! x2 gains in there." } },
	-- later
	{ id = "Auras", need = { spurts = 3, legacy = { spurts = 3 } }, tile = "Inventory", reward = 25,
		lines = { "Your first AURA! Tap ITEMS to wear it." } }, -- (7 Dec, owner: the button says ITEMS)
	{ id = "PumpShop", need = { spurts = 1, legacy = { spurts = 3 } }, big = true, place = "Tag:PumpShopCounter", label = "PUMP SHOP",
		lines = { "The PUMP SHOP sells boosts for coins." } },
}
-- (26 Nov) the new tutorial + NEXT GOAL card lead these now; the old guides doubled up with them
local Retired = { SpurtReady = true, SpurtReadyAgain = true, AlterReady = true, AlterTier = true, BeachGym = true, ProGym = true,
	PowerliftingGym = true, StrongmanYard = true, GoldenEraGym = true, TrainerAgency = true, -- (14 Dec: stored away)
	 Trainers = true, HeavierWeight = true,
	Spotting = true } -- (7 Dec: the old SPOT prompt is gone, 6 Dec)
for i = #Guides.List, 1, -1 do
	if Retired[Guides.List[i].id] then table.remove(Guides.List, i) end
end
Guides.ById = {}
for _, guide in ipairs(Guides.List) do Guides.ById[guide.id] = guide end

-- The things `need` reads, from a player's data (the server's or the client's copy).
local Muscles = require(script.Parent.Muscles)
local GrowthSpurts = require(script.Parent.GrowthSpurts)
function Guides.Level(data): number
	return math.floor(Muscles.Lvl(data)) -- (26 Oct: LVL never drops)
end
function Guides.Heavier(data): boolean
	for _, progress in pairs(data.machines or {}) do
		if type(progress) == "table" and (tonumber(progress.unlocked) or 1) >= 2 then return true end
	end
	return false
end

-- Is `need` met? (state = { spurtReady, alterReady, alterTier } for the "ready" checks, worked out by the caller)
function Guides.Met(need, data, state): boolean
	if not need or type(data) ~= "table" then return false end
	-- (18 Dec, admin panel UNLOCK) an admin's test switch: every lock and gate open for this save (onboarding.adminUnlockAll)
	if type(data.onboarding) == "table" and data.onboarding.adminUnlockAll == true and not need.ready and not need.alterTier then return true end
	state = state or {}
	if need.always then return true end
	-- (15 Dec, unlock pacing) an older save: the old rule is enough too
	if need.legacy and Guides.Grandfathered(data) and Guides.Met(need.legacy, data, state) then return true end
	-- (prompt 66, 28 Oct) after the Hall of Fame everything up to its alter stays open (Config/HallOfFame)
	local famed = require(script.Parent.HallOfFame).Unlocked(data)
	if famed and (need.spurts or need.maxed or (need.alter and need.alter <= require(script.Parent.HallOfFame).RequiredAlter)) then return true end
	if need.spurts and (data.growthSpurts or 0) >= need.spurts then return true end
	-- (prompt 66) alter = n: Body Alter n done (the highest ever)
	if need.alter and type(data.alter) == "table" and (tonumber(data.alter.highest) or 0) >= need.alter then return true end
	if need.goldenEra and require(script.Parent.GoldenEra).Unlocked(data) then return true end -- (1 Nov)
	-- (storyline, 1 Nov) a gym open for this save (Growth Spurt + its bully), the Strongman Yard open (Alter 2 + Hank)
	if need.gym then
		local Machines = require(script.Parent.Machines)
		if Machines.GymUnlock[need.gym] and Machines.GymLevel(data) >= Machines.GymUnlock[need.gym] then return true end
	end
	if need.yard and require(script.Parent.Strongman).Unlocked(data) then return true end
	if need.beaten and require(script.Parent.Story).Beaten(data, need.beaten) then return true end -- (3 Nov: a bully beaten)
	if need.level and Guides.Level(data) >= need.level then return true end
	if need.reps and (data.stats and data.stats.totalReps or 0) >= need.reps then return true end
	if need.heavier and Guides.Heavier(data) then return true end
	if need.ready == "spurt" and state.spurtReady then return true end
	if need.ready == "alter" and state.alterReady then return true end
	if need.alterTier and state.alterTier then return true end
	-- (prompt 39b) owning something to wear / an aura (a pass's auras: state.passAura), and 6'0" (or past it: an alter)
	if need.gear and type(data.cosmetics) == "table" and type(data.cosmetics.owned) == "table" and next(data.cosmetics.owned) ~= nil then return true end
	if need.gear and require(script.Parent.Seasonal).OwnedCount(data) > 0 then return true end -- (6 Dec) a limited event wearable
	if need.auras and ((type(data.auras) == "table" and type(data.auras.owned) == "table" and next(data.auras.owned) ~= nil) or state.passAura) then return true end
	if need.maxed and (GrowthSpurts.IsMaxed(data.growthSpurts or 0) or (type(data.alter) == "table" and (data.alter.highest or 0) > 0)) then return true end
	return false
end

-- The id a guide is saved under: "SpurtReadyAgain:3" for an `every` one (the spurt / alter it's for), else its id.
function Guides.SaveId(guide, data): string
	if guide.every == "spurt" then return guide.id .. ":" .. tostring((data.growthSpurts or 0) + 1) end
	if guide.every == "alter" then
		local highest = type(data.alter) == "table" and data.alter.highest or 0
		return guide.id .. ":" .. tostring(highest + 1)
	end
	return guide.id
end

-- the locked toast's lines: "LOCKED · Unlocks at Growth Spurt 1" and the tease (+ "Growth Spurt 1 · 54% there"); a tile's
-- or a tab's lock
function Guides.LockedLines(lock, data, share: number?): (string, string)
	local title = "LOCKED · Unlocks " .. (if lock.when == "a few minutes" then "in a few minutes" else "at " .. lock.when)
	local sub = lock.tease
	if lock.progress and share and (data.growthSpurts or 0) == lock.progress - 1 then
		sub ..= "  (" .. lock.when .. " · " .. math.floor(share * 100) .. "% there)"
	end
	return title, sub
end

------------------------------------------------------------------------
-- (owner, 29 Oct: "when i meant introducing new feature slowly, let coach dex dialogue show up and guide the player to
-- click on the buttons and let coach dex tell what they are like the stop button on tutorial; focusing on the stop button
-- only for example") TOURS: the first time a window opens, Coach Dex shows its buttons ONE AT A TIME: the rest of the
-- screen dims, a gold glow and arrow on that one button, and one short line about it (TourClient). Tap Dex's box (or the
-- button itself) for the next one. Once per player each (saved "Tour:<id>"); never in the tutorial; Settings "Show Tips"
-- Off = none; SKIP ends it. Research: Roblox's onboarding guide, "contextual tutorials triggered by play" (Playbook >
-- Onboarding, retention and live ops).
--   id, gui = the ScreenGui, when = a path inside it that must be on screen to start (default: the first step's target),
--   steps = { target = path inside the gui, line = what Dex says, word = the gold word by the arrow (optional),
--             lock = a Guides.TabLocks key: the step is skipped while that tab is locked }
------------------------------------------------------------------------
-- (6 Dec founder shift: the one written player comment, a downvote: "You always give me tutorials"; tours had 19 tap-
-- to-continue steps across 7 windows) each tour keeps only what a kid can't find alone: ROLL, pick + EQUIP, items, make
-- a crew, the quest bonus, the grow bar. The rest of each window explains itself.
Guides.Tours = {
	{ id = "Agency", gui = "Trainers", when = "Root.Group.AgencyControls.Row.Roll", steps = {
		{ target = "Root.Group.AgencyControls.Row.Roll", word = "ROLL", line = "ROLL: a random trainer for coins." },
	} },
	{ id = "AutoStop", gui = "AutoRollStop", steps = {
		{ target = "Root.StopAuto", word = "STOP", line = "Tap STOP AUTO to stop rolling." },
	} },
	{ id = "MyTrainers", gui = "Trainers", when = "Root.Group.Panel.Body.Trainers.Grid.Tile1", steps = {
		{ target = "Root.Group.Panel.Body.Trainers.Grid.Tile1", line = "Tap a trainer to see his boost." },
		{ target = "Root.Group.Panel.Body.Trainers.Detail.Equip", word = "EQUIP", line = "EQUIP: he lifts with you." },
	} },
	{ id = "Inventory", gui = "Inventory", steps = {
		{ target = "Root.Group.Panel.TitleRow.Tabs.Items", line = "Boosts you get land here. Tap one to use it." }, -- (6 Dec: true with an empty bag too)
	} },
	{ id = "Emotes", gui = "Emotes", steps = {
		{ target = "Root.Group.Panel.Body.Grid.FrontDoubleBiceps", line = "Tap a pose to hit it." },
	} },
	{ id = "Crew", gui = "Crew", steps = {
		-- (owner, 7 Dec: CREATE costs 99 Robux) the tour points at the free way in: JOIN from TOP CREWS
		{ target = "Root.Group.Panel.TitleRow.Tabs.Top", line = "Join a crew for free in TOP CREWS." },
	} },
	{ id = "Quests", gui = "DailyQuests", steps = {
		{ target = "Root.Group.Panel.Body.Daily.Bonus.Claim", line = "New quests every day. Do all 3 for this bonus." },
	} },
	{ id = "Muscles", gui = "MusclesScreen", steps = {
		{ target = if require(script.Parent.GlowUI).On("MyBody") then "Glow.GlowRoot.Stage.Muscles.Train" else "Root.Group.Panel.Body.Muscles.Body.GrowthSpurt",
			line = if require(script.Parent.GlowUI).On("MyBody") then "Fill all six muscles to grow taller." else "Fill this bar to grow taller." },
	} },
	-- (owner, 3 Nov: "when the player first enters the shop ... make it so that the coach dex dialogue makes the player buy
	-- the gears too if they have enough coins and if they dont then coach dex will just introduce about the gears") The
	-- first time Coach Dex's shop opens with GEAR open (Growth Spurt 2): its steps are built when it starts (TourClient,
	-- Guides.GearTour below): enough coins = Dex walks them through buying each piece they can afford (GEAR tab, the tile,
	-- BUY: these wait for the real tap, so a tap on Dex's box can't skip the buy; SKIP still ends it); not enough = he
	-- shows the belt, the wraps and the price. Someone who already owns gear and can't afford the next level gets nothing.
	{ id = "Gear", gui = "PumpShop", shop = "Coach", custom = "Gear", steps = {} },
}
-- The gear tour's words. {NAME} = the piece (LIFTING BELT), {HALF} = lower body / upper body, {BONUS} = 5, {PRICE} = 750,
-- {LEVEL} = Basic / Pro.
Guides.GearTour = {
	tab = "Root.Group.Panel.TitleRow.Tabs.Gear",
	tile = "Root.Group.Panel.Body.GearRows.%s.%s.Tile", -- (the piece's row, its item id)
	label = "Root.Group.Panel.Body.GearRows.%s.Label",
	buy = "Root.Group.Panel.Body.Detail.Buttons.Buy1",
	foot = "Tap the gold button",
	-- enough coins
	buyTab = "You can afford GEAR! Tap GEAR.",
	buyTile = "{NAME}: +{BONUS}% EXP for your {HALF}. Tap it!",
	buyTile2 = "{NAME} too: +{BONUS}% EXP for your {HALF}. Tap it!",
	buyButton = "Tap BUY: {PRICE} coins.",
	buyDone = "Gear on! Every rep is stronger now.",
	-- not enough coins (and no gear yet)
	introTab = "This is GEAR. Take a look!",
	introBelt = "BELT: +{BONUS}% EXP for your lower body.",
	introWraps = "WRAPS: the same for your upper body.",
	introPrice = "Gear costs {PRICE} coins. Come back for it!",
}
Guides.TourById = {}
for _, tour in ipairs(Guides.Tours) do Guides.TourById[tour.id] = tour end

return Guides