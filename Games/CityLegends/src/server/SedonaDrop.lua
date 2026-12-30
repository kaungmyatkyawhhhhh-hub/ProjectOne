--[[
	SedonaDrop (server, 30 Dec 2026): the robbery on the front of the Sedona hotel (rules and numbers: shared/SedonaData.lua,
	screen: client/SedonaClient.lua). The player's own game moves the body on the rope; everything that is worth money is
	decided here, from where the body really is: what is taken, who is seen, what the light costs, when it is over.
	Attributes: player Rope = true while on it; workspace Rob_sedona = the server time it can be robbed again (map, goals).
	Remote: SedonaPush { kind = "start" | "took" | "alarm" | "over" }. No remote from the player: nothing to fake.
	Off switch: Config.Robberies.Sedona.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local D = require(Shared:WaitForChild("SedonaData"))
local Luxe = require(script.Parent:WaitForChild("Luxe"))
local Rob = require(script.Parent:WaitForChild("Rob"))

local Sedona = {}

local ctx: any
local Police: any
local push: RemoteEvent
local prompt: ProximityPrompt

type Run = {
	plan: any,
	t0: number, -- server time the winch is up: the rooms' clock
	alarm: number?,
	taken: { [number]: boolean },
	worth: number, -- of one small thing
	got: number,
	hold: number, -- s in front of the star
	light: number, -- s in the light, in a row
	cost: number, -- the next time the light costs something
	lastAt: number, -- the last thing: when and where
	lastPos: Vector3,
	character: Model,
	rope: { Instance },
	top: BasePart,
}
local runs: { [Player]: Run } = {}
local again: { [number]: number } = {}
local rng = Random.new()

local function now(): number
	return workspace:GetServerTimeNow()
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local hum = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not hum or hum.Health <= 0 then
		return nil
	end
	return character:FindFirstChild("HumanoidRootPart") :: BasePart?
end

local function plain(name: string, at: Vector3): BasePart
	local p = Instance.new("Part")
	p.Name = name
	p.Size = Vector3.one * 0.2
	p.Position = at
	p.Transparency = 1
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	return p
end

local function line(a: Attachment, b: Attachment, parent: Instance): Beam
	local beam = Instance.new("Beam")
	beam.Name = "Rope"
	beam.Attachment0, beam.Attachment1 = a, b
	beam.Width0, beam.Width1 = 0.22, 0.22
	beam.FaceCamera = true
	beam.Segments = 1
	beam.LightInfluence = 1
	beam.Color = ColorSequence.new(Color3.fromRGB(196, 92, 40))
	beam.Transparency = NumberSequence.new(0)
	beam.Parent = parent
	return beam
end

local function over(player: Player, why: string)
	local r = runs[player]
	if not r then
		return
	end
	runs[player] = nil
	for _, o in r.rope do
		o:Destroy()
	end
	if player.Parent then
		player:SetAttribute("Rope", nil)
		push:FireClient(player, { kind = "over", why = why, got = r.got })
	end
	if r.got == 0 and not r.alarm then
		again[player.UserId] = os.clock() + D.Again
	end
end

-- the place is closed for everybody from the first alarm or the first bag; who is on a rope goes on
local function close()
	if workspace:GetAttribute("Rob_sedona") then
		return
	end
	workspace:SetAttribute("Rob_sedona", now() + D.Closed)
	prompt.Enabled = false
	task.delay(D.Closed, function()
		workspace:SetAttribute("Rob_sedona", nil)
		prompt.Enabled = true
	end)
end

local function alarm(player: Player, r: Run, why: string)
	if r.alarm then
		return
	end
	r.alarm = now()
	r.cost = now() + D.ChaseWait
	close()
	Police.setWanted(player, math.max(Police.getWanted(player), D.Stars), "sedona")
	Police.robbed("sedona", player)
	push:FireClient(player, { kind = "alarm", at = r.alarm, why = why })
end

local function take(player: Player, r: Run, i: number, pos: Vector3)
	local thing = r.plan.things[i]
	-- (somebody whose body jumps from one to the next gets nothing for it)
	if (pos - r.lastPos).Magnitude > D.Fastest * (now() - r.lastAt) + 12 then
		return
	end
	r.taken[i] = true
	r.lastAt, r.lastPos = now(), pos
	local total, added = Rob.addLoot(player, if thing.star then Luxe.levelBoost(player, D.StarPay) else r.worth, Config.Bank.MaxLoot, r.alarm ~= nil)
	r.got += added
	push:FireClient(player, { kind = "took", i = i, amount = added, total = total, full = total >= Config.Bank.MaxLoot })
	if thing.star then
		alarm(player, r, "star")
	end
end

local function step(player: Player, r: Run, dt: number)
	local root = rootOf(player)
	if not root or player.Character ~= r.character or player:GetAttribute("Lockup") or player:GetAttribute("Officer") then
		over(player, "lost")
		return
	end
	local t = now() - r.t0
	local u, y, d = D.wall(root.Position)
	-- (off the rope: fast travel, a fall through the world, a cheat)
	if u < -25 or u > D.Length + 25 or d < -8 or d > 45 then
		over(player, "lost")
		return
	end
	r.top.Position = D.at(math.clamp(u, 2, D.Length - 2), D.Eaves, 2.6)
	if t < 0 then
		return -- (still on the winch)
	end
	if y < D.Ground + D.Stand + 1.6 and t > 1 then
		if r.got > 0 then
			close()
			if r.alarm then
				Rob.loud(player)
			end
		end
		over(player, "down")
		return
	end
	if d < D.See + 1.5 then
		for i, thing in r.plan.things do
			if not r.taken[i] and math.abs(thing.u - u) < D.Reach + 1 and math.abs(thing.y - y) < D.Reach + 1 then
				if thing.star then
					r.hold += dt
				end
				if not thing.star or r.hold >= D.StarHold then
					take(player, r, i, root.Position)
				end
				break
			elseif thing.star then
				r.hold = 0
			end
		end
	end
	if not r.alarm then
		local i = if d < D.See then D.before(u, y) else nil
		if i and D.room(r.plan, i, t - D.Lag) == "lit" then
			r.light += dt
			if r.light >= D.SeeTime then
				alarm(player, r, "seen")
			end
		else
			r.light = 0
		end
		if t > D.Quiet then
			alarm(player, r, "time")
		end
	else
		local s = now() - r.alarm :: number
		if y > D.awake(s - D.Lag) and now() >= r.cost then
			r.cost = now() + D.ChaseEvery
			Rob.shake(player, D.ChaseShare, "late")
		end
		if s > D.Most + 25 then
			over(player, "lost") -- (his own game lets him down after Most)
		end
	end
end

local function start(player: Player)
	local root = rootOf(player)
	if runs[player] or not root or workspace:GetAttribute("Rob_sedona") or os.clock() < (again[player.UserId] or 0) then
		return
	end
	if player:GetAttribute("Guide") or not Police.mayRob(player) then
		return
	end
	if ((player:GetAttribute("Loot") :: number?) or 0) >= Config.Bank.MaxLoot then
		Luxe.fire(player, { kind = "full" })
		return
	end
	local seed = rng:NextInteger(1, 2 ^ 30)
	local top = plain("SedonaTop", D.at(D.Foot, D.Eaves, 2.6))
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent = top
	b.Name = "RopeHand"
	b.Position = Vector3.new(0, 1.2, -0.7)
	b.Parent = root
	line(a, b, top)
	top.Parent = workspace
	runs[player] = {
		plan = D.plan(seed), t0 = now() + D.Winch, taken = {}, got = 0, hold = 0, light = 0, cost = 0,
		worth = Luxe.levelBoost(player, rng:NextInteger(D.SmallPay[1], D.SmallPay[2])),
		lastAt = now() + D.Winch, lastPos = D.at(D.Foot, D.Top, D.Near),
		character = player.Character :: Model, rope = { top, b }, top = top,
	}
	player:SetAttribute("Rope", true)
	push:FireClient(player, { kind = "start", seed = seed, t0 = runs[player].t0 })
end

function Sedona.on(player: Player): boolean
	return runs[player] ~= nil
end

function Sedona.init(c: any, police: any)
	if Config.activeMap() ~= "Yangon" or not Rob.on("Sedona") then
		return
	end
	ctx, Police = c, police
	push = ctx.remote("RemoteEvent", "SedonaPush")
	-- the rope that hangs there for everybody to see, and the prompt at its end
	local foot = plain("SedonaRope", D.at(D.Foot, D.Ground + 3.4, D.Near))
	local high = plain("SedonaRopeTop", D.at(D.Foot, D.Eaves, 2.6))
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Parent, b.Parent = high, foot
	b.Position = Vector3.new(0, -2.9, 0)
	local hang = line(a, b, foot)
	prompt = Instance.new("ProximityPrompt")
	prompt.Name = "RobSedona"
	prompt.ActionText = "Clip on the rope"
	prompt.ObjectText = "Sedona Hotel"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = foot
	high.Parent = workspace
	foot.Parent = workspace
	prompt.Triggered:Connect(start)
	prompt:GetPropertyChangedSignal("Enabled"):Connect(function()
		hang.Enabled = prompt.Enabled
	end)
	table.insert(Police.onBusted, function(player: Player)
		over(player, "lost")
	end)
	Players.PlayerRemoving:Connect(function(player)
		over(player, "lost")
	end)
	RunService.Heartbeat:Connect(function(dt: number)
		for player, r in runs do
			local ok, err = pcall(step, player, r, dt)
			if not ok then
				warn("[CityLegends] SedonaDrop:", err)
				over(player, "lost")
			end
		end
	end)
end

return Sedona
