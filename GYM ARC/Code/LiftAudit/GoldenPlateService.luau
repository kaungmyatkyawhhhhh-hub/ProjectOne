-- GoldenPlateService (16 Dec 2026, full detail audit MORE FUN 7): about every 10 minutes ONE golden plate lands on a random
-- machine of the main floor (Workspace.Gym.Machines, no cardio). The server pings everyone where it is (Remotes.GoldenPlate
-- "Spawn"); the first player to FINISH A SET there (MachineService calls OnSet after SetPay pays a set) takes it: a flat
-- coin bonus plus a short boost (BoostService source "GoldenPlate": strength + cash for BonusSeconds). Unclaimed, it leaves
-- after LifeSeconds. Calm: one at a time, a small chip + a marker (GoldenPlateClient), no screen takeover.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")

local Machines = require(ReplicatedStorage.Shared.Config.Machines)

local GoldenPlateService = {}

local CFG = {
	Interval = 600, Jitter = 90, -- seconds between drops (10 min +- 1.5)
	FirstDelay = 240, -- the first drop after the server starts
	LifeSeconds = 240, -- unclaimed, it leaves
	Coins = 150, -- flat, taken by the first finished set there
	BonusSeconds = 90, Gains = 1.5, CashBoost = 1.5,
	Color = Color3.fromHex("#C9A24A"), -- brushed brass-gold (satin, not glossy)
}
GoldenPlateService.Config = CFG

local remote = nil
local active = nil -- { model, plate, machineName, untilTime }

local function remoteEvent(): RemoteEvent
	if remote then return remote end
	local folder = ReplicatedStorage:WaitForChild("Remotes")
	remote = folder:FindFirstChild("GoldenPlate")
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = "GoldenPlate"
		remote.Parent = folder
	end
	return remote
end

local function candidates(): { Model }
	local out = {}
	local folder = Workspace:FindFirstChild("Gym") and Workspace.Gym:FindFirstChild("Machines")
	if not folder then return out end
	for _, model in ipairs(folder:GetChildren()) do
		local id = model:IsA("Model") and model:GetAttribute("MachineId")
		local machine = id and Machines.ById[id]
		if machine and machine.trains ~= "Stamina" and not machine.strongman then
			table.insert(out, model)
		end
	end
	return out
end

local function nameOf(model: Model): string
	local machine = Machines.ById[model:GetAttribute("MachineId")]
	return (machine and machine.name) or model.Name
end

local function buildPlate(model: Model): BasePart
	local cf, size = model:GetBoundingBox()
	local top = cf.Position + Vector3.new(0, size.Y / 2 + 1.6, 0)
	local plate
	local template = ReplicatedStorage:FindFirstChild("GymAssets") and ReplicatedStorage.GymAssets:FindFirstChild("Plates")
		and ReplicatedStorage.GymAssets.Plates:FindFirstChild("Plate45")
	if template then
		local m = template:Clone()
		m.Name = "GoldenPlate"
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false
				d.Color, d.Material = CFG.Color, Enum.Material.Metal
				local sa = d:FindFirstChildOfClass("SurfaceAppearance")
				if sa then sa.Color = CFG.Color end
			end
		end
		m:PivotTo(CFrame.new(top) * CFrame.Angles(0, 0, math.rad(90)))
		plate = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart", true)
		m.Parent = Workspace
		CollectionService:AddTag(m, "GoldenPlate")
	else
		plate = Instance.new("Part")
		plate.Name = "GoldenPlate"
		plate.Shape = Enum.PartType.Cylinder
		plate.Size = Vector3.new(0.35, 2.4, 2.4)
		plate.Anchored, plate.CanCollide, plate.CanQuery, plate.CanTouch, plate.CastShadow = true, false, false, false, false
		plate.Color, plate.Material = CFG.Color, Enum.Material.Metal
		plate.CFrame = CFrame.new(top) * CFrame.Angles(0, math.rad(90), 0)
		plate.Parent = Workspace
		CollectionService:AddTag(plate, "GoldenPlate")
	end
	local light = Instance.new("PointLight")
	light.Color, light.Brightness, light.Range, light.Shadows = Color3.fromHex("#FFD58A"), 1.2, 10, false
	light.Parent = plate
	return plate
end

local function clear(reason: string, winner: Player?)
	if not active then return end
	local plate = active.plate
	local root = plate and (plate.Parent and plate.Parent:IsA("Model") and plate.Parent.Name == "GoldenPlate" and plate.Parent or plate)
	if root then root:Destroy() end
	active.model:SetAttribute("GoldenPlate", nil)
	ReplicatedStorage:SetAttribute("GoldenPlateAt", nil)
	remoteEvent():FireAllClients(reason, active.machineName, winner and winner.DisplayName or nil)
	active = nil
end

local function drop()
	if active or #Players:GetPlayers() == 0 then return end
	local list = candidates()
	if #list == 0 then return end
	-- a machine KIND first, then one spot of it (the many dumbbell spots would win most drops otherwise)
	local kinds, byKind = {}, {}
	for _, m in ipairs(list) do
		local id = m:GetAttribute("MachineId")
		if not byKind[id] then byKind[id] = {} table.insert(kinds, id) end
		table.insert(byKind[id], m)
	end
	local spots = byKind[kinds[math.random(1, #kinds)]]
	local model = spots[math.random(1, #spots)]
	local plate = buildPlate(model)
	active = { model = model, plate = plate, machineName = nameOf(model), untilTime = Workspace:GetServerTimeNow() + CFG.LifeSeconds }
	model:SetAttribute("GoldenPlate", active.untilTime)
	ReplicatedStorage:SetAttribute("GoldenPlateAt", active.untilTime)
	remoteEvent():FireAllClients("Spawn", active.machineName, nil, plate, active.untilTime)
	local mine = active
	task.delay(CFG.LifeSeconds, function()
		if active == mine then clear("Gone") end
	end)
end

-- MachineService: a set was paid on `model` (a finished, valid set)
function GoldenPlateService.OnSet(player: Player, model: Instance?)
	if not active or not model then return end
	if model ~= active.model and not model:IsDescendantOf(active.model) then return end
	local okD, PlayerData = pcall(require, script.Parent.PlayerData)
	if okD then pcall(PlayerData.AddCoins, player, CFG.Coins, "Gameplay:GoldenPlate") end
	local okB, BoostService = pcall(require, script.Parent.BoostService)
	if okB then
		local untilTime = Workspace:GetServerTimeNow() + CFG.BonusSeconds
		BoostService.SetPlayer(player, "GoldenPlate", { gains = CFG.Gains, coins = CFG.CashBoost, untilTime = untilTime })
		player:SetAttribute("GoldenPlateUntil", untilTime)
		task.delay(CFG.BonusSeconds + 0.5, function()
			if player.Parent then
				BoostService.SetPlayer(player, "GoldenPlate", nil)
				player:SetAttribute("GoldenPlateUntil", nil)
			end
		end)
	end
	clear("Claimed", player)
end

-- tests / admin: drop one now
function GoldenPlateService.DropNow() drop() end

function GoldenPlateService.Start()
	remoteEvent()
	task.spawn(function()
		task.wait(CFG.FirstDelay)
		while true do
			pcall(drop)
			task.wait(CFG.Interval + math.random(-CFG.Jitter, CFG.Jitter))
		end
	end)
end

return GoldenPlateService
