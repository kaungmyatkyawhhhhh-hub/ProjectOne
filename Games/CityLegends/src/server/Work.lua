--!strict
--[[
	Work (server, 1 Jan 2027, owner: "it should be like southwest florida jobs ... EPC, firefighters, janitor and car dealer",
	"there could be a job in melia hotel and sedona hotel too"): the hands-on jobs. This is the clock and the door: five times a
	second it looks where everybody at work stands and runs his task; the player's game asks through WorkCall and hears through
	WorkPush. What each job is: WorkCafe, WorkEpc, WorkFire, WorkJanitor, WorkDealer, WorkValet; numbers and places:
	shared/WorkData. Ranks, paychecks and the hour's limit: server/Jobs.lua. Player attribute WorkJob = the job's id (Jobs sets it).
	A shift: START SHIFT (the clothes go on: WorkWear), so many tasks, the pay slip, one more or home.
	A job = { new(w, e), act(w, e, what, arg), step(w, e): changed?, view(w), drives(w)?, left(w, e)? }, e = now, dt, pos (on foot),
	car (place), ride (the job's own car: its model), low, roll, pay, send, spawn, drop, stand. A task ends as { phase = "rest",
	untilAt, lost }. The phases "clock" and "slip" belong to this file.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Data = require(Shared:WaitForChild("WorkData"))
local Rules = require(Shared:WaitForChild("WorkRules"))
local Showrooms = require(Shared:WaitForChild("Showrooms"))
local PoseData = require(Shared:WaitForChild("PoseData")) :: any
local Who = require(Shared:WaitForChild("Who"))
local OnFoot = require(script.Parent:WaitForChild("OnFoot")) :: any
local Wear = require(script.Parent:WaitForChild("WorkWear"))

local Work = {}

local JOBS: { [string]: any } = {
	cafe = require(script.Parent:WaitForChild("WorkCafe")),
	epc = require(script.Parent:WaitForChild("WorkEpc")),
	fire = require(script.Parent:WaitForChild("WorkFire")),
	janitor = require(script.Parent:WaitForChild("WorkJanitor")),
	dealer = require(script.Parent:WaitForChild("WorkDealer")),
	valet = require(script.Parent:WaitForChild("WorkValet")),
}
local STEP = 0.2

local ctx: any
local pay: (Player, number, string) -> number = function()
	return 0
end
local rankOf: (Player) -> any = function()
	return nil
end
local push: RemoteEvent
local rng = Random.new()
type Session = { id: string, w: any, last: number, touched: number, calls: number, callAt: number, low: boolean, sent: string?, shift: any, body: any, spawning: boolean? }
local live: { [Player]: Session } = {}

---------------------------------------------------------------------
-- where a job is done on foot, for who takes it or walked away (nil: wherever the next call is)
---------------------------------------------------------------------
local function hallOf(id: string): any
	for _, r in Showrooms.List do
		if r.id == id then
			return r
		end
	end
	return nil
end
-- from: where he is (the nearer of the two hotels)
function Work.base(id: string, from: Vector3?): CFrame?
	if id == "cafe" then
		local p = Data.cafe.Work + Vector3.new(0, 3.2, 0)
		local to = Data.cafe.Face
		return CFrame.lookAt(p, Vector3.new(to.X, p.Y, to.Z))
	elseif id == "janitor" then
		return Data.janitor.Base
	elseif id == "dealer" then
		local r = hallOf(Data.dealer.Room)
		-- (just inside the door, looking in)
		return r.at * CFrame.new(r.door.X, 3.2, -r.size.Y / 2 + 7) * CFrame.Angles(0, math.pi, 0)
	elseif id == "valet" then
		local h = JOBS.valet.hotel(from)
		local p = h.guest + Vector3.new(0, 3.2, 0)
		return CFrame.lookAt(p, Vector3.new(h.porch.X, p.Y, h.porch.Z))
	end
	return nil
end
local function atWork(s: Session, pos: Vector3): boolean
	local id = s.id
	if id == "cafe" then
		return Rules.flat(pos, Data.cafe.Work) < 110
	elseif id == "janitor" then
		return Rules.flat(pos, Data.janitor.Base.Position) < 150 and math.abs(pos.Y - Data.janitor.Spots[1].Y) < 9
	elseif id == "dealer" then
		if JOBS.dealer.drives(s.w) then
			return Rules.flat(pos, s.w.room.arrive.Position) < Data.dealer.Drive.far
		end
		return Showrooms.near(pos, 20) ~= nil
	elseif id == "valet" then
		return JOBS.valet.near(s.w, pos)
	end
	return true
end

local function stopped(player: Player): boolean
	return ((player:GetAttribute("Wanted") :: number?) or 0) > 0 or player:GetAttribute("Lockup") ~= nil or player:GetAttribute("Loot") ~= nil or player:GetAttribute("Guide") ~= nil
end

-- a car lent for the work (a guest's, a showroom's): never his own, gone when the work with it ends. He sat in it: he stands at `at`
local function drop(player: Player, s: Session, at: CFrame?)
	local id = s.id
	local car = ctx.getCar(player) :: Model?
	if not car or car:GetAttribute("JobCar") ~= id then
		return
	end
	local inside = not player.Character
	ctx.despawn(player)
	if inside then
		OnFoot.standUp(player, at or Work.base(id, if s.w.hotel then s.w.hotel.guest else s.w.near))
	end
end

local function env(player: Player, s: Session, now: number, dt: number): any
	local foot = Who.walking(player)
	local car = ctx.getCar(player) :: Model?
	local ride = if car and car.PrimaryPart and car:GetAttribute("JobCar") == s.id then car else nil
	local own = if ride then (ride.PrimaryPart :: BasePart).Position else nil
	return {
		now = now, dt = dt, pos = if foot then foot.Position else nil, car = own or (if not foot and car and car.PrimaryPart then car.PrimaryPart.Position else nil), low = s.low,
		ride = ride, inside = not player.Character,
		roll = function(a: number, b: number): number
			return rng:NextInteger(a, b)
		end,
		pay = function(amount: number, name: string)
			s.touched = now
			local cash = pay(player, amount, name)
			local h = s.shift
			if h then
				h.cash += cash
				h.sum += amount
			end
		end,
		send = function(m: any)
			push:FireClient(player, m)
		end,
		-- (they take a moment: the ground there reaches him first)
		spawn = function(carId: string, at: CFrame)
			if not s.spawning then
				s.spawning = true
				task.spawn(function()
					local ok, err = pcall(ctx.spawnCar, player, carId, { stolen = true, job = s.id, at = at, wait = true })
					s.spawning = nil
					if not ok then
						warn("[CityLegends] Work car:", err)
					elseif live[player] ~= s then
						drop(player, s, nil) -- (he left the job meanwhile)
					end
				end)
			end
		end,
		spawning = s.spawning,
		drop = function(at: CFrame?)
			task.spawn(drop, player, s, at)
		end,
	}
end

---------------------------------------------------------------------
-- the shift
---------------------------------------------------------------------
local function slipView(player: Player, s: Session, bye: boolean?): any
	local h = s.shift
	return { phase = "slip", n = h.n, lost = h.lost, cash = h.cash, bonus = h.bonus or 0, secs = math.floor(workspace:GetServerTimeNow() - h.t0), rank = rankOf(player), bye = bye }
end
local function begin(player: Player, s: Session, now: number)
	s.shift = { n = 0, lost = 0, cash = 0, sum = 0, t0 = now, size = Data.Shift[s.id] or 4 }
	s.w.task = nil
	s.touched = now
	s.body = player.Character
	Wear.on(player, s.id)
end
local function finish(player: Player, s: Session, now: number)
	local h = s.shift
	local share = if h.lost == 0 then Data.Bonus.clean else Data.Bonus.all
	h.bonus = if h.sum > 0 then pay(player, h.sum * share, "work.slip.bonus") else 0
	h.cash += h.bonus
	s.w.task = { phase = "slip" }
	s.touched = now
end

local function show(player: Player, s: Session)
	local t = s.w.task
	local v
	if not t then
		local base = Work.base(s.id, s.w.near) -- (none: a job that finds its own call, before the first one is there)
		v = { phase = "go", pos = if base then base.Position else nil }
	elseif t.phase == "clock" then
		v = { phase = "clock", n = Data.Shift[s.id], untilAt = t.untilAt }
	elseif t.phase == "slip" then
		v = slipView(player, s)
	else
		v = JOBS[s.id].view(s.w)
		if s.shift then
			v.at_, v.of = s.shift.n + s.shift.lost + 1, s.shift.size
		end
	end
	player:SetAttribute("Holds", PoseData.holds(s.id, v)) -- (client/Poses shows it to the others)
	push:FireClient(player, { kind = "task", job = s.id, view = v })
end

local function over(player: Player, s: Session)
	live[player] = nil
	player:SetAttribute("Holds", nil)
	task.spawn(drop, player, s, nil)
	Wear.off(player)
	local h = s.shift
	local t = s.w.task
	-- (gone home in the middle: the slip for what he did, without the bonus; he has read it already when he goes from the slip)
	push:FireClient(player, { kind = "task", bye = if h and h.n > 0 and not (t and t.phase == "slip") then slipView(player, s, true) else nil, job = nil })
end

-- (the job of this player now; a fresh one starts with nothing in his hands)
local function session(player: Player): Session?
	local id = player:GetAttribute("WorkJob")
	local s = live[player]
	if s and s.id ~= id then
		over(player, s)
		s = nil
	end
	if type(id) ~= "string" or not JOBS[id] then
		return nil
	end
	if not s then
		local now = workspace:GetServerTimeNow()
		s = { id = id, w = {}, last = now, touched = now, calls = 0, callAt = 0, low = player:GetAttribute("WorkLow") == true }
		live[player] = s
	end
	return s
end

-- a task came to its end: it counts once
local function count(s: Session)
	local t, h = s.w.task, s.shift
	if t and h and t.phase == "rest" and not t.counted then
		t.counted = true
		if t.lost then
			h.lost += 1
		else
			h.n += 1
		end
	end
end

local function step(player: Player, now: number)
	local s = session(player)
	if not s then
		return
	end
	local dt = math.clamp(now - s.last, 0, 0.5)
	s.last = now
	local job = JOBS[s.id]
	local e = env(player, s, now, dt)
	local at = e.pos or e.car
	local w = s.w
	w.near = at or w.near
	local base = Work.base(s.id, at) ~= nil
	local drives = job.drives ~= nil and job.drives(w)
	if stopped(player) or not at or not atWork(s, at) or (not e.pos and base and not drives) then
		-- (between the car and his feet there is a moment without a body)
		if drives and not at and now - (w.lostAt or now) < 4 then
			w.lostAt = w.lostAt or now
			return
		end
		w.lostAt = nil
		if base and e.ride then -- (a lent car never goes for a drive)
			e.drop(nil)
		end
		-- away from it: the work waits (a call to a box or a fire stays where it is)
		if (w.task ~= nil or s.sent ~= "go") and base then
			if drives then
				if s.shift then -- (that was it for this shift: the slip)
					s.shift.lost += 1
					s.shift.size = 0
				end
				e.send({ kind = "away" })
			end
			w.task = nil
			s.sent = "go"
			show(player, s)
		end
		return
	end
	w.lostAt = nil
	-- (a new body, out of a car: the clothes again)
	if s.shift and player.Character and s.body ~= player.Character then
		s.body = player.Character
		Wear.on(player, s.id)
	end
	local changed = false
	local t = w.task
	if not s.shift then
		if not t then
			w.task = { phase = "clock", untilAt = now + Data.ClockWait }
			changed = true
		elseif t.phase == "clock" and now >= t.untilAt then
			begin(player, s, now)
			changed = true
		end
		t = w.task
	end
	if s.shift and (not t or (t.phase == "rest" and now >= t.untilAt)) then
		if s.shift.n + s.shift.lost >= s.shift.size then
			finish(player, s, now)
			changed = true
		elseif not base or e.pos then
			job.new(w, e)
			changed = true
		end
	end
	t = w.task
	if t and t.phase ~= "clock" and t.phase ~= "slip" and job.step(w, e) then
		changed = true
	end
	count(s)
	if changed then
		s.sent = nil
		show(player, s)
	end
end

-- at work (Jobs: the paycheck): the last thing he did with his hands is not long ago. A drive to a call counts as well
function Work.onDuty(player: Player): boolean
	local s = live[player]
	local t = s and s.w.task
	if not s or not t or t.phase == "clock" or t.phase == "slip" or stopped(player) then
		return false
	end
	return workspace:GetServerTimeNow() - s.touched < 100
end

local function call(player: Player, what: any, arg: any): any
	local s = live[player]
	local now = workspace:GetServerTimeNow()
	if not s or type(what) ~= "string" then
		return { ok = false }
	end
	-- (twelve a second at most: the hose asks five times)
	if now - s.callAt > 1 then
		s.callAt, s.calls = now, 0
	end
	s.calls += 1
	if s.calls > 12 then
		return { ok = false, busy = true }
	end
	if what == "low" then -- (a weak phone shows three cars in a showroom)
		s.low = arg == true
		return { ok = true }
	elseif what == "again" then -- (his game has lost the thread: the whole state once more)
		show(player, s)
		return { ok = true }
	end
	local t = s.w.task
	if not t or stopped(player) then
		return { ok = false }
	end
	if what == "shift" then -- the clock at the start, or one more after the slip
		if t.phase ~= "clock" and t.phase ~= "slip" then
			return { ok = false }
		end
		begin(player, s, now)
		return { ok = true } -- (the first task comes with the next step)
	elseif t.phase == "clock" or t.phase == "slip" then
		return { ok = false }
	end
	local e = env(player, s, now, 0)
	local res = JOBS[s.id].act(s.w, e, what, arg)
	count(s)
	if res.ok then
		s.touched = now
	end
	if what ~= "spray" then
		show(player, s)
	end
	return res
end

-- payFn(player, dollars at rank 1, name) and rankFn(player) = server/Jobs.lua's
function Work.init(c: any, payFn: (Player, number, string) -> number, rankFn: ((Player) -> any)?)
	if not Data.On or Config.activeMap() ~= "Yangon" then
		return
	end
	ctx, pay = c, payFn
	rankOf = rankFn or rankOf
	push = ctx.remote("RemoteEvent", "WorkPush")
	local ask: RemoteFunction = ctx.remote("RemoteFunction", "WorkCall")
	ask.OnServerInvoke = call
	Players.PlayerRemoving:Connect(function(player)
		live[player] = nil
		Wear.forget(player)
	end)
	task.spawn(function()
		while true do
			task.wait(STEP)
			local now = workspace:GetServerTimeNow()
			for _, player in Players:GetPlayers() do
				local ok, err = pcall(step, player, now)
				if not ok then
					warn("[CityLegends] Work step:", err)
				end
			end
		end
	end)
end

return Work
