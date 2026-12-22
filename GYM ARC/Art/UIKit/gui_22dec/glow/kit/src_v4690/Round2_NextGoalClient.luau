local function run()
-- NextGoalClient (10 Nov, fix prompt part 3: "after Growth Spurt 2 and after the Coral trainer lesson, there must always be a
-- next-goal chip with GO TO (Pro Gym, next boss, Plate Forge)"). The playtest: the guidance just ended twice (after Growth
-- Spurt 2, and after the trainer lesson: "the Pro Gym is open" with no arrow or GO). One card in the right column (the
-- kit's RightColumn.Tracker, gold), once the tutorial is over; a tap = GO TO. What it shows, first that applies:
--   1. a gym that's open for you but you've never trained in (Beach, Pro, Powerlifting)   -> GO TO that gym
--   2. the next storyline boss: ready = GO TO him; not yet = what he needs (tap = the Growth Spurt's "Train next")
--   3. the next PLATE tier you can afford (the Gem Mine open)                             -> GO TO the Plate Forge
--   4. else your next Growth Spurt / Alter                                                -> "Train next"
-- Hidden while Coach Dex is talking (a guide, a tour, the Coral lesson) and during the tutorial.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientData = require(Shared.ClientData)
local Onboarding = require(Shared.Config.Onboarding)
local Machines = require(Shared.Config.Machines)
local Story = require(Shared.Config.Story)
local PlateTiers = require(Shared.Config.PlateTiers)
local GrowthSpurts = require(Shared.Config.GrowthSpurts)
local Alters = require(Shared.Config.Alters)
local HallOfFame = require(Shared.Config.HallOfFame)
local Muscles = require(Shared.Config.Muscles)
local PlateLook = require(Shared.PlateLook)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local UIBus = require(Shared.UI.UIBus)
local RightColumn = require(Shared.UI.RightColumn)
local GuidePath = require(Shared.UI.GuidePath)
local Audio = require(Shared.Audio)
local Colors = Theme.Colors

local player = Players.LocalPlayer
UIBus.WaitForMenu()
while not ClientData.IsLoaded() do task.wait(0.5) end

-- (8 Dec, owner: "does the tutorial teach the plate system?") Coach Dex's PLATE SHOP pointed at ONCE a session: the first
-- time your next plate is open to you (its EXP gate PlateTiers.NeedExp + its price, the Gem update out, not in the
-- tutorial), one toast says what and where. The card below (3.) keeps GO TO for later.
task.spawn(function()
	local Muscles = require(Shared.Config.Muscles)
	local okG, GemMine = pcall(require, Shared.Config.GemMine)
	local said = false
	while not said do
		task.wait(3)
		local data = ClientData.Get()
		if okG and data and type(data.muscles) == "table" and not UIBus.TutorialRunning() and GemMine.Launched(data) then
			local k = PlateTiers.Owned(data) + 1
			local def = PlateTiers.List[k]
			if def and PlateTiers.CanBuy(data, k) and (data.coins or 0) >= (def.price or 0) then
				said = true
				require(Shared.UI.Notify).Toast("NEW PLATES: " .. def.name, "Heavier plates = bigger gains! Get them at Coach Dex's PLATE SHOP", "coin", Colors.Gold, "plateReady")
			end
		end
	end
end)

-- (30 Nov, overhaul, review r3: "NEXT BOSS still looks like a developer notification") the OBJECTIVE card: a 3D icon, a
-- small label, the objective in big upright words, one line under it and ONE green button that says where the tap goes
local UIFonts = require(Shared.UI.UIFonts)
local UIConfig = require(Shared.Config.UI)
local HudIcons = require(Shared.Config.HudIcons)
local New = Theme.New
local WIDTH = RightColumn.Width
local frame = Theme.Panel({ Name = "NextGoal", Piece = "calm_hud", Size = UDim2.fromOffset(WIDTH, 0), AutomaticSize = Enum.AutomaticSize.Y, Clickable = true, Visible = false }, {
	New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 7), PaddingBottom = UDim.new(0, 8) }),
	Theme.List(Enum.FillDirection.Vertical, 5, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Top),
})
local top = New("Frame", { Name = "Top", LayoutOrder = 1, Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, Parent = frame })
local picture = New("ImageLabel", { Name = "Picture", BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(-2, -3), Parent = top })
picture:SetAttribute("KeepColor", true)
local labelText = New("TextLabel", { Name = "Label", BackgroundTransparency = 1, Text = "", FontFace = UIFonts.Label, TextSize = 12, TextColor3 = Color3.fromHex("#C2B8A9"),
	TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(49, 2), Size = UDim2.new(1, -49, 0, 14), Parent = top })
