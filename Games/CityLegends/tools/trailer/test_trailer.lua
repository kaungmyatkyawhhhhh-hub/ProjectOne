-- test_trailer.lua: the film player on a fake clock, see test_trailer.py. arg: 1 = folder of converted files, 2 = roblox.lua, 3 = out file,
-- 4 = "" | "bare" (an old version of the game: no hand game, no DriverBody, no props) | "high" (the real road is 0.3 studs higher)
local R = dofile(arg[2])
local DIR, OUT, HOW = arg[1], io.open(arg[3], "w"), arg[4] or ""
math.randomseed(27)
local bad, checks, once = 0, 0, {}
local function check(ok, what)
	checks = checks + 1
	if not ok and not once[what] then once[what] = true bad = bad + 1 print("FAIL  " .. what) end
	return ok
end
local function put(...) OUT:write(table.concat({ ... }, " "), "\n") end
local warned = {}
warn = function(...) warned[#warned + 1] = table.concat({ ... }, " ") end
math.noise = function(a, b) return math.sin(a * 2.1 + (b or 0)) * 0.5 end

---------------------------------------------------------------------
-- CFrame, for real (from tools/living/test_living.lua)
---------------------------------------------------------------------
local V = Vector3.new
local v3 = getmetatable(V())
v3.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
v3.Lerp = function(a, b, t) return a + (b - a) * t end
local C = {}
local function frame(p, x, y, z) return setmetatable({ Position = p, XVector = x, YVector = y, ZVector = z, X = p.X, Y = p.Y, Z = p.Z, kind = "CFrame" }, C) end
local function turn(c, v) local x, y, z = c.XVector, c.YVector, c.ZVector return V(x.X * v.X + y.X * v.Y + z.X * v.Z, x.Y * v.X + y.Y * v.Y + z.Y * v.Z, x.Z * v.X + y.Z * v.Y + z.Z * v.Z) end
C.__index = function(c, k)
	if k == "RightVector" then return c.XVector elseif k == "UpVector" then return c.YVector elseif k == "LookVector" then return -c.ZVector end
	if k == "Rotation" then return frame(V(), c.XVector, c.YVector, c.ZVector) end
	return C[k]
end
C.__mul = function(a, b)
	if getmetatable(b) == C then return frame(a.Position + turn(a, b.Position), turn(a, b.XVector), turn(a, b.YVector), turn(a, b.ZVector)) end
	return a.Position + turn(a, b)
end
C.__add = function(a, v) return frame(a.Position + v, a.XVector, a.YVector, a.ZVector) end
C.__sub = function(a, v) return a + v * -1 end
C.__eq = function(a, b) return a.Position == b.Position and a.XVector == b.XVector and a.YVector == b.YVector end
function C:PointToObjectSpace(p) local d = p - self.Position return V(d:Dot(self.XVector), d:Dot(self.YVector), d:Dot(self.ZVector)) end
function C:PointToWorldSpace(p) return self * p end
function C:VectorToWorldSpace(p) return turn(self, p) end
function C:Inverse()
	local x, y, z = self.XVector, self.YVector, self.ZVector
	local o = frame(V(), V(x.X, y.X, z.X), V(x.Y, y.Y, z.Y), V(x.Z, y.Z, z.Z))
	return o + turn(o, self.Position) * -1
end
function C:Lerp(b, t) -- (good enough for turns about one axis: the vectors, made square again)
	local z = self.ZVector:Lerp(b.ZVector, t).Unit
	local x = self.YVector:Lerp(b.YVector, t):Cross(z).Unit
	return frame(self.Position:Lerp(b.Position, t), x, z:Cross(x), z)
end
local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
CFrame = { identity = frame(V(), X, Y, Z) }
CFrame.new = function(a, b, c) return frame(type(a) == "table" and a or V(a, b, c), X, Y, Z) end
CFrame.fromAxisAngle = function(k, a)
	k = k.Unit
	local c, s = math.cos(a), math.sin(a)
	local function r(v) return v * c + k:Cross(v) * s + k * (k:Dot(v) * (1 - c)) end
	return frame(V(), r(X), r(Y), r(Z))
end
CFrame.Angles = function(x, y, z) return CFrame.fromAxisAngle(X, x) * CFrame.fromAxisAngle(Y, y) * CFrame.fromAxisAngle(Z, z) end
CFrame.fromMatrix = function(p, x, y, z) return frame(p, x, y, z or x:Cross(y)) end
CFrame.lookAt = function(p, to, up) local z = (p - to).Unit local x = (up or Y):Cross(z).Unit return frame(p, x, z:Cross(x), z) end
local kindOf = typeof
typeof = function(v) if type(v) == "table" and getmetatable(v) == C then return "CFrame" end return kindOf(v) end

---------------------------------------------------------------------
-- instances: a property that a class does not have is a mistake
---------------------------------------------------------------------
local mt = getmetatable(R.gui)
local M
local index, newindex = mt.__index, mt.__newindex
for i = 1, 9 do local name, v = debug.getupvalue(index, i) if name == "M" then M = v end end
local NONE = {} -- (a property that is there and is nil)
local HAS = {
	Part = { Anchored = false, CanCollide = true, CanQuery = true, CanTouch = true, CastShadow = true, Massless = false, CFrame = CFrame.identity, Size = V(1, 1, 1), Color = NONE, Transparency = 0, LocalTransparencyModifier = 0, AssemblyLinearVelocity = V(), TextureID = "" },
	Motor6D = { Part0 = NONE, Part1 = NONE, C0 = CFrame.identity, C1 = CFrame.identity, Transform = CFrame.identity },
	Weld = { Part0 = NONE, Part1 = NONE, C0 = CFrame.identity, C1 = CFrame.identity },
	Decal = { LocalTransparencyModifier = 0 },
	Folder = {}, Model = { PrimaryPart = NONE, ModelStreamingMode = NONE }, Accessory = {}, PlayerScripts = {}, ModuleScript = {}, Attachment = { CFrame = CFrame.identity },
	Humanoid = { DisplayDistanceType = "Viewer", PlatformStand = false, EvaluateStateMachine = true },
	HumanoidDescription = { HeadColor = NONE, LeftArmColor = NONE, RightArmColor = NONE, TorsoColor = NONE, LeftLegColor = NONE, RightLegColor = NONE, HatAccessory = "", BackAccessory = "", ShouldersAccessory = "", FrontAccessory = "", WaistAccessory = "", NeckAccessory = "", Shirt = 0, Pants = 0 },
	SpotLight = { Brightness = 1, Range = 16, Angle = 90, Color = NONE, Face = "Front", Shadows = false, Enabled = true },
	PointLight = { Brightness = 1, Range = 8, Color = NONE, Shadows = false, Enabled = true }, SurfaceGui = { Enabled = true },
	Beam = { Attachment0 = NONE, Attachment1 = NONE, Enabled = true, Width0 = 1, Width1 = 1 },
	RemoteFunction = { OnServerInvoke = NONE }, BillboardGui = { Enabled = true },
	Atmosphere = { Density = 0.3, Haze = 2, Glare = 0.1 },
	Lighting = { Brightness = 2, Ambient = 1, OutdoorAmbient = 1, EnvironmentDiffuseScale = 0.3, EnvironmentSpecularScale = 1, ExposureCompensation = 0.4, ClockTime = 14 },
	Camera = { CFrame = CFrame.new(100, 50, 100), Focus = CFrame.new(100, 50, 90), FieldOfView = 70, CameraType = "Custom", CameraSubject = NONE, ViewportSize = Vector2.new(1920, 1080) },
	BubbleChatConfiguration = { Enabled = true }, ChatWindowConfiguration = { Enabled = true },
}
HAS.MeshPart = HAS.Part
HAS.PlayerObject = {}
local COMMON = { Name = true, Parent = true, ClassName = true, DescendantAdded = true, ChildAdded = true }
local ISA = { SpotLight = "Light", PointLight = "Light", MeshPart = "BasePart", Part = "BasePart", LocalScript = "LuaSourceContainer", ScreenGui = "LayerCollector" }
local isa = M.IsA
function M:IsA(c) return self.p.ClassName == c or ISA[self.p.ClassName] == c or isa(self, c) end
function M:FindFirstChildWhichIsA(c, deep) for _, k in ipairs(deep and self:GetDescendants() or self:GetChildren()) do if k:IsA(c) then return k end end end
function M:PivotTo(cf) local r = self.PrimaryPart r.CFrame = cf end
function M:GetPivot() local r = self.p.ClassName == "Model" and self.PrimaryPart or self return r.CFrame end
function M:ScaleTo(to)
	local k = to / (self.p._scale or 1)
	self.p._scale = to
	for _, d in ipairs(self:GetDescendants()) do
		if d:IsA("BasePart") then d.Size = d.Size * k
		elseif d:IsA("Weld") or d:IsA("Motor6D") then d.C0 = d.C0.Rotation + d.C0.Position * k d.C1 = d.C1.Rotation + d.C1.Position * k end
	end
end
function M:InvokeServer(...) local r = table.pack(self.OnServerInvoke(R.player, ...)) task.wait(0.1) return table.unpack(r, 1, r.n) end
function M:GetAppliedDescription() return Instance.new("HumanoidDescription") end
mt.__index = function(o, k)
	local h = HAS[o.p.ClassName]
	if (h == HAS.Part or h == HAS.Attachment) and k == "Position" then return o.CFrame.Position end
	if h and h[k] ~= nil and M[k] == nil then
		local v = o.p[k]
		if v == nil then v = h[k] end
		if v == NONE then return nil end
		return v
	end
	if h and not COMMON[k] and M[k] == nil and k:sub(1, 1) ~= "_" then
		for _, c in ipairs(o.p._kids) do if c.p.Name == k then return c end end
		if rawget(o.p, k) ~= nil then return o.p[k] end
		error(o.p.ClassName .. " " .. tostring(o.p.Name) .. " has no " .. tostring(k), 2)
	end
	return index(o, k)
end
local locked = {} -- nobody but its owner writes these
mt.__newindex = function(o, k, v)
	local h = HAS[o.p.ClassName]
	if k == "ReplicationFocus" then o.p[k] = v return end
	if h and k ~= "Parent" and k ~= "Name" then
		if h[k] == nil then error(o.p.ClassName .. " has no property " .. tostring(k), 2) end
		if k == "CFrame" then assert(typeof(v) == "CFrame" and v.X == v.X and math.abs(v.XVector.Magnitude - 1) < 1e-3, "a broken CFrame for " .. o.p.Name) end
		o.p[k] = v
		return
	end
	newindex(o, k, v)
	if k == "Parent" and v then -- (everything above hears it)
		local a = v
		while a do if rawget(a.p, "DescendantAdded") then a.DescendantAdded:Fire(o) end a = a.p.Parent end
	end
end
local function make(class, name, parent, props)
	local o = Instance.new(class)
	o.Name = name
	for k, v in pairs(props or {}) do o[k] = v end
	o.Parent = parent
	return o
end

---------------------------------------------------------------------
-- the clock: 60 pictures a second
---------------------------------------------------------------------
local bound = {}
local run = { PreRender = R.signal(), PreSimulation = R.signal(), Heartbeat = R.signal(), RenderStepped = R.signal() }
function run:IsStudio() return true end
local server = false
function run:IsServer() return server end
function run:IsClient() return not server end
function run:BindToRenderStep(name, order, f) assert(not bound[name], name .. " is bound twice") bound[name] = { order = order, f = f } end
function run:UnbindFromRenderStep(name) assert(bound[name], name .. " is not bound") bound[name] = nil end
R.services.RunService = run
Enum.RenderPriority.First.Value, Enum.RenderPriority.Camera.Value, Enum.RenderPriority.Last.Value = 0, 200, 2000
local FPS = 60
local seen = nil -- called with every picture
local function picture(dt)
	dt = dt or 1 / FPS
	R.run(dt)
	local list = {}
	for name, b in pairs(bound) do list[#list + 1] = b end
	table.sort(list, function(a, b) return a.order < b.order end)
	for _, b in ipairs(list) do b.f(dt) end
	run.RenderStepped:Fire(dt)
	run.PreRender:Fire(dt)
	if seen then seen() end
	run.PreSimulation:Fire(dt)
	run.Heartbeat:Fire(dt)
end
local function pictures(s) for _ = 1, math.ceil(s * FPS) do picture() end end

---------------------------------------------------------------------
-- the game: camera, HUD, city, modules
---------------------------------------------------------------------
workspace.p._loose = nil
HAS.Workspace = { CurrentCamera = NONE, Terrain = NONE }
local cam = make("Camera", "Camera", workspace)
workspace.p.CurrentCamera = cam
workspace.p.GetServerTimeNow = function() return R.now + 5000 end
workspace.p.BulkMoveTo = function(_, parts, cfs) for i, p in ipairs(parts) do p.CFrame = cfs[i] end end
workspace.p.GetPartBoundsInRadius = function() return table.create(400, 1) end
Enum.BulkMoveMode = { FireCFrameChanged = 1 }
R.services.Lighting = make("Lighting", "Lighting", nil)
make("Atmosphere", "Atmosphere", R.services.Lighting)
local me = R.player
me.p._loose = nil
me.p.GetPropertyChangedSignal = nil
local repl = make("Folder", "ReplicatedStorage", nil)
R.services.ReplicatedStorage = repl
R.services.TextChatService = make("Folder", "TextChatService", nil)
make("BubbleChatConfiguration", "B", R.services.TextChatService)
make("ChatWindowConfiguration", "W", R.services.TextChatService)
local core = { PlayerList = false, Health = true, Backpack = true, Chat = true, EmotesMenu = true, Captures = true, TopbarEnabled = true }
R.services.StarterGui = {
	GetCoreGuiEnabled = function(_, k) return core[k.Name] end, SetCoreGuiEnabled = function(_, k, v) core[k.Name] = v end,
	GetCore = function(_, k) return core[k] end, SetCore = function(_, k, v) core[k] = v end,
}
R.services.UserInputService = { MouseIconEnabled = true }
R.services.ProximityPromptService = { Enabled = true }
local HUD = make("ScreenGui", "HUD", R.gui) HUD.Enabled = true
local menu = make("ScreenGui", "Menu", R.gui) menu.Enabled = false
local tag = make("BillboardGui", "Name", workspace) make("TextLabel", "T", tag)
local glare = make("BillboardGui", "LampGlare", workspace) make("ImageLabel", "I", glare)
local playerCars, traffic = make("Folder", "PlayerCars", workspace), make("Folder", "Traffic", workspace)
local life = make("Folder", "YangonStreetLife", workspace)
make("Folder", "ParkedCars", life) make("Folder", "People", life)
local kitNear = make("Folder", "YgnKitNear", workspace)
local function thing(name, parent, at)
	local m = make("Model", name, parent)
	m.PrimaryPart = make("Part", "Chassis", m, { CFrame = CFrame.new(at) })
	return m
end
local parkedHere, parkedFar = thing("P1", life.ParkedCars, V(34605, 41, 27641)), thing("P2", life.ParkedCars, V(34500, 41, 27641))
local npcNear, npcFar = thing("N1", traffic, V(34700, 48, 26950)), thing("N2", traffic, V(34700, 48, 25500))
npcNear.p._drives, npcFar.p._drives = true, true

-- a figure with the measures of Roblox's plain R15 body, and an R6 one
local R15 = {
	{ "Root", "HumanoidRootPart", "LowerTorso", V(0, -1, 0), V(0, -0.2, 0), V(2, 0.4, 1) }, { "Waist", "LowerTorso", "UpperTorso", V(0, 0.2, 0), V(0, -0.8, 0), V(2, 1.6, 1) },
	{ "Neck", "UpperTorso", "Head", V(0, 0.8, 0), V(0, -0.6, 0), V(1.2, 1.2, 1.2) },
	{ "Shoulder", "UpperTorso", "UpperArm", V(1, 0.563, 0), V(-0.5, 0.394, 0), V(1, 1.169, 1) }, { "Elbow", "UpperArm", "LowerArm", V(0, -0.334, 0), V(0, 0.259, 0), V(1, 1.052, 1) }, { "Wrist", "LowerArm", "Hand", V(0, -0.5, 0), V(0, 0.125, 0), V(1, 0.3, 1) },
	{ "Hip", "LowerTorso", "UpperLeg", V(0.5, -0.2, 0), V(0, 0.421, 0), V(1, 1.217, 1) }, { "Knee", "UpperLeg", "LowerLeg", V(0, -0.401, 0), V(0, 0.379, 0), V(1, 1.193, 1) }, { "Ankle", "LowerLeg", "Foot", V(0, -0.548, 0), V(0, 0.102, 0), V(1, 0.3, 1) },
}
local function figure(kind)
	local m = make("Model", "Rig", nil)
	m.PrimaryPart = make("Part", "HumanoidRootPart", m, { Size = V(2, 2, 1) })
	make("Humanoid", "Humanoid", m)
	make("LocalScript", "Animate", m)
	if kind.Name == "R6" then
		for _, n in ipairs({ "Head", "Torso", "Left Leg", "Right Leg", "Left Arm", "Right Arm" }) do make("Part", n, m, { Size = n == "Torso" and V(2, 2, 1) or V(1, 2, 1) }) end
		make("Decal", "face", m.Head)
		return m
	end
	for _, side in ipairs({ "Left", "Right" }) do
		for _, j in ipairs(R15) do
			local limb = j[1]:match("Shoulder") or j[1]:match("Elbow") or j[1]:match("Wrist") or j[1]:match("Hip") or j[1]:match("Knee") or j[1]:match("Ankle")
			if limb or side == "Left" then
				local s = side == "Left" and -1 or 1
				local parent = limb and not j[2]:match("Torso") and side .. j[2] or j[2]
				local p = make("MeshPart", (limb and side or "") .. j[3], m, { Size = j[6] })
				local a, b = j[4], j[5]
				if limb then a, b = V(a.X * s, a.Y, a.Z), V(b.X * s, b.Y, b.Z) end
				make("Motor6D", (limb and side or "") .. j[1], p, { Part0 = m[parent], Part1 = p, C0 = CFrame.new(a), C1 = CFrame.new(b) })
			end
		end
	end
	return m
end
R.services.Players = {
	LocalPlayer = me, GetPlayers = function() return { me } end,
	CreateHumanoidModelFromDescription = function(_, d, kind) assert(d.p.ClassName == "HumanoidDescription") task.wait(0.05) return figure(kind) end,
	GetHumanoidDescriptionFromUserId = function(_, id) assert(id > 0) task.wait(0.05) return Instance.new("HumanoidDescription") end,
}
local char = figure({ Name = "R15" })
char.Parent = workspace
char.HumanoidRootPart.CFrame = CFrame.new(34850, 50, 27500)
me.p.Character = char
me.p.ReplicationFocus = char.HumanoidRootPart
local focusParts, asked = {}, 0
me.p.AddReplicationFocus = function(_, p) focusParts[p] = true end
me.p.RemoveReplicationFocus = function(_, p) focusParts[p] = nil end
me.p.RequestStreamAroundAsync = function(_, p) assert(typeof(p) == "Vector3") asked = asked + 1 task.wait(0.5) end

-- the road: the heights of the storyboard's own points (the nearest one)
local plan = dofile(DIR .. "/plan.lua")
local RISE = HOW == "high" and 0.3 or 0
local function road(p)
	local best, y = math.huge, nil
	for _, q in ipairs(plan.ground) do
		local d = (q[1] - p.X) ^ 2 + (q[3] - p.Z) ^ 2
		if d < best then best, y = d, q[2] end
	end
	return y + RISE, math.sqrt(best)
end
RaycastParams = { new = function() return {} end }
workspace.p.Raycast = function(_, from, way)
	if math.abs(way.X) + math.abs(way.Z) > 0.01 then return nil end
	return { Position = V(from.X, road(from), from.Z), Instance = workspace }
end

-- the modules
local scripts = make("PlayerScripts", "PlayerScripts", me)
local client, shared = make("Folder", "Client", scripts), make("Folder", "Shared", repl)
local mods = {}
local function mod(parent, name, value) mods[make("ModuleScript", name, parent)] = value end
function require(m) if type(m) == "string" then return mods[m] end return assert(mods[m], "module " .. m.Name) end
local CAR = { lambrini_lp750 = { 14.5, 6.3, 3.4 }, toyoka_chaser = { 14.2, 5.3, 4.2 } }
mod(shared, "Cars", { get = function(id) return { Id = assert(CAR[id] and id, "car " .. tostring(id)), Electric = false } end, modelOf = function(id) return id end })
mod(shared, "RoofLine", { lambrini_lp750 = 1.35 }) -- (27 Dec: DriverBody asks it how low the roof is; a car that is not in it uses half its height)
mod(shared, "Plates", { taxi = function() return "1A-1234" end, roll = function() return "9Z-9999" end })
local plain = R.services.HttpService
plain.JSONEncode = function(_, t) return "json" end
mod(shared, "CarBuilder", { build = function(spec, o)
	assert(o.anchored and o.interior and o.lights)
	local d = CAR[spec.Id]
	local m = make("Model", "x", nil)
	local root = make("Part", "Chassis", m, { Anchored = true })
	m.PrimaryPart = root
	m:SetAttribute("CarId", spec.Id) m:SetAttribute("Length", d[1]) m:SetAttribute("Width", d[2]) m:SetAttribute("Height", d[3])
	return m
end })
playerCars.ChildAdded:Connect(function(m) -- (Main.skinPlayerCar)
	task.wait(1)
	if not m.Parent then return end
	m:SetAttribute("Eye", V(-1.25, 1.05, 0.2)) m:SetAttribute("SteerMount", CFrame.new(-1.25, 0.35, -1.5) * CFrame.Angles(0.35, 0, 0))
	m:SetAttribute("GripL", V(-0.5, 0.18, 0.24)) m:SetAttribute("GripR", V(0.5, 0.18, 0.24))
	if m:GetAttribute("CarId") == "lambrini_lp750" then
		for _, s in ipairs({ "L", "R" }) do make("Motor6D", "SkinDoor" .. s, m.PrimaryPart):SetAttribute("Open", 65) end
	end
	local w = make("MeshPart", "SkinSteer1", m)
	w:SetAttribute("SteerOffset", CFrame.identity)
	make("Weld", "Weld", w)
	m:SetAttribute("Skinned", true)
end)
local TB = { buildNamed = function(name)
	local d = ({ Traffic_D_ybs = { 33, 8.6, 10 }, Traffic_E_toyoka_chaser = { 14.1, 5.2, 4.2 }, Traffic_H_carry = { 10.2, 4.4, 5.6 } })[name]
	if not d then return nil end
	local m = make("Model", name, nil)
	m.PrimaryPart = make("Part", "Chassis", m)
	m:SetAttribute("Length", d[1]) m:SetAttribute("Width", d[2]) m:SetAttribute("Height", d[3]) m:SetAttribute("WheelR", 1.1)
	make("Motor6D", "BodyTilt", m.PrimaryPart) make("Motor6D", "Wheel_FL", m.PrimaryPart)
	make("MeshPart", "Paint", m):SetAttribute("TrafficPaint", true)
	return m
end }
local taken = {}
if HOW ~= "bare" then
	mod(client, "TrafficBodies", TB)
	mods.LowEnd = { on = false }
	script = { Parent = { WaitForChild = function(_, n) return n end } }
	mod(client, "DriverBody", dofile(DIR .. "/DriverBody.lua"))
	-- the hand game: opens, moves the camera, wants to be fed its clock
	make("Folder", "HandKit", repl)
	local UI = { screen = function() return nil end }
	mod(client, "UI", UI)
	local HG, g = {}, nil
	function HG.start(l, call)
		assert(UI.screen(), "no screen for the hand game")
		assert(l.part and l.dir and #l.p.notes > 5 and l.game == "catch")
		R.services.ProximityPromptService.Enabled = false
		g = { t0 = l.t0, p = l.p, from = cam.CFrame, fov = cam.FieldOfView, game = { notes = l.p.notes, take = function(me2, i)
			local t = workspace:GetServerTimeNow() - me2.t0
			local n = me2.p.notes[i]
			assert(not n.red and t > n.t + 0.1 and t < n.t + n.life, "a note that is not there")
			call:InvokeServer("hand", {})
			taken[#taken + 1] = _G.FILM.inside.S.t
		end } }
		run:BindToRenderStep("HandGame", 205, function() cam.CFrame, cam.FieldOfView = CFrame.lookAt(V(34609, 44.4, 27660), V(34613, 44, 27660.5)), 50 end)
	end
	function HG.open() return g end
	function HG.stop() if g then run:UnbindFromRenderStep("HandGame") cam.CFrame, cam.FieldOfView, cam.CameraType = g.from, g.fov, "Custom" g = nil R.services.ProximityPromptService.Enabled = true end end
	mod(client, "HandGames", HG)
	local bag = make("Folder", "GunKitClient", repl)
	make("MeshPart", "Bag", bag, { Size = V(2.4, 1.5, 1.1) })
	make("MeshPart", "Hair", make("Folder", "Hair", make("Folder", "PedKit", repl)))
end
-- the big prison: the game's own numbers, its moving pieces, the cell house that hangs in the scene only near the camera (WorldFx:
-- a few pieces a picture, then the lamps), the rig that follows the server's clock (JailClient)
local F, JD, InsideCells, home = nil, nil, nil, nil
local GAME = {} -- the pieces of the game's rig that ours stand in for
if HOW ~= "bare" then
	script = { Parent = { WaitForChild = function(_, n) return n end } }
	mods.JailData = dofile(DIR .. "/JailData.lua")
	JD = dofile(DIR .. "/PrisonData.lua")
	F = JD.Frame
	mod(shared, "PrisonData", JD)
	local kit = make("Folder", "PrisonKit", repl)
	for name, o in pairs(plan.kit) do make("MeshPart", name, kit, { Anchored = true, CanCollide = false }):SetAttribute("Off", CFrame.new(o[1], o[2], o[3])) end
	home = make("Model", "Prison", make("Folder", "Yangon", workspace))
	make("Part", "Wall", make("Folder", "Shell", home))
	InsideCells = make("Folder", "InsideCells", nil)
	InsideCells:SetAttribute("Pieces", 60)
	local pieces = {}
	for i = 1, 60 do pieces[i] = make("MeshPart", "Piece", nil) end
	for i = 1, 4 do
		pieces[i].Name = "Hall" .. i
		make("PointLight", "Light", pieces[i], { Enabled = false })
	end
	local rig, lampsAt = nil, 0
	local function put(name, at) local p = kit[name]:Clone() p.Parent = rig p.CFrame = F * at * kit[name]:GetAttribute("Off") return p end
	run.Heartbeat:Connect(function()
		local eye = F:PointToObjectSpace(cam.CFrame.Position)
		if (eye - V(-350, 10, 156)).Magnitude > 330 then
			if InsideCells.Parent then
				InsideCells.Parent = nil
				for i, p in ipairs(pieces) do p.Parent = nil if i <= 4 then p.Light.Enabled = false end end
			end
		elseif #InsideCells:GetChildren() < 60 then
			if not InsideCells.Parent then InsideCells.Parent = home end
			pieces[#InsideCells:GetChildren() + 1].Parent = InsideCells
			lampsAt = R.now + 0.5
		elseif R.now > lampsAt then
			for i = 1, 4 do pieces[i].Light.Enabled = (eye - V(-350, 20, 156)).Magnitude < 150 end
		end
		if (cam.CFrame.Position - JD.Center).Magnitude > JD.Build then
			if rig then rig:Destroy() rig = nil GAME = {} end
			return
		end
		if not rig then
			rig = make("Folder", "JailRig", nil)
			local base = make("Part", "Base", rig, { CFrame = F, Transparency = 1 })
			for i, c in ipairs(JD.Cells) do
				local d = put("CellDoor", CFrame.new(c.door))
				make("Part", "CellDoor", rig, { CFrame = F * CFrame.new(c.door + V(0, 4.5, 0)), Transparency = 1 })
				if i == 4 then GAME.door = d elseif i == 5 then GAME.door5 = d end
			end
			for i, l in ipairs(JD.Lamps) do
				local disc = make("Part", "LampCircle", rig, { Transparency = 1 })
				make("ImageLabel", "Image", make("SurfaceGui", "SurfaceGui", disc))
				make("SpotLight", "Light", make("Attachment", "Over", disc))
				local ray = make("Beam", "Beam", base, { Attachment0 = make("Attachment", "Top", base, { CFrame = CFrame.new(l.Head) }), Attachment1 = make("Attachment", "Foot", base) })
				local g = { l = l, head = put("LampHead", CFrame.new(l.Head)), glass = put("LampGlass", CFrame.new(l.Head)), disc = disc, ray = ray }
				GAME["lamp" .. i] = g
			end
			GAME.handle = put("CableHandle", CFrame.new(JD.Cable.From))
			rig.Parent = workspace
		end
		for i = 1, 3 do -- (they go on by the server's clock)
			local g = GAME["lamp" .. i]
			local at = g.l.at(R.now + 5000) + V(0, g.l.floor, 0)
			g.disc.CFrame, g.ray.Attachment1.CFrame = F * CFrame.new(at), CFrame.new(at)
		end
	end)
end
local atms = make("Folder", "StreetAtms", workspace)
make("Part", "Box", thing("atm1", atms, V(34614.1, 40.4, 27660.7)), { CFrame = CFrame.new(34614.1, 43.6, 27660.7) })
-- the crate scene: its own clock, its own light, its own camera (the times of CrateOpening's Legendary)
local kit, open = {}, {}
function kit.calm() return false end
function kit.window(o)
	assert(#o.foot == 0)
	local g = make("ScreenGui", o.name, R.gui, { DisplayOrder = 50 })
	return { gui = g, close = function() g:Destroy() end }
end
function open.preload() end
function open.play(win, name, list, shown)
	assert(name == "Premium" and list[1].r == "Legendary")
	local L, was, wasCam = R.services.Lighting, {}, { cam.CFrame, cam.FieldOfView, cam.CameraType }
	was.Brightness = L.Brightness
	local layer = make("Frame", "Opening", win.gui)
	make("Frame", "Page", layer)
	local glass = make("ScreenGui", "CrateLight", R.gui)
	make("Frame", "Foot", glass) make("Frame", "Cover", glass)
	layer.Destroying:Connect(function() if bound.CrateOpening then run:UnbindFromRenderStep("CrateOpening") end glass:Destroy() L.Brightness = was.Brightness cam.CFrame, cam.FieldOfView, cam.CameraType = table.unpack(wasCam) end)
	local t, clock, toldIt = 0, 0, false
	run:BindToRenderStep("CrateOpening", 2001, function(dt)
		clock = clock + dt
		if clock > 0.7 then glass.Cover.Visible = false t = t + math.min(dt, 0.1) end
		if t >= 2.48 and not toldIt then toldIt = true shown() end
		L.Brightness = 0
		cam.CameraType, cam.FieldOfView, cam.CFrame = "Scriptable", 30, CFrame.lookAt(V(34700, 3804, 27030 - t), V(34700, 3804, 27000))
	end)
end
mod(client, "MarketKit", kit) mod(client, "CrateOpening", open)

-- the game goes on: its camera, its clock, its traffic, its HUD
run:BindToRenderStep("GameCamera", 200, function() if cam.CameraType == "Custom" then cam.CFrame = CFrame.lookAt(char.HumanoidRootPart.CFrame.Position + V(0, 5, 12), char.HumanoidRootPart.CFrame.Position) end end)
local rude = 0
run.Heartbeat:Connect(function(dt)
	rude = rude + 1
	if rude % 400 == 0 and _G.FILM and _G.FILM.inside.S.mode ~= "off" then HUD.Enabled = true end -- (a message comes up in the middle of the film)
	if not me:GetAttribute("TrafficOff") then local c = npcNear.PrimaryPart c.CFrame = CFrame.new(34700, 48, c.CFrame.Z < 26300 and 27700 or c.CFrame.Z - 40 * dt) end
end)

---------------------------------------------------------------------
-- a picture of everything, to compare before and after
---------------------------------------------------------------------
local function state()
	local o = {}
	local function walk(x, path)
		if x == playerCars or x == traffic then return end
		for k, v in pairs(x.p) do
			if k:sub(1, 1) ~= "_" and k ~= "Parent" and type(v) ~= "function" and not (type(v) == "table" and (rawget(v, "Connect") or rawget(v, "p"))) then
				if HAS[x.p.ClassName] and HAS[x.p.ClassName][k] == v then v = nil end
				if v ~= nil and not (typeof(v) == "Vector3" or typeof(v) == "CFrame") then o[path .. "." .. k] = tostring(type(v) == "table" and v.Name or v)
				elseif v ~= nil and not path:find("JailRig") then local q = v.Position or v o[path .. "." .. k] = ("%.3f %.3f %.3f"):format(q.X, q.Y, q.Z) end
			end
		end
		for k, v in pairs(x.p._attr) do o[path .. "@" .. k] = tostring(v) end
		for i, c in ipairs(x.p._kids) do walk(c, path .. "/" .. c.Name .. (i > 1 and i or "")) end
	end
	walk(workspace, "workspace") walk(me, "me") walk(R.services.Lighting, "light") walk(R.services.TextChatService, "chat")
	for k, v in pairs(core) do o["core." .. k] = tostring(v) end
	o.mouse, o.prompts = tostring(R.services.UserInputService.MouseIconEnabled), tostring(R.services.ProximityPromptService.Enabled)
	o.focus = tostring(me.p.ReplicationFocus and me.p.ReplicationFocus.Name)
	local n = 0 for _ in pairs(bound) do n = n + 1 end o.bound = tostring(n)
	for _, m in ipairs({ npcNear, npcFar }) do o["seen " .. m.Name] = tostring(m.Chassis.LocalTransparencyModifier) end
	return o
end
local function same(a, b, when)
	local n = 0
	for _, x in ipairs({ { a, b }, { b, a } }) do
		for k, v in pairs(x[1]) do if x[2][k] ~= v and not k:find("Camera.CFrame") and not k:find("Camera.Focus") then n = n + 1 if n < 8 then print("      " .. k .. ": " .. tostring(a[k]) .. " -> " .. tostring(b[k])) end end end
	end
	check(n == 0, when .. ": " .. n .. " things are not as before")
end
local function runs(name)
	local f = assert(loadfile(DIR .. "/" .. name .. ".lua"))
	local done, said = false, nil
	task.spawn(function() said = f() done = true end)
	for _ = 1, 600 do if done then break end picture() end
	assert(done, name .. " never answered")
	return said
end

---------------------------------------------------------------------
-- go
---------------------------------------------------------------------
workspace:SetAttribute("PreviewHour", 9.5)
pictures(1)
local before = state()
if HOW ~= "bare" then
	server = true
	print("ok    " .. runs("stage_server"))
	server = false
	pictures(2)
end
print("ok    " .. runs("film_client"))
local FILM = _G.FILM
local I = FILM.inside
local shots = I.shots
local function wait(f, most) for _ = 1, most * FPS do if f() then return true end picture() end return false end

if HOW ~= "" then -- only: it does not hang, it says what is missing, it gives everything back
	FILM.all(0.1)
	check(wait(function() return I.S.mode == "end" and I.S.i > 14 end, 400), HOW .. ": the film did not come to its end, it stands at shot " .. tostring(I.S.shot and I.S.shot.n) .. " " .. I.S.mode)
	print((FILM.log():gsub("[^\n]+", "      %0")))
	if HOW == "high" then
		check(math.abs(shots[12].cars[1].way.at(0).Y - 35.9 - 0.3) < 0.02, "the car did not come to the higher road")
	end
	FILM.stop()
	pictures(8)
	same(before, state(), HOW .. ": after stop()")
	print(checks .. " checks, " .. bad .. " wrong")
	os.exit(bad == 0)
end

-- 1. the camera at every cut, straight from the player's own function
local hero = { model = playerCars.Film_hero, cf = CFrame.identity }
for n, s in ipairs(shots) do
	if s.cam then
		for _, k in ipairs({ 1, #s.cam }) do
			local key, t = s.cam[k], k == 1 and s.from or s.to
			local cf, fov = I.cameraOf(s, t, hero)
			local off = (cf.Position - V(key[2], key[3], key[4])).Magnitude
			local dir = (V(key[5], key[6], key[7]) - V(key[2], key[3], key[4])).Unit
			local angle = math.deg(math.acos(math.min(1, cf.LookVector:Dot(dir))))
			check(off < 0.1 and angle < 0.6 and math.abs(fov - key[8]) < 0.01, ("shot %d at %.3f: camera %.3f studs and %.2f degrees off"):format(n, t, off, angle))
			put("cut", n, t, off, angle)
		end
	end
end

-- 2. the whole film, picture by picture
-- (a piece of the film's own: where its pivot is; nil: it waits far away)
local function own(name)
	for _, c in ipairs(workspace.FilmStage:GetChildren()) do
		if c.Name == name and c.CFrame.Y < 15000 then return c.CFrame * repl.PrisonKit[name]:GetAttribute("Off"):Inverse(), c end
	end
end
local function jailRows(n, t)
	local door, handle, head = own("CellDoor"), own("CableHandle"), own("LampHead")
	check((door ~= nil) == (n == 3) and (handle ~= nil) == (n == 12) and (head ~= nil) == (n == 12), "shot " .. n .. ": the wrong pieces of the prison are in the picture")
	local g = GAME
	if g.door then
		check(g.door.LocalTransparencyModifier == (n == 3 and 1 or 0) and g.door5.LocalTransparencyModifier == 0, "shot " .. n .. ": the game's own cell door")
		check(g.handle.LocalTransparencyModifier == (n == 12 and 1 or 0), "shot " .. n .. ": the game's own handle")
		local l, on = g.lamp3, n ~= 12
		check(l.head.LocalTransparencyModifier == (on and 0 or 1) and l.disc.SurfaceGui.Enabled == on and l.disc.Over.Light.Enabled == on and l.ray.Enabled == on, "shot " .. n .. ": the game's own search lamp")
		check(g.lamp1.ray.Enabled and g.lamp1.disc.SurfaceGui.Enabled, "shot " .. n .. ": the other lamps stay on")
	end
	if n == 3 then
		put("jail", n, t, "door", door.X, door.Y, door.Z)
		check(InsideCells.Parent and #InsideCells:GetChildren() == 60 and InsideCells.Hall1.Light.Enabled, "shot 3: the room or its light is not there")
	elseif n == 12 then
		check(g.door, "shot 12: no rig")
		put("jail", n, t, "handle", handle.X, handle.Y, handle.Z)
		local bar = handle * V(0, -2.6, 0)
		put("jail", n, t, "bar", bar.X, bar.Y, bar.Z)
		local c = F * JD.cableAt(t - shots[12].people[1].start)
		put("jail", n, t, "cable", c.X, c.Y, c.Z)
		local disc = workspace.FilmStage:FindFirstChild("LampCircle")
		local base = workspace.FilmStage:FindFirstChild("Base")
		if check(disc and base and base.Beam.Enabled and disc.SurfaceGui.Enabled, "shot 12: no light of our search lamp") then
			local foot, top = base.CFrame * base.Beam.Attachment1.CFrame.Position, base.CFrame * base.Beam.Attachment0.CFrame.Position
			check((foot - disc.CFrame.Position).Magnitude < 0.3 and (top - F * JD.Lamps[3].Head).Magnitude < 0.01, "shot 12: beam and circle apart")
			put("jail", n, t, "pool", foot.X, foot.Y, foot.Z)
			local look = (foot - top).Unit
			check(head.LookVector:Dot(look) > 0.999, "shot 12: the lamp looks beside its light")
		end
	end
end
local last = nil
seen = function()
	local S = I.S
	if S.mode ~= "play" or not S.shot then return end
	local n, t, cf = S.shot.n, S.t, cam.CFrame
	local cover = R.gui.FilmBlack.Black
	if S.shot.kind == "logo" then
		check(cover.Visible and cover.Logo.Visible, "no logo")
	else
		if not last or last.n ~= n then check(not cover.Visible, "shot " .. n .. " is black") end
	end
	if not last or last.n ~= n then put("begin", n, t) check(math.abs(t - S.shot.from) <= 1 / FPS + 1e-6 or n == 4, ("shot %d begins at %.4f"):format(n, t)) end
	last = { n = n }
	put("cam", n, t, cf.X, cf.Y, cf.Z, cf.LookVector.X, cf.LookVector.Y, cf.LookVector.Z, cam.FieldOfView, road(cf.Position))
	if HUD.Enabled or menu.Enabled or tag.Enabled then put("hud", n, t) end
	if not glare.Enabled then put("glare", n, t) end
	for _, c in ipairs(S.shot.cars) do
		local car = I.cars[c.who]
		if check(car, "no " .. c.who .. " in shot " .. n) then
			local r, l = car.root.CFrame, cam.CFrame
			local b = r:PointToObjectSpace(l.Position)
			put("car", n, t, c.who, r.X, r.Y - car.h / 2, r.Z, r.LookVector.X, r.LookVector.Z, b.X, b.Y, b.Z, car.root.AssemblyLinearVelocity.Magnitude, car.model:GetAttribute("Steer"), tostring(car.model:GetAttribute("Brake")), math.deg(math.asin(r.XVector.Y)), math.deg(math.asin(r.LookVector.Y)))
			if c.driver then
				local head = car.driver.body.parts[1].CFrame.Position
				put("head", n, t, c.who, (head - r.Position).Magnitude)
				if n == 2 then
					for side, a in pairs(car.driver.arms) do
						local cf = r:Inverse() * a.part.CFrame
						local h = a.part.Size.Y / 2
						local p1, p2 = cf * V(0, h, 0), cf * V(0, -h, 0)
						local from = side == "L" and car.driver.body.shoulderL or car.driver.body.shoulderR
						local m = car.model:GetAttribute("SteerMount")
						put("arm", n, t, side, p1.X, p1.Y, p1.Z, p2.X, p2.Y, p2.Z, from.X, from.Y, from.Z, m.X, m.Y, m.Z)
					end
				end
			end
		end
	end
	for _, p in ipairs(S.shot.props) do
		local o = I.props[p.who]
		if check(o, "no " .. p.who) then
			local r = o.root.CFrame
			put("prop", n, t, p.who, r.X, r.Y - o.h / 2, r.Z, r.LookVector.X, r.LookVector.Z, o.model:GetAttribute("Length"), o.model:GetAttribute("Width"))
		end
	end
	for _, p in ipairs(S.shot.people) do
		local o = I.people[p.who]
		if check(o, "no " .. p.who) and o.root.CFrame.Y < 15000 then
			local Xs = {}
			local deg, r0 = math.deg, o.root.CFrame
			for j, m in pairs(o.m) do
				local x = m.Transform
				Xs[j] = x
				put("joint", n, t, p.who, j, deg(math.atan(-x.ZVector.Y, x.ZVector.Z)), deg(math.asin(math.max(-1, math.min(1, x.ZVector.X)))), deg(math.atan(-x.YVector.X, x.XVector.X)))
			end
			put("root", n, t, p.who, r0.X, r0.Y - o.stand, r0.Z, r0.LookVector.X, r0.LookVector.Z)
			local at = I.piecesOf(o, Xs)
			for _, name in ipairs({ "LowerTorso", "UpperTorso", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" }) do
				local w = o.root.CFrame * at[name]
				put("body", n, t, p.who, name, w.X, w.Y, w.Z)
			end
			for _, side in ipairs({ "Left", "Right" }) do
				local foot = o.root.CFrame * at[side .. "Foot"]
				local low, where = math.huge, nil
				for _, x in ipairs({ -0.5, 0.5 }) do for _, z in ipairs({ -0.5, 0.5 }) do
					local q = foot * V(x, -0.15, z)
					if q.Y < low - 1e-6 then low, where = q.Y, q end
				end end
				local toe, heel = foot * V(0, -0.15, -0.5), foot * V(0, -0.15, 0.5)
				put("sole", n, t, side, low - (o.root.CFrame.Y - o.stand), toe.X, toe.Z, heel.X, heel.Z, toe.Y - (o.root.CFrame.Y - o.stand), heel.Y - (o.root.CFrame.Y - o.stand))
			end
			if o.bag then
				local q = o.root.CFrame * at.RightHand * o.bagWeld.C0
				put("bag", n, t, q.X, q.Y - o.bag.Size.Y / 2 - (o.root.CFrame.Y - o.stand), q.Z)
			end
		end
	end
	if S.shot.n == 7 or S.shot.n == 11 then
		local d = I.cars.hero.doors
		put("door", n, t, math.deg(math.asin(d.L.Transform.YVector.Z)), math.deg(math.asin(d.R.Transform.YVector.Z)))
	end
	jailRows(n, t)
	put("city", n, t, npcNear.Chassis.LocalTransparencyModifier, npcFar.Chassis.LocalTransparencyModifier, parkedHere.Chassis.LocalTransparencyModifier, parkedFar.Chassis.LocalTransparencyModifier, (npcNear.Chassis.CFrame.Position - cf.Position).Magnitude)
end
local clock0 = R.now
print("ok    " .. FILM.all(0.5))
check(wait(function() return I.S.mode == "end" and I.S.i > 14 end, 400), "the film did not come to its end")
seen = nil
local said = FILM.log()
print((said:gsub("[^\n]+", "      %0")))
check(not said:find("failed"), "something failed while filming, see above")
print(("ok    the whole film with its loading: %.1f s"):format(R.now - clock0))
check(#taken == 3, #taken .. " notes caught")
for i, t in ipairs(taken) do put("note", t) check(math.abs(t - ({ 11.25, 11.719, 12.188 })[i]) < 0.034, ("note %d caught at %.3f"):format(i, t)) end
FILM.stop()
pictures(8)
same(before, state(), "after stop()")
check(next(focusParts) == nil, "a focus part stays")

-- 3. stills, orders that cut into each other, slow filming
local function answer(f, most) local done, said = false, nil task.spawn(function() said = f() done = true end) check(wait(function() return done end, most or 60), "no answer") return said end
for _, q in ipairs({ { 5, 10.3 }, { 9, 17.6 }, { 3, 4.5 }, { 12, 23.4 }, { 4, 7.6 }, { 6, 11.9 }, { 7, 13.9 }, { 2, 2.8 }, { 14, 29 } }) do
	answer(function() return FILM.still(q[1], q[2]) end)
	local a, t = cam.CFrame, I.S.t
	pictures(0.5)
	check(I.S.mode == "still" and math.abs(t - q[2]) < 0.02 and (cam.CFrame.Position - a.Position).Magnitude < 1e-6, ("still %d at %.3f moves or is not there (%.3f, %s)"):format(q[1], q[2], t, I.S.mode))
	check(R.gui.FilmBlack.Black.Visible == (q[1] == 14), "still " .. q[1] .. ": black")
end
FILM.shot(5) pictures(0.4) FILM.shot(9) -- (the second order wins)
check(wait(function() return I.S.mode == "play" end, 60) and I.S.shot.n == 9, "the second order did not win")
FILM.speed = 0.25
local a, t = R.now, I.S.t
pictures(1)
check(math.abs((I.S.t - t) / (R.now - a) - 0.25) < 0.01, "slow filming runs at another speed")
FILM.speed = 1
FILM.stop()
pictures(8)
same(before, state(), "after stop() in the middle of a shot")
answer(FILM.done)
pictures(8)
check(#playerCars:GetChildren() == 0 and not repl:FindFirstChild("FilmStage") and _G.FILM == nil, "done() left something")
for _, w in ipairs(warned) do check(false, "warning: " .. w) end
print(checks .. " checks, " .. bad .. " wrong")
OUT:close()
os.exit(bad == 0)
