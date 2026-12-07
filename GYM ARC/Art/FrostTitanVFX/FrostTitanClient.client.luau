-- FrostTitanClient (LocalScript, StarterPlayer.StarterPlayerScripts). (7 Dec 2026, worker lift-fx)
-- Owner: "frost titan needs 3d vfx". Builds Shared.VFX.FrostTitanFX on every character wearing the FROST TITAN skin
-- (Player attribute "Alter" = "Alter_FrostTitan", BodyService) and on the Winter Yard statue (a Model named
-- "FrostTitanStatue" with the same "Alter" attribute; it can move between the Yard and Workspace.NPCs).
-- Cap (cheap phones, crowded gyms): yours LOD 0; others LOD 0 only for the nearest MAX_FULL within FULL studs,
-- LOD 1 up to MID studs, else LOD 2 (nothing). Settings "Others' Auras" Off / Low Graphics / Roblox graphics <= 3:
-- others LOD 2. The statue: LOD 0 within STATUE studs, else 2.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local FrostTitanFX = require(Shared:WaitForChild("VFX"):WaitForChild("FrostTitanFX"))
local ClientData = require(Shared.ClientData)
local LowEnd = require(Shared.LowEnd)

local player = Players.LocalPlayer
local SKIN = FrostTitanFX.Skin
local FULL, MID, STATUE = 45, 90, 160
local EVERY = 0.3

local handles = {} -- [key: Player | Model] = { handle, model }

local function drop(key)
	local e = handles[key]
	if e then
		pcall(function() e.handle:Destroy() end)
		handles[key] = nil
	end
end

local function build(key, model, opts)
	drop(key)
	local ok, h = pcall(FrostTitanFX.Build, model, opts)
	if ok and h then
		handles[key] = { handle = h, model = model, statue = opts.still == true }
	elseif not ok then
		warn("[FrostTitanClient] " .. tostring(h))
	end
end

-- players: rebuild when the skin or the character changes (after the muscle meshes settle)
local function refresh(other: Player)
	local character = other.Character
	local wearing = other:GetAttribute("Alter") == SKIN and character and character:FindFirstChild("HumanoidRootPart")
	local e = handles[other]
	if not wearing then drop(other) return end
	if e and e.model == character then return end
	task.delay(1.2, function() -- the skin's body meshes arrive a moment after the attribute / spawn
		if other:GetAttribute("Alter") == SKIN and other.Character == character and character.Parent then
			build(other, character, { others = other ~= player })
		end
	end)
end

local function watch(other: Player)
	other:GetAttributeChangedSignal("Alter"):Connect(function() refresh(other) end)
	other.CharacterAdded:Connect(function() drop(other) refresh(other) end)
	refresh(other)
end
for _, p in Players:GetPlayers() do watch(p) end
Players.PlayerAdded:Connect(watch)
Players.PlayerRemoving:Connect(drop)

-- the statue
local function statueAdded(d)
	if d:IsA("Model") and d.Name == "FrostTitanStatue" and d:GetAttribute("Alter") == SKIN and not handles[d] then
		task.spawn(function() -- (streaming: the root part can stream in after the model)
			local root = d:WaitForChild("HumanoidRootPart", 30)
			task.wait(1)
			if root and d.Parent and not handles[d] then build(d, d, { still = true }) end
		end)
	end
end
for _, d in Workspace:GetDescendants() do statueAdded(d) end
Workspace.DescendantAdded:Connect(statueAdded)

-- LOD + clean-up
local elapsed = 0
RunService.Heartbeat:Connect(function(dt)
	elapsed += dt
	if elapsed < EVERY then return end
	elapsed = 0
	local data = ClientData.IsLoaded() and ClientData.Get() or nil
	local settings = data and data.settings or {}
	local quality = UserSettings().GameSettings.SavedQualityLevel
	local lowQuality = quality ~= Enum.SavedQualitySetting.Automatic and quality.Value <= 3
	local othersOn = settings.otherAuras ~= "Off" and settings.lowGraphics ~= "On" and not lowQuality
	local camera = Workspace.CurrentCamera
	local eye = camera and camera.CFrame.Position or Vector3.zero
	local maxFull = LowEnd.IsLowEnd() and 1 or 3
	local ranked = {}
	for key, e in handles do
		if not e.model.Parent then
			drop(key)
		elseif typeof(key) == "Instance" and key:IsA("Player") and key ~= player then
			local root = e.model:FindFirstChild("HumanoidRootPart")
			table.insert(ranked, { key = key, d = root and (root.Position - eye).Magnitude or math.huge })
		end
	end
	table.sort(ranked, function(a, b) return a.d < b.d end)
	for i, r in ranked do
		local e = handles[r.key]
		local lod = if not othersOn or r.d > MID then 2 elseif r.d > FULL or i > maxFull then 1 else 0
		e.handle:SetLOD(lod)
	end
	for key, e in handles do
		if e.statue then
			local root = e.model:FindFirstChild("HumanoidRootPart")
			local d = root and (root.Position - eye).Magnitude or math.huge
			e.handle:SetLOD(if d > STATUE then 2 else 0)
		end
	end
end)
