--!strict
--[[
	WorkCalls (server, 1 Jan 2027): the radio of the electrician and the firefighter: two calls to choose from, a near one and a
	far urgent one that pays more for who gets there in time (numbers: shared/WorkData.Call). Nobody chooses: the near one.
]]
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Data = require(Shared:WaitForChild("WorkData"))
local Rules = require(Shared:WaitForChild("WorkRules"))
local C = Data.Call

local Calls = {}

function Calls.new(w: any, e: any, list: { any }, near: { number })
	local from = e.pos or e.car or list[1].pos
	local a = Rules.pick(list, from, near[1], near[2], w.lastPlace, e.roll)
	local farA = Rules.flat(from, a.pos)
	local b = Rules.pick(list, from, math.min(farA * C.far, near[2] * 1.3), near[2] * 2, a, e.roll)
	local calls = { { spot = a, far = farA } }
	if b and b ~= a and b ~= w.lastPlace and Rules.flat(from, b.pos) > farA * 1.2 then
		local far = Rules.flat(from, b.pos)
		table.insert(calls, { spot = b, far = far, extra = C.extra * (1 + far / near[2]), secs = math.floor(far / C.speed + C.grace) } :: any)
	end
	w.task = { phase = "call", calls = calls, untilAt = e.now + C.wait }
end

-- the one he takes: { spot, far, extra, secs }, or nil
function Calls.act(w: any, what: any, arg: any): any
	local c = if what == "take" and (arg == 1 or arg == 2) then w.task.calls[arg] else nil
	if c then
		w.lastPlace = c.spot
	end
	return c
end
function Calls.step(w: any, e: any): any
	return if e.now >= w.task.untilAt then Calls.act(w, "take", 1) else nil
end
-- what the urgent one is worth when he gets there
function Calls.extra(t: any, e: any): number
	return if t.extra and e.now <= t.due then t.extra else 0
end

function Calls.view(t: any): any
	local list = {}
	for i, c in t.calls do
		list[i] = { pos = c.spot.pos, far = c.far, extra = c.extra and math.floor(c.extra), secs = c.secs }
	end
	return { phase = "call", calls = list, untilAt = t.untilAt }
end

return Calls
