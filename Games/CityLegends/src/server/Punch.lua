--[[
	Punch (server, 27 Dec 2026): F on foot (numbers: shared/PunchData, screen: client/Punch).
	  * the player's game says only "I punched". Who, where, how often: decided here, from what the server sees
	  * players: an officer and somebody wanted or locked up, only each other (PunchData.foes). He is pushed back and slow for a
	    moment (attribute Punched = the push in studs; his own game moves him). Nobody falls or loses health
	  * a robber's punch stops a running arrest for a moment (attribute OffGuard on the officer, read by server/Crime)
	  * things with the tag Punchable (a BasePart or a Model). Attribute Need = punches until it gives way (none: never), Hits =
	    how many it has had, from everybody together. To close it again: SetAttribute("Hits", nil)
	Remote: Punch (unreliable): from the player nothing, to the players near (who, what he hit: a player, a thing, nil).
]]

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local P = require(Shared:WaitForChild("PunchData"))
local HolyPlaces = require(Shared:WaitForChild("HolyPlaces"))
local FirstDrive = require(Shared:WaitForChild("FirstDrive"))
local Activities = require(script.Parent:WaitForChild("Activities"))

local Punch = {}
-- every punch on a Punchable that hasn't given way yet. left = how many it still needs: 0 = it gives way now, nil = it has no
-- Need. Give back false: not his to break, the punch doesn't count
Punch.onHit = nil :: ((player: Player, thing: Instance, left: number?) -> boolean?)?

local ctx: any
local event: UnreliableRemoteEvent

type State = { next: number, hitAt: number, brokeAt: number }
local states: { [Player]: State } = {}

local function stateOf(player: Player): State
	local s = states[player]
	if not s then
		s = { next = 0, hitAt = -1e9, brokeAt = -1e9 }
		states[player] = s
	end
	return s
end

local function footRoot(player: Player): BasePart?
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not hum or hum.Health <= 0 or hum.SeatPart then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

-- how far his fist counts: a little more while they move and his connection is slow
local function range(player: Player, root: BasePart, other: Vector3): number
	return P.Range + math.clamp((root.AssemblyLinearVelocity - other).Magnitude * math.min(player:GetNetworkPing(), P.Ping), 0, P.Lead)
end

-- studs from the fist, or nil: too far, behind him, or something between
local function reach(root: BasePart, at: Vector3, far: number, ignore: Instance?): number?
	local from = root.Position
	local d = at - from
	local flat = Vector3.new(d.X, 0, d.Z)
	if flat.Magnitude > far or math.abs(d.Y) > P.Height then
		return nil
	end
	local look = root.CFrame.LookVector
	look = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude > 0.5 and look.Magnitude > 0.01 and look.Unit:Dot(flat.Unit) < math.cos(math.rad(P.Front)) then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local list: { Instance } = { ctx.playerCars }
	if ignore then
		table.insert(list, ignore)
	end
	for _, p in Players:GetPlayers() do
		if p.Character then
			table.insert(list, p.Character)
		end
	end
	params.FilterDescendantsInstances = list
	params.RespectCanCollide = true
	local hit = workspace:Raycast(from, d, params)
	return if hit and (hit.Position - at).Magnitude > 1 then nil else flat.Magnitude
end

local function hitPlayer(by: Player, who: Player, dir: Vector3)
	local s, t = stateOf(who), os.clock()
	if t - s.hitAt >= P.Rest then
		s.hitAt = t
		who:SetAttribute("Punched", dir * P.Push)
		task.delay(P.Slow, function()
			who:SetAttribute("Punched", nil)
		end)
	end
	-- (attribute Catch = an officer is arresting him now)
	if who:GetAttribute("Officer") and by:GetAttribute("Catch") and t - s.brokeAt >= P.BreakRest then
		s.brokeAt = t
		who:SetAttribute("OffGuard", true)
		task.delay(P.Break, function()
			who:SetAttribute("OffGuard", nil)
		end)
	end
