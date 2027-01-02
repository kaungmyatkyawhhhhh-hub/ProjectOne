--!strict
--[[
	WorkCalls (server, 2 Jan 2027, owner: "they shouldnt need to make a decision like this. they can just see where there is fire
	happening rn in the map and they can go clear the fire"): what burns and what is dark in the city right now (numbers:
	shared/WorkData.Call). The same for everybody: ReplicatedStorage.CityCalls, one Configuration each (Job, At, What, Hp), read by
	client/MapSigns and client/CityFires. The line on his map leads to the nearest one (always one within reach); he may drive to any other
	(the map: "go"). What nobody comes to goes out after a while and another one starts elsewhere.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local Rules = require(Shared:WaitForChild("WorkRules"))
local Crew = require(Shared:WaitForChild("CrewData"))
local C = Data.Call

export type Call = { id: string, job: string, spot: any, seen: number, node: Instance, done: string?, f: any, big: boolean? }
local Calls = {}
local LIST: { [string]: { any } } = { fire = Data.Fires, epc = Data.Boxes }
local pools: { [string]: { Call } } = { fire = {}, epc = {} }
local made = 0
local folder: Folder? = nil
local bigFrom = -math.huge -- (the next big fire not before this)
Calls.team = true -- server/Work puts Config.Jobs.Crew here

local function light(job: string, spot: any, now: number): Call
	local home = folder
	if not home then
		home = Instance.new("Folder")
		home.Name = "CityCalls"
		home.Parent = ReplicatedStorage
		folder = home
	end
	made += 1
	local node = Instance.new("Configuration")
	node.Name = "call" .. made
	node:SetAttribute("Job", job)
	node:SetAttribute("At", spot.pos)
	node:SetAttribute("What", spot.kind)
	node:SetAttribute("Hp", 1)
	node.Parent = home
	local c: Call = { id = node.Name, job = job, spot = spot, seen = now, node = node, done = nil, f = nil }
	-- (shared/CrewData: one big fire in the whole city at a time)
	if job == "fire" and Calls.team and now >= bigFrom then
		local one = false
		for _, o in pools.fire do
			one = one or o.big == true
		end
		if not one then
			c.big = true
			node:SetAttribute("Big", true)
		end
	end
	table.insert(pools[job], c)
	return c
end
-- it is over (out, burnt down, taken by the one who repairs it)
function Calls.close(c: Call, how: string, now: number?)
	c.done = how
	if c.big and now then
		bigFrom = now + Crew.Big.Wait
	end
	local i = table.find(pools[c.job], c)
	if i then
		table.remove(pools[c.job], i)
	end
	c.node:Destroy()
end

local function free(job: string, spot: any, apart: number): boolean
	for _, c in pools[job] do
		if c.spot == spot or Rules.flat(c.spot.pos, spot.pos) < apart then
			return false
		end
	end
	return true
end

-- now and then (server/Work): old ones go, new ones come
function Calls.tick(now: number, roll: (number, number) -> number)
	for job, pool in pools do
		for i = #pool, 1, -1 do
			if now - pool[i].seen > C.life then
				Calls.close(pool[i], "old")
			end
		end
		local list = LIST[job]
		for _ = 1, 12 do
			if #pool >= C.many[job] or #list == 0 then
				break
			end
			local spot = list[roll(1, #list)]
			if free(job, spot, C.apart[job]) then
				-- (not all of them end in the same minute)
				light(job, spot, now - roll(0, math.floor(C.life / 2)))
			end
		end
	end
end

local function nearest(job: string, from: Vector3, small: boolean?): (Call?, number)
	local best, bestD = nil, math.huge
	for _, c in pools[job] do
		local d = Rules.flat(c.spot.pos, from)
		if d < bestD and not (small and c.big) then
			best, bestD = c, d
		end
	end
	return best, bestD
end

-- where the line leads him first: the nearest one; none within reach: one starts there
function Calls.new(w: any, e: any, job: string, near: { number }): Call
	local from = e.pos or e.car or LIST[job][1].pos
	local c, d = nearest(job, from, w.lastPlace == nil) -- (the very first one of his day is never the big one)
	if not c or d > near[2] then
		local spot, pool = nil, pools[job]
		for _ = 1, 8 do
			spot = Rules.pick(LIST[job], from, near[1], near[2], w.lastPlace, e.roll)
			if free(job, spot, 1) then
				break
			end
		end
		if free(job, spot, 1) then
			-- (the one nobody has come to for longest makes room)
			local old: Call? = nil
			for _, o in pool do
				if not o.f and not o.big and e.now - o.seen > 2 and (not old or o.seen < old.seen) then
					old = o
				end
			end
			if old and #pool >= C.many[job] then
				Calls.close(old, "old")
			end
			c = light(job, spot, e.now)
		end
	end
	local call = c :: Call
	w.call, w.from, w.lastPlace = call, from, call.spot
	call.seen = e.now
	return call
end

-- on the way: the one he stands at (on foot, this near), and whether the line leads to another one now
function Calls.step(w: any, e: any, job: string, near: { number }, reach: number): (Call?, boolean)
	local c: Call = w.call
	if c.done then
		Calls.new(w, e, job, near)
		return nil, true
	end
	c.seen = e.now
	local at = e.pos or e.car
	if not at then
		return nil, false
	end
	local o, d = nearest(job, at)
	if o and e.pos and d < reach then
		w.call, w.lastPlace = o, o.spot
		return o, o ~= c
	end
	-- (he drives past another one: that one then)
	if o and o ~= c and d < C.past and d < Rules.flat(c.spot.pos, at) / 2 then
		w.call, w.lastPlace = o, o.spot
		return nil, true
	end
	return nil, false
end

-- he touched another one on his map
function Calls.go(w: any, job: string, id: any): boolean
	for _, c in pools[job] do
		if c.id == id and c ~= w.call then
			w.call, w.lastPlace = c, c.spot
			return true
		end
	end
	return false
end

-- after a big fire the street box close by is broken: work for the electricians
function Calls.dark(pos: Vector3, now: number)
	local best, bestD = nil, Crew.Big.Dark
	for _, spot in LIST.epc do
		local d = Rules.flat(spot.pos, pos)
		if d < bestD and free("epc", spot, 1) then
			best, bestD = spot, d
		end
	end
	if best then
		light("epc", best, now)
	end
end

-- how far he came for it
function Calls.far(w: any): number
	return Rules.flat(w.from, w.call.spot.pos)
end

return Calls