labelText:SetAttribute("AllowSmall", true)
local headText = New("TextLabel", { Name = "Head", BackgroundTransparency = 1, Text = "", FontFace = UIFonts.Section, TextSize = 18, TextColor3 = Color3.fromHex("#F4EFE5"),
	TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(49, 17), Size = UDim2.new(1, -49, 0, 22), Parent = top })
Kit.Fit(headText, 18, 12) -- (30 Nov, text look review: label 12, objective 18, line 13, button 14)
local subText = New("TextLabel", { Name = "Sub", LayoutOrder = 2, BackgroundTransparency = 1, Text = "", FontFace = UIFonts.Label, TextSize = 13, TextColor3 = Color3.fromHex("#D8D1C6"),
	TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = frame })
subText:SetAttribute("AllowSmall", true)
local benchProgress, setBenchProgress = Kit.Bar(Colors.Gold, {
	Name = "BenchProgress", LayoutOrder = 3, Size = UDim2.new(1, 0, 0, 8), Visible = false, Parent = frame,
}, { outline = 1 })
local go = Kit.Button("Go", "GO", { Name = "Go", LayoutOrder = 4, Parent = frame }, { width = WIDTH - 16, height = 30, textSize = 14 })
do -- (review r4, Gemini: the words looked squeezed under the heavy outline) upright, a thin dark-green edge
	local words = go:FindFirstChild("Label")
	if words then
		words.FontFace = UIFonts.Section
		local edge = words:FindFirstChildOfClass("UIStroke")
		if edge then edge.Thickness, edge.Color = 1, Color3.fromHex("#1B6B3D") end
	end
end
-- (15 Dec, mechanics review 2: "show the next boss + the next rank + the next body step on the goal card") three short lines
-- under the goal, above the button: what's coming on each track (DOMINANCE, STRENGTH, BODY)
go.LayoutOrder = 5
local infoText = New("TextLabel", { Name = "Next3", LayoutOrder = 4, BackgroundTransparency = 1, Text = "", FontFace = UIFonts.Label, TextSize = 12,
	TextColor3 = Color3.fromHex("#C2B8A9"), TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, RichText = true,
	Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false, Parent = frame })
infoText:SetAttribute("AllowSmall", true)
RightColumn.Add(frame, 1, true, RightColumn.Priority.NextGoal)
local tapped = Instance.new("BindableEvent")
frame.Activated:Connect(function() tapped:Fire() end)
go.Activated:Connect(function() tapped:Fire() end)
local card = { frame = frame, Activated = tapped.Event }
local ICONS = { trainers = HudIcons.Tiles.Trainers and HudIcons.Tiles.Trainers.image }
local function show(goal)
	labelText.Text = goal.title
	headText.Text = goal.head or goal.text
	subText.Text = goal.sub or ""
	subText.Visible = (goal.sub or "") ~= ""
	benchProgress.Visible = goal.fraction ~= nil
	if goal.fraction ~= nil then setBenchProgress(goal.fraction) end
	Kit.SetButton(go, nil, string.upper(goal.button or "GO"))
	-- a boss: his own portrait tile (Config/UI.BossPortraits)
	local portrait = goal.portrait and UIConfig.BossPortraits and UIConfig.BossPortraits[goal.portrait]
	picture.Image = goal.image or portrait or ICONS[goal.icon] or (UIConfig.Icon3D and UIConfig.Icon3D[goal.icon or "star"]) or ""
end

local GYMS = {} -- (14 Dec replan: World 1 is the one main gym, all open; the other gyms are stored in ServerStorage.FutureWorlds)
local goal = nil -- { kind, target }

