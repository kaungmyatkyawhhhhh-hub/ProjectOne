local function run()
-- TutorialClient: the first 5 minutes, after the menu and the genetics reveal. Steps come from Config.Onboarding.
-- Owner's UI v2 (mockup 11): each step's short line goes to the top band (Notify.SetBand), a green SKIP TUTORIAL sits
-- under it (tap twice: the first tap asks "Tap again to skip"), and the step's coach pages show in a dialog at the bottom
-- (a live portrait of the Coach NPC, "Coach Dex · Reward (coin) 50", the words, "Tap to continue (1/3)"). On a machine
-- there is no dialog, so it never covers the machine HUD (the band has the step's line). Steps that lead to a machine
-- draw a glowing path of dots on the floor (Shared/UI/GuidePath: Roblox pathfinding, so it walks around equipment) and
-- outline the machine.
-- Progress is saved through the server, so a player who leaves mid-tutorial picks up where they were.
-- Prompt 53a (23 Oct): the new UI. The dialog (Shared/UI/CoachDialog), the gold marker with the target's name over it
-- (GuidePath.Mark), the band (a dark pill, Notify), SKIP (dark pill; "TAP AGAIN TO SKIP" in gold) and, for a button on
-- screen (the shake slot, STOP, Stats, Muscles), the Spotlight (Shared/UI/Spotlight: the rest dims, a gold glow and a
-- bouncing gold arrow). The steps and rewards are unchanged.
-- Prompt 68 (27 Oct, tester: "confusing, breaks midway"): no genetics reveal before it (new players start at x1.00, the
-- server places them at the start spot on "TutorialStart"); a step's timeout and a "seconds" step only count while the
-- step can be done (the tutorial on screen, no window open, not teleporting, and off a machine unless the step is about the
-- machine), so nothing is skipped while the player is still lifting or looking at a window; the step's line comes back in
-- the band every BandAgain seconds while the player hasn't done it; the Goal step points at the GROWTH SPURT card (its
-- "Train next" window); the Coach step has a timeout too (a missed Talk never holds the player).
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Onboarding = require(Shared.Config.Onboarding)
-- (10 Dec, tutorial audit) "{LEAVE}" in a step line = how THIS device leaves a machine: a phone only with the red STOP,
-- PC with Space, a gamepad with A (MachineClient: jump-only leave, phone STOP)
local function leaveWords(text)
	if type(text) ~= "string" or not string.find(text, "{LEAVE}", 1, true) then return text end
	local UIS = game:GetService("UserInputService")
	local words = if UIS.TouchEnabled and not UIS.KeyboardEnabled then "Tap STOP"
		elseif UIS.GamepadEnabled and not UIS.KeyboardEnabled then "Press A to leave" else "Press SPACE to leave"
	return (string.gsub(text, "{LEAVE}", words))
end
local Quests = require(Shared.Config.Quests)
local Stamina = require(Shared.Config.Stamina)
local ClientData = require(Shared.ClientData)
local Theme = require(Shared.UI.Theme)
local Kit = require(Shared.UI.Kit)
local Notify = require(Shared.UI.Notify)
local UIBus = require(Shared.UI.UIBus)
local Audio = require(Shared.Audio)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local New, Colors, Spacing = Theme.New, Theme.Colors, Theme.Spacing


------------------------------------------------------------------------
-- Wait for the menu, the data, and the genetics reveal
------------------------------------------------------------------------
local data = ClientData.Get()
local savedStep = data.onboarding.tutorialStep or Onboarding.Done
if savedStep >= Onboarding.Done or savedStep > #Onboarding.Steps then return end
UIBus.WaitForMenu()

-- First-time players enter the gym as soon as Play is ready.
if savedStep == 1 then Remotes.PlayerAction:FireServer("TutorialStart") end
-- (prompt 68) the first look: once the server has put the player at the start spot, the camera high behind them looking
-- down the way to the Flat Bench, so the gold arrows on the floor show (from the usual low angle the player's own body
-- hid the whole path)
if savedStep == 1 and Onboarding.StartFacing then
	task.spawn(function()
		local t0 = os.clock()
		local rootPart
		repeat
			local character = player.Character
			rootPart = character and character:FindFirstChild("HumanoidRootPart")
			local there = rootPart and (rootPart.Position * Vector3.new(1, 0, 1) - Onboarding.StartSpot * Vector3.new(1, 0, 1)).Magnitude < 4
			if there then break end
			task.wait(0.1)
		until os.clock() - t0 > 4
		task.wait(0.3)
		local camera = Workspace.CurrentCamera
		if not camera or not rootPart or camera.CameraType ~= Enum.CameraType.Custom then return end
		local flat = (Onboarding.StartFacing - rootPart.Position) * Vector3.new(1, 0, 1)
		if flat.Magnitude < 0.1 then return end
		flat = flat.Unit
		local left = -Vector3.new(-flat.Z, 0, flat.X)
		camera.CFrame = CFrame.lookAt(rootPart.Position - flat * 6 + left * 2.5 + Vector3.new(0, 11, 0), rootPart.Position + flat * 6 - Vector3.new(0, 2.5, 0))
	end)
end

------------------------------------------------------------------------
-- Coach line
------------------------------------------------------------------------
local gui = Theme.ScreenGui({ Name = "Tutorial", DisplayOrder = 23, Parent = playerGui }) -- above the stats screen (22), under open panels (24+)
local line = Theme.Panel({
	Name = "CoachLine",
	AnchorPoint = Vector2.new(0.5, 0),
	Size = UDim2.fromOffset(0, 40),
	AutomaticSize = Enum.AutomaticSize.X,
	Parent = gui,
}, {
	New("UIPadding", { PaddingLeft = UDim.new(0, Spacing.L), PaddingRight = UDim.new(0, Spacing.L) }),
	Theme.List(Enum.FillDirection.Horizontal, "S"),
})
New("Frame", { LayoutOrder = 1, Size = UDim2.fromOffset(Spacing.S, Spacing.S), BackgroundColor3 = Colors.Text, Parent = line }, { Theme.Round("Round") })
local lineText = Theme.Text({ LayoutOrder = 2, Font = "Regular", TextSize = "Body", AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1), Parent = line })

