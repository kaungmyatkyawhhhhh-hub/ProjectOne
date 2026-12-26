--!strict
--[[
	RoomsNear (2026-12-26, owner: "the players can get the same quality and same experience while getting HIGH fps")
	Roblox sends the inside of a hall, a suite or a workshop to every player within 2,000 studs, and WorldFx on the client
	hides it again until 380 to 700 studs (tag LOD, lodGroup). The rewards hall alone is 2,300 pieces nobody can see.
	Here the server keeps those insides in ServerStorage.RoomsAway until somebody comes near: always further out than any
	client shows them (Range x 1.15 on Ultra, plus MARGIN), a few pieces a frame, so nothing can pop in. Nobody near for AWAY
	seconds: out again. Floors and walls belong to the building, not to these groups: nobody can fall.

	ready(position)   fills the rooms round a place at once: call it before a player is put there (lift, fast travel, home)
	Studio test switch: workspace attribute RoomsNearOff (server) = every room stays in, as before.
	Not here: the Gems Museum (its inside is part of a robbery) and the bank.
	A new inside: build it with kit.lodGroup and write its name in ROOMS. Vault: City Legends/2026-12-26 High FPS - same look.md
]]
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local RoomsNear = {}

local ROOMS = { RewardsInterior = true, SuiteDressing = true, Penthouse = true, Lobby = true, Remodel = true }
local CLIENT_SCALE = 1.15 -- = WorldFx's biggest scale (Ultra)
local MARGIN = 400 -- studs further out than the furthest a client shows the room (2 s at 200 studs a second)
local PER_FRAME = 40 -- pieces in or out in one frame, all rooms together
local BIG = 60 -- a folder or plain model with more pieces than this goes in bits
local AWAY = 20 -- seconds with nobody near before a room goes out
local EVERY = 0.25

type Piece = { inst: Instance, home: Instance, size: number }
export type Room = { group: Instance, center: Vector3, reach: number, pieces: { Piece }, inside: number, want: boolean, seen: number }
RoomsNear.rooms = {} :: { Room }
local away: Folder

-- the things of a group, big folders opened up; a model with a main part, a person or a car stays whole
local function collect(group: Instance, list: { Piece })
	for _, inst in group:GetChildren() do
		local below = inst:GetDescendants()
		local nested = inst:HasTag("LOD")
		for _, d in below do
			nested = nested or d:HasTag("LOD")
		end
		if nested then
			continue -- (the client keeps hold of a LOD group: taken out and sent again it would stand there twice)
		end
		local plain = inst:IsA("Folder") or (inst.ClassName == "Model" and (inst :: Model).PrimaryPart == nil and not inst:FindFirstChildWhichIsA("Humanoid") and not inst:FindFirstChild("Chassis"))
		if #below + 1 > BIG and plain then
			collect(inst, list)
		else
			table.insert(list, { inst = inst, home = group, size = #below + 1 })
		end
	end
end

local function put(p: Piece, where: Instance)
	if p.inst.Parent ~= nil and p.home.Parent ~= nil then -- (nil: a script threw it away meanwhile)
		p.inst.Parent = where
	end
end

-- moves one room on by up to `budget` pieces; gives how many it moved
local function step(room: Room, budget: number): number
	local moved = 0
	while moved < budget do
		if room.want and room.inside < #room.pieces then
			room.inside += 1
			local p = room.pieces[room.inside]
			put(p, p.home)
			moved += p.size
		elseif not room.want and room.inside > 0 then
			local p = room.pieces[room.inside]
			put(p, away)
			room.inside -= 1
			moved += p.size
		else
			break
		end
	end
	return moved
end

local function near(room: Room, at: Vector3): boolean
	return (room.center - at).Magnitude < room.reach
end

function RoomsNear.ready(at: Vector3)
	for _, room in RoomsNear.rooms do
		if near(room, at) then
			room.want, room.seen = true, os.clock()
			step(room, math.huge)
		end
	end
end

-- where a player is: their car (ReplicationFocus) and their character
local function places(): { Vector3 }
	local list = {}
	for _, player in Players:GetPlayers() do
		local focus = player.ReplicationFocus
		if focus and focus:IsA("BasePart") then
			table.insert(list, focus.Position)
		end
		if player.Character then
			table.insert(list, player.Character:GetPivot().Position)
		end
	end
	return list
end

function RoomsNear.start()
	local city = workspace:FindFirstChild("City")
	if not city or away then
		return
	end
	away = Instance.new("Folder")
	away.Name = "RoomsAway"
	away.Parent = ServerStorage
	local now = os.clock()
	for _, group in CollectionService:GetTagged("LOD") do
		local center, range = group:GetAttribute("Center"), group:GetAttribute("Range")
		if ROOMS[group.Name] and group:IsDescendantOf(city) and typeof(center) == "Vector3" and type(range) == "number" then
			local pieces = {}
			collect(group, pieces)
			table.insert(RoomsNear.rooms, {
				group = group,
				center = center,
				reach = range * CLIENT_SCALE + MARGIN,
				pieces = pieces,
				inside = #pieces,
				want = true,
				seen = now - AWAY,
			})
		end
	end
	task.spawn(function()
		while true do
			local list, t = places(), os.clock()
			for _, room in RoomsNear.rooms do
				for _, at in list do
					if near(room, at) then
						room.seen = t
						break
					end
				end
				room.want = t - room.seen < AWAY or workspace:GetAttribute("RoomsNearOff") == true
			end
			task.wait(EVERY)
		end
	end)
	RunService.Heartbeat:Connect(function()
		local budget = PER_FRAME
		for _, room in RoomsNear.rooms do
			if budget <= 0 then
				break
			end
			budget -= step(room, budget)
		end
	end)
end

return RoomsNear