-- has this save trained on any machine in that gym?
local function usedGym(data, gym: string): boolean
	-- (3 Dec, owner: "it keeps saying beach gym ... when i already at beach gym") the Beach Gym's machines are copies with
	-- the starter ids, so the check below never saw it: the tutorial takes everyone there, and standing in a gym counts
	if gym == "Beach" and ((data.onboarding and data.onboarding.tutorialStep) or Onboarding.Done) >= Onboarding.Done then return true end
	local okTown, Town = pcall(require, Shared.Config.Town)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if okTown and root and Town.AreaOf(root.Position) == gym then return true end
	for id, progress in pairs(data.machines or {}) do
		local machine = Machines.ById[id]
		if machine and machine.gym == gym and type(progress) == "table" then return true end
	end
	return false
end

-- (12 Nov, SHORTER CHAPTER 1) the Trainer Agency is no longer a forced tutorial step: after Benny, until the first roll,
-- the chip says the first roll is free (this one shows during Chapter 1 too; the right column folds away on a machine)
local function agencyGoal(data)
	local trainers = type(data.trainers) == "table" and data.trainers or {}
	-- (15 Dec, unlock pacing) only once trainers are open (Growth Spurt 3)
	if (data.growthSpurts or 0) >= 1 and (tonumber(trainers.rolls) or 0) == 0 and Story.Beaten(data, "Benny") and not UIBus.FeatureLocked("Trainers") then
		return { kind = "agency", target = "Tag:TrainerDesk", title = "FREE TRAINER", text = "A free trainer roll is waiting!", foot = "TAP: GO TO AGENCY",
			-- (founder, 5 Dec playtest: "Your first roll costs nothing" right after a roll card had shown) true either way
			head = "Free trainer roll", sub = "A free roll is waiting", button = "GO TO AGENCY", icon = "trainers" }
	end
	return nil
end

local Bars = require(Shared.Config.Bars)
local LiftRanks = require(Shared.Config.LiftRanks)
local recordLifts = {
	{ id = "FlatBench", name = "Bench", muscle = "Chest" },
	{ id = "SquatRack", name = "Squat", muscle = "Quad" },
	{ id = "Deadlift", name = "Deadlift", muscle = "Lower back" },
}

local function recordGoal(data, lift, firstBench)
	local machine = Machines.ById[lift.id]
	local progress = (data.machines or {})[lift.id]
	if not firstBench and (not progress or not progress.best) then return nil end
	local best = Machines.RealTier(machine, progress and progress.best)
	local nextIndex = best + 1
	while machine.tiers[nextIndex] and not Machines.IsReal(machine, nextIndex) do nextIndex += 1 end
	local tier = machine.tiers[nextIndex]
	if not tier or (firstBench and tier.weight ~= 95) then return nil end

	local entry = (data.muscles or {})[machine.muscles[1].id]
	local ready = Machines.UsableTier(machine, progress, entry and entry.level or 0, PlateTiers.Access(data)) >= nextIndex
	if not ready and not firstBench then return nil end
	local fraction = if ready then 1 else math.clamp(Muscles.EntryXp(entry) / math.max(1e-6, Muscles.CumXp(tier.unlockLevel)), 0, 0.99)
	local tip = string.format("%s strength %d%%", lift.muscle, math.floor(fraction * 100))
	if ready then
		local plates, total = PlateLook.Best(machine.tiers[1].weight, tier.weight, PlateTiers.Owned(data), Bars.Owned(data))
		-- Only advertise a record the player's actual plates and bar can load.
		if total ~= tier.weight and not firstBench then return nil end
		tip = if #plates == 1 and total == tier.weight then "Load " .. plates[1].lb .. " lb per side" else "Tap CHANGE for plates"
	end
	return {
		kind = if firstBench then "bench" else "record", target = lift.id, title = if firstBench then "NEXT BENCH PR" else string.upper(lift.name) .. " PR READY",
		head = Machines.WeightText(tier), sub = Machines.WeightText(machine.tiers[best]) .. " best\n" .. tip,
		fraction = fraction, button = "Go to " .. lift.name, icon = "dumbbell",
	}
end

