--!nonstrict
-- LimitedLive (ReplicatedStorage.Shared.UI), CLIENT ONLY. 25 Dec 2026: the live picture on a limited item's page (seam agreed with menus).
-- YOU (own head, hair, hat, clothes; the VIP card's way, Glow.Avatar) wearing the item: the dragon at rest on the shoulders, the
-- star wreath behind the head, the fists on the hands. It never wakes the dragon and never uses the stand's figure.
--   local h = LimitedLive.Show(frame, { item, ... }, { still = bool, phone = bool })   returns at once, draws when you are dressed
--   h:Destroy()                                        items = Config/Limiteds entries, never a pack
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Portrait = {}
Portrait.__index = Portrait

-- THE ONE NUMBER for the star wreath: 0 = where it is worn (behind the back), 1 = behind the head like a halo (owner, 25 Dec: "Yes,
-- build it"). Only this picture: worn that high in the gym it hid 43 to 47 of 49 points of the head from behind.
Portrait.HALO = 1
local OVER = 0.55 -- halo height over the middle of the head, in heads (the drawing)
local STRIP = 34 / 298 -- the "This is you!" strip over the bottom of the frame: nothing important behind it

local FOV, YAW = 18, math.rad(12) -- (the VIP card's camera)

local function corners(cf: CFrame, size: Vector3, out: { Vector3 })
	for x = -1, 1, 2 do for y = -1, 1, 2 do for z = -1, 1, 2 do table.insert(out, cf * (size * Vector3.new(x, y, z) / 2)) end end end
end
-- a copy of you comes with the fists you wear and with the hands they hide: the fists off, the hands back
function Portrait.BareHands(body: Model)
	for _, d in ipairs(body:GetDescendants()) do
		if d:IsA("Model") and (d.Name == "NorthStarDragon" or string.sub(tostring(d:GetAttribute("GearKind")), 1, 10) == "NSGauntlet") then d:Destroy() end
	end
	for _, d in ipairs(body:GetChildren()) do
		local was = d:IsA("BasePart") and d:GetAttribute("GloveHid")
		if was then d.Transparency = was d:SetAttribute("GloveHid", nil) end
	end
end
-- the head-high box of hair and hats, in the head's own space: half width, top
local function hatOf(body: Model, head: BasePart): (number, number)
	local wide, top = head.Size.X / 2, head.Size.Y / 2
	for _, item in ipairs(body:GetChildren()) do
		local h = item:IsA("Accessory") and item:FindFirstChild("Handle")
		if h and (h.Position - head.Position).Magnitude < head.Size.Y * 2 then
			local pts = {}
			corners(head.CFrame:ToObjectSpace(h.CFrame), h.Size, pts)
			local x, y, low = 0, -math.huge, math.huge
			for _, p in pts do x, y, low = math.max(x, p.X), math.max(y, p.Y), math.min(low, p.Y) end
			if y > -head.Size.Y / 2 and x < head.Size.X * 2.2 then wide, top = math.max(wide, x), math.max(top, y) end
		end
	end
	return wide, top
end
Portrait.HatOf = hatOf

local GROUP = { NSC_StarMain = 0, NSC_StarLight = 0, NSC_Core = 0, NSC_CoreGlow = 0, NSC_RingA = 1, NSC_RingANotch = 1, NSC_Wreath = 1, NSC_RingB = 2, NSC_RingBNotch = 2 }
local GOLD, LIGHT = Color3.fromHex("#FFC94D"), Color3.fromHex("#FFF3C4")
local LOOK = { NSC_StarMain = GOLD, NSC_StarLight = LIGHT, NSC_Core = Color3.fromHex("#A6DBF7"), NSC_RingA = GOLD, NSC_RingANotch = LIGHT, NSC_RingB = GOLD, NSC_RingBNotch = Color3.fromHex("#A81E2E") }
-- the star wreath, sized and placed as PolarisCompassXmas wears it, standing still
local function wreath(body: Model, tall: number, world: Instance): any
	local tpl = ReplicatedStorage.GymAssets:FindFirstChild("PolarisCompassXmas")
	local star, torso, head = tpl and tpl:FindFirstChild("NSC_StarMain", true), body:FindFirstChild("UpperTorso"), body:FindFirstChild("Head")
	if not (star and torso and head) then return nil end
	local kh = math.clamp(tall / 5, 0.7, 3)
	local s = 1.3 * 0.9 * 2 / 5 * 5 * kh / 4.2
	local up = -0.2 * kh
	local base = torso.CFrame * CFrame.new(0, up, torso.Size.Z * 0.5 + 1.9 * kh) * CFrame.Angles(0, math.pi, 0)
	local worn = base
	local turn = { [0] = CFrame.identity, CFrame.new(0, 0, 0.34 * s) * CFrame.fromAxisAngle(Vector3.new(1, 1, 0).Unit, math.rad(4)), CFrame.fromAxisAngle(Vector3.new(-1, 1, 0).Unit, math.rad(34)) }
	local m = Instance.new("Model")
	m.Name = "Wreath"
	local list = {}
	for _, p in ipairs(tpl:GetDescendants()) do
		if p:IsA("BasePart") and GROUP[p.Name] then
			local c = p:Clone()
			c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.CastShadow = true, false, false, false, false
			if LOOK[p.Name] then c.Color = LOOK[p.Name] end
			local rel = CFrame.new(star.Position):ToObjectSpace(p.CFrame)
			c.Size = p.Size * s
			table.insert(list, { c, GROUP[p.Name], rel.Rotation + rel.Position * s })
			c.Parent = m
		end
	end
	m.Parent = world
	-- the rings turn slowly (the worn speeds), the star stands
	local function step(t: number)
		local spin = { [0] = 0, math.rad(20 * t), math.rad(-26 * t) }
		for _, e in ipairs(list) do e[1].CFrame = base * turn[e[2]] * CFrame.Angles(0, 0, spin[e[2]]) * e[3] end
	end
	-- seen from the picture's camera (12 degrees to the side) the star stands right behind the head and looks at you: on the line
	-- from the camera through the head, as deep as it is worn
	local function aim(eye: Vector3, t: number)
		local target = head.Position + Vector3.new(0, head.Size.Y * OVER, 0)
		local way = target - eye
		local at = target + way * ((worn.Position.Z - target.Z) / way.Z)
		base = worn:Lerp(CFrame.new(at) * CFrame.Angles(0, math.atan2(way.X, way.Z) + math.pi, 0), Portrait.HALO)
		step(t)
	end
	return { model = m, step = step, aim = aim }
end

-- a body that already stands in `world` (Show makes yours; the check in the vault brings its own); items = Portrait.Wants(...)
function Portrait.Dress(body: Model, world: Instance, camera: Camera, items, aspect: number?)
	local self = setmetatable({ body = body, world = world, camera = camera, t = 0, gear = {}, aspect = aspect or 1 }, Portrait)
	Portrait.BareHands(body)
	self.tall = body:GetExtentsSize().Y
	self:Set(items)
	return self
end
function Portrait:Set(items)
	self.items = items
	if self.dragon then self.dragon.model:Destroy() self.dragon = nil end
	if self.wreath then self.wreath.model:Destroy() self.wreath = nil end
	for _, g in ipairs(self.gear) do g:Destroy() end
	self.gear = {}
	Portrait.BareHands(self.body) -- (hands back before anything new goes on)
	local head = self.body.Head
	local wide, top = hatOf(self.body, head)
	if items.fists then
		local Gear = require(Shared.Gear)
		for _, kind in ipairs(items.fists) do for _, g in ipairs(Gear.Build(self.body, kind, nil, self.body)) do table.insert(self.gear, g) end end
	end
	if items.dragon then
		self.dragon = require(Shared.VFX.DragonAura).Still(self.body, self.world, wide)
		self.wreath = wreath(self.body, self.tall, self.world)
	end
	self.top = top
	self:Step(0)
	self:Aim()
end
function Portrait:Step(dt: number)
	self.t += dt
	if self.dragon then self.dragon.step(dt) end
	if self.wreath then self.wreath.step(self.t) end
end
-- head and hat, the dragon's head and, with the fists on, both hands always fit
function Portrait:Aim()
	local body, head = self.body, self.body.Head
	local h, pts = head.Size.Y, {}
	table.insert(pts, head.Position + Vector3.new(0, self.top + h * 0.15, 0))
	table.insert(pts, head.Position - Vector3.new(0, h * 1.9, 0))
	for _, n in ipairs({ "LeftUpperArm", "RightUpperArm" }) do
		local a = body:FindFirstChild(n)
		if a then for _, k in ipairs({ -0.5, 0.5 }) do table.insert(pts, a.Position + Vector3.new(a.Size.X * k, 0, 0)) end end
	end
	if self.dragon then
		local p = self.dragon.model.Head
		corners(p.CFrame, p.Size * 1.15, pts)
	end
	if self.items.fists then
		for _, n in ipairs({ "LeftHand", "RightHand" }) do
			local a = body:FindFirstChild(n)
			if a then corners(a.CFrame, a.Size * 1.5, pts) end
		end
	end
	local rot = CFrame.lookAt(Vector3.zero, -(CFrame.Angles(0, YAW, 0) * Vector3.new(0, 0, -1)))
	local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
	for _, p in pts do local q = rot:VectorToObjectSpace(p) lo, hi = lo:Min(q), hi:Max(q) end
	local mid, tan = (lo + hi) / 2, math.tan(math.rad(FOV / 2))
	local half = math.max((hi.Y - lo.Y) / 2 / (1 - STRIP), (hi.X - lo.X) / 2 / self.aspect) * 1.05
	local at = rot:VectorToWorldSpace(Vector3.new(mid.X, mid.Y - half * STRIP, hi.Z + half / tan))
	self.camera.FieldOfView, self.camera.CFrame = FOV, rot + at
	if self.wreath then self.wreath.aim(at, self.t) end
end

function Portrait:Destroy()
	for _, c in ipairs(self.conns or {}) do c:Disconnect() end
	self.conns = nil
	if self.view then self.view:Destroy() end
end

-- which of the picture's pieces the items ask for (by kind / aura / gear, so a next set only adds its aura here)
function Portrait.Wants(items)
	local want = {}
	for _, it in ipairs(items) do
		if it.aura and string.find(string.lower(it.aura), "north", 1, true) then want.dragon = true end
		if it.gear then
			want.fists = want.fists or {}
			for _, kind in ipairs(it.gear) do table.insert(want.fists, kind) end
		end
	end
	return want
end

local LimitedLive = { Portrait = Portrait }
function LimitedLive.Show(frame: GuiObject, items, opts)
	opts = opts or {}
	local want = Portrait.Wants(items)
	assert(want.dragon or want.fists, "LimitedLive: nothing to show for this item")
	local handle = { gone = false, live = nil :: any }
	function handle:Destroy()
		self.gone = true
		if self.live then self.live:Destroy() self.live = nil end
	end
	local function draw(character: Model)
		local Glow = require(Shared.UI.Glow)
		local view = Instance.new("ViewportFrame")
		view.Name, view.Size, view.BackgroundTransparency, view.BorderSizePixel, view.ZIndex = "Live", UDim2.fromScale(1, 1), 1, 0, 3
		view.Parent = frame
		local live = setmetatable({ view = view, conns = {} }, Portrait)
		handle.live = live
		Glow.Avatar(view, character, 1, "bust")
		local world = view:FindFirstChildOfClass("WorldModel")
		local body = world and world:FindFirstChildOfClass("Model")
		assert(body and body:FindFirstChild("Head") and view.CurrentCamera, "no body in the picture")
		local function aspect() local s = view.AbsoluteSize return if s.X > 0 and s.Y > 0 then s.X / s.Y else 322 / 298 end
		for k, v in Portrait.Dress(body, world, view.CurrentCamera, want, aspect()) do (live :: any)[k] = v end
		table.insert(live.conns, view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() live.aspect = aspect() live:Aim() end))
		if opts.still then return end
		local beat, wait = if opts.phone then 1 / 20 else 1 / 30, 0
		table.insert(live.conns, RunService.RenderStepped:Connect(function(dt)
			if not view:IsDescendantOf(game) then handle:Destroy() return end
			wait += dt
			if wait < beat then return end
			live:Step(wait)
			wait = 0
		end))
	end
	task.spawn(function()
		local player, since = game:GetService("Players").LocalPlayer, nil
		while not handle.gone and frame:IsDescendantOf(game) do
			local c = player.Character
			local dressed = c and player:HasAppearanceLoaded() and c:FindFirstChild("Head") and c:FindFirstChildOfClass("Shirt") and c:FindFirstChildOfClass("Pants")
			since = if dressed then since or os.clock() else nil
			if since and os.clock() - since > 1 then -- (the muscle parts get their cloth a moment after the shirt arrives)
				local ok, err = pcall(draw, c)
				if not ok then
					warn("[LimitedLive] " .. tostring(err))
					handle:Destroy()
					if opts.failed then opts.failed() end
				end
				return
			end
			task.wait(0.1)
		end
	end)
	return handle
end
return LimitedLive
