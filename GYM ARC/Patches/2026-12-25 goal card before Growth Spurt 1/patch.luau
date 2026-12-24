-- Goal card before Growth Spurt 1 (25 Dec 2026, gui-modern). Run in EDIT. Base v4916. Every piece must be found exactly once, else nothing is written.
-- 1. Shared.UI.RightColumn: at 0 Growth Spurts the goal card can't be folded and an old saved fold is ignored; after that folding works as before.
-- 2. ProgressClient: the first Growth Spurt is ready = the green bar says TAP TO GROW! (on a machine too) and the card pulses.
local RC = game.ReplicatedStorage.Shared.UI.RightColumn
local PC = game.StarterPlayer.StarterPlayerScripts.ProgressClient
local edits = {
	{ RC, {
		{ "local function isFolded(): boolean\n	return boardOpen or collapsedChoice\n", "-- (25 Dec, new-player test: one press on \"-\" and a new player had no goal left on screen) before Growth Spurt 1 the card stays: no \"-\", no \"<\", an old saved fold waits\nlocal beforeFirstSpurt = false\nlocal function isFolded(): boolean\n	return boardOpen or (collapsedChoice and not beforeFirstSpurt)\n" },
		{ "		local data = ClientData.Get()\n		if data and data.settings and data.settings.rightCollapsed == true then\n			collapsedChoice = true\n			RightColumn.Layout(false)\n		end\n", "		local data = ClientData.Get()\n		if data and data.settings and data.settings.rightCollapsed == true then collapsedChoice = true end\n		beforeFirstSpurt = data ~= nil and (data.growthSpurts or 0) == 0\n		RightColumn.Layout(false)\n		ClientData.Changed:Connect(function(path)\n			if path[1] ~= \"growthSpurts\" then return end\n			beforeFirstSpurt = (ClientData.Get().growthSpurts or 0) == 0\n			RightColumn.Layout(true)\n		end)\n" },
		{ "	Layout.Set(tab, \"Visible\", eligibleCount > 0 and not boardOpen)\n", "	Layout.Set(tab, \"Visible\", eligibleCount > 0 and not boardOpen and not beforeFirstSpurt)\n" },
	} },
	{ PC, {
		{ "trainButton.Activated:Connect(function()\n	if not trainTarget then return end\n", [[
-- (25 Dec, new-player test: at 100% nothing said "tap") the FIRST Growth Spurt is ready: this button says TAP TO GROW!, on a machine too, and the card pulses.
-- A tap does what the card's tap does (growNow: off the machine first)
local GROW = { id = "Grow" }
local growCard, growTween = nil, nil
local function pulseCard(on: boolean)
	growCard = growCard or strip:FindFirstChild("IconCard")
	if not growCard or on == (growTween ~= nil) then return end
	local scale = growCard:FindFirstChild("ReadyPulse") or New("UIScale", { Name = "ReadyPulse", Parent = growCard })
	if on and not Theme.ReducedMotion() then
		growCard.AnchorPoint, growCard.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		growTween = game:GetService("TweenService"):Create(scale, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Scale = 1.04 })
		growTween:Play()
	elseif growTween then
		growTween:Cancel()
		growTween, scale.Scale = nil, 1
	end
end
local function growBar(): boolean
	local data = ClientData.Get()
	local on = started and ready and not alterMode and data ~= nil and (data.growthSpurts or 0) == 0
	pulseCard(on)
	if not on then
		if trainTarget == GROW then trainTarget = nil trainButton.Visible = false end
		return false
	end
	stayButton.Visible = false
	if trainTarget ~= GROW then
		trainTarget = GROW
		trainButton:SetAttribute("Label", "Tap to grow!")
		Kit.SetButton(trainButton, "Gold", "Tap to grow!")
	end
	trainButton.Position = UDim2.new(0.5, 0, 1, -(if currentMachine then GROW_ON_MACHINE else CoachDialog.BottomClear(trainRoot)))
	trainGui.DisplayOrder = if Kit.ModalOpen() then 5 else 30
	trainButton.Visible = os.clock() >= trainHiddenUntil and not GrowthFX.Running() and UIBus.MenuOpen ~= true and player:GetAttribute("WindowOpen") ~= true and not UIBus.CoverOpen(playerGui) and not needsModal.isOpen() and not Kit.ModalOpen()
	return true
end
trainButton.Activated:Connect(function()
	if not trainTarget then return end
	if trainTarget == GROW then
		trainHiddenUntil = os.clock() + 4
		trainButton.Visible = false
		Audio.PlayUI("Click")
		growNow()
		return
	end
]] },
		{ "local function updateTrainButton()\n	local data = ClientData.Get()\n", "local function updateTrainButton()\n	if growBar() then return end\n	local data = ClientData.Get()\n" },
		-- (the Stay button is made further down: known here first)
		{ "local trainTarget = nil -- the machine the button leads to\n", "local stayButton\nlocal GROW_ON_MACHINE = 12 -- (px over the bottom edge)\nlocal trainTarget = nil -- the machine the button leads to\n" },
		{ "local stayButton = Kit.Button(", "stayButton = Kit.Button(" },
	} },
}
local out = {}
for _, e in edits do
	local src = e[1].Source
	for i, p in e[2] do
		local a, b = string.find(src, p[1], 1, true)
		if not a then error(e[1].Name .. " piece " .. i .. ": not found, nothing written") end
		if string.find(src, p[1], b + 1, true) then error(e[1].Name .. " piece " .. i .. ": found twice, nothing written") end
		src = string.sub(src, 1, a - 1) .. p[2] .. string.sub(src, b + 1)
	end
	local ok, err = loadstring(src)
	if not ok then error(e[1].Name .. ": " .. tostring(err)) end
	out[e[1]] = src
end
for s, src in out do game:GetService("ScriptEditorService"):UpdateSourceAsync(s, function() return src end) end
return "goal card patch: 2 scripts written"
