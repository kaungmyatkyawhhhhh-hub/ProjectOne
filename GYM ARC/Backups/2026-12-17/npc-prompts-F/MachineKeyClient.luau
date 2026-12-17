-- MachineKeyClient (15 Dec, owner: "on mobile i cant see the E to train proximityprompt which makes people leave the game
-- ... use our own custom one but make sure it never breaks")
-- THE one key that starts a machine, an arm-wrestle table or a dumbbell spot, on every device.
-- Why the old key (MachineSignsClient's billboard) broke: it showed only while Roblox showed THAT machine's prompt
-- (Roblox flips between neighbours and picks through walls), it hid with the sign (screen edges, HUD, close camera),
-- and the machine's frame could cover it. Now this script decides:
--  1. every 0.1 s ONE prompt: in reach, ranked like the sign (machine centre, flat), the first you can see (walls block);
--  2. every other machine prompt gets reach 0 on this device, so Roblox shows / E triggers only the key's machine;
--  3. a flat screen key (never covered by the world) over that machine, kept in the safe middle of the screen: E (PC),
--     X (gamepad), a breathing tap dot (phones, bigger), the action word, OCCUPIED in red;
--  4. tap / click -> PlayerAction "MachineKey" -> Guard.TriggerFor: the prompt's own guarded handler on the server.
local Players = game:GetService("Players")
local PPS = game:GetService("ProximityPromptService")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local Theme = require(Shared.UI.Theme)
local UIBus = require(Shared.UI.UIBus)
local Machines = require(Shared.Config.Machines)
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local New = Theme.New
local TAGS = { "Machine", "ArmWrestleTable" }
local PICK_EVERY = 0.1
local GLASS = Color3.fromRGB(22, 22, 25)
local RED = Color3.fromRGB(255, 70, 70)

local gui = New("ScreenGui", { Name = "MachineKey", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 3, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = playerGui })
-- (16 Dec) the holder's bottom sits on the machine's prompt anchor, so the key stands over the machine
local holder = New("Frame", { Name = "Holder", AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.fromOffset(120, 96), BackgroundTransparency = 1, Visible = false, Parent = gui })
local keyButton = New("TextButton", { Name = "Key", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(58, 58),
	BackgroundColor3 = GLASS, BackgroundTransparency = 0.2, AutoButtonColor = false, Text = "", Parent = holder }, {
	New("UICorner", { CornerRadius = UDim.new(0.18, 0) }),
	New("UIStroke", { Color = Color3.new(1, 1, 1), Transparency = 0.2, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }),
})
local function stroke(label, thickness)
	New("UIStroke", { Color = Color3.fromHex("#080C14"), Transparency = 0.1, Thickness = thickness, LineJoinMode = Enum.LineJoinMode.Round, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Parent = label })
	return label
end
local keyLabel = stroke(New("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, FontFace = Theme.Fonts.Bold, TextSize = 30, TextColor3 = Color3.new(1, 1, 1), Text = "E", Parent = keyButton }), 1.5)
local tapDot = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.4, 0.4), BackgroundColor3 = Color3.new(1, 1, 1), Visible = false, Parent = keyButton }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
local tapRing = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.62, 0.62), BackgroundTransparency = 1, Visible = false, Parent = keyButton }, {
	New("UICorner", { CornerRadius = UDim.new(1, 0) }), New("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2, Transparency = 0.4 }) })
local actionLabel = stroke(New("TextLabel", { Position = UDim2.fromOffset(0, 62), Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, FontFace = Theme.Fonts.Bold, TextSize = 22, TextColor3 = Color3.new(1, 1, 1), Text = "TRAIN", Parent = holder }), 2.4)

local entries, dirty = {}, true
local reach = setmetatable({}, { __mode = "k" }) -- [prompt] = its real reach (before this script sets 0)
local watched = setmetatable({}, { __mode = "k" })
for _, tag in ipairs(TAGS) do
	CollectionService:GetInstanceAddedSignal(tag):Connect(function() dirty = true end)
	CollectionService:GetInstanceRemovedSignal(tag):Connect(function() dirty = true end)
end
local function rebuild()
	dirty = false
	table.clear(entries)
	for _, tag in ipairs(TAGS) do
		for _, model in ipairs(CollectionService:GetTagged(tag)) do
			if model:IsDescendantOf(workspace) then
				for _, d in ipairs(model:GetDescendants()) do
					if d:IsA("ProximityPrompt") then
						table.insert(entries, { prompt = d, model = model })
						if reach[d] == nil then reach[d] = d.MaxActivationDistance end
					end
				end
				if not watched[model] then
					watched[model] = true
					model.DescendantAdded:Connect(function(d) if d:IsA("ProximityPrompt") then dirty = true end end)
					model.DescendantRemoving:Connect(function(d) if d:IsA("ProximityPrompt") then dirty = true end end)
				end
			end
		end
	end
end
local function promptPos(p)
	local par = p.Parent
	if par and par:IsA("Attachment") then return par.WorldPosition end
	if par and par:IsA("BasePart") then return par.Position end
	return nil
end
local function ours(p) return p.Style == Enum.ProximityPromptStyle.Custom and p:GetAttribute("KitPrompt") ~= true end
local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Exclude
ray.RespectCanCollide = true
local function seen(from, to)
	local skip = { player.Character }
	local npcs = workspace:FindFirstChild("NPCs") if npcs then table.insert(skip, npcs) end
	local signs = workspace:FindFirstChild("MachineSigns") if signs then table.insert(skip, signs) end
	for _, tag in ipairs(TAGS) do for _, m in ipairs(CollectionService:GetTagged(tag)) do table.insert(skip, m) end end
	for _, other in ipairs(Players:GetPlayers()) do if other.Character then table.insert(skip, other.Character) end end
	ray.FilterDescendantsInstances = skip
	return workspace:Raycast(from, to - from, ray) == nil
end
local function occupied(model) return model:GetAttribute("UserId") ~= nil or model:FindFirstChild("Occupant") ~= nil end
local function busy()
	if player:GetAttribute("OnMachine") == true or player:GetAttribute("PhotoMode") == true then return true end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return true end
	if humanoid.SeatPart then return true end
	local camera = workspace.CurrentCamera
	if camera and camera.CameraType == Enum.CameraType.Scriptable then return true end
	if not UIBus.InTutorial() and UIBus.MomentOn() then return true end
	return false
end

-- (16 Dec, owner: "the arm wrestling dont work") a boss's ARM WRESTLE prompt (StoryClient's BossPrompt / StoryPrompt) and
-- a machine's key both used E: one press sat you on the machine instead. While a boss prompt is shown, the machine key
-- steps aside (machine prompts get reach 0), so E only starts the arm wrestle.
local BOSS_PROMPTS = { BossPrompt = true, StoryPrompt = true }
local bossShown = setmetatable({}, { __mode = "k" })
PPS.PromptShown:Connect(function(p)
	if BOSS_PROMPTS[p.Name] then
		bossShown[p] = true
		p.PromptHidden:Once(function() bossShown[p] = nil end)
	end
end)
local function bossNear(): boolean
	for p in pairs(bossShown) do
		if p.Parent and p.Enabled and p:IsDescendantOf(workspace) then return true end
		bossShown[p] = nil
	end
	return false
end

local pick, pickModel = nil, nil
local function choose()
	pick, pickModel = nil, nil
	if dirty then rebuild() end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root and not busy() and not bossNear() then
		local eye = root.Position + Vector3.new(0, 1.5, 0)
		local found = {}
		for _, e in ipairs(entries) do
			local p = e.prompt
			if p.Parent and p.Enabled and ours(p) then
				local pos = promptPos(p)
				if pos then
					local d = (pos - root.Position).Magnitude
					if d <= (reach[p] or p.MaxActivationDistance) then
						local ok, pivot = pcall(function() return e.model:GetPivot().Position end)
						local rank = if ok then (Vector3.new(pivot.X, root.Position.Y, pivot.Z) - root.Position).Magnitude else d
						table.insert(found, { p = p, m = e.model, d = rank, pos = pos })
					end
				end
			end
		end
		table.sort(found, function(a, b) return a.d < b.d end)
		for _, f in ipairs(found) do
			if seen(eye, f.pos + Vector3.new(0, 0.5, 0)) then pick, pickModel = f.p, f.m break end
		end
	end
	for _, e in ipairs(entries) do
		local p = e.prompt
		if p.Parent and ours(p) then
			local want = if p == pick then (reach[p] or 10) else 0
			if p.MaxActivationDistance ~= want then p.MaxActivationDistance = want end
		end
	end
end

local tops = setmetatable({}, { __mode = "k" })
local function topOf(model)
	local cached = tops[model]
	if cached then return cached end
	local ok, cf, size = pcall(function() return model:GetBoundingBox() end)
	local point = if ok then cf.Position + Vector3.new(0, math.min(size.Y / 2, 3), 0) else model:GetPivot().Position + Vector3.new(0, 2.5, 0)
	tops[model] = point
	return point
end
local smooth = nil
-- (16 Dec, owner on a screenshot: "Make train button always on the machine": the key sat on the player's back beside a
-- bench) the key stands ON its machine: at the prompt's own anchor (MachineService puts it 2.5 studs over the seat / bar),
-- the key's bottom on that point, so it sits above the machine; never snapped to the screen middle (that is where the
-- player stands in third person): a machine off screen shows no key. -> false = off screen.
local function place(dt): boolean
	local camera = workspace.CurrentCamera
	local view = camera.ViewportSize
	local point, onScreen = camera:WorldToViewportPoint((pick and promptPos(pick)) or topOf(pickModel))
	if not (onScreen and point.Z > 0) then return false end
	local x, y = point.X, point.Y
	-- clear of the side menus, the top bar and the bottom row (joystick, jump, GO TO); a small nudge only
	x = math.clamp(x, view.X * 0.12, view.X * 0.88)
	y = math.clamp(y, view.Y * 0.18 + holder.AbsoluteSize.Y, view.Y * 0.8)
	local target = Vector2.new(x, y)
	smooth = if smooth then smooth:Lerp(target, math.min(1, dt * 14)) else target
	holder.Position = UDim2.fromOffset(math.floor(smooth.X), math.floor(smooth.Y))
	return true
