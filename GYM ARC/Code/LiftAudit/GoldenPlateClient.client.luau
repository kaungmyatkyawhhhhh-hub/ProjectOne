-- GoldenPlateClient (16 Dec 2026, full detail audit MORE FUN 7): the golden plate's look and its calm ping.
--  * Spawn: one small chip (GOLDEN PLATE · "On the Bench Press. Finish a set there first.") and a marker over the plate
--    (brass Montserrat, a countdown) you can see across the gym; the plate turns slowly and bobs.
--  * Claimed: the winner gets a chip with what they got; everyone else's marker just goes. Gone (unclaimed): it goes.
-- Hidden in the tutorial. (Shared.UI.Notify toasts are muted game-wide, so the ping is its own small chip.) LOADLINE look: matte carbon chip, brass word, no flashing.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local UIBus = require(Shared.UI.UIBus)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local player = Players.LocalPlayer
local BRASS = Color3.fromHex("#D8B25A")
local CARBON = Color3.fromHex("#16181C")
local CHALK = Color3.fromHex("#ECE8DF")
local HEAVY = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
local BOLD = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold)

-- the ping: one small carbon chip under the top bar for ~5 s (gameplay toasts are muted game-wide, Shared.UI.Notify);
-- it asks the shared top lane (UIBus.TopClaim, quiet) and waits its turn, never over a window
local pingGui = nil
local function ping(title: string, body: string)
	task.spawn(function()
		for _ = 1, 20 do
			if player:GetAttribute("WindowOpen") ~= true and not UIBus.InTutorial() and UIBus.TopClaim("GoldenPlate", 2, true) then break end
			task.wait(0.5)
		end
		if UIBus.InTutorial() then return end
		if pingGui then pingGui:Destroy() end
		local gui = Instance.new("ScreenGui")
		gui.Name, gui.DisplayOrder, gui.ResetOnSpawn = "GoldenPlatePing", 40, false
		gui.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
		local chip = Instance.new("Frame")
		chip.AnchorPoint = Vector2.new(0.5, 0)
		chip.Position = UDim2.new(0.5, 0, 0, 6)
		chip.Size = UDim2.fromOffset(300, 46)
		chip.BackgroundColor3, chip.BackgroundTransparency = CARBON, 0.1
		chip.Parent = gui
		Instance.new("UICorner", chip).CornerRadius = UDim.new(0, 4)
		local stroke = Instance.new("UIStroke", chip)
		stroke.Color, stroke.Thickness, stroke.Transparency = BRASS, 1.5, 0.2
		local bar = Instance.new("Frame") -- a brass edge on the left (the LOADLINE accent)
		bar.Size, bar.BackgroundColor3, bar.BorderSizePixel = UDim2.new(0, 4, 1, 0), BRASS, 0
		bar.Parent = chip
		local t = Instance.new("TextLabel")
		t.BackgroundTransparency, t.Position, t.Size = 1, UDim2.fromOffset(14, 4), UDim2.new(1, -22, 0, 18)
		t.FontFace, t.TextSize, t.TextColor3, t.TextXAlignment, t.Text = HEAVY, 17, BRASS, Enum.TextXAlignment.Left, title
		t.Parent = chip
		local b = Instance.new("TextLabel")
		b.BackgroundTransparency, b.Position, b.Size = 1, UDim2.fromOffset(14, 23), UDim2.new(1, -22, 0, 18)
		b.FontFace, b.TextSize, b.TextColor3, b.TextXAlignment, b.Text = BOLD, 14, CHALK, Enum.TextXAlignment.Left, body
		b.TextTruncate = Enum.TextTruncate.AtEnd
		b.Parent = chip
		gui.Parent = player:WaitForChild("PlayerGui")
		pingGui = gui
		task.wait(5)
		if gui.Parent then gui:Destroy() end
		UIBus.TopRelease("GoldenPlate")
	end)
end