end

local function hitThing(player: Player, thing: Instance)
	local need = tonumber(thing:GetAttribute("Need"))
	local hits = tonumber(thing:GetAttribute("Hits")) or 0
	if need and hits >= need then
		return -- (open already)
	end
	if need then
		thing:SetAttribute("Hits", hits + 1)
	end
	if Punch.onHit and Punch.onHit(player, thing, if need then need - hits - 1 else nil) == false and need then
		thing:SetAttribute("Hits", hits)
	end
end

local function nearestThing(player: Player, root: BasePart): Instance?
	local far = range(player, root, Vector3.zero)
	local best, bestD = nil :: Instance?, math.huge
	for _, thing in CollectionService:GetTagged("Punchable") do
		if thing:IsDescendantOf(workspace) and (thing:IsA("BasePart") or thing:IsA("Model")) then -- (not a template in a kit)
			local cf: CFrame, size: Vector3
			if thing:IsA("Model") then
				cf, size = thing:GetBoundingBox()
			else
				cf, size = (thing :: BasePart).CFrame, (thing :: BasePart).Size
			end
			if (cf.Position - root.Position).Magnitude < far + size.Magnitude / 2 then
				-- (the place of its box that is nearest to him)
				local p, h = cf:PointToObjectSpace(root.Position), size / 2
				local at = cf:PointToWorldSpace(Vector3.new(math.clamp(p.X, -h.X, h.X), math.clamp(p.Y, -h.Y, h.Y), math.clamp(p.Z, -h.Z, h.Z)))
				local d = reach(root, at, far, thing)
				if d and d < bestD then
					best, bestD = thing, d
				end
			end
		end
	end
	return best
end

local function nearestFoe(player: Player, root: BasePart): (Player?, Vector3)
	local best, bestD, dir = nil :: Player?, math.huge, root.CFrame.LookVector
	if player:GetAttribute("OnPost") or Activities.isBusy(player) then -- (at work, in a race: as with a gun)
		return nil, dir
	end
	for _, p in Players:GetPlayers() do
		local r = if P.foes(player, p) and not FirstDrive.running(p) then footRoot(p) else nil
		local d = if r then reach(root, r.Position, range(player, root, r.AssemblyLinearVelocity), nil) else nil
		if r and d and d < bestD then
			best, bestD = p, d
			dir = if d > 0.3 then r.Position - root.Position else root.CFrame.LookVector
		end
	end
	return best, Vector3.new(dir.X, 0, dir.Z).Unit
end

local function swing(player: Player)
	local s, t = stateOf(player), os.clock()
	if not Config.Punch or t < s.next then
		return
	end
	local root = footRoot(player)
	if not root or player:GetAttribute("Gun") or FirstDrive.running(player) or HolyPlaces.at(root.Position) then
		return
	end
	s.next = math.max(t - P.Early, s.next) + P.Gap

	local foe, dir = nearestFoe(player, root)
	local what: Instance? = foe
	if foe then
		hitPlayer(player, foe, dir)
	else
		what = nearestThing(player, root)
		if what then
			hitThing(player, what)
		end
	end
	for _, p in Players:GetPlayers() do
		if p == player then
			if what then
				event:FireClient(p, player, what)
			end
		else
			local character = p.Character
			local car = if character then nil else ctx.getCar(p)
			local r = if character then character:FindFirstChild("HumanoidRootPart") else car and car.PrimaryPart
			if r and (r.Position - root.Position).Magnitude < P.See then
				event:FireClient(p, player, what)
			end
		end
	end
end

function Punch.init(c: any)
	if not Config.Punch then
		return
	end
	ctx = c
	event = ctx.remote("UnreliableRemoteEvent", "Punch")
	event.OnServerEvent:Connect(function(player: Player)
		swing(player) -- (whatever else his game sends is not looked at)
	end)
	Players.PlayerRemoving:Connect(function(player)
		states[player] = nil
	end)
end

return Punch