-- Suggest one attainable lift that raises the player's actual competition total.
local function nextTotalGoal(data)
	local bests, total = LiftRanks.Bests(data, Machines.List)
	if total <= 0 then return nil end
	local access = PlateTiers.Access(data)
	local owned, barTier = PlateTiers.Owned(data), Bars.Owned(data)
	local progressById = data.machines or {}
	local muscles = data.muscles or {}
	local goal, smallest = nil, math.huge
	for _, machine in ipairs(Machines.List) do
		local lift = LiftRanks.LiftOf(machine)
		local progress = progressById[machine.id]
		if lift and progress and Machines.GymLevel(data) >= Machines.OpenAt(machine) and Story.GatePassed(data, machine.gym) then
			local muscle = muscles[machine.muscles[1].id]
			local working = Machines.UsableTier(machine, progress, muscle and muscle.level or 0, access)
			for index = math.max(1, Machines.RealTier(machine, progress.best)), working do
				local tier = machine.tiers[index]
				local add = tier.weight - bests[lift]
				if add > 0 and add < smallest and Machines.IsReal(machine, index) then
					local _, load = PlateLook.Best(machine.tiers[1].weight, tier.weight, owned, barTier)
					if load == tier.weight then
						smallest = add
						goal = { kind = "record", target = machine.id, title = "NEXT LIFT RECORD",
							head = lift .. " " .. Machines.WeightText(tier), sub = "+" .. LiftRanks.Commas(add) .. " lb to your total",
							button = "Go to " .. machine.name, icon = "dumbbell" }
					end
				end
			end
		end
	end
	return goal
end

