-- run in Edit: the fun walking screen (23 Dec). Every old text must match exactly once. GlowWalk itself goes in first.
local S = game.ReplicatedStorage.Shared
local P = game.StarterPlayer.StarterPlayerScripts
local out, ready = {}, {}
local function patch(s, list)
	local src = s.Source
	for n, pair in ipairs(list) do
		local i, j = src:find(pair[1], 1, true)
		assert(i and not src:find(pair[1], j + 1, true), s:GetFullName() .. " patch " .. n .. " matches " .. (i and "twice" or "never"))
		src = src:sub(1, i - 1) .. pair[2] .. src:sub(j + 1)
	end
	local f, e = loadstring(src)
	assert(f, s.Name .. ": " .. tostring(e))
	table.insert(ready, { s, src })
end
local ON = 'require(game:GetService("ReplicatedStorage").Shared.Config.GlowUI).On("Hud")'

-- 1. coloured tiles, "Next growth"
patch(S.UI.GlowHud, {
	{ [[local WORD = { Store = "Shop"]], [[-- (23 Dec, "same look, more fun") the menu tiles in full colour: top, foot
local FILL = { Store = { "#FF6167", "#D8253F" }, TopAdvent = { "#FF6167", "#D8253F" }, Muscles = { "#A974FF", "#6B31E4" }, Inventory = { "#46A5FF", "#1A66E0" }, Menu = { "#66728A", "#3A4356" } }
function GlowHud.Fill(face: GuiObject, id: string)
	local colors = FILL[id]
	if not colors then return end
	local base = Glow.Solid(face, WHITE, 14, { Name = "Fill", ZIndex = 1 })
	New("UIGradient", { Rotation = 75, Color = ColorSequence.new(Color3.fromHex(colors[1]), Color3.fromHex(colors[2])) }, base)
	-- a lit top edge and a darker foot, both cut from the tile's own shape
	local top = Glow.Solid(face, WHITE, 14, { Name = "TopLight", ZIndex = 2 })
	New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(0.05, 0.82), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1) }) }, top)
	local foot = Glow.Solid(face, Color3.new(0, 0, 0), 14, { Name = "Foot", ZIndex = 2 })
	New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.93, 1), NumberSequenceKeypoint.new(0.95, 0.78), NumberSequenceKeypoint.new(1, 0.78) }) }, foot)
	for _, name in ipairs({ "Light", "ring" }) do
		local item = face:FindFirstChild(name)
		if item and name == "Light" then item.Visible = false end
	end
