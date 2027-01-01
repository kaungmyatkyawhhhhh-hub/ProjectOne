--!strict
--[[
	Work (server, 1 Jan 2027, owner: "it should be like southwest florida jobs ... EPC, firefighters, janitor and car dealer"):
	the hands-on jobs. This is the clock and the door: five times a second it looks where everybody at work stands and runs his
	task; the player's game asks through WorkCall and hears through WorkPush. What each job is: WorkCafe, WorkEpc, WorkFire,
	WorkJanitor, WorkDealer; numbers and places: shared/WorkData. Ranks, paychecks and the hour's limit: server/Jobs.lua.
	Player attribute WorkJob = the job's id while he has one (Jobs sets it, the client reads it).
	A job = { new(w, e), act(w, e, what, arg), step(w, e): changed?, view(w) }, e = now, dt, pos (on foot), car, low, roll, pay, send.
]]
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Data = require(Shared:WaitForChild("WorkData"))
local Rules = require(Shared:WaitForChild("WorkRules"))
local Showrooms = require(Shared:WaitForChild("Showrooms"))
local Who = require(Shared:WaitForChild("Who"))

local Work = {}

local JOBS: { [string]: any } = {
	cafe = require(script.Parent:WaitForChild("WorkCafe")),
	epc = require(script.Parent:WaitForChild("WorkEpc")),
	fire = require(script.Parent:WaitForChild("WorkFire")),
	janitor = require(script.Parent:WaitForChild("WorkJanitor")),
	dealer = require(script.Parent:WaitForChild("WorkDealer")),
}
local STEP = 0.2

local ctx: any
local pay: (Player, number, string) -> number = function()
	return 0
end
local push: RemoteEvent
local rng = Random.new()
type Session = { id: string, w: any, last: number, touched: number, calls: number, callAt: number, low: boolean, sent: string? }
local live: { [Player]: Session } = {}

-- where a job is done on foot, for who takes it or walked away (nil: wherever the next call is)
local function hallOf(id: string): any
	for _, r in Showrooms.List do
		if r.id == id then
			return r
		end
	end
	return nil
end
function Work.base(id: string): CFrame?
	if id == "cafe" then
		local p = Data.cafe.Work + Vector3.new(0, 3.2, 0)
		return CFrame.lookAt(p, p + Data.cafe.Counter.LookVector)
	elseif id == "janitor" then
		return Data.janitor.Base
	elseif id == "dealer" then
		local r = hallOf(Data.dealer.Room)
		-- (just inside the door, looking in)
		return r.at * CFrame.new(r.door.X, 3.2, -r.size.Y / 2 + 7) * CFrame.Angles(0, math.pi, 0)
	end
	return nil
end
local function atWork(id: string, pos: Vector3): boolean
	if id == "cafe" then
		return Rules.flat(pos, Data.cafe.Work) < 110
	elseif id == "janitor" then
		return Rules.flat(pos, Data.janitor.Base.Position) < 150 and math.abs(pos.Y - Data.janitor.Spots[1].Y) < 9
	elseif id == "dealer" then
		return Showrooms.near(pos, 20) ~= nil
	end
	return true
end

local function stopped(player: Player): boolean
	return ((player:GetAttribute("Wanted") :: number?) or 0) > 0 or player:GetAttribute("Lockup") ~= nil or player:GetAttribute("Loot") ~= nil or player:GetAttribute("Guide") ~= nil
end

local function env(player: Player, s: Session, now: number, dt: number): any
	local foot = Who.walking(player)
	local car = ctx.getCar(player) :: Model?
	local own = if car and car.PrimaryPart and car:GetAttribute("JobCar") == s.id then car.PrimaryPart.Position else nil
	return {
		now = now, dt = dt, pos = if foot then foot.Position else nil, car = own or (if not foot and car and car.PrimaryPart then car.PrimaryPart.Position else nil), low = s.low,
		roll = function(a: number, b: number): number
			return rng:NextInteger(a, b)
		end,
		pay = function(amount: number, name: string)
			s.touched = now
			pay(player, amount, name)
		end,
		send = function(m: any)
			push:FireClient(player, m)
		end,
	}
end

local function show(player: Player, s: Session)
	local v = if s.w.task then JOBS[s.id].view(s.w) else { phase = "go", pos = (Work.base(s.id) :: CFrame).Position }
	push:FireClient(player, { kind = "task", job = s.id, view = v })
end

-- (the job of this player now; a fresh one starts with nothing in his hands)
local function session(player: Player): Session?
	local id = player:GetAttribute("WorkJob")
	local s = live[player]
	if type(id) ~= "string" or not JOBS[id] then
		if s then
			live[player] = nil
			push:FireClient(player, { kind = "task" })
		end
		return nil
	end
	if not s or s.id ~= id then
		local now = workspace:GetServerTimeNow()
		s = { id = id, w = {}, last = now, touched = now, calls = 0, callAt = 0, low = player:GetAttribute("WorkLow") == true }
		live[player] = s
	end
	return s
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
	if stopped(player) or not at or not atWork(s.id, at) or (not e.pos and Work.base(s.id) ~= nil) then
		-- away from it: the work waits (a call to a box or a fire stays where it is)
		if (w.task ~= nil or s.sent ~= "go") and Work.base(s.id) then
			w.task = nil
			s.sent = "go"
			show(player, s)
		end
		return
	end
	local changed = false
	if not w.task or (w.task.phase == "rest" and now >= w.task.untilAt) then
		if s.id == "fire" or s.id == "epc" or e.pos then
			job.new(w, e)
			changed = true
		end
	end
	if w.task and job.step(w, e) then
		changed = true
	end
	if changed then
		s.sent = nil
		show(player, s)
	end
end

-- at work (Jobs: the paycheck): the last thing he did with his hands is not long ago. A drive to a call counts as well
function Work.onDuty(player: Player): boolean
	local s = live[player]
	if not s or not s.w.task or stopped(player) then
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
	if not s.w.task or stopped(player) then
		return { ok = false }
	end
	local e = env(player, s, now, 0)
	local res = JOBS[s.id].act(s.w, e, what, arg)
	if res.ok then
		s.touched = now
	end
	if what ~= "spray" then
		show(player, s)
	end
	return res
end

-- payFn(player, dollars at rank 1, name) = server/Jobs.lua's
function Work.init(c: any, payFn: (Player, number, string) -> number)
	if not Data.On or Config.activeMap() ~= "Yangon" then
		return
	end
	ctx, pay = c, payFn
	push = ctx.remote("RemoteEvent", "WorkPush")
	local ask: RemoteFunction = ctx.remote("RemoteFunction", "WorkCall")
	ask.OnServerInvoke = call
	Players.PlayerRemoving:Connect(function(player)
		live[player] = nil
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