local statsOpen = false
local onMachine = nil -- MachineId of the machine the player is on
-- (9 Dec, live play: "Get back on the X and finish your reps!" nagged the moment you stepped off) the back line waits
-- BackAfter s after leaving and shows once; the arrow, marker and GO TO still lead back meanwhile
local BackAfter = 20
local leftAt = -math.huge
local backRefreshed = -math.huge
local NEAR = 12 -- (9 Dec) at the target's standing spot: no GO TO button (you're there; its prompt seats you)
local nearHid = false
local atTarget -- (below: on the step's machine, or the one the arrow led to)
local function placeLine()
	-- the top row (TopBar: coins / level / height) owns the top center: sit just under it. While the stats screen is
	-- open the row hides, so the line moves up to the top (it draws above the stats screen).
	local spurtGui = playerGui:FindFirstChild("TopBar")
	local bar = spurtGui and spurtGui:FindFirstChild("Row", true)
	line.AnchorPoint = Vector2.new(0.5, 0)
	if not statsOpen and spurtGui and spurtGui.Enabled and bar and bar:IsA("GuiObject") and bar.AbsoluteSize.Y > 0 then
		-- both are Theme.ScreenGuis (same inset), so the bar's AbsolutePosition is in this gui's space
		line.Position = UDim2.new(0.5, 0, 0, bar.AbsolutePosition.Y - gui.AbsolutePosition.Y + bar.AbsoluteSize.Y + Spacing.S)
	else
		line.Position = UDim2.new(0.5, 0, 0, Spacing.S)
	end
end

-- (owner, 13 Oct: one hint at a time, in the top band, gone after 4 s: the step's line goes to Notify's band; the old
-- coach line pill stays hidden)
line.Visible = false
local shownText = nil
local bandAt = 0 -- (prompt 68) the step's live seconds when its line last showed in the band
local BandAgain = 10 -- (4 Dec rework #8: was 12, and Notify's once-a-minute rule blocked it)
-- (14 Dec, owner: "why does it keep repeating ... almost every line") each line shows in the band ONCE: going back to a
-- step's machine, or the same words again later, no longer brings it back, and there is no 10 s reminder; the GO button
-- and the arrow still lead
local bandSaid = {}
local function setLine(text, persistent: boolean?)
	if text == shownText then return end
	shownText = text
	lineText.Text = text
	if bandSaid[text] then
		Notify.SetBand(nil)
	else
		bandSaid[text] = true
		Notify.SetBand(text, persistent, persistent)
	end
	bandAt = 0
end
local function lineAgain()
	-- (14 Dec: no repeats)
end

------------------------------------------------------------------------
-- SKIP TUTORIAL and the coach dialog (mockup 11)
------------------------------------------------------------------------
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets -- the same top as Notify's band and toasts, so they line up
local root = Kit.Root(gui)
-- (22 Oct, owner) a small dark SKIP pill top-right (was a big green SKIP TUTORIAL bar under the band). Prompt 53: always
-- the same spot, just under the top bar on the right (Shared/UI/SkipPill: tap twice, the first tap turns it gold, "TAP AGAIN
-- TO SKIP").
local skipPill = nil -- (made below, once finish exists)
local skipReady = false
local applySkip -- (below)
-- (owner, 21 Oct) SKIP TUTORIAL only after the player has been in the game for SkipAfter seconds: counted from when the
-- menu is gone and the genetics screen has closed, so a new player sees the first step before the way out
local SkipAfter = 5
task.spawn(function()
	UIBus.WaitForMenu()
	task.wait(1.5) -- (the genetics screen opens a moment after Play)
	while UIBus.GeneticsUp do
		UIBus.GeneticsVisible.Event:Wait()
	end
	task.wait(SkipAfter)
	skipReady = true
	if applySkip then applySkip() end
end)

-- (prompt 39) the Coach Dex dialog lives in Shared/UI/CoachDialog now (the unlock guides use the same box)
local CoachDialog = require(Shared.UI.CoachDialog)
local coachDialog = CoachDialog.new(root, Onboarding.FinishCoins or 0)
coachDialog.SetReward(Onboarding.FinishCoins or 0, "at the end") -- (live playtest, 2 Nov: "+750" looked paid already)
local dialog = coachDialog.frame
-- (prompt 28) the dialog and the GO TO button above the hotbar while it shows: on a phone the dialog sat on the shake slot
-- the shake step asks you to tap. (Prompt 53) Both at the bottom centre, above the hotbar / stamina bar
-- (CoachDialog.BottomClear), GO TO 12 px above the dialog when it shows, never over the character.
-- (owner, 12 Nov critic review: "you can't see your own body") Dex's box sits at the TOP centre now, in the band's place
-- (the band hides while he talks: it repeated him), and GO TO sits alone at the bottom: nothing on the character.
task.spawn(function()
	while gui.Parent do
		local clear = CoachDialog.BottomClear(root)
		local height = coachDialog.Height()
		dialog.Position = UDim2.new(0.5, 0, 0, Notify.Top + height)
		local go = root:FindFirstChild("GoTo")
		if go then go.Position = UDim2.new(0.5, 0, 1, -clear) end
		task.wait(0.2)
	end
end)
-- on a machine the machine HUD owns the screen: no dialog (the band shows the step's line)
local function placeDialog()
	if onMachine and coachDialog.IsShowing() then coachDialog.Hide() end
end
local function showCoach(step)
	if step and not onMachine and step.coach then coachDialog.Show(step.coach) else coachDialog.Hide() end
end

------------------------------------------------------------------------
-- The glowing path + outline to the step's machine (Shared/UI/GuidePath; the Growth Spurt's Go buttons use it too)
------------------------------------------------------------------------
local GuidePath = require(Shared.UI.GuidePath)
local function showPath(machineId) GuidePath.Show(machineId, "Tutorial") end
local function hidePath() GuidePath.Hide("Tutorial") GuidePath.StopWalk() end
local markedTarget = nil -- (22 Oct) the target the gold marker + arrow are on

-- (prompt 11, 21 Oct) "GO TO FLAT BENCH" above the coach dialog, only while a step leads to a machine the player isn't on.
-- (22 Oct, owner) It TELEPORTS: a short fade to black, the server puts the player in front of the target facing it (off a
-- machine first; GoToService), the fade back in (GuidePath.Teleport); the gold marker + arrow are on the target.
-- (prompt 53) the gold ChunkyButton at its normal size (~30% of a phone screen), placed by the loop above
local goButton = Kit.Button("Gold", "Go to bench", { Name = "GoTo", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -130), Visible = false,
	Parent = root }, { minWidth = 240, height = 38, textSize = 15 }) -- (16 Dec: grows for long machine names)
Theme.SetChrome(goButton) -- (owner, 23 Oct, chrome reset: clean italic dark words on metallic gold, no shine)
local walking = false -- (a teleport is running)
local firstBench = {
	promptReported = false,
	lastTap = -math.huge,
}
-- (9 Dec, B4 live bug: "you get yanked onto machines") the PICK closes by itself instead of picking for you; while it's
-- closed (dismissed) the machines left glow, GO reads "Pick a muscle" and opens it again, sitting on one counts as the pick
local pickState = { dismissed = false }
local PICK_LABEL = "Pick a muscle"
local arrivedAt = nil -- the target the last teleport put the player at (its GO TO button stays hidden)
local lastTeleportAt = -math.huge -- (3 Nov: the server takes one teleport per 3 s, GoToService.Cooldown)
local function growthRunning(): boolean
	local ok, GrowthFX = pcall(require, Shared.VFX.GrowthFX)
	return ok and GrowthFX.Running ~= nil and GrowthFX.Running() == true
end
local function goNow(target, dash: boolean?)
	if walking or not target then return end
	walking = true
	lastTeleportAt = os.clock()
	Audio.PlayUI("Click")
	task.spawn(function()
		-- (there: the button steps aside, it sat over the machine and its Occupy prompt)
		-- (26 Nov, Phase 2d) an autoGo inside the gym is a 2 s DASH (Onboarding.AutoGoDash), not a black fade
		local useDash = dash == true and Onboarding.AutoGoDash == true and string.sub(tostring(target), 1, 4) ~= "Gym:"
		if GuidePath.Teleport(target, { dash = useDash }) then arrivedAt = target end
		walking = false
		if goButton.Parent then Kit.SetButton(goButton, "Gold", goButton:GetAttribute("Label") or "Go") end
		if arrivedAt == goButton:GetAttribute("Target") then goButton.Visible = false end
	end)
end
goButton.Activated:Connect(function()
	if goButton:GetAttribute("FirstBench") == true then
		if os.clock() - firstBench.lastTap < 1 then return end
		firstBench.lastTap = os.clock()
		Audio.PlayUI("Click")
		if GuidePath.Near("FlatBench", NEAR) then
			Remotes.PlayerAction:FireServer("FirstBenchTrain")
			return
		end
	end
	-- (16 Dec) the ShopBar step: GO = Coach Dex's shop, opened on PLATES (PumpShopService GoForge: moves you there and opens it)
	if goButton:GetAttribute("GoForge") == true then -- (set by refreshStep: this handler sits above stepDef)
		if os.clock() - lastTeleportAt < 3.3 then return end
		lastTeleportAt = os.clock()
		Audio.PlayUI("Click")
		local shopRemote = Remotes:FindFirstChild("PumpShop")
		if shopRemote then shopRemote:FireServer("GoForge") end
		return
	end
	if goButton:GetAttribute("Target") == "Pick" then -- (9 Dec, B4) the closed pick opens again
		Audio.PlayUI("Click")
		pickState.dismissed = false
		goButton.Visible = false
		return
	end
	goNow(goButton:GetAttribute("Target"))
end)
-- (16 Nov, funnel: 17% of new players left between 75% and the first Growth Spurt, i.e. while switching to the crunch
-- bench and the pull-up bar; each switch cost a dialog, a GO TO tap and a seat) a step with autoGo takes the player
-- there by itself, a short beat after the last set ended, and seats them (GoToService). GO TO stays as the fallback.
local autoGoneFor = nil
local function targetName(target): string
	if target == "Coach" then return Quests.CoachName end
	if target == "Ned" then return "Noodle Ned" end -- (16 Dec)
	local Machines = require(Shared.Config.Machines)
	local machine = Machines.ById[target]
	return if machine then machine.name else "it"
end
local function goLabel(target): string
	return "Go to " .. targetName(target)
end

------------------------------------------------------------------------
-- What the player is doing
------------------------------------------------------------------------
local statsOpenTime = 0 -- seconds Stats has been open during the current step
local needsOpenTime = 0 -- (prompt 68) seconds the Growth Spurt's "Train next" window has been open during the step
local needsSeenThisStep = false
local stepLiveTime = 0 -- (prompt 68) seconds the current step could be done (its timeout and "seconds" count these)
local statsSeenThisStep = false
local drankShake = false -- during the current step
local stepIndex = data.onboarding.tutorialStep
local stepReps = 0
local stepStarted = os.clock()

local advance -- forward declaration
local updateSpotlight -- (below)
local autoDrank = false -- the shake step's safety net already drank the shake for the player

-- (26 Nov, Phase 2d: PICK YOUR NEXT MUSCLE) the Squat / Crunch / Pull-Up slots run in the order the player picks
-- (Onboarding.ChoiceGroup). Saved step numbers stay: slot k's Go / Lift steps take the picked muscle's Go / Lift
-- definitions; the Stop steps between slots get a neutral line. The order is saved in settings.tutorialPick.
local choiceSlots = {} -- { { go = index, lift = index } } in step order
local choiceById = {}
for _, id in ipairs(Onboarding.ChoiceGroup or {}) do
	for index, step in ipairs(Onboarding.Steps) do
		if step.id == id then
			table.insert(choiceSlots, { go = index, lift = index + 1, id = id })
			choiceById[id] = { go = Onboarding.Steps[index], lift = Onboarding.Steps[index + 1] }
		end
	end
end
table.sort(choiceSlots, function(a, b) return a.go < b.go end)
local choiceOrder = {}
do
	local saved = data.settings and data.settings.tutorialPick
	if type(saved) == "table" then
		for _, id in ipairs(saved) do if choiceById[id] and not table.find(choiceOrder, id) then table.insert(choiceOrder, id) end end
	end
end
local function slotOf(index: number): (number?, string?)
	for k, slot in ipairs(choiceSlots) do
		if index == slot.go then return k, "go" end
		if index == slot.lift then return k, "lift" end
	end
	return nil, nil
end
local function choiceLeft(): { string }
	local left = {}
	for _, slot in ipairs(choiceSlots) do if not table.find(choiceOrder, slot.id) then table.insert(left, slot.id) end end
	return left
end
local function stepDef()
	local k, part = slotOf(stepIndex)
	if k then
		local id = choiceOrder[k]
		if not id and #choiceLeft() == 1 then id = choiceLeft()[1] end
		if id and choiceById[id] then return choiceById[id][part] end
	end
	local step = Onboarding.Steps[stepIndex]
	-- a Stop step between two slots: neutral words (the next muscle is the player's pick)
	if step and step.autoLeave and #choiceSlots > 0 and stepIndex > choiceSlots[1].go and stepIndex < choiceSlots[#choiceSlots].go then
		return { id = step.id, text = "Pick your next muscle.", onMachineText = "Set complete. Pick your next muscle when the set ends.", autoLeave = true, done = step.done, timeout = step.timeout }
	end
	return step
end
-- the pick is needed at a slot's Go step when that slot's muscle isn't chosen yet and more than one is left
local function pickNeeded(): boolean
	local k, part = slotOf(stepIndex)
	return k ~= nil and part == "go" and choiceOrder[k] == nil and #choiceLeft() > 1
end

-- (owner, 3 Nov) Chapter 1 (after Growth Spurt 1, to Growth Spurt 2; Config/Onboarding): story waits, Beach Gym targets,
-- windows, genetics and the Growth Spurt's needs
local Machines = require(Shared.Config.Machines)
local MusclesCfg = require(Shared.Config.Muscles)
local GrowthSpurtsCfg = require(Shared.Config.GrowthSpurts)
local Story = require(Shared.Config.Story)
local BarsCfg = require(Shared.Config.Bars) -- (16 Dec: the ShopBar step)
local okTown, Town = pcall(require, Shared.Config.Town)
local windowWasClosed = false -- (a "window" step: the window was closed at some point during the step)
local teleportedFor = nil -- (the step whose `teleport` already ran)
local geneticsKept = false
local function storyBusy(): boolean
	if UIBus.StoryBusy then return true end
	for _, name in ipairs({ "StoryScene", "StoryCard" }) do
		local g = playerGui:FindFirstChild(name)
		if g and g:IsA("LayerCollector") and g.Enabled then return true end
	end
	return false
end
local function storySeen(key: string): boolean
	local s = ClientData.Get().story
	return type(s) == "table" and type(s.seen) == "table" and s.seen[key] == true
end
local function spurtProgress()
	local d = ClientData.Get()
	return GrowthSpurtsCfg.Progress(d, MusclesCfg.Groups, Machines.TrainableMuscles(d.growthSpurts or 0))
end
-- the Beach Gym's machine types for a muscle group (by their main muscle), in the machine list's order
local beachIdsCache = {}
local function beachIdsFor(groupId: string): { string }
	if beachIdsCache[groupId] then return beachIdsCache[groupId] end
	local present = {}
	for _, model in ipairs(CollectionService:GetTagged("Machine")) do
		if model:IsA("Model") and model:GetAttribute("Gym") == "Beach" and model:GetAttribute("Members") ~= true and model:GetAttribute("Club") == nil
			and model:GetAttribute("Dumbbell") ~= true then
			present[model:GetAttribute("MachineId") or ""] = true
		end
	end
	local list = {}
	for _, machine in ipairs(Machines.List) do
		if present[machine.id] and machine.trains ~= "Stamina" and machine.muscles and machine.muscles[1] then
			local muscle = MusclesCfg.ById[machine.muscles[1].id]
			if muscle and muscle.group == groupId and not table.find(list, machine.id) then table.insert(list, machine.id) end
		end
	end
	if #list > 0 then beachIdsCache[groupId] = list end -- (streaming: looked up again until the gym is on this device)
	return list
end
-- the group the Growth Spurt needs most (furthest behind, one the Beach Gym can train) and its share of the goal
local stickyGroup = nil -- (3 Dec, owner: "ARM FULL go train BACK ... 1 rep ... BACK FULL go train ARM, keeps looping")
local function neededGroup()
	local p = spurtProgress()
	if p.ready or p.maxed then return nil, 1 end
	-- the group being worked on stays the target until it's really full (the furthest-behind pick flipped after 1 rep
	-- whenever two groups were close)
	if stickyGroup then
		local share = (p.groups[stickyGroup.id] or 0) / math.max(p.required, 1)
		if share < 1 then return stickyGroup, share end
	end
	local best, bestShare = nil, math.huge
	for _, group in ipairs(MusclesCfg.Groups) do
		local share = (p.groups[group.id] or 0) / math.max(p.required, 1)
		if share < 1 and share < bestShare and #beachIdsFor(group.id) > 0 then best, bestShare = group, share end
	end
	stickyGroup = best
	return best, bestShare
end
-- what a step leads to: the target, its marker word, the GO button's words, the machine types that count
local function stepTarget(step): (string?, string?, string?, { string }?)
	if not step then return nil end
	if step.id == "ShopBar" and (tonumber(ClientData.Get().coins) or 0) < ((BarsCfg.List[1] and BarsCfg.List[1].price) or 0) then return nil end -- (16 Dec)
	if step.done.type == "spurtReady" then
		local group = neededGroup()
		if not group then return nil end
		local ids = beachIdsFor(group.id)
		return "Beach:" .. table.concat(ids, ","), string.upper(group.name), "GO TRAIN " .. string.upper(group.name), ids
	end
	if not step.target then return nil end
	return step.target, step.name, step.label, step.done.machines
end
-- on a machine the step wants (its list, its machine, or its target)
local function onStepMachine(step): boolean
	if not onMachine or not step then return false end
	local _, _, _, ids = stepTarget(step)
	if ids then return table.find(ids, onMachine) ~= nil end
	if step.done.machine then return step.done.machine == onMachine end
	return atTarget(step)
end

-- (prompt 53a) the Spotlight on the button the step needs (prompt 20's arrow over the shake, now for every button): on a
-- machine with a "Tap STOP, then..." line, STOP; the shake step, hotbar slot 1 (HotbarClient "Slot_Shake", once the free
-- shake has arrived); Open Stats / Open Muscles, that menu tile until it's open. Re-checked every half second (a button
-- can appear later), never while a window or the genetics screen is up.
local Spotlight = require(Shared.UI.Spotlight)
local SideMenu = require(Shared.UI.SideMenu)
local function needsOpen(): boolean
	return UIBus.NeedsIsOpen ~= nil and UIBus.NeedsIsOpen() == true
end
local plateBeat = {
	model = nil :: Model?,
	startWeight = nil :: number?,
	lastWeight = nil :: number?,
	completedWeight = nil :: number?,
	card = nil :: GuiObject?,
}
local BenchRack = require(Shared.UI.PlateRack)
local function spotlightTarget(step): (GuiObject?, string?)
	if not step or player:GetAttribute("WindowOpen") or UIBus.GeneticsUp then return nil, nil end
	if step.id == "StopBench" and onMachine == "FlatBench" then
		local hud = playerGui:FindFirstChild("MachineHud")
		local function control(name)
			local button = hud and hud:FindFirstChild(name, true)
			if button and button:IsA("GuiButton") and button.Visible then return button end
			return nil
		end
		local rackOpen = BenchRack.IsOpen()
		if plateBeat.completedWeight then
			return if rackOpen then control("PlatesOpen") else control("Exit"), if rackOpen then "Tap Done" else "Leave bench"
		end
		if not rackOpen and plateBeat.card == nil then
			local weight = plateBeat.model and tonumber(plateBeat.model:GetAttribute("LoadoutTotal"))
			if weight and plateBeat.startWeight and weight > plateBeat.startWeight then return nil, nil end
			if BenchRack.TutorialPair() then return control("PlatesOpen"), "Tap CHANGE" end
		elseif rackOpen then
			if plateBeat.card and plateBeat.card.Parent then return plateBeat.card, "Add plates" end
			local weight = plateBeat.model and tonumber(plateBeat.model:GetAttribute("LoadoutTotal"))
			if weight and plateBeat.startWeight and weight > plateBeat.startWeight then return control("PlatesOpen"), "Tap Done" end
		end
		return nil, nil
	end
	-- (prompt 68) the Goal step: the GROWTH SPURT card (on a machine its small strip at the top left opens the same window)
	if step.done.type == "spurtOpen" or (step.spotSpurt and spurtProgress().ready) then
		local strip = UIBus.SpurtStrip
		if strip and strip.Visible and strip.Parent and strip.Parent.Visible then return strip, "Tap it" end
		if not onMachine then return UIBus.SpurtTile, "Tap it" end
		return nil, nil
	end
	-- (9 Dec, owner on v3491: the green TAP STOP arrow in chapter 1) the STOP arrow only in the core tutorial
	if onMachine and step.onMachineText and not onStepMachine(step) and stepIndex < (Onboarding.ChapterFromStep or Onboarding.Done) then
		-- (10 Dec: no arrow; the step's line says how this device leaves: {LEAVE}, leaveWords)
		return nil, nil
	end
	if step.done.type == "shake" then
		local hotbar = playerGui:FindFirstChild("Hotbar")
		local slot = hotbar and hotbar:FindFirstChild("Slot_Shake", true)
		return slot and slot:FindFirstChild("Face") :: GuiObject?, "Tap it"
	end
	-- (10 Dec: STATS moved into the MENU drawer, MUSCLES is the side button) Button() gives the MENU tile for a drawer tile
	if step.done.type == "statsOpen" and not statsOpen then
		return SideMenu.Button("Stats"), if SideMenu.ColumnIds and SideMenu.ColumnIds.Stats then "Tap Stats" else "Open More, tap Stats"
	end
	if step.done.type == "statsOpenFor" and not statsOpen then return SideMenu.Button("Muscles"), "Tap Muscles" end
	-- (3 Nov) a side menu tile the step needs (GENETICS, INVENTORY, TRAINERS), off a machine
	if step.tile and not onMachine then return SideMenu.Button(step.tile), "Tap it" end
	return nil, nil
end
function updateSpotlight()
	-- (3 Nov) the genetics screen runs its own spotlight (the tutorial's REROLL / KEEP walk-through): hands off
	if UIBus.GeneticsUp then return end
	local object, word = nil, nil
	if stepIndex < Onboarding.Done then object, word = spotlightTarget(stepDef()) end
	if Spotlight.Pointed() ~= object then Spotlight.Point(object, word) end
end

-- Keep the next action in the existing tutorial band and only point at a plate while the rack is open.
local function benchPlateLine(): string?
	plateBeat.card = nil
	if onMachine ~= "FlatBench" or not plateBeat.model then return nil end
	if plateBeat.completedWeight then
		local record = tostring(plateBeat.completedWeight) .. " lb lifted!"
		if BenchRack.IsOpen() then return record .. " Tap Done to close the rack." end
		return leaveWords(record .. " {LEAVE} to keep going.") -- (14 Dec: the Growth Spurt card isn't on screen yet at this step)
	end
	local base = Machines.ById.FlatBench.tiers[1].weight
	local weight = tonumber(plateBeat.model:GetAttribute("LoadoutTotal")) or base
	plateBeat.startWeight = plateBeat.startWeight or plateBeat.lastWeight or weight
	if weight > plateBeat.startWeight then
		return if BenchRack.IsOpen() then weight .. " lb loaded. Tap Done." else "Lift once at " .. weight .. " lb."
	end
	local pair, card = BenchRack.TutorialPair()
	plateBeat.card = card
	if not pair then return "Keep lifting to unlock heavier plates." end
	return if BenchRack.IsOpen() then "Tap " .. pair .. " LB to add a pair." else "Heavier plates ready. Tap CHANGE."
end

-- (owner, 2 Nov: "when u exit the machine while ur doing the bench/squat in the tutorial, show an arrow to that machine
-- again until the player do the reps") a reps step's machine: its own (done.machine), else the one an earlier step led
-- to (the bench for FirstLift / FillBar)
local function repsHome(step): string?
	if not step or step.done.type ~= "reps" then return nil end
	if step.done.machine then return step.done.machine end
	for i = stepIndex - 1, 1, -1 do
		local earlier = Onboarding.Steps[i]
		if earlier and earlier.target then return earlier.target end
	end
	return nil
end

-- (14 Dec, owner: "it says check my growth spurt goal but that frame isnt even here like the one on top right") the last
-- step's line says WHAT to train itself, read from the Growth Spurt card's own "Needs ..." line, and only sends the player
-- to the card (top right) when that card is really on screen
-- (14 Dec, owner: "why does it keep repeating, i already know what the top right card means after the first time") the
-- card is named once; after that the line only changes when the muscles it needs change
local cardNamed = false
local lastGoalWords, lastGoalLine = nil, nil
local function growthGoalLine(): string
	local strip = UIBus.SpurtStrip
	local needs = strip and strip:FindFirstChild("Needs")
	local words = if needs and needs:IsA("TextLabel") then needs.Text else ""
	if words == lastGoalWords and lastGoalLine then return lastGoalLine end
	local screen = strip and strip:FindFirstAncestorOfClass("ScreenGui")
	local shown = strip ~= nil and strip.Visible and strip.Parent ~= nil and strip.Parent:IsA("GuiObject") and strip.Parent.Visible
		and screen ~= nil and screen.Enabled
	local line
	local low = string.lower(words)
	if string.sub(low, 1, 6) == "needs " and #words > 6 then
		line = "Train " .. string.upper(string.sub(words, 7)) .. " to fill your Growth Spurt" .. (if shown and not cardNamed then " (top right)." else "!")
	elseif shown and not cardNamed then
		line = "Your Growth Spurt card (top right) shows what to train next."
	else
		line = "Keep training to fill your Growth Spurt and grow taller!"
	end
	if shown then cardNamed = true end
	lastGoalWords, lastGoalLine = words, line
	return line
end

local coachShownFor = nil
local function refreshStep()
	local step = stepDef()
	if not step then return end
	-- (16 Dec) a step after the grow waits for the GROW transform: no line, arrow or GO over it (one thing at a time)
	if step.waitGrow and growthRunning() then
		hidePath()
		goButton.Visible = false
		if markedTarget then markedTarget = nil GuidePath.Unmark() end
		if shownText then shownText = nil Notify.SetBand(nil) end
		return
	end
	-- (3 Nov) a step that waits while a story scene plays (Benny's chapter shot, the match, Coral's lines): nothing shows
	-- (23 Nov sweep: after the win Dex kept saying "Beat BENNY" for ~15 s over VICTORY and his cliffhanger) a bully
	-- already beaten counts as the story still playing
	if step.waitStory and (storyBusy() or (step.done.type == "beaten" and Story.Beaten(ClientData.Get(), step.done.id))) then
		hidePath()
		goButton.Visible = false
		if markedTarget then
			markedTarget = nil
			GuidePath.Unmark()
		end
		if coachDialog.IsShowing() then coachDialog.Hide() end
		if shownText then
			shownText = nil
			Notify.SetBand(nil)
		end
		return
	end
	-- (26 Nov, Phase 2d) the PICK screen is up: no path, marker or GO TO until the player picks
	if pickNeeded() and pickState.dismissed then
		-- (9 Dec, B4) the pick closed with no tap: nothing moves you; the machines left glow, GO opens the pick again
		hidePath()
		if markedTarget then
			markedTarget = nil
			GuidePath.Unmark()
		end
		goButton:SetAttribute("Target", "Pick")
		if goButton:GetAttribute("Label") ~= PICK_LABEL then
			goButton:SetAttribute("Label", PICK_LABEL)
			if not walking then Kit.SetButton(goButton, "Gold", PICK_LABEL) end
		end
		goButton.Visible = not onMachine and not walking
		setLine("Pick your next muscle: walk to a glowing machine, or tap " .. string.upper(PICK_LABEL) .. ".")
		return
	end
	if pickNeeded() then
		hidePath()
		goButton.Visible = false
		if markedTarget then
			markedTarget = nil
			GuidePath.Unmark()
		end
		Notify.SetBand(nil)
		shownText = nil
		return
	end
	-- (3 Nov) moved there when the step starts (in front of Coral)
	if step.teleport and Onboarding.AutoMove == true and teleportedFor ~= stepIndex and not walking then -- (8 Dec: AutoMove off = the GO button)
		walking = true
		local forStep = stepIndex
		task.spawn(function()
			-- (after a GO TO the server's 3 s cooldown first; done only once it worked, else tried again)
			task.wait(math.max(0, 3.3 - (os.clock() - lastTeleportAt)))
			lastTeleportAt = os.clock()
			if stepIndex == forStep and GuidePath.Teleport(step.teleport) then teleportedFor = forStep end
			walking = false
		end)
	end
	local plateLine = if step.id == "StopBench" then benchPlateLine() else nil
	local text = plateLine or leaveWords((onMachine and step.onMachineText and (step.id == "StopBench" or not onStepMachine(step)) and step.onMachineText) or step.text)
	if step.id == "GrowthSpurt1" and not plateLine then text = growthGoalLine() end
	if step.id == "ShopBar" and not onMachine and stepTarget(step) == nil then text = "Keep lifting to earn coins for the POWER BAR!" end -- (16 Dec) -- (14 Dec: never points at a card that isn't there)
	-- off the machine in the middle of a reps step: the arrow, marker and GO TO lead back to it
	local target, targetWord, targetLabel = stepTarget(step)
	local back = if not target and not onMachine then repsHome(step) else nil
	if back then
		target = back
		text = "Get back on the " .. targetName(back) .. " and finish your reps!"
	end
	if back and os.clock() - leftAt < BackAfter then
		if shownText then shownText = nil Notify.SetBand(nil) end
	elseif not onMachine and step.coach and not back then
		Notify.SetBand(nil)
		shownText = nil
	elseif not back and step.done and step.done.type == "reps" and onStepMachine(step) then
		-- (6 Dec, studio-queue) the rep card says this line: the band no longer flashes it on top first
		if shownText ~= text then shownText = text lineText.Text = text Notify.SetBand(nil) end
	else
		setLine(text, plateLine ~= nil or step.id == "GoBench")
	end
	-- (prompt 68) a step reached on a machine shows its coach pages once the player is off it (they were lost before)
	if coachShownFor ~= stepIndex and not onMachine and not walking then -- (4 Dec rework #9: no Dex box flash mid-dash)
		coachShownFor = stepIndex
		showCoach(step)
	elseif coachDialog.IsShowing() then
		placeDialog()
	end
	if target and (back ~= nil or not onStepMachine(step)) then
		if GuidePath.Target() ~= target then showPath(target) end -- (a spot target: GuidePath.Show skips a repeat itself)
		local directBench = step.id == "GoBench" and not onMachine
		local label = if directBench and GuidePath.Near(target, NEAR) then "Train" else targetLabel or goLabel(target)
		goButton:SetAttribute("Target", target)
		goButton:SetAttribute("GoForge", step.goForge == true) -- (16 Dec: GO opens Coach Dex's shop)
		if goButton:GetAttribute("Label") ~= label then
			goButton:SetAttribute("Label", label)
			if not walking then Kit.SetButton(goButton, "Gold", label) end
		end
		nearHid = arrivedAt ~= target and GuidePath.Near(target, NEAR)
		-- (9 Dec, owner on v3491: GO TO BEACH GYM sat over the lifter) never while seated: the line says it, STOP first
		goButton:SetAttribute("FirstBench", directBench)
		goButton.Visible = not onMachine and (directBench or (arrivedAt ~= target and not nearHid))
		if directBench and gui.Enabled and not firstBench.promptReported then
			firstBench.promptReported = true
			Remotes.PlayerAction:FireServer("FirstBenchPrompt")
		end
		-- (23 Nov, chapter 1 too: only ~half of the players who reach Growth Spurt 1 reach Growth Spurt 2) once per step AND
		-- target (FillSpurt2 leads to a new group each time); also from ANOTHER machine (the last set's): GoToService takes you
		-- off it first, after a 2 s beat to see the set end
		local goKey = tostring(stepIndex) .. "|" .. tostring(target)
		-- (8 Dec, owner: never moved without asking) only a PICK card slot (the player's pick) still moves by itself
		-- (9 Dec, B4: the LAST slot, with no pick left, dashed a kid walking to the Winter Yard onto the Pull-Up Bar) no slot
		-- moves by itself any more: a tapped PICK card dashes you itself (choose -> goNow); everything else is the GO button
		if step.autoGo and Onboarding.AutoMove == true and autoGoneFor ~= goKey and not walking and arrivedAt ~= target then
			autoGoneFor = goKey
			local forStep = stepIndex
			local wait = if onMachine then 2 else 1.4
			task.delay(math.max(wait, 3.3 - (os.clock() - lastTeleportAt)), function()
				-- (owner, 26 Nov: "on the first tutorial dialogue, i think the player wont even have time to react") never
				-- while Coach Dex's box is up: it waits for the box to close (a tap, or its own timer; 10 s at most), then a beat
				local t0 = os.clock()
				-- (4 Dec, early-game rework #1: 3 s, was 10: a kid who doesn't tap the box stood still)
				while coachDialog.IsShowing() and os.clock() - t0 < 3 do task.wait(0.1) end
				task.wait(0.8)
				if stepIndex ~= forStep or onStepMachine(stepDef()) then return end
				-- (4 Dec rework #4) blocked (a window, the picker, a story, the Growth FX, a teleport running): it never
				-- retried before; now the next refresh tries again
				if walking or player:GetAttribute("WindowOpen") or (UIBus.PickOpen and UIBus.PickOpen()) or UIBus.StoryBusy or growthRunning() then
					if autoGoneFor == goKey then autoGoneFor = nil end
					return
				end
				goNow(target, true)
			end)
		end
		-- (22 Oct) the glowing gold marker + arrow on the target, the only machine sign shown (MachineSignsClient)
		if markedTarget ~= target then
			markedTarget = target
			-- (a bully has his own BEAT HIM marker: StoryClient)
			if string.sub(target, 1, 6) == "Bully:" then GuidePath.Unmark() else GuidePath.Mark(target, nil, targetWord or targetName(target)) end
		end
		if UIBus.TutorialTarget ~= target then
			UIBus.TutorialTarget = target
			UIBus.TutorialChanged:Fire()
		end
	else
		hidePath()
		goButton.Visible = false
		if markedTarget then
			markedTarget = nil
			GuidePath.Unmark()
		end
		if UIBus.TutorialTarget ~= nil then
			UIBus.TutorialTarget = nil
			UIBus.TutorialChanged:Fire()
		end
	end
	-- a button the step needs: the Spotlight on it
	updateSpotlight()
end

-- (owner, 27 Oct) on the step's machine, or on the one the arrow led to instead (another of its type, or the closest open
-- machine when every one of that type was taken: GuidePath.LastMachineId)
function atTarget(step): boolean
	if not step or not step.target or not onMachine then return false end
	return onMachine == step.target or onMachine == GuidePath.LastMachineId(step.target)
end

-- Give players time to read the set completion message before transitioning to the next muscle.
local autoLeaveStep = nil
local function check()
	local step = stepDef()
	if not step then return end
	local done = step.done
	if done.type == "onMachine" then
		if atTarget(step) then advance() end
	elseif done.type == "offMachine" then -- (31 Oct, v4) off the machine (the arrow is on STOP meanwhile)
		if not onMachine then advance()
		elseif step.autoLeave and autoLeaveStep ~= stepIndex then
			autoLeaveStep = stepIndex
			local at = stepIndex
			task.delay(2.2, function()
				-- (9 Dec, step 0b) asked again each second while still on, like the STOP button (a lost Leave left STOP up)
				for _ = 1, 4 do
					if stepIndex ~= at or not onMachine then break end
					Remotes:WaitForChild("MachineAction"):FireServer("Leave")
					task.wait(1)
				end
			end)
		end
	elseif done.type == "spurts" then -- (31 Oct) the first Growth Spurt reached
		if (ClientData.Get().growthSpurts or 0) >= done.count then advance() end
	elseif done.type == "reps" then
		if stepReps >= done.count then advance() end
	elseif done.type == "staminaLow" then
		local max = player:GetAttribute("MaxStamina")
		if ClientData.Get().stamina / (type(max) == "number" and max or Stamina.Max) < done.below or stepReps >= done.count then advance() end
	elseif done.type == "statsOpen" then
		if statsOpen then advance() end
	elseif done.type == "statsOpenFor" then
		if statsOpenTime >= done.count then advance() end
	elseif done.type == "shake" then
		if drankShake then advance() end
	elseif done.type == "quest" then
		local quests = ClientData.Get().quests
		if quests and quests.active then advance() end
	elseif done.type == "spurtOpen" then
		if needsOpenTime >= done.count then advance() end
	elseif done.type == "seconds" then
		if stepLiveTime >= done.count then advance() end
	-- (3 Nov) Chapter 1
	elseif done.type == "beaten" then -- the bully beaten and his cliffhanger over
		if Story.Beaten(ClientData.Get(), done.id) and storySeen(done.id .. ":cliff") and not storyBusy() then advance() end
	elseif done.type == "window" then -- that window opened (after being closed during the step)
		local g = playerGui:FindFirstChild(done.gui)
		local up = g ~= nil and g:IsA("LayerCollector") and g.Enabled
		if not up then windowWasClosed = true elseif windowWasClosed then advance() end
	elseif done.type == "inGym" then
		local rootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if rootPart and okTown and Town.AreaOf(rootPart.Position) == done.gym then advance() end
	elseif done.type == "storySeen" then
		if storySeen(done.key) and not storyBusy() then advance() end
	elseif done.type == "genetics" then
		if geneticsKept then advance() end
	elseif done.type == "spurtReady" then
		if (ClientData.Get().growthSpurts or 0) >= 2 or spurtProgress().ready then advance() end
	elseif done.type == "barOwned" then -- (16 Dec) the POWER BAR bought
		if BarsCfg.Owned(ClientData.Get()) >= 1 then advance() end
	elseif done.type == "beatNed" then -- (16 Dec) Noodle Ned's first lift-off won (BossGateServer: stats.beatNed)
		local stats = ClientData.Get().stats
		if type(stats) == "table" and (tonumber(stats.beatNed) or 0) >= 1 then advance() end
	end
end
UIBus.TutorialGeneticsDone.Event:Connect(function()
	geneticsKept = true
	if stepIndex < Onboarding.Done then check() end
end)

local function finish(skipped: boolean?, quiet: boolean?)
	hidePath()
	markedTarget = nil
	GuidePath.Unmark()
	UIBus.TutorialTarget = nil
	UIBus.TutorialChanged:Fire()
	Spotlight.Point(nil)
	shownText = nil
	coachDialog.Hide()
	Notify.SetBand(nil)
	Notify.Reserve(0)
	if skipPill then skipPill.Destroy() skipPill = nil end
	gui:Destroy()
	if skipped then
		Notify.Toast("Tutorial skipped", "Quests and hints are in the menu", "list-checks", Colors.Blue, "tutorial")
	elseif not quiet then
		Notify.Toast(leaveWords(Onboarding.FinishedText), Onboarding.FinishCoins and ("+" .. Onboarding.FinishCoins .. " coins") or nil, "coin", Colors.Gold, "tutorial")
	end
	Audio.PlayUI("Whoosh")
end

-- (prompt 69, owner: "dont let players skip tutorial") no SKIP pill any more (skipPill stays nil; the server ignores
-- "SkipTutorial" too). Every step has its arrows and a safety net, so nobody gets stuck.

function advance()
	local from = stepIndex
	stepIndex = Onboarding.NextStep(stepIndex, ClientData.Get().growthSpurts or 0)
	stepReps = 0
	stepStarted = os.clock()
	statsOpenTime = 0
	statsSeenThisStep = statsOpen
	needsOpenTime = 0
	needsSeenThisStep = false
	stepLiveTime = 0
	drankShake = false
	autoDrank = false
	windowWasClosed = false
	geneticsKept = false
	Remotes.PlayerAction:FireServer("TutorialStep", stepIndex)
	-- (3 Nov) the unlock guides this step covers: saved as seen (no reward), so they never repeat after the tutorial
	local covering = Onboarding.Steps[stepIndex]
	if covering and covering.guides then
		for _, id in ipairs(covering.guides) do Remotes.PlayerAction:FireServer("Guide", { id = id, how = "skip" }) end
	end
	hidePath()
	if stepIndex >= Onboarding.Done then
		finish(false, from >= Onboarding.FirstGrowthStep)
		return
	end
	Audio.PlayUI("Click")
	-- (owner, 26 Oct: "an instant strength reward on the first click") the first rep: a coin burst, a level-up sound and
	-- "FIRST REP! YOU GOT STRONGER" with the step's coins
	local reached = Onboarding.Steps[stepIndex]
	if reached and reached.gift and reached.gift.coins then
		Audio.PlayUI("LevelUp")
		local burst = New("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45),
			Size = UDim2.fromOffset(60, 60), Parent = gui })
		pcall(Kit.CoinBurst, burst)
		task.delay(2, function() burst:Destroy() end)
		Notify.Reward("FIRST REP! YOU GOT STRONGER", "Bonus: +" .. reached.gift.coins .. " coins! Every rep gives EXP.", "arrow-big-up", Colors.Gold, "QuestClaim", "firstrep")
	end
	refreshStep()
	task.defer(check) -- e.g. already on the next target machine
end

Remotes.MachineState.OnClientEvent:Connect(function(state, model)
	if state == "Enter" and typeof(model) == "Instance" then
		onMachine = model:GetAttribute("MachineId")
		plateBeat.model = model
		-- (9 Dec, B4) sat on a muscle the pick offers, by yourself: that's your pick (no dash, you're there)
		if stepIndex < Onboarding.Done and pickNeeded() then
			for _, id in ipairs(choiceLeft()) do
				local go = choiceById[id] and choiceById[id].go
				if go and go.target == onMachine then
					table.insert(choiceOrder, id)
					Remotes.PlayerAction:FireServer("SetSettings", { tutorialPick = choiceOrder })
					pickState.dismissed = false
					stepLiveTime = 0
					break
				end
			end
		end
	elseif state == "Exit" then
		onMachine = nil
		plateBeat.model = nil
		plateBeat.card = nil
		leftAt = os.clock()
		arrivedAt = nil -- (left the machine: its GO TO shows again)
	end
	if stepIndex < Onboarding.Done then
		refreshStep()
		check()
	end
end)

Remotes.RepResult.OnClientEvent:Connect(function(result)
	if stepIndex >= Onboarding.Done or type(result) ~= "table" or result.noStamina or result.maxRest or result.tooHeavy or result.failed then return end
	local step = stepDef()
	if onMachine == "FlatBench" and plateBeat.model then
		local weight = tonumber(result.liftedWeight)
		if weight then
			local startWeight = plateBeat.startWeight or plateBeat.lastWeight or Machines.ById.FlatBench.tiers[1].weight
			if step and step.id == "StopBench" and weight > startWeight and not plateBeat.completedWeight then
				plateBeat.completedWeight = weight
				refreshStep()
			end
			plateBeat.lastWeight = weight
		end
	end
	-- (4 Dec rework #2) also the machine the arrow led to instead, or any machine of the same muscle group
	local counts = step and GuidePath.RepCounts(step.done, onMachine, step.target)
	if counts then
		stepReps += 1
		check()
	end
end)

-- (owner, 2 Nov: "at the bench, when the dialogue tells u to go on the bench, the dialogue cuts off there and people get
-- confused. so put like a bar that counts the reps and every rep, it fills up ... so that players dont think the tutorial
-- randomly ended") the REP CARD: while a "do N reps" step runs and you're on the machine, a card above the stamina bar
-- that stays: the machine's name, "3 / 5 REPS", a gold bar that fills a notch every rep, and the step's line (the band
-- above hides itself after a few seconds). The right column's tracker card look (hud_box, Kit.Bar).
local MachinesCfg = require(Shared.Config.Machines)
-- (12 Nov critic review) at the TOP centre in the band's place (it was above the stamina bar, on the lifter's body); the
-- band hides while it shows (the card has the step's line) and toasts wait under it (Notify.Reserve)
local repCard = Theme.Panel({ Name = "RepCard", Piece = "hud_box", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, Notify.Top),
	Size = UDim2.fromOffset(300, 58), Visible = false, Parent = root })
local repTitle = Kit.Text({ Name = "Title", Text = "", Font = "Title", KeepItalic = true, Stroke = false, TextSize = 13, Upper = true,
	Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -110, 0, 16), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = repCard })
local repCount = Kit.Text({ Name = "Count", Text = "", Font = "Number", TextSize = 14, TextColor3 = Colors.Gold, AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0, 5), Size = UDim2.fromOffset(96, 18), TextXAlignment = Enum.TextXAlignment.Right, Parent = repCard })
repCount:SetAttribute("KeepColor", true)
local _, setRepBar = Kit.Bar(Colors.Gold, { Name = "Bar", Position = UDim2.fromOffset(12, 25), Size = UDim2.new(1, -24, 0, 12), Parent = repCard }, { outline = 1.5 })
local repLine = Kit.Text({ Name = "Line", Text = "", Font = "Strong", TextSize = 11, TextColor3 = Color3.fromHex("#E9E3E5"), Position = UDim2.fromOffset(12, 39),
	Size = UDim2.new(1, -24, 0, 14), TextXAlignment = Enum.TextXAlignment.Left, Parent = repCard })
Kit.Fit(repLine, 11, 8)
repLine:SetAttribute("KeepColor", true) -- (8 Dec: gold during the plate beat)
-- the notches: one thin divider per rep, so 5 reps read as 5 steps
local notches = New("Frame", { Name = "Notches", BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 25), Size = UDim2.new(1, -24, 0, 12), ZIndex = 5, Parent = repCard })
local notchCount = -1
local shownReps = -1
local reservedTop = 0 -- (12 Nov) px kept free under the top for Dex's box / the rep card (Notify.Reserve)
local repScale = New("UIScale", { Parent = repCard })
task.spawn(function()
	while gui.Parent do
		task.wait(0.1)
		local step = stepIndex < Onboarding.Done and stepDef() or nil
		local want = step and step.done.type == "reps" and onMachine ~= nil and step.done.count > 1
			and GuidePath.RepCounts(step.done, onMachine, step.target) -- (4 Dec rework #2)
		-- (3 Nov) the Growth Spurt 2 step: the bar is the trained group's share of its goal
		local fill = step and step.done.type == "spurtReady" and onMachine ~= nil and onStepMachine(step)
		repCard.Visible = (want or fill) == true
		repCard.Position = UDim2.new(0.5, 0, 0, Notify.Top)
		-- (12 Nov) the top centre belongs to Dex's box or the rep card: no band under them, toasts below them
		local topUsed = if coachDialog.IsShowing() then coachDialog.Height() + 8 elseif repCard.Visible then 66 else 0
		-- (12 Nov) on a machine the Goal step's pointer ("TAP IT" beside the Growth Spurt strip) ran into the band's words:
		-- the strip and the pointer say it, no band
		local pointing = step ~= nil and step.done.type == "spurtOpen" and onMachine ~= nil
		if (topUsed > 0 or pointing) and Notify.BandBottom() > 0 then Notify.SetBand(nil) end
		if topUsed ~= reservedTop then reservedTop = topUsed Notify.Reserve(topUsed) end
		if fill then
			local okP, p = pcall(spurtProgress)
			local machine = Machines.ById[onMachine]
			local muscle = machine and machine.muscles and machine.muscles[1] and MusclesCfg.ById[machine.muscles[1].id]
			local group = nil
			for _, g in ipairs(MusclesCfg.Groups) do if muscle and g.id == muscle.group then group = g end end
			-- (12 Nov: stays at the top, set above)
			local share = if okP and group then math.clamp(MusclesCfg.Shown(math.min(math.max(p.groups[group.id] or 0, 0), p.required)) / math.max(MusclesCfg.Shown(p.required), 1), 0, 1) else 0
			local name = if group then string.upper(group.name) else "KEEP LIFTING"
			if repTitle.Text ~= name then repTitle.Text = name end
			repCount.Text = math.floor(share * 100) .. "%"
			repLine.Text = "Fill it to 100% for your GROWTH SPURT!"
			setRepBar(share)
			if notchCount ~= 1 then
				notchCount = 1
				notches:ClearAllChildren()
			end
			shownReps = -1
		elseif want then
			-- (12 Nov: at the top centre now, set above; it sat just above the stamina bar, on the lifter's body)
			local total = step.done.count
			local reps = math.min(stepReps, total)
			local machine = MachinesCfg.ById[onMachine]
			local name = string.upper(if machine then machine.name else "Keep lifting")
			if repTitle.Text ~= name then repTitle.Text = name end
			repCount.Text = reps .. " / " .. total .. " REPS"
			-- (8 Dec) the plate beat's line, gold, while its Spotlight is up (the band hides under this card)
			repLine.Text = step.text
			setRepBar(reps / total)
			if notchCount ~= total then
				notchCount = total
				notches:ClearAllChildren()
				for i = 1, total - 1 do
					New("Frame", { BackgroundColor3 = Colors.Outline, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(i / total, 0, 0, 2),
						Size = UDim2.new(0, 2, 1, -4), ZIndex = 5, Parent = notches })
				end
			end
			-- a little pop on each rep
			if reps ~= shownReps then
				if shownReps >= 0 and reps > shownReps then
					repScale.Scale = 1.06
					Theme.Tween(repScale, { Scale = 1 }, 0.25, Theme.Motion.Bounce)
				end
				shownReps = reps
			end
		else
			shownReps = -1
		end
	end
end)

ClientData.Changed:Connect(function(path)
	if (path[1] == "stamina" or path[1] == "quests" or path[1] == "growthSpurts" or path[1] == "bar" or path[1] == "stats") and stepIndex < Onboarding.Done then check() end
end)

Remotes.PlayerEvent.OnClientEvent:Connect(function(kind)
	if kind == "ShakeDrunk" and stepIndex < Onboarding.Done then
		drankShake = true
		check()
	end
end)

-- "stats open" = the stat labels around you (the Stats tile) or the Muscles window
local labelsShown, musclesShown = false, false
local function onStatsVisible()
	local visible = labelsShown or musclesShown
	statsOpen = visible
	if stepIndex >= Onboarding.Done then return end
	placeLine()
	task.delay(0.1, placeLine) -- again once the goal panel has its measured size
	local step = stepDef()
	if visible then statsSeenThisStep = true end
	updateSpotlight()
	-- closing Stats after a look also finishes a "statsOpenFor" step
	if not visible and step and step.done.type == "statsOpenFor" and statsSeenThisStep and statsOpenTime > 1 then
		advance()
	else
		check()
	end
end
UIBus.StatsVisible.Event:Connect(function(visible) labelsShown = visible onStatsVisible() end)
UIBus.MusclesVisible.Event:Connect(function(visible) musclesShown = visible onStatsVisible() end)

-- The skip pill and the coach dialog step aside while the genetics screen or a menu window is open.
local geneticsShown = false
function applySkip()
	-- (prompt 68) not during the Goal step off a machine: the arrow on the GROWTH SPURT card sits where SKIP is
	local step = stepDef()
	local onCard = step ~= nil and step.done.type == "spurtOpen" and not onMachine
	if skipPill then skipPill.SetShown(skipReady and not onCard and stepIndex < Onboarding.Done and gui.Parent ~= nil and gui.Enabled) end
end
local function applyHidden()
	if stepIndex < Onboarding.Done and gui.Parent then
		gui.Enabled = not geneticsShown and not player:GetAttribute("WindowOpen")
	end
	applySkip()
end
UIBus.GeneticsVisible.Event:Connect(function(visible)
	geneticsShown = visible == true
	applyHidden()
end)
player:GetAttributeChangedSignal("WindowOpen"):Connect(applyHidden)
applyHidden() -- (a window can already be open when the tutorial starts: the Daily Reward after Play)

-- (prompt 68) can the step be done right now? Only then do its timeout and a "seconds" step count, and its line come back.
-- A step about the machine (getting on, reps, the shake, the Growth Spurt strip) counts on a machine too; the others wait
-- until the player is off it (the arrow is on STOP meanwhile).
local ON_MACHINE_OK = { onMachine = true, offMachine = true, reps = true, staminaLow = true, shake = true, spurtOpen = true, seconds = true, spurts = true } -- (v4: the last line counts on a machine too)
local function stepLive(step): boolean
	if not step or not gui.Parent or not gui.Enabled or walking then return false end
	if onMachine and not ON_MACHINE_OK[step.done.type] then return false end
	if step.waitStory and storyBusy() then return false end -- (4 Dec rework #7: MeetCoral's timeout ran during her scene)
	return true
end

-- Timed steps
task.spawn(function()
	while stepIndex < Onboarding.Done do
		local dt = task.wait(0.5)
		local step = stepDef()
		if statsOpen then statsOpenTime += dt end
		-- (prompt 68) the Goal step: the "Train next" window open for a few seconds, or closed after a look
		if step and step.done.type == "spurtOpen" then
			if needsOpen() then
				needsOpenTime += dt
				needsSeenThisStep = true
			elseif needsSeenThisStep and needsOpenTime > 1 then
				advance()
				step = stepDef()
			end
		end
		if step and stepLive(step) then stepLiveTime += dt end
		-- (4 Dec rework #2) a reps step's timeout counts only the seconds OFF a machine its reps count on (it never timed out)
		if step and step.done.type == "reps" and onMachine and GuidePath.RepCounts(step.done, onMachine, step.target) then stepLiveTime = 0 end
		-- the line comes back on a machine too (there it's the only guidance: "Tap STOP, then...")
		if step and gui.Parent and gui.Enabled and not walking then
			bandAt += dt
			if bandAt >= BandAgain and not (step.id == "StopBench" and onMachine == "FlatBench") and not (shownText and string.sub(shownText, 1, 12) == "Get back on ") and not coachDialog.IsShowing() and not repCard.Visible and not (onMachine and stepDef() and stepDef().done.type == "spurtOpen")
				and not (stepDef() and stepDef().open) then -- (14 Dec, owner: the open last step's line said once, not every 10 s)
				bandAt = 0
				lineAgain()
			end
		end
		-- (9 Dec) the back line's 20 s are up; the GO TO button follows the player near / away from the target's spot
		if not onMachine and backRefreshed ~= leftAt and os.clock() - leftAt >= BackAfter then
			backRefreshed = leftAt
			refreshStep()
		end
		local goTarget = goButton:GetAttribute("Target")
		if goTarget and goTarget ~= "Pick" and not walking and not (step and step.id == "GoBench") then
			if goButton.Visible and GuidePath.Near(goTarget, NEAR) then
				goButton.Visible = false
				nearHid = true
			elseif nearHid and not GuidePath.Near(goTarget, NEAR) then
				refreshStep()
			end
		end
		applySkip()
		updateSpotlight()
		if step and (step.done.type == "seconds" or step.done.type == "statsOpenFor" or step.done.type == "spurtOpen") then check() end
		-- (3 Nov) Chapter 1: story waits, windows, the gym you're in, the Growth Spurt's needs (its target moves on)
		local kind = step and step.done.type
		if step and (step.waitStory or step.teleport or kind == "beaten" or kind == "window" or kind == "inGym" or kind == "storySeen"
			or kind == "genetics" or kind == "spurtReady" or kind == "barOwned" or kind == "beatNed" or step.spotSpurt or step.autoGo or (step.id == "StopBench" and onMachine == "FlatBench")) then -- (4 Dec rework #4: autoGo retries)
			refreshStep()
			check()
		end
		-- the safety net (prompt 20): a step with a `timeout` never holds the player. The shake step drinks the free shake for
		-- them (the server checks they have one) and moves on when it lands, or a few seconds later anyway.
		step = stepDef()
		-- (9 Dec, B4) never while the muscle is still the player's to pick: the pick's timeout chose LEGS for them
		if step and step.timeout and stepIndex < Onboarding.Done and not pickNeeded() then
			local waited = stepLiveTime
			if step.done.type == "shake" then
				if waited >= step.timeout and not autoDrank then
					autoDrank = true
					local items = ClientData.Get().items
					if items and (tonumber(items.Shake) or 0) > 0 then Remotes.PlayerAction:FireServer("DrinkShake") end
				elseif autoDrank and waited >= step.timeout + 3 then
					advance()
				end
			elseif waited >= step.timeout then -- (4 Dec rework #2: a reps step times out too, counting only time OFF its machines; on them it waits for YOUR reps)
				advance()
			end
		end
	end
end)

------------------------------------------------------------------------
-- (26 Nov, Phase 2d) PICK YOUR NEXT MUSCLE: after the bench, the Squat Rack, Crunch Bench and Pull-Up Bar glow and three
-- big kit buttons (leg / abs / back icons) pick the next one; the pick is that slot's autoGo (a dash). The others keep
-- glowing until done. No tap for Onboarding.AutoTrainAfter s: the first one left is picked.
------------------------------------------------------------------------
local RunCards = require(game:GetService("ReplicatedStorage").Shared.Config.RunCards)
-- (owner, 26 Nov: "this is very bad. study modern GUI's", then the owner's brief "improve the current muscle selection UI")
-- the TDS lobby look: no window; the world blurs under a light dark veil, the top HUD dims to 30 % and the bottom HUD
-- steps aside; a centred title + one helper line, three 3:4 cards (colour + soft radial light + faint brushed grain + a
-- colour-matched edge; the picture on top, the word and the machine under it), a thin countdown bar under them. The
-- whole card is the button (Theme.BindPress: hover 1.04, press 0.96); the pick lights its edge, then everything fades out.
-- (owner, 27 Nov final brief) typography cards: 240x160 landscape, a restrained top-to-bottom gradient, grain, a thin
-- colour-matched edge, a faint white muscle silhouette (Gemini, Assets/pick_watermarks) cropped on the right, the big
-- heavy-italic word and the machine under it. No AUTO chip: the auto card gets a brighter edge and a slightly bigger scale.
-- (owner, 27 Nov "Soft Sporty", Gemini sheet Assets/picker_gemini/picker_softsporty_gemini.png row B) symmetrical
-- compact cards: rich colour with a restrained gradient, a lighter colour-matched border, a 1 px inner top highlight,
-- a darker lip of the same hue as the depth, a barely visible tone-on-tone halftone from the bottom-right corner.
local PICK = {
	GoSquat = { word = "LEGS", machine = "SquatRack", color = Color3.fromRGB(214, 58, 46),
		top = Color3.fromHex("C9332F"), bottom = Color3.fromHex("961A20"), border = Color3.fromHex("F08A82"), lip = Color3.fromHex("63141A"), wm = "rbxassetid://95894521061407" },
	GoCrunch = { word = "ABS", machine = "CrunchBench", color = Color3.fromRGB(228, 160, 30),
		top = Color3.fromHex("E4AB36"), bottom = Color3.fromHex("BA8418"), border = Color3.fromHex("FFD47E"), lip = Color3.fromHex("765010"), wm = "rbxassetid://70713789605335" },
	GoPullUp = { word = "BACK", machine = "PullUpBar", color = Color3.fromRGB(126, 68, 214),
		top = Color3.fromHex("7C42C2"), bottom = Color3.fromHex("552594"), border = Color3.fromHex("C3A0F2"), lip = Color3.fromHex("371663"), wm = "rbxassetid://100418555780735" },
}
local PICK_HALFTONE = "rbxassetid://113657059550288" -- (Assets/pick_surface/halftone_corner.png, made in code)
local PICK_WATERMARK = true -- (owner, 27 Nov: "both") the faint muscle silhouettes on top of the halftone
local WORD_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
local SUB_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
local TweenService = game:GetService("TweenService")
local PICK_LIGHT, PICK_GRAIN = "rbxassetid://75701970852689", "rbxassetid://131298143741442" -- (Assets/pick_card_textures, made in code)
-- (owner, 26 Nov: "lets just do without picture, texts & details with designs only") no picture: the machine name on
-- top, the big word, then the muscles the machine trains (Config.Machines muscles) with a bar for each one's share
local MusclesCfg = require(Shared.Config.Muscles)
local CARD_W, CARD_H, CARD_GAP, CARD_DEPTH = 176, 112, 14, 5
local pickVeil = New("Frame", { Name = "PickVeil", BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
	Position = UDim2.fromOffset(0, -80), Size = UDim2.new(1, 0, 1, 80), ZIndex = 0, Visible = false, Parent = gui })
local pickPanel = New("CanvasGroup", { Name = "PickMuscle", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(3 * CARD_W + 2 * CARD_GAP + 24, 240), Visible = false, Parent = root },
	{ Theme.List(Enum.FillDirection.Vertical, 0, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
Kit.Text({ Name = "Title", Text = "What will you train next?", Font = "Title", KeepItalic = true, TextSize = 26, LayoutOrder = 1,
	Size = UDim2.new(1, 0, 0, 32), Parent = pickPanel })
New("Frame", { Name = "Gap", BackgroundTransparency = 1, LayoutOrder = 3, Size = UDim2.fromOffset(1, 16), Parent = pickPanel })
local pickRow = New("Frame", { Name = "Row", BackgroundTransparency = 1, LayoutOrder = 4, Size = UDim2.new(1, 0, 0, CARD_H + 10), Parent = pickPanel },
	{ Theme.List(Enum.FillDirection.Horizontal, CARD_GAP, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
New("Frame", { Name = "Gap2", BackgroundTransparency = 1, LayoutOrder = 5, Size = UDim2.fromOffset(1, 14), Parent = pickPanel })
local pickTrack = New("Frame", { Name = "Track", BackgroundColor3 = Color3.fromRGB(20, 16, 28), BackgroundTransparency = 0.35, BorderSizePixel = 0, LayoutOrder = 6,
	Size = UDim2.fromOffset(220, 6), Parent = pickPanel }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }),
	New("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.8, Thickness = 1 }) })
local pickFill = New("Frame", { Name = "Fill", BackgroundColor3 = Color3.fromRGB(240, 214, 150), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = pickTrack },
	{ New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
New("Frame", { Name = "Gap3", BackgroundTransparency = 1, LayoutOrder = 7, Size = UDim2.fromOffset(1, 4), Parent = pickPanel })
local pickTimer = Kit.Text({ Name = "Timer", Text = "", Font = "Body", TextSize = 15, TextColor3 = Color3.new(1, 1, 1), LayoutOrder = 8,
	Size = UDim2.new(1, 0, 0, 20), Parent = pickPanel })
local pickBlur = New("BlurEffect", { Name = "PickBlur", Size = 0, Parent = game:GetService("Lighting") })
local pickHidingUi = false
local hideOtherUi

-- (owner, 27 Nov: "while that selection is showing up, hide all the other ui and dont let them show because we are
-- emphasizing the selection") every other ScreenGui / BillboardGui in PlayerGui, the Tutorial gui's other pieces and
-- Roblox's own chat / player list / backpack are off while the pick shows; anything that turns itself on meanwhile is
-- turned off again. Each one's own state comes back on close.
local StarterGui = game:GetService("StarterGui")
local hiddenGuis = {} -- [LayerCollector or GuiObject] = true (it was showing)
local hiddenCore = {} -- [CoreGuiType] = was enabled
local hideConns = {}
local function isOn(g: Instance): boolean
	if g:IsA("LayerCollector") then return (g :: any).Enabled end
	return (g :: any).Visible
end
local function setOn(g: Instance, on: boolean)
	if g:IsA("LayerCollector") then (g :: any).Enabled = on else (g :: any).Visible = on end
end
local function hideOne(g: Instance)
	if g == gui or g == root or g == pickPanel or g == pickVeil then return end
	if not (g:IsA("ScreenGui") or g:IsA("BillboardGui") or g:IsA("GuiObject")) then return end
	if hiddenGuis[g] == nil then
		hiddenGuis[g] = isOn(g)
		local prop = if g:IsA("LayerCollector") then "Enabled" else "Visible"
		table.insert(hideConns, g:GetPropertyChangedSignal(prop):Connect(function()
			if pickHidingUi and isOn(g) then hiddenGuis[g] = true; setOn(g, false) end
		end))
	end
	setOn(g, false)
end
function hideOtherUi(on: boolean)
	pickHidingUi = on
	if on then
		for _, g in ipairs(playerGui:GetChildren()) do if not g:IsA("GuiObject") then hideOne(g) end end
		for _, g in ipairs(gui:GetChildren()) do hideOne(g) end
		for _, g in ipairs(root:GetChildren()) do hideOne(g) end
		table.insert(hideConns, playerGui.ChildAdded:Connect(function(g) if pickHidingUi and not g:IsA("GuiObject") then hideOne(g) end end))
		table.insert(hideConns, root.ChildAdded:Connect(function(g) if pickHidingUi then hideOne(g) end end))
		for _, t in ipairs(Enum.CoreGuiType:GetEnumItems()) do
			if t ~= Enum.CoreGuiType.All then
				local ok, was = pcall(StarterGui.GetCoreGuiEnabled, StarterGui, t)
				if ok then hiddenCore[t] = was end
			end
		end
		pcall(StarterGui.SetCoreGuiEnabled, StarterGui, Enum.CoreGuiType.All, false)
	else
		for _, c in ipairs(hideConns) do c:Disconnect() end
		table.clear(hideConns)
		for g, was in pairs(hiddenGuis) do
			if g.Parent and was then setOn(g, true) end
		end
		table.clear(hiddenGuis)
		for t, was in pairs(hiddenCore) do pcall(StarterGui.SetCoreGuiEnabled, StarterGui, t, was) end
		table.clear(hiddenCore)
	end
end

local pickOn = false
local function pickBackdrop(on: boolean)
	if pickOn == on then return end
	pickOn = on
	Theme.Tween(pickBlur, { Size = on and Kit.BlurSize or 0 }, on and 0.15 or 0.25)
	if on then pickVeil.Visible = true end
	local veil = Theme.Tween(pickVeil, { BackgroundTransparency = on and 0.72 or 1 }, on and 0.15 or 0.25)
	if not on then veil.Completed:Connect(function() if not pickOn then pickVeil.Visible = false end end) end
	hideOtherUi(on)
end

local pickButtons = {}
local pickGlows = {}
local pickShownAt = 0
local pickLength = 15
local pickFillTween = nil
local pickClosing = false
UIBus.PickOpen = function() return pickPanel.Visible end
local function setGlows(ids: { string }?)
	for _, h in pairs(pickGlows) do h:Destroy() end
	table.clear(pickGlows)
	if not ids then return end
	local rootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	for _, id in ipairs(ids) do
		local best, bestD = nil, math.huge
		for _, model in ipairs(CollectionService:GetTagged("Machine")) do
			if model:IsA("Model") and model:GetAttribute("MachineId") == PICK[id].machine and rootPart then
				local d = (model:GetPivot().Position - rootPart.Position).Magnitude
				if d < bestD then best, bestD = model, d end
			end
		end
		if best then
			local h = New("Highlight", { Name = "PickGlow", FillColor = Colors.Gold, FillTransparency = 0.75, OutlineColor = Colors.Gold, OutlineTransparency = 0,
				DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Adornee = best, Parent = gui })
			pickGlows[id] = h
		end
	end
end
local function hidePick(instant: boolean?)
	if pickFillTween then pickFillTween:Cancel() pickFillTween = nil end
	pickBackdrop(false)
	if instant or not pickPanel.Visible then
		pickPanel.Visible = false
		pickClosing = false
		return
	end
	pickClosing = true
	Theme.Tween(pickPanel, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 12) }, 0.2)
	task.delay(0.2, function()
		if pickClosing then pickPanel.Visible, pickClosing = false, false end
	end)
end
local pickDims = {}
local pickEdges, pickScales = {}, {}
local pickAuto = nil
local function restEdge(id: string)
	local cfg, edge = PICK[id], pickEdges[id]
	if not (cfg and edge) then return end
	-- (owner: "standardize the physical button depth") every card keeps the same size and lip; the auto card only gets
	-- its colour-matched border at full strength
	local auto = id == pickAuto
	Theme.Tween(edge, { Color = cfg.border, Transparency = if auto then 0 else 0.4, Thickness = if auto then 2 else 1.5 }, 0.15)
	Theme.Tween(pickScales[id], { Scale = 1 }, 0.15)
end
local function choose(id: string)
	if not pickPanel.Visible or pickClosing then return end
	-- a second tap (or the timer) inside the 0.18 s before the close starts must not pick again
	pickClosing = true
	for other, dim in pairs(pickDims) do
		if other ~= id then Theme.Tween(dim, { BackgroundTransparency = 0.45 }, 0.12) end
	end
	table.insert(choiceOrder, id)
	Remotes.PlayerAction:FireServer("SetSettings", { tutorialPick = choiceOrder })
	stepLiveTime = 0 -- (9 Dec, B4: the step's timeout counts from the pick)
	pickState.dismissed = false
	Audio.PlayUI("Select")
	setGlows(choiceLeft())
	autoGoneFor = nil
	task.delay(0.18, hidePick)
	refreshStep()
	local target = stepTarget(stepDef())
	if target then goNow(target, true) end
end
for _, id in ipairs(Onboarding.ChoiceGroup or {}) do
	local cfg = PICK[id]
	if cfg then
		local holder = New("Frame", { Name = id, BackgroundTransparency = 1, LayoutOrder = table.find(Onboarding.ChoiceGroup, id), Size = UDim2.fromOffset(CARD_W, CARD_H), Parent = pickRow })
		pickScales[id] = New("UIScale", { Parent = holder })
		-- (owner, 27 Nov: "must not look like placeholder UI") a darker base 6 px under the card makes it a pressable
		-- button: the card sits on it and sinks 3 px when pressed
		New("Frame", { Name = "Base", BackgroundColor3 = cfg.lip, BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(1, 0, 1, -CARD_DEPTH), Parent = holder }, { New("UICorner", { CornerRadius = UDim.new(0, 10) }) })
		local card = New("TextButton", { Name = "Card", Text = "", AutoButtonColor = false, BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(1, 0, 1, -CARD_DEPTH), Parent = holder }, {
			New("UICorner", { CornerRadius = UDim.new(0, 10) }),
			New("UIGradient", { Rotation = 90, Color = ColorSequence.new(cfg.top, cfg.bottom) }),
			New("UIStroke", { Name = "Edge", Color = cfg.border, Transparency = 0.4, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
		})
		-- the art layer is a CanvasGroup so the halftone / watermark follow the rounded corners
		local art = New("CanvasGroup", { Name = "Art", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = card },
			{ New("UICorner", { CornerRadius = UDim.new(0, 10) }) })
		-- the inner top highlight: a 1 px light line 2 px in, then a soft fade over the top third
		New("Frame", { Name = "Rim", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.72, BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 2), Size = UDim2.new(1, -14, 0, 1), Parent = art })
		New("Frame", { Name = "Shine", BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, Size = UDim2.fromScale(1, 0.35), Parent = art },
			{ New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0.9, 1) }) })
		New("ImageLabel", { Name = "Halftone", BackgroundTransparency = 1, Image = PICK_HALFTONE, ImageColor3 = cfg.lip, ImageTransparency = 0.86,
			ScaleType = Enum.ScaleType.Stretch, Size = UDim2.fromScale(1, 1), Parent = art })
		New("ImageLabel", { Name = "Watermark", BackgroundTransparency = 1, Image = cfg.wm, ImageTransparency = 0.94, ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 14, 0.5, 6), Size = UDim2.fromScale(0.5, 1.25), Visible = PICK_WATERMARK, Parent = art })
		local machine = Machines.ById[cfg.machine]
		local function cardText(name: string, text: string, font: Font, size: number, x: number, y: number, color: Color3, transparency: number, z: number)
			return New("TextLabel", { Name = name, BackgroundTransparency = 1, Text = text, FontFace = font, TextSize = size, TextColor3 = color, TextTransparency = transparency,
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0.5, y), Size = UDim2.new(1, -12, 0, size + 6), ZIndex = z, Parent = card })
		end
		-- optical centring: the word + machine block sits on the face (the lip is outside the card), nudged 2 px left
		-- for the italic lean and 1 px up because caps carry no descenders
		cardText("WordShadow", cfg.word, WORD_FONT, 40, -1, -10, cfg.lip, 0.55, 3)
		cardText("Word", cfg.word, WORD_FONT, 40, -2, -11, Color3.new(1, 1, 1), 0, 4)
		cardText("Machine", machine and machine.name or "", SUB_FONT, 14, 0, 19, Color3.new(1, 1, 1), 0.12, 4)
		pickDims[id] = New("Frame", { Name = "Dim", BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
			ZIndex = 8, Parent = card }, { New("UICorner", { CornerRadius = UDim.new(0, 10) }) })
		Theme.BindPress(card)
		local edge = card.Edge
		pickEdges[id] = edge
		card.MouseEnter:Connect(function() if not pickClosing then Theme.Tween(edge, { Color = cfg.border, Transparency = 0 }, 0.15) end end)
		card.MouseLeave:Connect(function()
			Theme.Tween(card, { Position = UDim2.fromScale(0.5, 0) }, 0.12)
			if not pickClosing then restEdge(id) end
		end)
		local function isPress(input: InputObject): boolean
			return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
		end
		card.InputBegan:Connect(function(input) if isPress(input) then Theme.Tween(card, { Position = UDim2.new(0.5, 0, 0, CARD_DEPTH - 2) }, 0.06) end end)
		card.InputEnded:Connect(function(input) if isPress(input) then Theme.Tween(card, { Position = UDim2.fromScale(0.5, 0) }, 0.12) end end)
		card.Activated:Connect(function()
			if pickClosing then return end
			edge.Color, edge.Transparency, edge.Thickness = cfg.border:Lerp(Color3.new(1, 1, 1), 0.3), 0, 2.5
			choose(id)
		end)
		pickButtons[id] = holder
	end
end
local function showPick(left: { string })
	for id, b in pairs(pickButtons) do b.Visible = table.find(left, id) ~= nil end
	for id, dim in pairs(pickDims) do dim.BackgroundTransparency = 1 end
	pickAuto = nil -- (9 Dec, B4: nothing is picked for you, so no card is the default)
	for id in pairs(pickEdges) do restEdge(id) end
	local autoCfg = PICK[left[1]]
	Kit.PaintFill(pickFill, autoCfg and autoCfg.color:Lerp(Color3.new(1, 1, 1), 0.2) or Color3.fromRGB(240, 214, 150)) -- (7 Dec: the kit's bar fill)
	-- (owner) the first pick of the tutorial gets 15 s (Onboarding.FirstPickAfter); later picks keep AutoTrainAfter
	-- (9 Dec, B4) every pick stays FirstPickAfter s, then closes (it never picks)
	pickLength = Onboarding.FirstPickAfter or 15
	pickClosing = false
	pickPanel.GroupTransparency, pickPanel.Position = 1, UDim2.new(0.5, 0, 0.5, 10)
	pickPanel.Visible = true
	pickShownAt = os.clock()
	pickBackdrop(true)
	Theme.Tween(pickPanel, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) }, 0.22)
	for _, h in pairs(pickButtons) do h.Card.Position = UDim2.fromScale(0.5, 0) end
	pickFill.Size = UDim2.fromScale(1, 1)
	pickFillTween = TweenService:Create(pickFill, TweenInfo.new(pickLength, Enum.EasingStyle.Linear), { Size = UDim2.fromScale(0, 1) })
	pickFillTween:Play()
end
task.spawn(function()
	while gui.Parent do
		task.wait(0.2)
		local want = stepIndex < Onboarding.Done and pickNeeded() and not onMachine and not walking and gui.Enabled and not pickState.dismissed
		if want and not pickPanel.Visible then
			local left = choiceLeft()
			-- (owner: "hide the yellow equipment highlight during selection") the glows come back with the pick
			showPick(left)
			setGlows(nil)
			if coachDialog.IsShowing() then coachDialog.Hide() end
			Audio.PlayUI("Whoosh")
		elseif not want and pickPanel.Visible and not pickClosing then
			hidePick()
		end
		if pickPanel.Visible and not pickClosing then
			local leftTime = math.max(0, math.ceil(pickLength - (os.clock() - pickShownAt)))
			pickTimer.Text = string.format("Closes in %ds", leftTime)
			-- (9 Dec, B4) time's up: it closes, nothing is picked and nobody is moved
			if os.clock() - pickShownAt >= pickLength then
				pickState.dismissed = true
				hidePick()
				refreshStep()
			end
		end
		if pickState.dismissed and stepIndex < Onboarding.Done and pickNeeded() and not next(pickGlows) then setGlows(choiceLeft()) end
		-- the glows go once the slots are all done
		-- (8 Dec founder shift: the last machine (no pick left) kept its yellow outline + floor glow around you for its
		-- whole lift) the glows go once you're on the last slot's lift
		if next(pickGlows) and (stepIndex >= Onboarding.Done or stepIndex >= (choiceSlots[#choiceSlots] and choiceSlots[#choiceSlots].lift or math.huge)) then setGlows(nil) end
		-- a muscle finished: its glow goes
		for id, h in pairs(pickGlows) do
			if table.find(choiceOrder, id) then
				local k = table.find(choiceOrder, id)
				if k and choiceSlots[k] and stepIndex > choiceSlots[k].lift then h:Destroy() pickGlows[id] = nil end
			end
		end
	end
end)

player.CharacterAdded:Connect(function()
	onMachine = nil
	if stepIndex < Onboarding.Done then
		hidePath()
		task.wait(1)
		refreshStep()
	end
end)

refreshStep()
check()

end
run()
return true
