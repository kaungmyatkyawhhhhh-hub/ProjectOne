--!strict
--[[
	StreamAhead (2026-11-26, owner: "when u go fast, the next map chunk takes long to load and u just fall off the map")
	Streaming only promises StreamingMinRadius (64 studs) round a player's ReplicationFocus: at 200 studs/s that's
	0.3 s of road. Each driver gets two extra replication foci ahead of the car along its velocity (0.6 s and 1.4 s
	of travel), so the road ahead streams in at the top priority before the car gets there. Slow or on foot: the
	foci sit on the focus itself (no extra area to stream). Client side, Driving's safety floor catches what's left.
	Vault: City Legends/2026-11-26 Streaming ahead - no more falling off the map.md

	The far view (2026-12-25): StreamingTargetRadius is 2048 for everyone now (was 4096): a phone held twice the parts
	and drew twice as much for ground the haze hides. A PC on Render distance High or more keeps the 4096 the owner
	chose (27 Nov, "Use 4096"): six more foci stand in a ring round it (`wide`, asked for by MainMenu.applyRenderDistance).
	Vault: City Legends/2026-12-24 Low-end phones - optimisation.md
]]
local Players = game:GetService("Players")

local StreamAhead = {}

local LEADS = { 0.6, 1.4 } -- seconds of travel ahead of the car
local MAX_AHEAD = 420 -- studs (a teleport's jump in velocity can't throw a focus across the map)
local MIN_SPEED = 45 -- studs/s: slower than this the normal 64-stud bubble keeps up
local EVERY = 0.2

local RING = 6 -- the far view's foci (six circles of the same radius reach 3,500 to 4,100 studs)
local RADIUS = 2048 -- = Workspace.StreamingTargetRadius (a game script may not read it: the error stopped this loop)
local WIDE_EVERY = 3 -- seconds between two changes of a player's far view (the client asks for it)

local folder: Folder
local wants: { [Player]: boolean } = {}

local function partsFor(player: Player, kind: string, n: number): { BasePart }
	local list = {}
	for i = 1, n do
		local p = Instance.new("Part")
		p.Name = player.Name .. "_" .. kind .. i
		p.Anchored = true
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.Transparency = 1
		p.Size = Vector3.one
		p.Parent = folder
		list[i] = p
	end
	return list
end

function StreamAhead.wide(player: Player, on: boolean)
	wants[player] = on or nil
end

function StreamAhead.init()
	folder = Instance.new("Folder")
	folder.Name = "StreamAhead"
	folder.Parent = workspace
	local foci: { [Player]: { BasePart } } = {}
	local added: { [Player]: boolean } = {}
	local ring: { [Player]: { BasePart } } = {}
	local ringAt: { [Player]: number } = {}
	Players.PlayerRemoving:Connect(function(player)
		for _, list in { foci[player] or {}, ring[player] or {} } do
			for _, p in list do
				p:Destroy()
			end
		end
		foci[player], ring[player] = nil, nil
		added[player], wants[player], ringAt[player] = nil, nil, nil
	end)
	-- the far view: made, moved along (only after a stretch: a ring that shifts every step makes the server sort the
	-- map again) and taken away
	local function far(player: Player, at: Vector3)
		local list = ring[player]
		if (wants[player] == true) ~= (list ~= nil) and os.clock() - (ringAt[player] or -WIDE_EVERY) >= WIDE_EVERY then
			ringAt[player] = os.clock()
			if list then
				for _, p in list do
					pcall(player.RemoveReplicationFocus, player, p)
					p:Destroy()
				end
				ring[player] = nil
				return
			end
			list = partsFor(player, "far", RING)
			ring[player] = list
			for i, p in list :: { BasePart } do
				p.Position = at + CFrame.Angles(0, i * 2 * math.pi / RING, 0).LookVector * RADIUS
				pcall(player.AddReplicationFocus, player, p)
			end
		elseif list and ((list[1].Position + list[4].Position) / 2 - at).Magnitude > 128 then
			for i, p in list do
				p.Position = at + CFrame.Angles(0, i * 2 * math.pi / RING, 0).LookVector * RADIUS
			end
		end
	end
	task.spawn(function()
		while true do
			task.wait(EVERY)
			for _, player in Players:GetPlayers() do
				-- (on foot the focus is nil = the character: the foci must follow it, not stay where the car was)
				local focus: Instance? = player.ReplicationFocus
					or (player.Character and player.Character:FindFirstChild("HumanoidRootPart"))
				if not (focus and focus:IsA("BasePart") and focus.Parent) then
					continue
				end
				local parts = foci[player]
				if not parts then
					parts = partsFor(player, "ahead", #LEADS)
					foci[player] = parts
				end
				local at = (focus :: BasePart).Position
				far(player, at)
				local v = (focus :: BasePart).AssemblyLinearVelocity
				local flat = Vector3.new(v.X, 0, v.Z)
				local speed = flat.Magnitude
				for i, p in parts do
					local ahead = if speed > MIN_SPEED then flat * math.min(LEADS[i], MAX_AHEAD / speed) else Vector3.zero
					p.Position = at + ahead
				end
				if not added[player] then
					added[player] = true
					for _, p in parts do
						pcall(player.AddReplicationFocus, player, p)
					end
				end
			end
		end
	end)
end

return StreamAhead
