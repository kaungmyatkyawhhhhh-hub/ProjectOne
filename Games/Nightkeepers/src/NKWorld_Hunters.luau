-- NKWorld.Hunters: draws the Hunters of State.Hunters (named by id, standing at Pos), their shots, the ghost of one not placed yet, and the range ring.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local NK = game:GetService("ReplicatedStorage"):WaitForChild("NK")
local Config = require(NK:WaitForChild("Config"))
local Models = require(script.Parent.Models)
local Effects = require(script.Parent.Effects)
local Enemies = require(script.Parent.Enemies)
local Sounds = require(script.Parent.Sounds)

local Hunters = {}
local ctx: any
local list: { [number]: any } = {}
local lastPos: { [number]: Vector3 } = {} -- a sold Hunter is gone before its event arrives
local pools: { [string]: { any } } = {}
local ghosts: { [string]: any } = {}
local ring: { BasePart } = {}
local disc: BasePart
local selected: number? = nil
local ghost: any = nil -- { kind, rig, want, spot, at, ok }
local ringShown = ""
local V3, ANG, rad = Vector3.new, CFrame.Angles, math.rad
local WHITE, GOLD, SMOKE = Color3.new(1, 1, 1), Color3.fromRGB(255, 214, 70), Color3.fromRGB(230, 220, 240)
local GOOD, BAD = Color3.fromRGB(110, 255, 130), Color3.fromRGB(255, 70, 70)
local SHOT = { Scout = 0.09, Lantern = 0.22, Boomer = 0.42, Archer = 0.16 }
local DASHES = 40
local FLAT = V3(1, 0, 1)

