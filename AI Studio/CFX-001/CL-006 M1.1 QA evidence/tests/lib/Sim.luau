--!nocheck
-- CL-006 harness: deterministic virtual-time cooperative scheduler.
-- NOT part of the implementation under review. Replaces task.wait/task.spawn so
-- every interleaving is replayable and "crashing a server" = abandoning its threads.
local Sim = {}

local t = 0
local seqn = 0
local runq = {}
local tags = setmetatable({}, { __mode = "k" })
local dead = {}
local current = nil
Sim.errors = {}

function Sim.reset()
	t, seqn, runq, dead, current = 0, 0, {}, {}, nil
	tags = setmetatable({}, { __mode = "k" })
	Sim.errors = {}
end
function Sim.now() return t end
function Sim.wall() return 1.7e9 + t end -- wall-clock stand-in (Unix-like)
function Sim.self() return coroutine.running() end
function Sim.tag() local co = coroutine.running(); return tags[co] end

local function resume(co, ...)
	local prev = current
	current = co
	local ok, err = coroutine.resume(co, ...)
	current = prev
	if not ok then
		table.insert(Sim.errors, { err = tostring(err), trace = debug.traceback(co) })
	end
end

-- like task.spawn: runs immediately until first yield. Child inherits the tag.
function Sim.spawn(fn, tag, ...)
	local co = coroutine.create(fn)
	tags[co] = tag or tags[coroutine.running()]
	if tags[co] and dead[tags[co]] then return co end
	resume(co, ...)
	return co
end

function Sim.wait(s)
	seqn += 1
	table.insert(runq, { at = t + (s or 0), seq = seqn, co = coroutine.running() })
	coroutine.yield()
	return s
end

-- park until Sim.unpark(co, ...). Returns what unpark passed.
function Sim.park()
	return coroutine.yield()
end
function Sim.unpark(co, ...)
	seqn += 1
	table.insert(runq, { at = t, seq = seqn, co = co, args = table.pack(...) })
end

function Sim.kill(tag)
	dead[tag] = true
	for i = #runq, 1, -1 do
		if tags[runq[i].co] == tag then table.remove(runq, i) end
	end
end
function Sim.isDead(tag) return dead[tag] == true end
function Sim.revive(tag) dead[tag] = nil end

-- simulate a process crash of the calling thread's whole server tag, right here.
function Sim.crashSelf()
	local tag = tags[coroutine.running()]
	assert(tag ~= nil, "crashSelf outside a tagged thread")
	Sim.kill(tag)
	Sim.crashed = (Sim.crashed or 0) + 1
	coroutine.yield() -- never resumed
	error("unreachable: resumed after crash")
end

function Sim.run(maxT)
	maxT = maxT or 1e9
	local steps = 0
	while true do
		local bi
		for i, e in runq do
			local b = runq[bi]
			if not b or e.at < b.at or (e.at == b.at and e.seq < b.seq) then bi = i end
		end
		if not bi then return "idle" end
		local e = runq[bi]
		if e.at > maxT then return "time" end
		table.remove(runq, bi)
		if e.at > t then t = e.at end
		local tg = tags[e.co]
		if not (tg and dead[tg]) and coroutine.status(e.co) == "suspended" then
			resume(e.co, table.unpack(e.args or {}, 1, e.args and e.args.n or 0))
		end
		steps += 1
		if steps > 5e7 then return "step_limit" end
	end
end

return Sim