end
local WORD = { Store = "Shop"]] },
	{ [[	local ring = face:FindFirstChild("ring")
	local key = ICON[id]
]], [[	local ring = face:FindFirstChild("ring")
	GlowHud.Fill(face, id)
	local key = ICON[id]
]] },
	{ [[then text = "Next\nspurt"]], [[then text = "Next\ngrowth"]] },
	-- the boosts behind a tap: one small button under the growth card
	{ [[-- Light / Working / Heavy / PR attempt (the same row]], [[function GlowHud.BoostChip(holder: Instance, count: number, right: number, y: number, tap: () -> ())
	local button = New("TextButton", { Name = "BoostChip", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromOffset(right, y), Size = UDim2.fromOffset(66, 44) }, holder)
	local face = New("Frame", { Name = "Face", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 3), Size = UDim2.fromOffset(62, 34) }, button)
	GlowHud.Plate(face, true, nil, GOLD)
	Glow.Image(face, "i_zap", { Name = "Bolt", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(22, 22), ScaleType = Enum.ScaleType.Fit, ZIndex = 3 })
	Glow.Text(face, tostring(count), 17, 0, 0, 10, { Name = "Count", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(20, 21), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 3 })
	Glow.Press(button)
	button.Activated:Connect(tap)
	return button
end

-- Light / Working / Heavy / PR attempt (the same row]] },
})
patch(P.ActiveBoostsClient.Round2, {
	{ [[local lastLayout = ""
]], [[local lastLayout = ""
local openUntil = 0 -- (23 Dec: the boosts show for 6 s after a tap on the bolt)
]] },
	{ [[	local inCard = onStrip or onGoal
]], [[	local open = os.clock() < openUntil
	if not open then onStrip, onGoal = false, false end
	local inCard = onStrip or onGoal
]] },
	{ [[	local layout = tostring(inCard) .. cardTop]], [[	local layout = tostring(open) .. tostring(inCard) .. cardTop]] },
	{ [[	for _, old in ipairs(badgeHolder:GetChildren()) do old:Destroy() end
	do
]], [[	for _, old in ipairs(badgeHolder:GetChildren()) do old:Destroy() end
	if not open then
		require(Shared.UI.GlowHud).BoostChip(badgeHolder, #labels, rightX, top, function() openUntil = os.clock() + 6 end)
		text.Text = table.concat(labels, SEPARATOR)
		return
	end
	do
]] },
})

-- 2. the goal: who knows it, said to the pill
patch(P.TutorialClient.Round2, {
	{ [[	if bandSaid[text] then
		Notify.SetBand(nil)]], [[	if bandSaid[text] or require(Shared.UI.GlowWalk).Knows() then -- (23 Dec: the goal pill says it)
		Notify.SetBand(nil)]] },
	{ [[goButton.Activated:Connect(function()
	if goButton:GetAttribute("FirstBench")]], [[-- (23 Dec) the goal pill is the GO button now: this one keeps its state in an unseen holder
do
	local unseen = New("Frame", { Name = "PillHasThis", Visible = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = root })
	goButton.Parent = unseen
end
UIBus.CoachGo = function()
	if goButton:GetAttribute("FirstBench")]] },
	{ [[	goNow(goButton:GetAttribute("Target"))
end)
]], [[	goNow(goButton:GetAttribute("Target"))
end
goButton.Activated:Connect(UIBus.CoachGo)
]] },
	{ [[local notchCount = -1
]], [[repCard.Parent = goButton.Parent
UIBus.CoachStep = function()
	if stepIndex >= Onboarding.Done then return nil end
	local step = stepDef()
	if not step then return nil end
	local target, _, _, ids = stepTarget(step)
	return { id = step.id, target = target, ids = ids, text = shownText, reps = stepReps, count = step.done.count, doneType = step.done.type, machine = onMachine, talking = coachDialog.IsShowing(), home = repsHome(step) }
end
local notchCount = -1
]] },
})
patch(P.NextGoalClient.Round2, {
	{ [[local function refresh()
	local data = ClientData.Get()]], [[local goalUp = false -- (23 Dec: the goal shows in the pill, Shared/UI/GlowWalk; this card stays away)
UIBus.CoachGoal = function() return if goalUp then goal else nil end
local function refresh()
	local data = ClientData.Get()]] },
	{ [[		card.frame.Visible = false
		return
	end
	-- (16 Dec, full audit)]], [[		card.frame.Visible = false
		goalUp = false
		return
	end
	-- (16 Dec, full audit)]] },
	{ [[RightColumn.Priority.NextGoal)
	card.frame.Visible = true
]], [[RightColumn.Priority.NextGoal)
	card.frame.Visible = false
	goalUp = true
]] },
	{ [[if card.Activated then
	card.Activated:Connect(function()
		if not goal]], [[do
	UIBus.CoachGoalGo = function()
		if not goal]] },
	{ [[			UIBus.OpenNeeds:Fire()
		end
	end)
end]], [[			UIBus.OpenNeeds:Fire()
		end
	end
	if card.Activated then card.Activated:Connect(UIBus.CoachGoalGo) end
end]] },
})
patch(P.ProgressClient.Round2, {
	{ [[function UIBus.GoTrain(group: string)]], [[-- (23 Dec) where the next growth is trained, for the goal pill: the machine you are on when it helps, else the group furthest behind
do
	local cached, cachedFor, cachedAt = nil, nil, 0
	function UIBus.GrowPlace(on: string?)
		if cachedFor == on and os.clock() - cachedAt < 0.5 then return cached end
		cachedFor, cachedAt, cached = on, os.clock(), nil
		local data = ClientData.Get()
		if not data or not data.muscles then return nil end
		local progress = spurtProgress(data)
		if progress.ready then cached = { ready = true } return cached end
		local hof = if progress.maxed and HallOfFame.Training(data) then HallOfFame.GoalProgress(data) else nil
		local list = missingGroups(hof or progress)
		if #list == 0 then return nil end
		local left = {}
		for _, item in ipairs(list) do left[item.group.id] = true end
		for _, item in ipairs(list) do
			for _, machine in ipairs(if on then machinesFor(data, item.group.id) else {}) do
				if machine.id == on then cached = { id = machine.id, name = machine.name, group = item.group.id, missing = left } return cached end
			end
		end
		for _, item in ipairs(list) do
			local machine = machinesFor(data, item.group.id)[1]
			if machine then cached = { id = machine.id, name = machine.name, group = item.group.id, missing = left } return cached end
		end
		return nil
	end
end
function UIBus.GoTrain(group: string)]] },
	{ [[trainButton.Activated:Connect(function()]], [[trainButton.Parent = New("Frame", { Name = "PillHasThis", Visible = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = trainButton.Parent }) -- (23 Dec: the goal pill is this button now; its state still runs)
trainButton.Activated:Connect(function()]] },
	{ [[
end
run()]], [[
require(Shared.UI.GlowWalk).Start()
end
run()]] },
})

-- 3. the path of light and the spotlight (behind the same switch)
patch(S.UI.GuidePath, {
	{ [[local GuidePath = {}
]], [[local GuidePath = {}
local GLOW = require(script.Parent.Parent.Config.GlowUI).On("Hud") -- (23 Dec: dashes of light to a spotlight, no arrows)
]] },
	{ [[	arms[i].Transparency = transparency
end]], [[	arms[i].Transparency = if GLOW then 1 else transparency
end
if GLOW then
	for i = 1, PATH.MaxDots do
		dots[i].Size, dots[i].Color = Vector3.new(0.42, 0.05, 1.35), Color3.fromHex("#FFD98A")
	end
end]] },
	{ [[	local tip = p + d * 0.35
]], [[	if GLOW then return CFrame.lookAt(p, p + d), CFrame.lookAt(p, p + d) end
	local tip = p + d * 0.35
]] },
	{ [[-- A gold arrow over the target, bouncing]], [[-- (look E) a warm spotlight on the target: a pool on the floor, a soft shaft of light, a real light. seconds = -1: it goes
-- out when the path leads somewhere else
local function goalLight(target, model: Model?, floor: Vector3, width: number, seconds: number?, token: number)
	local soft = require(script.Parent.Parent.Config.GlowUI).Art.soft
	local warm = ColorSequence.new(Color3.fromHex("#FFDFA0"))
	local holder = New("Part", { Name = "GoalLight", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = Vector3.one * 0.2,
		CFrame = CFrame.new(floor + Vector3.new(0, 0.12, 0)), Parent = Workspace.CurrentCamera })
	local function at(offset: Vector3): Attachment
		return New("Attachment", { CFrame = CFrame.fromMatrix(offset, Vector3.xAxis, Vector3.zAxis), Parent = holder })
	end
	local pool = New("Beam", { Name = "Pool", Attachment0 = at(Vector3.new(-width / 2, 0, 0)), Attachment1 = at(Vector3.new(width / 2, 0, 0)), Width0 = width, Width1 = width, FaceCamera = false, Segments = 1,
		Texture = soft, TextureMode = Enum.TextureMode.Stretch, TextureLength = 1, TextureSpeed = 0, LightEmission = 1, LightInfluence = 0, Color = warm, Transparency = NumberSequence.new(0.25), Parent = holder })
	local shaft = New("Beam", { Name = "Shaft", Attachment0 = New("Attachment", { Position = Vector3.new(0, 15, 0), Parent = holder }), Attachment1 = New("Attachment", { Parent = holder }), Width0 = 1.6, Width1 = width * 0.8, FaceCamera = true,
		Segments = 1, LightEmission = 1, LightInfluence = 0, Color = warm, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.62), NumberSequenceKeypoint.new(0.75, 0.88), NumberSequenceKeypoint.new(1, 1) }), Parent = holder })
	local lampAt = New("Attachment", { CFrame = CFrame.new(0, 14, 0) * CFrame.Angles(math.rad(-90), 0, 0), Parent = holder })
	local lamp = New("SpotLight", { Face = Enum.NormalId.Front, Angle = 50, Range = 22, Brightness = 5, Color = Color3.fromHex("#FFDFA0"), Shadows = false, Parent = lampAt })
	task.spawn(function()
		local t0 = os.clock()
		while holder.Parent and token == markToken and (not model or model.Parent) do
			if seconds == -1 then
				if wantedTarget ~= target then break end
			elseif os.clock() - t0 >= (seconds or math.huge) then break end
			local growing = false
			pcall(function() growing = require(script.Parent.UIBus).GrowMomentOn() end)
			local root = rootPart()
			-- (right at the machine the light steps aside: it is there to be found, not to shine in your face)
			local near = root ~= nil and ((root.Position - floor) * Vector3.new(1, 0, 1)).Magnitude < 7
			local on = not growing
			pool.Enabled, lamp.Enabled, shaft.Enabled = on, on, on and not near
			pool.Transparency = NumberSequence.new(0.25 + 0.12 * math.sin((os.clock() - t0) * 2.4))
			task.wait(0.05)
		end
		holder:Destroy()
	end)
end

-- A gold arrow over the target, bouncing]] },
	{ [[	local anchor = New("Attachment", { Name = "GoToMarkAnchor"]], [[	if GLOW then
		local floor, width = nil, 9
		if model then
			local boxCFrame, size = model:GetBoundingBox()
			floor, width = boxCFrame.Position - Vector3.new(0, size.Y / 2, 0), math.clamp(math.max(size.X, size.Z) * 1.35, 8, 15)
		else
			floor = (point :: Vector3) - Vector3.new(0, 2.8, 0)
		end
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = { model or Workspace.CurrentCamera, player.Character or Workspace.CurrentCamera }
		local hit = Workspace:Raycast(floor + Vector3.new(0, 3, 0), Vector3.new(0, -8, 0), params)
		if hit then floor = hit.Position end
		goalLight(target, model, floor, width, seconds, token)
		return
	end
	local anchor = New("Attachment", { Name = "GoToMarkAnchor"]] },
})
-- 4. nothing else points at a goal
patch(P.StoryClient, {
	{ [[local CAP_RESERVE = 66
]], [[local CAP_RESERVE = 66
UIBus.CaptionUp = function() local p = capRoot:FindFirstChild("Panel") return capGui.Enabled and p ~= nil and p.Visible end -- (the goal pill steps aside)
]] },
	{ [[local function setMarker(bully)
]], [[local function setMarker(bully)
	if ]] .. ON .. [[ then bully = nil end -- (23 Dec: one goal light, GuidePath)
]] },
	{ [[				if isNext and not glow then]], [[				if isNext and not glow and not ]] .. ON .. [[ then]] },
})
-- 5. the name tag: a soft dark plate, straight letters, the rank as a plain word
patch(P.NameplateClient, {
	{ [[	entry.shine.Visible = mark.shine == true and art == nil
]], [[	entry.shine.Visible = mark.shine == true and art == nil
	if ]] .. ON .. [[ and not art then
		for _, label in ipairs({ entry.rank, entry.shadow }) do
			label.Text = string.upper(string.sub(rank.name, 1, 1)) .. string.lower(string.sub(rank.name, 2))
			label.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
		end
		entry.shine.Visible, entry.glow.Visible = false, false
		entry.rankGrad.Color = ColorSequence.new(tone:Lerp(WHITE, 0.35))
		entry.line.BackgroundTransparency = 1
	end
]] },
	{ [[	plates[other] = { gui = gui, s = s]], [[	if ]] .. ON .. [[ then
		name.FontFace = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy)
		name.TextTransparency, rankLabel.TextTransparency = 0, 0
		New("ImageLabel", { Name = "SoftPlate", BackgroundTransparency = 1, Image = require(game:GetService("ReplicatedStorage").Shared.Config.GlowUI).Art.soft, ImageColor3 = Color3.fromHex("#0B0D12"), ImageTransparency = 0.35,
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(1.15, 1.7), ZIndex = 0, Parent = gui })
	end
	plates[other] = { gui = gui, s = s]] },
})
if not APPLY then return "dry run fine: " .. #ready end
for _, item in ipairs(ready) do item[1].Source = item[2] table.insert(out, item[1]:GetFullName() .. " " .. #item[2]) end
return table.concat(out, "\n")
