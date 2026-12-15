-- ChoreService (15 Dec 2026, money v2; owner: "in their game, u dont get money from lifting and instead u get money from
-- cleaning puddles, collecting trash and doing quests"). Lifting pays no cash. Gym chores do: trash (a crushed can, a
-- paper cup, a bar wrapper), spilled drinks / sweat puddles and loose plates appear beside the machines; a player holds
-- the prompt to clean one and gets a small, FLAT amount of coins (Config/Economy.Chores), x their coin boosts (2x Coins
-- pass etc., BoostService.Coins, capped there). Server-only: spots, payouts, distance (Guard), a per-player cooldown and an
-- hourly cap. Each clean feeds the "chores" daily quest (GameEvents "Chore").
-- Props: Blender (vault GYM ARC/Art/Chores/chores_v1.glb), asset 101586184249045, kept in ServerStorage.ChoreProps.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")

local Config = ReplicatedStorage.Shared.Config
local Economy = require(Config.Economy)
local PlayerData = require(script.Parent.PlayerData)
local Guard = require(script.Parent.Guard)
local GameEvents = require(script.Parent.GameEvents)
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local ChoreService = {}
local C = Economy.Chores
local rng = Random.new()
local live = {} -- [model] = spawn time
local lastClaim = {} -- [player] = os.clock()
local hour = {} -- [player] = { start = os.clock(), count = n }

local function folder()
	local f = Workspace:FindFirstChild("Chores")
	if not f then
		f = Instance.new("Folder")
		f.Name = "Chores"
		f.Parent = Workspace
	end
	return f
end

local function boost(player): number
	local ok, BoostService = pcall(require, script.Parent.BoostService)
	if ok and BoostService.Coins then
		local okC, m = pcall(BoostService.Coins, player)
		if okC and type(m) == "number" and m >= 1 then return m end
	end
	return 1
end

-- machines that stand in the gym (not FutureWorlds / ServerStorage)
local function machines()
	local list = {}
	for _, m in ipairs(CollectionService:GetTagged("Machine")) do
		if m:IsA("Model") and m:IsDescendantOf(Workspace) and m:GetAttribute("MachineId") then table.insert(list, m) end
	end
	return list
end

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Exclude

