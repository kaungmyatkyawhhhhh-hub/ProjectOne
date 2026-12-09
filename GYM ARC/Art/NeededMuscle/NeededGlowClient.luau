-- NeededGlowClient (10 Dec 2026, NEEDED MUSCLE; worker lift-fx). StarterPlayer.StarterPlayerScripts, LocalScript.
-- The NEXT card's needed groups ("NEEDS CORE, SHOULDERS" = the player attribute SpurtNeeds that ProgressClient sets) glow
-- softly on YOUR body: a faint steady pale warm-gold Highlight on those body regions (no pulsing), only you see it (a client Highlight on
-- your own character). Off while you lift (the PUMP glow, VFX/PumpGlow, owns your body then: never two glows on one part),
-- fades when the group stops being needed. At most MAX_LIGHTS Highlights (Roblox draws ~31; tagged PumpGlow so
-- HighlightBudgetClient never turns them off). One RenderStepped only while something glows.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local NeededMuscles = require(Shared:WaitForChild("NeededMuscles"))
local UIBus = require(Shared:WaitForChild("UI"):WaitForChild("UIBus"))

local player = Players.LocalPlayer
local FILL = Color3.fromRGB(255, 226, 150)    -- pale warm gold (lighter than the pump glow's orange-gold)
local OUTLINE = Color3.fromRGB(255, 214, 120)
-- (founder, 10 Dec: "subtle, fill transparency high, no pulsing") a steady faint glow
local FILL_T = 0.93                           -- FillTransparency (light: a strong fill muddies dark skin)
local LINE_T = 0.7                            -- OutlineTransparency
local FADE = 0.6
local MAX_LIGHTS = 4

-- group -> the body regions it's drawn on, and each region's pieces (= VFX/PumpGlow REGION / PIECES: the stage meshes in
-- MuscleMeshes, else the plain body parts)
local REGIONS = {
	Chest = { "Chest" }, Core = { "Chest" }, Back = { "Back" }, Shoulders = { "Arms" },
	Arms = { "Arms", "Forearms" }, Legs = { "Thighs", "Calves" },
}
local PIECES = {
	Chest = { { "UpperTorsoFrontStage", "UpperTorso" } },
	Back = { { "UpperTorsoBackStage", "UpperTorso" } },
	Arms = { { "RightUpperArmArmStage", "RightUpperArm" }, { "LeftUpperArmArmStage", "LeftUpperArm" } },
	Forearms = { { "RightLowerArmForearmsStage", "RightLowerArm" }, { "LeftLowerArmForearmsStage", "LeftLowerArm" } },
	Thighs = { { "RightUpperLegSkinStage", "RightUpperLeg" }, { "LeftUpperLegSkinStage", "LeftUpperLeg" } },
	Calves = { { "RightLowerLegCalvesStage", "RightLowerLeg" }, { "LeftLowerLegCalvesStage", "LeftLowerLeg" } },
}

local lights = {}      -- Highlight per slot
local regions = {}     -- the regions wanted now
local amount = 0
local conn = nil

local function pieces(character: Model): { BasePart }
	local meshes = character:FindFirstChild("MuscleMeshes")
	local list, seen = {}, {}
	for _, region in ipairs(regions) do
		for _, names in ipairs(PIECES[region] or {}) do
			local part = meshes and meshes:FindFirstChild(names[1])
			if not (part and part:IsA("BasePart")) then part = character:FindFirstChild(names[2]) end
			if part and part:IsA("BasePart") and not seen[part] and #list < MAX_LIGHTS then
				seen[part] = true
				table.insert(list, part)
			end
		end
	end
	return list
end

local function light(i: number, character: Model): Highlight
	local h = lights[i]
	if not h or h.Parent ~= character then
		if h then h:Destroy() end
		h = Instance.new("Highlight")
		h.Name = "NeededGlow"
		h.FillColor, h.OutlineColor = FILL, OUTLINE
		h.FillTransparency, h.OutlineTransparency = 1, 1
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Enabled = false
		CollectionService:AddTag(h, "PumpGlow") -- (HighlightBudgetClient leaves these on)
		h.Parent = character
		lights[i] = h
	end
	return h
end

-- the PUMP glow is on (you're lifting): it owns your body
local function pumping(character: Model): boolean
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Highlight") and child.Name == "PumpGlow" and child.Enabled then return true end
	end
	return false
end

local function stop()
	if conn then conn:Disconnect() conn = nil end
	for _, h in ipairs(lights) do h.Enabled = false end
end

local lastScan, parts = 0, {}
local function step(dt: number)
	local character = player.Character
	if not character or not character.Parent then stop() return end
	local now = os.clock()
	if now - lastScan > 0.5 then -- (a stage swap makes new pieces; the pump check)
		lastScan = now
		parts = pieces(character)
	end
	-- (kid sims, 10 Dec) never in the tutorial (a second pointer next to the guide arrow); the loop idles until it ends
	local tutorial = UIBus.InTutorial()
	local want = #regions > 0 and not tutorial and not pumping(character)
	amount = if want then math.min(1, amount + dt / FADE) else math.max(0, amount - dt / FADE)
	if amount <= 0 and not want and not (tutorial and #regions > 0) then stop() return end
	local fill, line = FILL_T, LINE_T
	for i = 1, MAX_LIGHTS do
		local part = parts[i]
		if part then
			local h = light(i, character)
			if h.Adornee ~= part then h.Adornee = part end
			h.FillTransparency = 1 - (1 - fill) * amount
			h.OutlineTransparency = 1 - (1 - line) * amount
			if not h.Enabled then h.Enabled = true end
		elseif lights[i] then
			lights[i].Enabled = false
		end
	end
end

local function refresh()
	local groups = NeededMuscles.FromText(player:GetAttribute("SpurtNeeds"))
	local list, seen = {}, {}
	for _, g in ipairs(groups) do
		for _, region in ipairs(REGIONS[g] or {}) do
			if not seen[region] then seen[region] = true table.insert(list, region) end
		end
	end
	regions = list
	lastScan = 0
	if #regions > 0 and not conn then
		conn = RunService.RenderStepped:Connect(function(dt) step(math.min(dt, 0.1)) end)
	end
end

player:GetAttributeChangedSignal("SpurtNeeds"):Connect(refresh)
player.CharacterAdded:Connect(function()
	for _, h in ipairs(lights) do h:Destroy() end
	table.clear(lights)
	amount = 0
	task.defer(refresh)
end)
refresh()