end

local nextPick, lastModel = 0, nil
local function inputKind()
	local t = UserInputService:GetLastInputType()
	if t == Enum.UserInputType.Touch then return "touch" end
	if t.Name:find("^Gamepad") then return "gamepad" end
	if t == Enum.UserInputType.Keyboard or t.Name:find("^Mouse") then return "pc" end
	return if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then "touch" else "pc"
end
RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	if now >= nextPick then
		nextPick = now + PICK_EVERY
		choose()
		if pickModel ~= lastModel then smooth, lastModel = nil, pickModel end
	end
	local show = pick ~= nil and pick.Parent ~= nil and pick.Enabled and PPS.Enabled
	if show and not place(dt) then show = false end
	holder.Visible = show
	if not show then return end
	local isBusy = occupied(pickModel)
	local kind = inputKind()
	local machine = Machines.ById[pickModel:GetAttribute("MachineId") or ""]
	local action = if CollectionService:HasTag(pickModel, "ArmWrestleTable") then "WRESTLE" elseif machine and machine.action then machine.action else "TRAIN"
	actionLabel.Text = if isBusy then "OCCUPIED" else action
	actionLabel.TextColor3 = if isBusy then RED else Color3.new(1, 1, 1)
	keyButton.BackgroundTransparency = if isBusy then 0.55 else 0.2
	keyLabel.TextTransparency = if isBusy then 0.6 else 0
	local touch = kind == "touch" and not isBusy
	tapDot.Visible, tapRing.Visible = touch, touch
	keyLabel.Visible = not touch
	keyLabel.Text = if kind == "gamepad" then string.gsub(pick.GamepadKeyCode.Name, "^Button", "") else pick.KeyboardKeyCode.Name
	if touch then
		local wave = 0.5 + 0.5 * math.sin(now * 4)
		tapRing.Size = UDim2.fromScale(0.58 + 0.2 * wave, 0.58 + 0.2 * wave)
		tapRing:FindFirstChildOfClass("UIStroke").Transparency = 0.25 + 0.6 * wave
	end
	local side = if kind == "touch" then 66 else 54
	if keyButton.Size.X.Offset ~= side then
		keyButton.Size = UDim2.fromOffset(side, side)
		actionLabel.Position = UDim2.fromOffset(0, side + 4)
	end
end)

-- (10 Dec, owner: walking past the Pull-Up Bar seated him) only a clean tap / click; a camera swipe doesn't count
local pressAt = {}
local cleanTap = false
keyButton.InputBegan:Connect(function(input)
	local t = input.UserInputType
	if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then pressAt[input] = { t = os.clock(), p = input.Position } end
end)
keyButton.InputEnded:Connect(function(input)
	local start = pressAt[input]
	pressAt[input] = nil
	if start then cleanTap = os.clock() - start.t < 0.45 and (input.Position - start.p).Magnitude < 16 end
end)
local busyUntil = 0
keyButton.Activated:Connect(function()
	task.wait()
	if not cleanTap then return end
	cleanTap = false
	if os.clock() < busyUntil then return end
	choose()
	if not pick or occupied(pickModel) then return end
	busyUntil = os.clock() + 0.6
	Remotes.PlayerAction:FireServer("MachineKey", pick)
end)