local function stat(cfg: any, name: string, level: number): number
	local v = cfg[name]
	return if type(v) == "table" then v[level] or v[#v] else v or 0
end

local function drop(id: number)
	local h = list[id]
	if h then
		list[id] = nil
		Models.reset(h.rig)
		local key = h.kind .. h.level
		pools[key] = pools[key] or {}
		table.insert(pools[key], h.rig)
	end
end

local function sync(conf: Instance)
	local id = tonumber(conf.Name)
	local kind, pos = conf:GetAttribute("Kind") :: string?, conf:GetAttribute("Pos") :: Vector3?
	if not id or not kind or typeof(pos) ~= "Vector3" or not Config.Hunters[kind] or conf.Parent ~= ctx.HunterFolder then
		return
	end
	local level = math.clamp(tonumber(conf:GetAttribute("Level")) or 1, 1, 3)
	local old = list[id]
	if old and old.kind == kind and old.level == level and old.pos == pos then
		return
	end
	drop(id)
	local pool = pools[kind .. level]
	local rig = (pool and table.remove(pool)) or Models.new(kind, level, ctx.folder)
	local road = Vector3.new(pos.X, 0, pos.Z) - Enemies.road(0, 0) -- a new one looks towards the gate
	list[id] = {
		id = id, kind = kind, level = level, rig = rig, pos = pos, recoil = 0, target = nil, aimUntil = 0, due = 0, shown = false,
		face = if old then old.face elseif road.Magnitude > 1 then -(road * FLAT).Unit else V3(-1, 0, 0),
		born = if old then -10 else ctx.t, up = if old then ctx.t else -10,
	}
	lastPos[id] = pos
	ringShown = ""
	if ghost then
		ghost.want = nil -- the free places have changed
	end
end

function Hunters.start(c: any)
	ctx = c
	local function part(shape: Enum.PartType, t: number): BasePart
		local p = Instance.new("Part")
		p.Name, p.Shape = "RangeRing", shape
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow = true, false, false, false, false
		p.Material, p.Transparency, p.CFrame = Enum.Material.Neon, t, Models.HIDE
		p.Parent = ctx.folder
		return p
	end
	disc = part(Enum.PartType.Cylinder, 0.93)
	for i = 1, DASHES do
		ring[i] = part(Enum.PartType.Block, 0.1)
	end
	local folder = ctx.HunterFolder
	local function add(conf: Instance)
		conf.AttributeChanged:Connect(function()
			sync(conf)
		end)
		sync(conf)
	end
	folder.ChildAdded:Connect(add)
	folder.ChildRemoved:Connect(function(conf)
		local id = tonumber(conf.Name)
		if id and not folder:FindFirstChild(conf.Name) then
			drop(id)
			ringShown = ""
			if ghost then
				ghost.want = nil
			end
		end
	end)
	for _, conf in folder:GetChildren() do
		add(conf)
	end
end

------------------------------------------------------------------ choosing a place
local function hideGhost()
	if ghost then
		Models.hide(ghost.rig)
		ghost.rig.line.Enabled = false
		ghost = nil
		ctx.tell("Spot", nil, false)
	end
end

-- forget aim, selection and ghost; Hunters themselves follow State.Hunters
function Hunters.clear()
	selected = nil
	hideGhost()
	for id, h in list do
		h.target, h.recoil = nil, 0
		if not ctx.HunterFolder:FindFirstChild(tostring(id)) then
			drop(id)
		end
	end
	table.clear(lastPos)
	for id, h in list do
		lastPos[id] = h.pos
	end
end

function Hunters.select(id: any)
	selected = if type(id) == "number" then id else nil
end

-- the ghost of a Hunter; pos = where the finger or mouse points, nil = we choose
function Hunters.preview(kind: any, pos: any)
	if type(kind) ~= "string" or not Config.Hunters[kind] then
		hideGhost()
		return
	end
	if not ghost or ghost.kind ~= kind then
		hideGhost()
		local rig = ghosts[kind]
		if not rig then
			rig = Models.new(kind, 1, ctx.folder)
			for _, p in rig.parts do
				p.Transparency = 0.2
			end
			local line = Instance.new("Highlight") -- one at a time is on: the ghost must be seen in front of anything
			line.FillTransparency, line.Adornee, line.Enabled, line.Parent = 1, rig.model, false, rig.model
			rig.line = line
			ghosts[kind] = rig
		end
		rig.line.Enabled = true
		ghost = { kind = kind, rig = rig }
	end
	ghost.given = if typeof(pos) == "Vector3" then pos else nil
end

local function pointed(): Vector3
	if ghost.given then
		return ghost.given
	elseif next(list) == nil and (ctx.State:GetAttribute("Wave") or 0) == 0 then
		return Config.FirstSpot
	end
	local cam = workspace.CurrentCamera
	if cam and UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
		local at = UserInputService:GetMouseLocation()
		local ray = cam:ViewportPointToRay(at.X, at.Y)
		local far = -ray.Origin.Y / math.min(ray.Direction.Y, -0.02)
		return ray.Origin + ray.Direction * math.clamp(far, 0, 260)
	end
	local ahead = ctx.cam.LookVector * FLAT
	return ctx.focus + (if ahead.Magnitude > 0.05 then ahead.Unit else V3(-1, 0, 0)) * 11
end

local function mayBuy(kind: string): boolean
	local me = Players.LocalPlayer
	if not me then
		return true
	end
	local all, mine = 0, 0
	for _, conf in ctx.HunterFolder:GetChildren() do
		all += 1
		mine += if conf:GetAttribute("OwnerId") == me.UserId then 1 else 0
	end
	if all >= Config.HunterCap or mine >= math.ceil(Config.HunterCap / math.max(1, #Players:GetPlayers())) then
		return false
	end
	return (kind == "Scout" and me:GetAttribute("FreeScout") == true) or (me:GetAttribute("Coins") or 0) >= Config.Hunters[kind].Cost
end

local groups: { [string]: CFrame } = {}
local function stepGhost(dt: number)
	local g = ghost
	if not g then
		return
	end
	local want = pointed()
	if not g.want or ((want - g.want) * FLAT).Magnitude > 0.4 then
		g.want = want
		local others = {}
		for _, h in list do
			table.insert(others, h.pos)
		end
		g.spot = Config.nearestSpot(want, others)
	end
	local ok = g.spot ~= nil and mayBuy(g.kind)
	local spot = g.spot or V3(want.X, 0, want.Z)
	if g.told ~= g.spot or g.ok ~= ok then
		if g.ok ~= ok then
			g.rig.line.OutlineColor = if ok then Color3.new(1, 1, 1) else BAD
			for i, p in g.rig.parts do
				p.Color = g.rig.colors[i]:Lerp(if ok then GOOD else BAD, if ok then 0.3 else 0.65)
			end
		end
		g.told, g.ok = g.spot, ok
		ctx.tell("Spot", g.spot, ok)
	end
	g.at = if g.at then g.at:Lerp(spot, math.min(1, dt * 22)) else spot
	table.clear(groups)
	Models.idle(g.rig, ctx.t, groups, 0)
	local gate = (Enemies.road(0, 0) - g.at) * FLAT
	local face = if gate.Magnitude > 1 then gate.Unit else V3(-1, 0, 0)
	Models.pose(g.rig, CFrame.lookAlong(g.at + V3(0, 0.3 + math.sin(ctx.t * 4) * 0.2, 0), face), groups, ctx.P, ctx.C)
end

local function drawRing()
	local at, r, color
	local h = selected and list[selected]
	if ghost and ghost.at then
		at, r, color = ghost.at, stat(Config.Hunters[ghost.kind], "Range", 1), if ghost.ok then GOOD else BAD
	elseif h then
		at, r, color = h.pos, stat(Config.Hunters[h.kind], "Range", h.level), Config.Hunters[h.kind].Color
	end
	local key = if at then `{math.round(at.X * 10)}/{math.round(at.Z * 10)}/{r}/{color}` else "off"
	if key == ringShown then
		return
	end
	ringShown = key
	if not at then
		disc.CFrame = Models.HIDE
		for _, p in ring do
			p.CFrame = Models.HIDE
		end
		return
	end
	if disc.Size.Y ~= r * 2 or disc.Color ~= color then
		disc.Size, disc.Color = V3(0.1, r * 2, r * 2), color
		local size = V3(0.5, 0.3, math.pi * 2 * r / DASHES * 0.62)
		for _, p in ring do
			p.Size, p.Color = size, color:Lerp(WHITE, 0.4)
		end
	end
	table.insert(ctx.P, disc)
	table.insert(ctx.C, CFrame.new(at.X, 0.3, at.Z) * ANG(0, 0, rad(90)))
	for i, p in ring do
		table.insert(ctx.P, p)
		table.insert(ctx.C, CFrame.new(at.X, 0.4, at.Z) * ANG(0, i / DASHES * math.pi * 2, 0) * CFrame.new(r, 0, 0))
	end
end

------------------------------------------------------------------ shots
-- all shot events of one batch; hits from one Hunter share one projectile
function Hunters.shots(events: { any })
	local by: { [number]: any } = {}
	for _, e in events do
		if type(e.hunter) == "number" and type(e.id) == "number" then
			by[e.hunter] = by[e.hunter] or {}
			table.insert(by[e.hunter], e)
		end
	end
	for id, hits in by do
		local h = list[id]
		local target
		for _, e in hits do
			target = target or Enemies.get(e.id)
		end
		local function land()
			for _, e in hits do
				Enemies.hit(e.id, tonumber(e.dmg) or 0, e.big == true)
			end
		end
		Sounds.fired(id)
		if not h or not target then
			land()
			continue
		end
		local cfg = Config.Hunters[h.kind]
		local len = SHOT[h.kind]
		h.target, h.aimUntil, h.recoil = target, ctx.t + 1, 1
		local flat = (target.pos - h.pos) * FLAT
		if flat.Magnitude > 0.5 then
			h.face = flat.Unit -- snap so the shot leaves the barrel in the right direction
		end
		for _, e in hits do
			local ent = Enemies.get(e.id)
			if ent then
				ent.impactAt = ctx.t + len
			end
		end
		local from = (CFrame.lookAlong(h.pos, h.face) * CFrame.new(h.rig.muzzle * h.rig.base)).Position
		local last = Enemies.aim(target)
		local function goal(): Vector3
			if Enemies.get(target.id) == target then
				last = Enemies.aim(target)
			end
			return last
		end
		-- everybody inside the splash waits for the blast, so a group goes up together
		if h.kind == "Boomer" or h.kind == "Lantern" then
			for _, ent in Enemies.near(target.pos, stat(cfg, "Splash", h.level) + 1.5) do
				ent.impactAt = ctx.t + len + (if h.kind == "Boomer" then 0.14 else 0)
			end
		end
		if h.kind == "Scout" then
			ctx.sound("scout", h.pos, 90)
			Effects.bolt(from, goal, Color3.fromRGB(210, 255, 120), 0.5 + h.level * 0.16, len, function()
				land()
				Effects.poof(last, Color3.fromRGB(235, 255, 170), 0.8 + h.level * 0.2, 3)
			end, 6)
		elseif h.kind == "Lantern" then
			ctx.sound("lantern", h.pos, 90)
			Effects.lob(from, goal, Color3.fromRGB(150, 236, 255), 1.5 + h.level * 0.35, 0, len, function()
				land()
				Effects.pulse(last, cfg.Color, stat(cfg, "Splash", h.level), 0.35)
			end)
		elseif h.kind == "Archer" then
			-- a cream shaft with a long glowing red trail, and a hard hit at the end
			ctx.sound("arrow", h.pos, 100)
			Effects.bolt(from, goal, cfg.Color, 0.45 + h.level * 0.18, len, nil, 10 + h.level * 2, 0.45)
			Effects.bolt(from, goal, Color3.fromRGB(255, 244, 210), 0.22 + h.level * 0.08, len, function()
				land()
				Effects.pulse(last, cfg.Color, 2 + h.level, 0.25)
				Effects.poof(last, Color3.fromRGB(255, 226, 150), 1 + h.level * 0.25, 5)
			end, 4)
		else
			ctx.sound("boomer", h.pos, 100)
			Effects.poof(from, Color3.fromRGB(220, 220, 230), 1.1, 3)
			Effects.lob(from, goal, Color3.fromRGB(255, 170, 90), 1.2 + h.level * 0.3, 7, len, function()
				land()
				Enemies.knock(last, stat(cfg, "Splash", h.level) + 1.5)
				ctx.sound("boom", last, 120)
				Effects.pulse(last, cfg.Color, stat(cfg, "Splash", h.level), 0.3)
				Effects.poof(last, Color3.fromRGB(255, 170, 80), 2.2 + h.level * 0.4, 7)
			end)
		end
	end
end

function Hunters.event(kind: string, id: any, by: any)
	local pos = type(id) == "number" and lastPos[id]
	if not pos then
		return
	end
	local h = list[id]
	local mine = Players.LocalPlayer ~= nil and by == Players.LocalPlayer.UserId
	local pitch = if kind == "upgrade" and h and h.level > 2 then 1.12 else 1 -- level 3 sounds higher than level 2
	if mine then
		Sounds.play(kind, pitch)
	else
		ctx.sound(kind, pos, 90, pitch)
	end
	if kind == "place" then
		Effects.poof(pos + V3(0, 1, 0), SMOKE, 2.4, 8)
		Effects.pulse(pos, WHITE, 5, 0.35)
	elseif kind == "upgrade" then
		Effects.pulse(pos, GOLD, 7, 0.5)
		Effects.sparks(pos + V3(0, 4, 0), 10, 5)
		Effects.number(pos + V3(0, 9.5, 0), "LEVEL UP!", GOLD, true)
	else
		Effects.poof(pos + V3(0, 3, 0), SMOKE, 2.8, 8)
		Effects.coins(pos + V3(0, 2, 0), 5, 5)
		lastPos[id] = nil
	end
end

------------------------------------------------------------------ every frame
local function draw(h: any, dt: number, near: number)
	local t = ctx.t
	local want = h.face -- idle: keep looking where the last one was
	local ent = h.target
	if ent and t < h.aimUntil and Enemies.get(ent.id) == ent and not ent.hidden then
		local flat = (ent.pos - h.pos) * FLAT
		if flat.Magnitude > 0.5 then
			want = flat.Unit
		end
	elseif t >= h.aimUntil + 0.6 then
		h.target = nil
	end
	local f = h.face:Lerp(want, math.min(1, dt * 7))
	h.face = if f.Magnitude > 0.05 then f.Unit else V3(1, 0, 0)
	h.recoil = math.max(0, h.recoil - dt * 5)
	local kick = h.recoil * h.recoil
	table.clear(groups)
	if h.kind == "Lantern" then
		groups.gun = Models.pivot(V3(0, 3.5, 0), ANG(-0.45 * kick, 0, 0))
	else
		groups.gun = CFrame.new(0, 0, kick * (if h.kind == "Boomer" then 1 else 0.6))
	end
	groups.halo = ANG(0, t * 1.6, 0)
	if near < 60 then
		Models.idle(h.rig, t, groups, h.id)
	end
	local pop, fall, turn = 1, 0, 0
	local age, up = t - h.born, t - h.up
	if age < 0.45 then
		local k = age / 0.45
		local c = k - 1
		pop = math.max(0.1, 1 + 2.7 * c * c * c + 1.7 * c * c) -- back-out
		fall = (1 - math.min(1, k * 2.2)) * 6
	elseif up < 0.55 then
		-- level up: one happy jump with a full turn
		local k = up / 0.55
		pop = 1 + 0.35 * math.sin(k * math.pi)
		fall = 3 * 4 * k * (1 - k)
		turn = if ctx.reduced then 0 else (1 - (1 - k) ^ 2) * math.pi * 2
	end
	Models.setScale(h.rig, pop)
	local lean = kick * (if h.kind == "Boomer" then 0.2 else 0.1) + math.sin(t * 2.6 + h.id * 1.7) * 0.012
	Models.pose(h.rig, CFrame.lookAlong(h.pos + V3(0, fall, 0), h.face) * ANG(lean, turn, 0), groups, ctx.P, ctx.C)
	h.shown = true
end

function Hunters.step(dt: number)
	stepGhost(dt)
	drawRing()
	local t = ctx.t
	for id, h in list do
		h.due += dt
		-- a Hunter right in front of the camera must not hide the game
		local fade = if ctx.blocks(h.pos + V3(0, 4, 0)) then 0.8 else 0
		if fade ~= (h.fade or 0) then
			h.fade = fade
			for _, p in h.rig.parts do
				p.LocalTransparencyModifier = fade
			end
		end
		local near = ctx.see(h.pos, 9)
		local busy = t - h.born < 0.6 or t - h.up < 0.7 or h.recoil > 0.02
		-- standing Hunters hardly move: close ones every second frame, far ones seldom, unseen ones not at all
		local every
		if not h.shown then
			every = 1
		elseif not near then
			continue
		elseif near < 60 then
			every = if busy then 1 else 2
		elseif near < 120 then
			every = if busy then 2 else 5
		else
			every = if busy then 4 else 12
		end
		if every == 1 or (ctx.frame + id) % every == 0 then
			draw(h, math.min(h.due, 0.3), near or 999)
			h.due = 0
		end
	end
end

return Hunters