-- a free floor spot beside a random machine: floor under it, nothing standing in a 2.6 x 2 x 2.6 box, no other chore or
-- player close, not in the machine's own footprint
local function findSpot(): CFrame?
	local list = machines()
	if #list == 0 then return nil end
	local exclude = { folder() }
	for _, p in ipairs(Players:GetPlayers()) do if p.Character then table.insert(exclude, p.Character) end end
	params.FilterDescendantsInstances = exclude
	overlap.FilterDescendantsInstances = exclude
	for _ = 1, 16 do
		local m = list[rng:NextInteger(1, #list)]
		local cf, size = m:GetBoundingBox()
		local a = rng:NextNumber(0, math.pi * 2)
		local reach = math.max(size.X, size.Z) / 2 + rng:NextNumber(1.6, 3.2)
		local p = cf.Position + Vector3.new(math.cos(a) * reach, 0, math.sin(a) * reach)
		local top = cf.Position.Y + size.Y / 2 + 2
		local hit = Workspace:Raycast(Vector3.new(p.X, top, p.Z), Vector3.new(0, -(size.Y + 8), 0), params)
		local floorY = cf.Position.Y - size.Y / 2
		if hit and math.abs(hit.Position.Y - floorY) < 1.2 and hit.Normal.Y > 0.95 then
			local ground = hit.Position
			local parts = Workspace:GetPartBoundsInBox(CFrame.new(ground + Vector3.new(0, 1.15, 0)), Vector3.new(2.6, 2, 2.6), overlap)
			local clear = #parts == 0
			if clear then
				for other in pairs(live) do
					if other.Parent and (other:GetPivot().Position - ground).Magnitude < C.MinApart then clear = false break end
				end
			end
			if clear then
				for _, pl in ipairs(Players:GetPlayers()) do
					local root = pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
					if root and (root.Position - ground).Magnitude < 4 then clear = false break end
				end
			end
			if clear then return CFrame.new(ground) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0) end
		end
	end
	return nil
end

local function pickKind()
	local total = 0
	for _, k in ipairs(C.Kinds) do total += k.weight end
	local r = rng:NextNumber(0, total)
	for _, k in ipairs(C.Kinds) do
		r -= k.weight
		if r <= 0 then return k end
	end
	return C.Kinds[1]
end

-- the prop for a kind, its bottom resting on `at`
local function build(kind, at: CFrame): Model?
	local model = Instance.new("Model")
	model.Name = "Chore" .. kind.id
	if kind.id == "Plate" then
		local PlateLook = require(ReplicatedStorage.Shared.PlateLook)
		local weight = C.PlateWeights[rng:NextInteger(1, #C.PlateWeights)]
		local plate = PlateLook.Build({ lb = weight }, true)
		local thick = PlateLook.Thickness({ lb = weight })
		plate:PivotTo(at * CFrame.new(0, 0.15 + thick / 2, 0) * CFrame.Angles(0, 0, math.rad(90)))
		plate.Parent = model
	else
		local props = ServerStorage:FindFirstChild("ChoreProps")
		local names = kind.props
		local src = props and props:FindFirstChild(names[rng:NextInteger(1, #names)])
		if not src then return nil end
		local part = src:Clone()
		part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, true
		if kind.id == "Puddle" then
			local tint = kind.colors[rng:NextInteger(1, #kind.colors)]
			part.Color = Color3.fromHex(tint)
			part.Material = Enum.Material.Glass
			part.Transparency = 0.35
			part.Reflectance = 0.12
			local s = rng:NextNumber(0.8, 1.2)
			part.Size = part.Size * Vector3.new(s, 1, s)
		end
		part.CFrame = at * CFrame.new(0, part.Size.Y / 2 + 0.02, 0)
		part.Parent = model
	end
	model.PrimaryPart = model:FindFirstChildWhichIsA("BasePart", true)
	return model
end

local function canClaim(player): boolean
	local now = os.clock()
	if lastClaim[player] and now - lastClaim[player] < C.Cooldown then return false end
	local h = hour[player]
	if not h or now - h.start > 3600 then h = { start = now, count = 0 }; hour[player] = h end
	if h.count >= C.MaxPerHour then return false end
	lastClaim[player] = now
	h.count += 1
	return true
end

local function spawnOne()
	local cap = math.min(C.CapBase + #Players:GetPlayers(), C.CapMax)
	local n = 0
	for m in pairs(live) do if m.Parent then n += 1 else live[m] = nil end end
	if n >= cap then return end
	local at = findSpot()
	if not at then return end
	local kind = pickKind()
	local model = build(kind, at)
	if not model or not model.PrimaryPart then return end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = kind.action
	prompt.ObjectText = "+" .. kind.coins .. " coins"
	prompt.HoldDuration = kind.hold
	prompt.MaxActivationDistance = 7
	prompt.RequiresLineOfSight = false
	prompt.Parent = model.PrimaryPart
	-- (15 Dec) bend down while holding (PoseController on every client blends Pose = "ChoreBend")
	local function setPose(player, on)
		local char = player and player.Character
		if char then char:SetAttribute("Pose", if on then "ChoreBend" else "") end
	end
	prompt.PromptButtonHoldBegan:Connect(function(player) setPose(player, true) end)
	prompt.PromptButtonHoldEnded:Connect(function(player) setPose(player, false) end)
	local claimed = false
	Guard.OnTriggered(prompt, function(player)
		task.delay(0.15, setPose, player, false)
		if claimed or not PlayerData.Get(player) or not canClaim(player) then return end
		claimed = true
		local coins = math.floor(kind.coins * boost(player) + 0.5)
		PlayerData.AddCoins(player, coins, "Gameplay:Chores")
		Remotes.PlayerEvent:FireClient(player, "Reracked", { coins = coins, kind = kind.id, text = kind.done, pos = model:GetPivot().Position })
		GameEvents.Fire("Chore", player, 1, { kind = kind.id })
		live[model] = nil
		model:Destroy()
	end)
	model.Parent = folder()
	live[model] = os.clock()
end

function ChoreService.Start()
	Players.PlayerRemoving:Connect(function(p) lastClaim[p] = nil; hour[p] = nil end)
	task.spawn(function()
		for _ = 1, C.CapBase do pcall(spawnOne) end
		while true do
			local players = math.max(1, #Players:GetPlayers())
			task.wait(math.clamp(C.SpawnEvery / players, C.SpawnMin, C.SpawnEvery))
			-- old ones go stale and leave (so a spot never holds the same can all day)
			for m, t in pairs(live) do
				if not m.Parent then live[m] = nil elseif os.clock() - t > C.LifeSeconds then live[m] = nil; m:Destroy() end
			end
			pcall(spawnOne)
		end
	end)
end

return ChoreService
