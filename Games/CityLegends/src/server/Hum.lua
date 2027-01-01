--[[
	Hum (server, 1 Jan 2027): "The hum" in the Gems Museum (rules: shared/HumData; screen: client/HumClient). server/GemShowcase keeps its
	cases, the alarm, the shutter and the limit of the bag; here: who runs, who cuts, how loud the floor sings.
	Counted is only who opened a case himself: a passer-by cannot ring the alarm for him.
	Attribute on workspace: HumLevel = 0..40 (fortieths) while somebody robs it. Remote HumPush { kind = "cut" | "stop" | "open" | "locked" (the dome, left = cases still to open) }.
	Nothing comes from the player but his body's place. Off: Config.Robberies.Hum.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Who = require(Shared:WaitForChild("Who"))
local D = require(Shared:WaitForChild("HumData"))

local Hum = {}

type Man = { pos: Vector3, fast: number, cases: number, lastAt: number, lastPos: Vector3, cut: any? }

local push: RemoteEvent
local men: { [Player]: Man } = {}
local level = 0
local sing: (Player) -> () -- the alarm

local function now(): number
	return workspace:GetServerTimeNow()
end

local function stop(who: Player, m: Man)
	local c = m.cut
	m.cut = nil
	if c then
		push:FireClient(who, { kind = "stop" })
		c.stop()
	end
end

-- at = the case, dome = the big one; done = open, stop = he walked away. false: he can't now
function Hum.cut(who: Player, at: Vector3, dome: boolean, done: () -> (), stopped: () -> ()): boolean
	local root = Who.foot(who)
	if not root or (root.Position - at).Magnitude > D.Stay + 6 then
		return false
	end
	if dome then
		local open = 0
		for _, o in men do
			open += o.cases
		end
		if open < D.DomeAfter then
			push:FireClient(who, { kind = "locked", left = D.DomeAfter - open })
			return false
		end
	end
	local m = men[who]
	if not m then
		m = { pos = root.Position, fast = 0, cases = 0, lastAt = now() - 5, lastPos = root.Position, cut = nil }
		men[who] = m
	elseif m.cut or (root.Position - m.lastPos).Magnitude > 34 * (now() - m.lastAt) + 8 then
		return false -- (one at a time, and nobody jumps from case to case)
	end
	local time = if dome then D.DomeTime else D.CutTime
	m.cut = { at = at, dome = dome, ends = now() + time, done = done, stop = stopped }
	push:FireClient(who, { kind = "cut", dome = dome, at = at, time = time })
	return true
end

function Hum.step(dt: number)
	if not next(men) then
		level = 0
		if workspace:GetAttribute("HumLevel") then
			workspace:SetAttribute("HumLevel", nil)
		end
		return
	end
	local mx, mz = D.machine(now())
	local up, open = 0, 0
	local loudest: Player? = nil
	for who, m in men do
		local root = Who.foot(who)
		local x, z, y = 0, 0, -99
		if root then
			x, z, y = D.own(root.Position)
		end
		if not root or not D.inside(x, z, y) or who:GetAttribute("Officer") or who:GetAttribute("Lockup") then
			men[who] = nil
			stop(who, m)
			continue
		end
		local pos = root.Position
		local d = pos - m.pos
		m.fast += (Vector3.new(d.X, 0, d.Z).Magnitude / dt - m.fast) * 0.5 -- (two looks: one late packet is no run)
		m.pos = pos
		open += m.cases
		local covered = (x - mx) ^ 2 + (z - mz) ^ 2 < D.Cover ^ 2
		local adds = if covered or m.fast <= D.Walk then 0 else D.Run
		local c = m.cut
		if c then
			if (pos - c.at).Magnitude > D.Stay + 4 then
				stop(who, m)
			else
				adds += if covered then 0 elseif c.dome then D.Dome else D.Cut
				if now() >= c.ends then
					m.cut = nil
					m.cases += 1
					m.lastAt, m.lastPos = now(), pos
					level += if covered then D.Open / 2 else D.Open
					push:FireClient(who, { kind = "open", dome = c.dome })
					c.done()
				end
			end
		end
		if adds > 0 then
			loudest = who
		end
		up += adds
	end
	-- it calms down by itself, but every open case keeps it awake; with many open it climbs on its own
	level = math.clamp(level + (if up > 0 then up else 0) * dt - (if up > 0 then 0 else D.Calm) * dt + D.Base * open * dt, 0, 1)
	if level >= 1 then
		local who = loudest or next(men) :: Player
		for player, m in men do
			if m.cut then
				stop(player, m)
			end
		end
		table.clear(men)
		level = 0
		workspace:SetAttribute("HumLevel", nil)
		if who then
			sing(who)
		end
		return
	end
	local shown = math.floor(level * 40)
	if workspace:GetAttribute("HumLevel") ~= shown then
		workspace:SetAttribute("HumLevel", shown)
	end
end

function Hum.init(ctx: any, alarm: (Player) -> ())
	sing = alarm
	push = ctx.remote("RemoteEvent", "HumPush")
	Players.PlayerRemoving:Connect(function(who)
		local m = men[who]
		men[who] = nil
		if m and m.cut then
			m.cut.stop()
		end
	end)
	task.spawn(function()
		local last = now()
		while true do
			task.wait(0.15)
			local dt = math.clamp(now() - last, 0.02, 0.5)
			last = now()
			local ok, err = pcall(Hum.step, dt)
			if not ok then
				warn("[CityLegends] Hum:", err)
				table.clear(men)
				task.wait(1)
			end
		end
	end)
end

return Hum