local marker: BillboardGui? = nil
local markerUntil = 0

local function removeMarker()
	if marker then marker:Destroy() end
	marker = nil
end

local function addMarker(plate: BasePart, untilTime: number)
	removeMarker()
	local gui = Instance.new("BillboardGui")
	gui.Name = "GoldenPlateMarker"
	gui.Size = UDim2.fromOffset(150, 40)
	gui.StudsOffsetWorldSpace = Vector3.new(0, 2.6, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 400
	gui.LightInfluence = 0
	gui.Adornee = plate
	local chip = Instance.new("Frame")
	chip.Size = UDim2.fromScale(1, 1)
	chip.BackgroundColor3 = CARBON
	chip.BackgroundTransparency = 0.18
	chip.Parent = gui
	Instance.new("UICorner", chip).CornerRadius = UDim.new(0, 4)
	local stroke = Instance.new("UIStroke", chip)
	stroke.Color, stroke.Thickness, stroke.Transparency = BRASS, 1.5, 0.15
	local title = Instance.new("TextLabel")
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, -8, 0.58, 0)
	title.Position = UDim2.fromOffset(4, 2)
	title.FontFace, title.TextScaled, title.TextColor3 = HEAVY, true, BRASS
	title.Text = "GOLDEN PLATE"
	title.Parent = chip
	local sub = Instance.new("TextLabel")
	sub.Name = "Time"
	sub.BackgroundTransparency = 1
	sub.Size = UDim2.new(1, -8, 0.36, 0)
	sub.Position = UDim2.new(0, 4, 0.6, 0)
	sub.FontFace, sub.TextScaled, sub.TextColor3 = BOLD, true, CHALK
	sub.Text = "FINISH A SET"
	sub.Parent = chip
	gui.Parent = player:WaitForChild("PlayerGui")
	marker, markerUntil = gui, untilTime
end

-- the plate turns slowly and bobs (client only; the server's CFrame is the rest pose)
local rest = setmetatable({}, { __mode = "k" })
RunService.RenderStepped:Connect(function()
	local t = os.clock()
	for _, inst in ipairs(CollectionService:GetTagged("GoldenPlate")) do
		if not inst.Parent then continue end
		if not rest[inst] then rest[inst] = inst:GetPivot() end
		local base = rest[inst]
		inst:PivotTo(CFrame.new(base.Position + Vector3.new(0, math.sin(t * 1.4) * 0.25, 0)) * CFrame.Angles(0, t * 0.8, 0) * base.Rotation)
	end
	if marker then
		local left = math.floor(math.max(0, markerUntil - Workspace:GetServerTimeNow()))
		local label = marker:FindFirstChild("Time", true)
		if label then label.Text = string.format("FINISH A SET · %d:%02d", left // 60, left % 60) end
		marker.Enabled = not UIBus.InTutorial()
	end
end)

local remote = Remotes:WaitForChild("GoldenPlate")
remote.OnClientEvent:Connect(function(kind: string, machineName: string?, winner: string?, plate: BasePart?, untilTime: number?)
	if kind == "Spawn" then
		if plate then addMarker(plate, untilTime or (Workspace:GetServerTimeNow() + 240)) end
		ping("GOLDEN PLATE", "On the " .. (machineName or "gym floor") .. ". Finish a set there first.")
	elseif kind == "Claimed" then
		removeMarker()
		if winner == player.DisplayName then
			ping("GOLDEN PLATE TAKEN", "+150 cash · 1.5x strength + cash for 90s")
		end
	else
		removeMarker()
	end
end)

-- joined while a plate is out: its marker too (no ping)
local at = ReplicatedStorage:GetAttribute("GoldenPlateAt")
if at then
	for _, inst in ipairs(CollectionService:GetTagged("GoldenPlate")) do
		local part = if inst:IsA("BasePart") then inst else (inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true))
		if part then addMarker(part, at) break end
	end
end