local function pick(data)
	if data.growthSpurts == 1 then
		local bench = recordGoal(data, recordLifts[1], true)
		if bench then return bench end
	end
	local agency = agencyGoal(data)
	if agency then return agency end
	-- 1. an open gym you haven't trained in
	for _, gym in ipairs(GYMS) do
		local need = Machines.GymUnlock[gym.key]
		if need and Machines.GymLevel(data) >= need and Story.GatePassed(data, gym.key) and not usedGym(data, gym.key) then
			return { kind = "gym", target = "Gym:" .. gym.key, title = "NEW GYM OPEN", text = "The " .. gym.name .. " is open!", foot = "TAP: GO TO " .. gym.name,
				head = gym.name, sub = "Open for you now", button = "GO THERE", icon = "dumbbell" }
		end
	end
	-- (15 Dec, unlock pacing) 2a. the arm-wrestle ladder's next opponent (a regular rung); the story bosses stay the
	-- tier capstones below
	local okL, ArmLadder = pcall(require, Shared.Config.ArmLadder)
	local armOpen = not UIBus.FeatureLocked("ArmWrestle")
	if okL and armOpen then
		local okN, nextRung = pcall(ArmLadder.Next, data)
		local rung = okN and nextRung and ArmLadder.Rung(nextRung)
		if rung and rung.kind == "regular" and ArmLadder.Open(data, nextRung) then
			return { kind = "opponent", target = "Tag:ArmWrestleTable", title = "NEXT OPPONENT", text = "Beat " .. tostring(rung.name) .. " at arm wrestling!",
				foot = "TAP: GO ARM WRESTLE", head = "Beat " .. tostring(rung.name), sub = tostring(rung.tierName or "Arm wrestling") .. " · " .. tostring(rung.pos or nextRung) .. "/10",
				button = "GO ARM WRESTLE", icon = "biceps-flexed" }
		end
	end
	-- 2. the next storyline boss
	local okS, bully = pcall(Story.Current, data)
	if armOpen and Story.On() and okS and type(bully) == "table" and not Story.Beaten(data, bully.id) and Story.Available(bully, data) then
		local name = string.upper(bully.name)
		if Story.NeedMet(data, bully) then
			-- (6 Dec founder shift 2: after GO TO CORAL you stand at his table and the card still said "GO TO CORAL") next to the
			-- boss the button opens his challenge card, like his Arm Wrestle prompt
			local npcs = workspace:FindFirstChild("NPCs")
			local model = npcs and npcs:FindFirstChild(bully.id)
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local here = model ~= nil and model:IsA("Model") and root ~= nil and (model:GetPivot().Position - root.Position).Magnitude < 14
			return { kind = "boss", target = "Bully:" .. bully.id, title = "NEXT BOSS", text = "Beat " .. name .. " at arm wrestling!", foot = "TAP: GO TO " .. name,
				head = "Beat " .. bully.name, sub = "Arm wrestling", button = if here then "ARM WRESTLE" else "GO TO " .. name, icon = "biceps-flexed", portrait = bully.id,
				here = here, bossId = bully.id }
		end
		return { kind = "grow", title = "NEXT BOSS", text = name .. " at " .. Story.NeedText(bully) .. ".", foot = "TAP: WHAT TO TRAIN",
			head = bully.name, sub = "At " .. Story.NeedText(bully), button = "WHAT TO TRAIN", icon = "biceps-flexed", portrait = bully.id }
	end
	-- 3. plates you can buy now (the Plate Forge, in the Gem Mine)
	local okG, GemMine = pcall(require, Shared.Config.GemMine)
	if okG and GemMine.Unlocked(data, player) then
		local owned = PlateTiers.Owned(data)
		local nextTier = PlateTiers.List[owned + 1]
		-- (owner, 10 Dec: "make the top right PLATE SHOP {weight}LB plates, GO TO PLATE SHOP only appear when the next plate
		-- requirement for both exp and coins are met") the coins AND the top bar's total EXP (PlateTiers.CanBuy); hidden after a
		-- buy until the next plate's are both met
		if nextTier and (data.coins or 0) >= nextTier.price and PlateTiers.CanBuy(data, owned + 1) then
			return { kind = "forge", title = "PLATE SHOP", text = "Buy " .. nextTier.name .. " PLATES: heavier weights!", foot = "TAP: GO TO PLATE SHOP",
				head = nextTier.name .. " plates", sub = "Heavier weights", button = "GO TO PLATE SHOP", icon = "coin",
				-- (6 Dec, owner eye: a plate shop card shows the plate you'd buy, not a coin)
				image = (function() local ok, PlateArt = pcall(require, Shared.UI.PlateArt) return ok and PlateArt.Images["tier" .. (owned + 1)] or nil end)() }
		end
		-- (10 Dec, plates-vip: BARS) the next bar once you can buy it now (the same card, other words; a plate comes first)
		local okB, Bars = pcall(require, Shared.Config.Bars)
		if okB then
			local nb, open = Bars.Next(data)
			if nb and open and (data.coins or 0) >= nb.price then
				return { kind = "forge", title = "PLATE SHOP", text = "Buy the " .. nb.name .. ": heavier loads!", foot = "TAP: GO TO PLATE SHOP",
					head = nb.name, sub = "HOLDS UP TO " .. tostring(Bars.Capacity(nb.index)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "") .. " LB (+" .. tostring(Bars.Capacity(nb.index) - Bars.Capacity(nb.index - 1)) .. ")", button = "GO TO PLATE SHOP", icon = "dumbbell" }
			end
		end
	end
	-- 4. the next Growth Spurt / Alter
	local spurts = data.growthSpurts or 0
	if spurts >= 2 then
		local record = nextTotalGoal(data)
		if record then return record end
	end
	if GrowthSpurts.IsMaxed(spurts) then
		local highest = Alters.State(data).highest or 0
		local cap = Alters.LastAvailable(data)
		if highest >= cap then
			if HallOfFame.CanEnter(data) then
				return { kind = "hall", title = "HALL OF FAME", head = "Become a Legend",
					sub = "Unlock the Legend Bar", button = "View Hall of Fame", icon = "star" }
			end
			if HallOfFame.StarsOf(data) > 0 then
				local source = HallOfFame.NextSources(data, 1)[1]
				return { kind = "stars", title = "HALL OF FAME", head = if source then "Next Legend star" else "Legend records",
					sub = if source and (source.kind ~= "alter" or source.n <= cap) then source.text else "View your star progress",
					button = "View Stars", icon = "star" }
			end
			-- (16 Dec, full audit: "always a real next goal for maxed players") the next lift rank and the pounds to go
			local okR, _, total = pcall(function() return LiftRanks.Bests(data, Machines.List) end)
			total = if okR and type(total) == "number" then total else 0
			local nextRank = LiftRanks.Ranks[LiftRanks.RankFor(total) + 1]
			if nextRank then
				local name = if nextRank.secret or nextRank.hidden then "???" else tostring(nextRank.name)
				return { kind = "recordHome", target = "FlatBench", title = "NEXT RANK", head = "Reach " .. name,
					sub = LiftRanks.Commas(math.max(0, math.ceil(nextRank.total - total))) .. " lb to go on your total", button = "Go to Bench", icon = "dumbbell" }
			end
			return { kind = "recordHome", target = "FlatBench", title = "TOP RANK", head = "Beat your best total",
				sub = LiftRanks.Commas(math.floor(total)) .. " lb now", button = "Go to Bench", icon = "dumbbell" }
		end
		local nextAlter = Alters.Get(highest + 1)
		local milestone = (highest + 1) % 5 == 0
		local milestoneReward = "New title and aura"
		for _, reward in ipairs(Alters.BarMilestones) do
			if reward.alter == highest + 1 and Bars.Owned(data) < reward.bar then
				milestoneReward = Bars.Get(reward.bar).name
			end
		end
		return { kind = "grow", title = if milestone then "ALTER MILESTONE" else "NEXT ALTER",
			head = nextAlter.name, sub = if milestone then "Alter " .. (highest + 1) .. " · " .. milestoneReward else "Alter " .. (highest + 1),
			button = "What to Train", icon = "arrow-big-up" }
	end
	return { kind = "grow", title = "NEXT GOAL", text = "Train for GROWTH SPURT " .. (spurts + 1) .. "!", foot = "TAP: WHAT TO TRAIN",
		head = "Growth Spurt " .. (spurts + 1), sub = "Train to grow taller", button = "WHAT TO TRAIN", icon = "arrow-big-up" }
end

-- (15 Dec, unlock pacing part 3: ChatGPT review 2 "first 15 min = a mini whole game; a workout contract from join, auto-
-- progress, no accepting") after the short tutorial (it ends at Growth Spurt 1) this card is TODAY'S WORKOUT: eight goals
-- in order, each checked from the save (nothing to accept, nothing stored), the bar = the workout done so far, the button
-- = the existing GO for that goal. Done -> "Workout done: a new workout tomorrow" (the daily quests, open at GS4) for 90 s,
-- then the normal next-goal card. Targets (kid sim D3): Benny 2:30-4:00, POWER BAR 4-5:30, GS2 ~5:30, trainer 6-9,
-- 3 more arm wins 7-12, GS3 ~9, GS4 ~14.
local okLadder, ArmLadderCfg = pcall(require, Shared.Config.ArmLadder)
local workoutDoneAt, workoutWasOpen = nil, false
local function workoutGoal(data)
	local spurts = data.growthSpurts or 0
	if spurts < 1 then return nil end
	local function benny()
		local okS, b = pcall(Story.Current, data)
		if okS and type(b) == "table" and b.id == "Benny" and not UIBus.FeatureLocked("ArmWrestle") and Story.NeedMet(data, b) then
			local npcs = workspace:FindFirstChild("NPCs")
			local model = npcs and npcs:FindFirstChild(b.id)
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local here = model ~= nil and model:IsA("Model") and root ~= nil and (model:GetPivot().Position - root.Position).Magnitude < 14
			return { kind = "boss", target = "Bully:" .. b.id, button = if here then "ARM WRESTLE" else "GO TO " .. string.upper(b.name), icon = "biceps-flexed",
				portrait = b.id, here = here, bossId = b.id, sub = "Arm wrestling: STRENGTH x1.10" }
		end
		return nil
	end
	local function powerBar()
		local nb = Bars.List[1] -- (List[1] = the POWER BAR, the first upgrade; data.bar 0 = the starter bar)
		if not nb or not nb.price then return nil end
		local coins = tonumber(data.coins) or 0
		return { kind = "forge", button = if coins >= nb.price then "GO TO PLATE SHOP" else "WHAT TO TRAIN", icon = "dumbbell",
			sub = Kit.Format(math.min(coins, nb.price)) .. " / " .. Kit.Format(nb.price) .. " coins", afford = coins >= nb.price }
	end
	local function opponent()
		if not okLadder or UIBus.FeatureLocked("ArmWrestle") then return nil end
		local okN, r = pcall(ArmLadderCfg.Next, data)
		local rung = okN and r and ArmLadderCfg.Rung(r)
		if rung and rung.kind == "regular" and ArmLadderCfg.Open(data, r) then
			return { kind = "opponent", target = "Tag:ArmWrestleTable", button = "GO ARM WRESTLE", icon = "biceps-flexed", sub = "Next: " .. tostring(rung.name) }
		end
		return nil
	end
	-- (15 Dec part 4, money v4049: the Silver plates, 6,000 coins at ~12.7 min, the payoff before Growth Spurt 4)
	local silver = PlateTiers.List[2]
	local function plates()
		if not silver or not silver.price then return nil end
		local coins = tonumber(data.coins) or 0
		local can = coins >= silver.price and PlateTiers.CanBuy(data, 2)
		return { kind = if can then "forge" else "grow", button = if can then "GO TO PLATE SHOP" else "WHAT TO TRAIN", icon = "coin",
			sub = Kit.Format(math.min(coins, silver.price)) .. " / " .. Kit.Format(silver.price) .. " coins", afford = can }
	end
	local cleared = 0
	if okLadder then local ok, c = pcall(ArmLadderCfg.ClearedCount, data) cleared = ok and c or 0 end
	local rolls = type(data.trainers) == "table" and tonumber(data.trainers.rolls) or 0
	local steps = {
		-- (15 Dec part 4, money v4049: the first bar is affordable at ~1.5 min, so it comes first; the arm wins right after
		-- the trainer roll fill the 7-10 min stretch (kid sim E1: 10 min 41 -> 76%); the Silver plates before GS4)
		{ head = "Buy the " .. tostring(Bars.List[1] and Bars.List[1].name or "next bar"), done = Bars.Owned(data) >= 1, doer = powerBar },
		{ head = "Beat " .. Story.ById.Benny.name, done = Story.Beaten(data, "Benny"), doer = benny },
		{ head = "Growth Spurt 2", done = spurts >= 2 },
		{ head = "Free trainer roll", done = rolls >= 1, doer = function() return agencyGoal(data) end },
		{ head = "Win 3 arm wrestles", done = cleared >= 4, doer = opponent, count = math.clamp(cleared - 1, 0, 3) },
		{ head = "Growth Spurt 3", done = spurts >= 3 },
		{ head = "Buy " .. tostring(silver and silver.name or "new") .. " plates", done = PlateTiers.Owned(data) >= 2, doer = plates },
		{ head = "Growth Spurt 4", done = spurts >= 4 },
	}
	local doneCount = 0
	for _, s in ipairs(steps) do if s.done then doneCount += 1 end end
	for _, s in ipairs(steps) do
		if not s.done then
			workoutDoneAt, workoutWasOpen = nil, true
			local d = s.doer and s.doer() or nil
			if d and d.kind == "forge" and not d.afford then d.kind = "grow" end
			local g = d or { kind = "grow", button = "WHAT TO TRAIN", icon = "arrow-big-up", sub = "Train to fill your bar" }
			g.title = "TODAY'S WORKOUT " .. doneCount .. "/" .. #steps
			g.head = s.head .. (if s.count then " (" .. s.count .. "/3)" else "")
			g.fraction = doneCount / #steps
			g.workout = true
			return g
		end
	end
	-- all done: say so for 90 s, only when it was finished during this visit, then the normal card
	if not workoutWasOpen then return nil end
	workoutDoneAt = workoutDoneAt or os.clock()
	if os.clock() - workoutDoneAt > 90 then return nil end
	return { kind = "grow", title = "TODAY'S WORKOUT " .. #steps .. "/" .. #steps, head = "Workout done!",
		sub = "Tomorrow: your daily workout", fraction = 1, button = "WHAT TO TRAIN", icon = "star", workout = true }
end

local function refresh()
	local data = ClientData.Get()
	local step = data and data.onboarding and data.onboarding.tutorialStep or Onboarding.Done
	local talking = UIBus.GuideRunning == true or UIBus.DexTalking == true or UIBus.StoryBusy == true
	-- (12 Nov) in Chapter 1 only the FREE TRAINER chip shows (the tutorial's own line guides the rest)
	local inChapter = data ~= nil and step < Onboarding.Done and step >= (Onboarding.ChapterFromStep or Onboarding.Done)
	-- (4 Dec, early-game rework #7) the FREE TRAINER chip only once the beach's CHEST set is done (it was one more new thing
	-- in the Benny -> beach rush)
	local chapterGoal = nil
	if inChapter and not talking then
		chapterGoal = if data.growthSpurts == 1 then recordGoal(data, recordLifts[1], true) else nil
		if not chapterGoal and step > (Onboarding.BeachChestStep or 0) then chapterGoal = agencyGoal(data) end
	end
	if not data or talking or (step < Onboarding.Done and not chapterGoal) then
		card.frame.Visible = false
		return
	end
	-- (16 Dec, full audit) the MEGA GIFT LIFT card branch is gone: nothing sets its attribute since v4134 (owner removed the
	-- gift's arrow and takeover)
	goal = chapterGoal or workoutGoal(data) or pick(data)
	show(goal)
	-- (15 Dec) the next boss / rank / body step (after the tutorial; each line only when it applies)
	do
		local lines = {}
		if not chapterGoal then
			local okS, b = pcall(Story.Current, data)
			if okS and type(b) == "table" and not UIBus.FeatureLocked("ArmWrestle") then table.insert(lines, "<b>Boss</b>  " .. tostring(b.name)) end
			local okR, _, total = pcall(function() return LiftRanks.Bests(data, Machines.List) end)
			if okR and total then
				local index = LiftRanks.RankFor(total)
				local nextRank = LiftRanks.Ranks[index + 1]
				if nextRank then
					local name = if nextRank.secret or nextRank.hidden then "???" else tostring(nextRank.name)
					table.insert(lines, "<b>Rank</b>  " .. name .. "  " .. LiftRanks.Commas(math.floor(total)) .. " / " .. LiftRanks.Commas(nextRank.total) .. " lb")
				end
			end
			local spurts = data.growthSpurts or 0
			if not GrowthSpurts.IsMaxed(spurts) then
				local okH, h = pcall(GrowthSpurts.GetHeight, spurts + 1)
				if okH and h then table.insert(lines, "<b>Body</b>  " .. GrowthSpurts.FormatHeight(h) .. " at Growth Spurt " .. (spurts + 1)) end
			end
		end
		infoText.Text = table.concat(lines, "\n")
		infoText.Visible = #lines > 0
	end
	card.frame:SetAttribute("ShowDuringQuietStart", goal.kind == "bench")
	card.frame:SetAttribute("CardPriority", if goal.kind == "bench" then RightColumn.Priority.GrowReady - 1 else RightColumn.Priority.NextGoal)
	card.frame.Visible = true
end

local going = false
if card.Activated then
	card.Activated:Connect(function()
		if not goal or going then return end
		Audio.PlayUI("Click")
		if goal.kind == "boss" and goal.here then
			local storyRemote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("Story")
			if storyRemote and not UIBus.MomentOn() then storyRemote:FireServer("Card", goal.bossId) end
		elseif goal.kind == "gym" or goal.kind == "boss" or goal.kind == "agency" or goal.kind == "bench" or goal.kind == "record" or goal.kind == "opponent" then
			going = true
			local kind, target = goal.kind, goal.target
			task.spawn(function()
				pcall(GuidePath.Teleport, target)
				going = false
				-- (6 Dec founder shift: GO TO AGENCY left you at the desk with the same card and a prompt a kid may not see)
				-- arriving at the Agency opens it, as if its prompt was pressed (same as CoralTrainersClient's GO)
				if kind ~= "agency" then return end
				task.wait(0.4)
				local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				local best, bestD = nil, 12
				for _, p in ipairs(workspace:GetDescendants()) do
					if root and p:IsA("ProximityPrompt") and p.Name == "TrainerPrompt" and p.Enabled then
						local par = p.Parent
						local pos = if par:IsA("Attachment") then par.WorldPosition elseif par:IsA("BasePart") then par.Position else nil
						if pos and (pos - root.Position).Magnitude < bestD then best, bestD = p, (pos - root.Position).Magnitude end
					end
				end
				if best then pcall(function() best:InputHoldBegin() task.wait(best.HoldDuration + 0.05) best:InputHoldEnd() end) end
			end)
		elseif goal.kind == "hall" then
			UIBus.OpenHallChoice:Fire()
		elseif goal.kind == "stars" then
			UIBus.OpenStarTrack:Fire()
		elseif goal.kind == "recordHome" then
			GuidePath.Show(goal.target, "NextGoal")
		elseif goal.kind == "forge" then
			local remote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("PumpShop")
			if remote then remote:FireServer("GoForge") end
		else
			UIBus.OpenNeeds:Fire()
		end
	end)
end

ClientData.Changed:Connect(function(path)
	local key = path and path[1]
	if key == "machines" or key == "growthSpurts" or key == "story" or key == "onboarding" or key == "plateTiers" or key == "alter" or key == "trainers" then refresh() end -- (coins: the 2 s loop)
end)
task.spawn(function()
	while true do
		refresh()
		task.wait(2)
	end
end)

end
run()
return true
