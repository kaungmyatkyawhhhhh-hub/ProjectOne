--[[
	RedPack (server, 1 Jan 2027): "The red pack", what comes out of a street ATM (rules: shared/RedPackData; screen: client/RedPackClient).
	server/Crime opens the ATM and keeps its own rules (stars, closed time, the pay: straight into his cash); here: who stands where when a note
	lies there, and the red packs. Nothing comes from the player but his body's place.
	Remote RedPackPush: { kind = "start" | "took" | "tick" | "kick" | "burst" | "painted" | "end", id = the ATM } to everybody: the street
	sees the notes fly. Off: Config.Robberies.RedPack.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Who = require(Shared:WaitForChild("Who"))
local D = require(Shared:WaitForChild("RedPackData"))

local RedPack = {}

-- o: id, at = the ATM's foot, face, loud, pay(share) -> false when no more, and what he has taken so far; painted(); done(n)
export type Open = { id: string, at: Vector3, face: Vector3, loud: boolean, pay: (number) -> (boolean, number?), painted: (() -> ())?, done: (number) -> () }
type Run = { who: Player, o: Open, plan: any, t0: number, got: { [number]: boolean }, n: number, lastAt: number, lastPos: Vector3, reds: { [number]: { at: number, x: number, z: number, kicked: boolean } } }

local push: RemoteEvent
local runs: { [Player]: Run } = {}
local rng = Random.new()

local function now(): number
	return workspace:GetServerTimeNow()
end

local function finish(r: Run)
	if runs[r.who] == r then
		runs[r.who] = nil
		push:FireAllClients({ kind = "end", id = r.o.id })
		r.o.done(r.n)
	end
end

function RedPack.busy(who: Player): boolean
	return runs[who] ~= nil
end

function RedPack.open(who: Player, o: Open): boolean
	local root = Who.foot(who)
	if runs[who] or not root then
		return false
	end
	local seed = rng:NextInteger(1, 2 ^ 30)
	runs[who] = { who = who, o = o, plan = D.plan(seed, o.loud), t0 = now(), got = {}, n = 0, lastAt = now(), lastPos = root.Position, reds = {} }
	push:FireAllClients({ kind = "start", id = o.id, by = who.UserId, seed = seed, loud = o.loud, t0 = now(), at = o.at, face = o.face })
	return true
end

-- a pack ticks when somebody is near, then it bursts; who runs right at it kicks it away from himself
local function red(r: Run, i: number, n: any, t: number, x: number, z: number)
	local p = r.reds[i]
	if not p then
		local nx, nz = D.at(r.plan, n, t)
		if nx and nz and t > n.t + D.Air and (nx - x) ^ 2 + (nz - z) ^ 2 < D.Arm ^ 2 then
			r.reds[i] = { at = t, x = nx, z = nz, kicked = false }
			push:FireAllClients({ kind = "tick", id = r.o.id, i = i, t0 = now() })
		end
		return
	end
	local dx, dz = p.x - x, p.z - z
	local far = math.sqrt(dx * dx + dz * dz)
	if t - p.at > D.Fuse then
		r.got[i] = true
		push:FireAllClients({ kind = "burst", id = r.o.id, i = i })
		if far < D.Burst then
			if r.o.painted then
				r.o.painted()
			end
			push:FireClient(r.who, { kind = "painted", id = r.o.id })
		end
	elseif not p.kicked and far < D.Kick then
		p.kicked = true
		local k = D.KickFar / math.max(far, 0.5)
		p.x += if far < 0.5 then D.KickFar else dx * k
		p.z = math.max(2, p.z + (if far < 0.5 then 0 else dz * k))
		push:FireAllClients({ kind = "kick", id = r.o.id, i = i, x = p.x, z = p.z })
	end
end

local function step(r: Run)
	local t = now() - r.t0
	local root = Who.foot(r.who)
	if not r.who.Parent or not root or r.who:GetAttribute("Officer") or r.who:GetAttribute("Lockup") or t > r.plan.ends then
		finish(r)
		return
	end
	local pos = root.Position
	local x, z = D.own(r.o.at, r.o.face, pos)
	if x * x + z * z > D.Leash ^ 2 or math.abs(pos.Y - r.o.at.Y) > 14 then
		finish(r)
		return
	end
	local left = 0
	for i, n in r.plan.notes do
		if r.got[i] then
			continue
		elseif n.red then
			red(r, i, n, t, x, z)
			continue
		end
		left += 1
		local nx, nz, high = D.at(r.plan, n, t)
		if nx and nz and high and high < 4.5 and t > n.t + 0.5 and (nx - x) ^ 2 + (nz - z) ^ 2 < D.Reach ^ 2 then
			local fair = (pos - r.lastPos).Magnitude <= D.Fastest * (now() - r.lastAt) + 5
			r.lastAt, r.lastPos = now(), pos
			if fair then
				r.got[i] = true
				r.n += 1
				local more, sum = r.o.pay(n.pay)
				push:FireAllClients({ kind = "took", id = r.o.id, i = i, n = r.n, sum = sum })
				if not more then
					finish(r)
					return
				end
				left -= 1
			end
		end
	end
	if left == 0 then
		finish(r)
	end
end

function RedPack.init(ctx: any)
	push = ctx.remote("RemoteEvent", "RedPackPush")
	RunService.Heartbeat:Connect(function()
		for _, r in runs do
			local ok, err = pcall(step, r)
			if not ok then
				warn("[CityLegends] RedPack:", err)
				finish(r)
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		local r = runs[player]
		if r then
			finish(r)
		end
	end)
end

return RedPack
