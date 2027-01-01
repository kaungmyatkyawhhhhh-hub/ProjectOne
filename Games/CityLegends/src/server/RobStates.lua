--[[
	RobStates (server, 1 Jan 2027, owner: the map must "show what robberies are available like on jailbreak"): the one truth about
	what can be robbed now, for the maps and the signs. ReplicatedStorage.RobStates = a folder with one Configuration per robbery
	(its name = the id) and these attributes:
	  State    "open" | "busy" (being robbed right now) | "closed"
	  OpensAt  workspace:GetServerTimeNow() value when it opens again; only while closed, and only when it is known
	  Spot     Vector3: where you go in. The cash truck's moves (every 2 s at most)
	  Name     a key of shared/Strings. ATMs have one name for all; Place = the street name in English for who wants it
	  Kind     "bank" | "museum" | "drop" | "atm" | "truck"
	A robbery that is switched off, or whose room is missing in this place, has no entry. It only reads what the robberies
	say themselves: workspace Rob_<id>, Live_<id>, Trolley, TruckStart, TruckOpen, TruckNext. Nobody else writes here.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CD = require(Shared:WaitForChild("CrimeData"))
local TruckPath = require(Shared:WaitForChild("TruckPath"))

local RobStates = {}

-- y of the ground at the door (CrimeData.Places has none), what it is called, which kind
local PLACES: { [string]: { any } } = {
	bank = { Vector3.new(38843.75, 20, 45133.71), "bank.name", "bank" },
	gems = { Vector3.new(35247, 72, 18346), "robs.gems", "museum" },
	sedona = { Vector3.new(34873.4, 49, 26840.1), "sedona.name", "drop" },
	central = { Vector3.new(35000.6, 49, 25082.8), "trolley.place", "bank" }, -- (its front door; the goods door is round the corner)
}
local FAR = 3600 -- s: "closed" for longer than that = not in this place at all

local folder: Folder
local all: { [string]: Configuration } = {}

local function put(c: Configuration, name: string, value: any)
	if c:GetAttribute(name) ~= value then
		c:SetAttribute(name, value)
	end
end

local function entry(id: string, spot: Vector3, name: string, kind: string, place: string?)
	local c = Instance.new("Configuration")
	c.Name = id
	c:SetAttribute("State", "closed")
	c:SetAttribute("Spot", spot)
	c:SetAttribute("Name", name)
	c:SetAttribute("Kind", kind)
	c:SetAttribute("Place", place)
	c.Parent = folder
	all[id] = c
end

-- what one place is now: its state, and when it opens
function RobStates.of(id: string, now: number): (string, number?)
	local till = workspace:GetAttribute("Rob_" .. id) :: number?
	if till and till - now > FAR then
		return "gone", nil
	end
	local live = ((workspace:GetAttribute("Live_" .. id) :: number?) or 0) > now
	if id == "central" and workspace:GetAttribute("Trolley") then
		-- (silent robbers stay silent: the map says nothing before the alarm)
		return if live then "busy" else "open", nil
	elseif live then
		return "busy", nil
	elseif till then
		return "closed", till
	end
	return "open", nil
end

local movedAt = -math.huge
local function truck(now: number)
	local nextAt = workspace:GetAttribute("TruckNext") :: number?
	local pos = if workspace:GetAttribute("TruckStart") then TruckPath.now(now) else nil
	local c = all.truck
	if not nextAt and not pos then
		if c then
			c:Destroy()
			all.truck = nil
		end
		return
	elseif not c then
		if not pos then
			local way = TruckPath.way(1)
			pos = if way then TruckPath.at(way, 0) else nil
		end
		if not pos then
			return
		end
		entry("truck", pos, "truck.name", "truck")
		c = all.truck
		pos = if workspace:GetAttribute("TruckStart") then pos else nil
	end
	if pos then
		local live = ((workspace:GetAttribute("Live_truck") :: number?) or 0) > now
		put(c, "State", if live or workspace:GetAttribute("TruckOpen") then "busy" else "open")
		put(c, "OpensAt", nil)
		if now - movedAt >= 2 then
			movedAt = now
			put(c, "Spot", pos)
		end
	else
		put(c, "State", "closed")
		put(c, "OpensAt", nextAt)
	end
end

function RobStates.step(now: number)
	for id, c in all do
		if id ~= "truck" then
			local state, at = RobStates.of(id, now)
			c.Parent = if state == "gone" then nil else folder
			if state ~= "gone" then
				put(c, "State", state)
				put(c, "OpensAt", at)
			end
		end
	end
	truck(now)
end

function RobStates.init()
	folder = Instance.new("Folder")
	folder.Name = "RobStates"
	for _, p in CD.Places do
		local own = PLACES[p.id]
		if own then
			entry(p.id, own[1], own[2], own[3], p.name)
		end
	end
	for _, a in CD.Atms do
		entry(a.id, a.pos, "robs.atm", "atm", a.name)
	end
	RobStates.step(workspace:GetServerTimeNow())
	folder.Parent = ReplicatedStorage
	task.spawn(function()
		while true do
			task.wait(0.5)
			local ok, err = pcall(RobStates.step, workspace:GetServerTimeNow())
			if not ok then
				warn("[CityLegends] RobStates:", err)
				task.wait(5)
			end
		end
	end)
end

return RobStates
