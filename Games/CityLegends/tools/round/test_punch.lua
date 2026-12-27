-- test_punch.lua: see test_punch.py. arg: 1 = folder of converted modules, 2 = roblox.lua, 3 = "server" | "client", 4 = common.lua, 5 = CFrame math
dofile(arg[4])
assert(load(io.open(arg[5]):read("a"), "@cframe"))()
local V = Vector3.new
getmetatable(CFrame.identity).PointToWorldSpace = function(c, p) return c * p end
local ok = function(words, yes, detail) check(arg[3], words, yes, detail) end

-- what the stand-in lacks
local mt = getmetatable(R.gui)
local M
for i = 1, 9 do local name, v = debug.getupvalue(mt.__index, i) if name == "M" then M = v end end
local isa = M.IsA
function M:IsA(c) return isa(self, c) or c == "BasePart" and (self.ClassName == "Part" or self.ClassName == "MeshPart") end
function M:HasTag(t) return self.p._tags ~= nil and self.p._tags[t] == true end
function M:FindFirstChildWhichIsA(c, deep) for _, k in ipairs(deep and self:GetDescendants() or self:GetChildren()) do if k:IsA(c) then return k end end end
function M:GetPivot() return self.CFrame end
function M:PivotTo(cf) self.p.CFrame, self.p.Position = cf, cf.Position end
local newindex, RAW = mt.__newindex, { Humanoid = true, Motor6D = true, AnimationConstraint = true, Part = true }
mt.__newindex = function(o, k, v)
	if not RAW[o.p.ClassName] or k == "Parent" or k == "Name" then return newindex(o, k, v) end
	o.p[k] = v
	if k == "CFrame" then o.p.Position = v.Position end
end
local tagged = {}
R.services.CollectionService.GetTagged = function(_, t) return t == "Punchable" and tagged or {} end
R.services.StarterPlayer = { CharacterWalkSpeed = 16 }
local wall = nil -- {x} = a wall across every ray at this x
workspace.p.Raycast = function(_, from, d)
	if not wall or (from.X - wall) * (from.X + d.X - wall) >= 0 then return nil end
	return { Position = from + d * ((wall - from.X) / d.X), Instance = workspace.p.wallPart, Material = workspace.p.wallPart.Material }
end
local function part(name, pos, parent, material)
	local q = Instance.new("Part")
	q.Name = name
	q.p.CFrame, q.p.Position, q.p.Size, q.p.Material, q.p.Anchored = CFrame.new(pos), pos, V(1, 1, 1), material or Enum.Material.Metal, true
	q.p.AssemblyLinearVelocity, q.p.AssemblyMass = V(), 10
	q.Parent = parent
	return q
end
workspace.p.wallPart = part("Wall", V(9e5, 0, 0), workspace, Enum.Material.Wood)
local function person(id, pos, look, attributes)
	local p = newPlayer(id, "P" .. id)
	local c = Instance.new("Model")
	c.Name = "P" .. id
	c.Parent = workspace
	local h = Instance.new("Humanoid")
	for k, v in pairs({ Health = 100, SeatPart = false, WalkSpeed = 16, MoveDirection = V(), FloorMaterial = Enum.Material.Concrete, CameraOffset = V() }) do h.p[k] = v end
	h.p.states = {}
	h.p.GetStateEnabled = function(_, s) return h.p.states[s.Name] ~= false end
	h.p.SetStateEnabled = function(_, s, on) h.p.states[s.Name] = on end
	h.Parent = c
	local r = part("HumanoidRootPart", pos, c)
	r.p.CFrame, r.p.Anchored = CFrame.lookAt(pos, pos + look), false
	p.p.Character, p.p.GetNetworkPing = c, function() return p.p.ping or 0.05 end
	for k, v in pairs(attributes or {}) do p:SetAttribute(k, v) end
	return p, r, h
end
local function put(p, pos, look)
	local r = p.Character.HumanoidRootPart
	r.p.Position, r.p.CFrame = pos, CFrame.lookAt(pos, pos + look)
end
local X, FAR = V(1, 0, 0), V(9000, 0, 0)

---------------------------------------------------------------------
if arg[3] == "server" then
	local PD = plainData()
	local holy, busy = false, {}
	loaded.HolyPlaces = { at = function() return holy end }
	loaded.Activities = { isBusy = function(p) return busy[p] == true end }
	loaded.Jail = { init = function() end, lock = function() end, bail = function() end }
	loaded.Luxe, loaded.Rob, loaded.Guns, loaded.OnFoot = {}, {}, {}, {}
	R.services.ServerStorage = { FindFirstChild = function() end }
	ctx.playerCars = Instance.new("Folder")
	local sent = {}
	remotes.Punch = { OnServerEvent = R.signal(), FireClient = function(_, to, who, what) sent[#sent + 1] = { to = to, who = who, what = what } end }
	local P, Punch = require("PunchData"), require("Punch")
	Punch.init(ctx)
	local function go(p, ...) remotes.Punch.OnServerEvent:Fire(p, ...) end
	-- one punch from rest: did b get it?
	local function hits(a, b, ...)
		R.run(3)
		go(a, ...)
		return b:GetAttribute("Punched") ~= nil
	end
	local kinds = { officer = { Officer = 1 }, wanted = { Wanted = 2 }, prisoner = { Lockup = 99999 }, citizen = {}, ["new officer"] = { Officer = 1, Guide = 2 }, ["new wanted"] = { Wanted = 1, Guide = 1 } }
	local may = { ["officer>wanted"] = 1, ["wanted>officer"] = 1, ["officer>prisoner"] = 1, ["prisoner>officer"] = 1 }
	local wrong, n = {}, 0
	for ka, aa in pairs(kinds) do
		for kb, ab in pairs(kinds) do
			local a, b = person(1, V(), X, aa), person(2, V(4, 0, 0), -X, ab)
			if hits(a, b) ~= (may[ka .. ">" .. kb] ~= nil) then wrong[#wrong + 1] = ka .. ">" .. kb end
			n = n + 1
			players = {}
		end
	end
	ok("who may hit whom: officer and wanted / locked up, nobody else, no first drive", #wrong == 0, n .. " pairs " .. table.concat(wrong, " "))

	local cop, copRoot, copHum = person(1, V(), X, { Officer = 1 })
	local rob, robRoot, robHum = person(2, V(5.5, 0, 0), -X, { Wanted = 3 })
	ok("range: 5.5 studs yes", hits(rob, cop))
	put(rob, V(6.8, 0, 0), -X)
	ok("range: 6.8 no", not hits(rob, cop))
	copRoot.p.AssemblyLinearVelocity = V(24, 0, 0)
	rob.p.ping = 0.2
	ok("...yes when they run and his ping is 200 ms", hits(rob, cop))
	rob.p.ping = 30
	put(rob, V(9.5, 0, 0), -X)
	ok("...never more than 3 studs of help, whatever the ping", not hits(rob, cop))
	rob.p.ping, copRoot.p.AssemblyLinearVelocity = 0.05, V()
	put(rob, V(4, 0, 0), X)
	ok("not behind his back", not hits(rob, cop))
	put(rob, V(4, 7, 0), -X)
	ok("not a floor higher", not hits(rob, cop))
	put(rob, V(4, 0, 0), -X)
	wall = 2
	ok("not through a wall", not hits(rob, cop))
	wall = nil
	put(rob, V(400, 0, 0), -X)
	ok("what his game sends is not looked at", not hits(rob, cop, cop, V(4, 0, 0), 999))
	put(rob, V(4, 0, 0), -X)
	for _, w in ipairs({ { "a gun out", function(on) rob:SetAttribute("Gun", on and "pistol" or nil) end }, { "in a seat", function(on) robHum.p.SeatPart = on and robRoot or false end },
		{ "no health", function(on) robHum.p.Health = on and 0 or 100 end }, { "near a holy place", function(on) holy = on end }, { "in a race", function(on) busy[rob] = on end } }) do
		w[2](true)
		local a = hits(rob, cop)
		w[2](false)
		ok("not with / while: " .. w[1], not a and hits(rob, cop))
	end

	-- speed
	local seer = person(3, V(60, 0, 0), X)
	local away = person(4, V(400, 0, 0), X)
	R.run(3)
	sent = {}
	for _ = 1, 100 do go(rob) R.run(0.1) end
	local seen, far = 0, 0
	for _, s in ipairs(sent) do if s.to == seer then seen = seen + 1 end if s.to == away then far = far + 1 end end
	ok("spam: 10 a second for 10 s is one per 0.45 s", seen >= 20 and seen <= 24, seen .. " punches")
	ok("one small message to those near, none to those far away", far == 0)
	sent = {}
	R.run(3)
	for _ = 1, 50 do go(rob) end
	ok("50 in one frame is one", #sent <= 6, #sent .. " messages")

	-- the push and the slow
	R.run(3)
	go(rob)
	local push = cop:GetAttribute("Punched")
	ok("push: 7 studs, away from the fist, flat", push and math.abs(push.Magnitude - 7) < 0.01 and push.X < -6.9 and push.Y == 0)
	R.run(0.5)
	local mid = cop:GetAttribute("Punched") ~= nil
	R.run(0.2)
	ok("the slow ends after 0.6 s", mid and cop:GetAttribute("Punched") == nil)
	local gang = { rob }
	for i = 11, 14 do gang[#gang + 1] = person(i, V(4, 0, i - 12.5), -X, { Wanted = 1 }) end
	R.run(3)
	local slow, pushes = 0, 0
	cop:GetAttributeChangedSignal("Punched"):Connect(function() if cop:GetAttribute("Punched") then pushes = pushes + 1 end end)
	for _ = 1, 200 do for _, g in ipairs(gang) do go(g) end R.run(0.1) if cop:GetAttribute("Punched") then slow = slow + 1 end end
	ok("five of them can't lock him: slow at most 40% of the time", slow > 40 and slow <= 80, slow / 2 .. "%")
	ok("...and pushed at most once in 1.5 s", pushes >= 10 and pushes <= 14, pushes .. " in 20 s")
	ok("nobody lost health", copHum.Health == 100 and robHum.Health == 100)

	-- the arrest, with the real server/Crime
	players = { cop, rob }
	local stars, busts = { [rob] = 3 }, 0
	ctx.jobs = { officerBusy = function() end, officerPay = function() end }
	local arrested
	require("Crime").init(ctx, { getWanted = function(p) return stars[p] or 0 end, officerSaw = function() end, bust = function() busts = busts + 1 arrested = R.now end })
	local function arrest(punch)
		put(cop, FAR, X)
		R.run(12)
		put(cop, V(), X)
		local t, b = R.now, busts
		while busts == b and R.now < t + 60 do if punch then go(rob) end R.run(0.1) end
		return R.now - t
	end
	local plain, fought = arrest(false), arrest(true)
	ok("a punch holds an arrest off, but not for ever", plain > 3.5 and plain < 4.8 and fought > plain + 1.4 and fought < plain + 5, string.format("%.1f s, %.1f s with punches", plain, fought))
	put(cop, FAR, X)
	R.run(12)
	put(cop, V(), X)
	R.run(2)
	local before = rob:GetAttribute("Catch")
	go(rob)
	local off = cop:GetAttribute("OffGuard")
	R.run(1.3)
	local during, still = rob:GetAttribute("Catch") or 0, cop:GetAttribute("OffGuard")
	R.run(0.4)
	ok("...for 1.5 s: the arrest runs back, then goes on", off and still and before and during < before and cop:GetAttribute("OffGuard") == nil, before .. " > " .. during)
	put(cop, FAR, X)
	R.run(12)
	put(cop, V(), X)
	go(cop)
	ok("an officer's punch slows the robber and breaks nothing", rob:GetAttribute("Punched") ~= nil and rob:GetAttribute("OffGuard") == nil)

	-- things
	players = { rob, seer }
	local box = part("Cover", V(1, 0, 0), workspace)
	tagged = { box }
	box:SetAttribute("Need", 3)
	local calls = {}
	Punch.onHit = function(p, thing, left) calls[#calls + 1] = { p, thing, left } end
	for _ = 1, 5 do R.run(1) go(rob) end
	ok("Punchable with Need 3: onHit(player, thing, 2 / 1 / 0), then never again", #calls == 3 and calls[1][1] == rob and calls[1][2] == box and calls[1][3] == 2 and calls[3][3] == 0 and box:GetAttribute("Hits") == 3, #calls .. " calls")
	box:SetAttribute("Hits", nil)
	Punch.onHit = function() return false end
	R.run(1) go(rob)
	ok("onHit says false: the punch doesn't count", (box:GetAttribute("Hits") or 0) == 0)
	Punch.onHit = nil
	R.run(1) go(rob)
	ok("nobody listens: it still counts", box:GetAttribute("Hits") == 1)
	box:SetAttribute("Need", nil) box:SetAttribute("Hits", nil)
	calls = {}
	Punch.onHit = function(_, _, left) calls[#calls + 1] = tostring(left) end
	for _ = 1, 6 do R.run(1) go(rob) end
	ok("no Need (a punching bag): every punch, for ever", #calls == 6 and calls[6] == "nil" and box:GetAttribute("Hits") == nil)
	box.p.Position, box.p.CFrame = V(-9, 0, 0), CFrame.new(V(-9, 0, 0))
	R.run(1) go(rob)
	ok("...not from 13 studs", #calls == 6)
	box.p.Position, box.p.CFrame, box.p.Size = V(-9, 0, 0), CFrame.new(V(-9, 0, 0)), V(16, 8, 1)
	R.run(1) go(rob)
	ok("...a wide one counts from its edge", #calls == 7)
	box.Parent = R.repl
	R.run(1) go(rob)
	ok("...a template outside the world doesn't", #calls == 7)

	-- off
	C.Punch, loaded.Punch, remotes.Punch = false, nil, nil
	require("Punch").init(ctx)
	ok("Config.Punch = false: no remote, nothing", remotes.Punch == nil)
	finish()
end

---------------------------------------------------------------------
-- the client
---------------------------------------------------------------------
local step = R.signal()
R.services.RunService.PreSimulation = step
R.services.RunService.IsServer = function() return false end
players = {}
local me, root, hum = person(1, V(), X, { Wanted = 2 })
R.services.Players.LocalPlayer = me
local gui = Instance.new("Folder")
gui.Name = "PlayerGui"
gui.Parent = me
local UIS = R.services.UserInputService
local shift = false
UIS.IsKeyDown = function() return shift end
R.cam.p.CameraType, R.cam.p.FieldOfView = Enum.CameraType.Custom, 70
local driving, cover, lock, holy, asked, doors, toasts, scared, bins, sounds = false, false, false, false, {}, 0, 0, 0, 0, {}
local pill
loaded.UI = { modalOpen = false, isTouch = true, toast = function() toasts = toasts + 1 end, setAction = function(t, k) pill = t and t .. k end, setOnFoot = function() end, setCameraLabel = function() end, isGarageOpen = function() return false end, setSpeedLines = function() end, setSprintButton = function() end }
loaded.Driving = { isDriving = function() return driving end, getSpeed = function() return 0 end, isEngineOn = function() return true end, attach = function() driving = true end, park = function() end, onDoorKey = function() doors = doors + 1 end }
loaded.Audio = { play = function(key, v) sounds[#sounds + 1] = key end, pickCustom = function() return true end, whoosh = function() end }
loaded.SoundPlay = { has = function() return false end, pitch = function() return 1 end }
loaded.LowEnd = { on = false }
loaded.Frame = { Connect = function(f) R.services.RunService.Heartbeat:Connect(f) end }
loaded.RobCards = { covered = function() return cover end, isLock = function() return lock end }
loaded.HolyPlaces = { at = function() return holy end }
loaded.YangonStreetLife = { scare = function() scared = scared + 1 end, punchBin = function() bins = bins + 1 end }
local WHITE = Color3.new(1, 1, 1)
local function make(class, props) local o = Instance.new(class) for k, v in pairs(props or {}) do if k ~= "Parent" then o[k] = v end end if props and props.Parent then o.Parent = props.Parent end return o end
loaded.PackKit = { WHITE = WHITE, new = make, piece = function(_, _, p, class) return make(class or "ImageLabel", p) end, icon = function(_, _, p) return make("ImageLabel", p) end, text = function(t, _, _, p) local o = make("TextLabel", p) o.Text = t return o end }
local terrain = Instance.new("Folder") terrain.Name = "Terrain" terrain.Parent = workspace
function M:Emit() end
local rawNew = Instance.new -- (particles and movers: any property)
Instance.new = function(c) local o = rawNew(c) if c == "ParticleEmitter" or c == "Attachment" or c == "LinearVelocity" then o.p._loose = true end return o end

local sent = 0
local wire = R.remote("Punch")
wire.p.FireServer = function(_, ...) assert(select("#", ...) == 0) sent = sent + 1 end
for _, n in ipairs({ "EnterCar", "RideCar" }) do R.remote(n, function() asked[#asked + 1] = n return true end) end
local pads = make("ScreenGui", { Name = "TouchDrive", Parent = gui })
local holder = make("Frame", { Name = "Holder", Size = UDim2.fromOffset(66, 66), Parent = pads })
make("ImageButton", { Name = "SprintButton", Parent = holder })

local P, OnFoot, Punch = require("PunchData"), require("OnFoot"), require("Punch")
OnFoot.init()
-- before Punch.init (as with the switch off): F is what it was
OnFoot.active = true
R.run(0.2)
local function key(k, processed) UIS.InputBegan:Fire({ KeyCode = Enum.KeyCode[k], UserInputType = Enum.UserInputType.Keyboard }, processed or false) end
key("F")
ok("switched off: F alone on foot does nothing", sent == 0 and #asked == 0)
C.Punch = false
Punch.init()
ok("Config.Punch = false: no key, no button", OnFoot.punch == nil and holder:FindFirstChild("PunchButton") == nil)
C.Punch = true
Punch.init()

local function press(k) R.run(1) local n = sent key(k or "F") return sent - n end
ok("F on foot: a punch", press() == 1 and #asked == 0)
shift = true
ok("Shift + F with no car near (running): a punch", press() == 1 and doors == 0)
shift = false
local yard = Instance.new("Folder") yard.Name = "PlayerCars" yard.Parent = workspace
local car = Instance.new("Model") car.Name = me.Name car.p.CFrame = CFrame.new(V(8, 0, 0)) car.Parent = yard
shift = true
ok("Shift + F beside your car: its doors", press() == 0 and doors == 1)
shift = false
ok("F with GET IN showing: in the car, no punch", press() == 0 and asked[1] == "EnterCar" and driving, pill)
ok("F in the car: no punch", press() == 0)
driving, OnFoot.active = false, true
car.Name = "Somebody"
car.p.CFrame = CFrame.new(V(3, 0, 0))
ok("F with RIDE showing: ride along, no punch", press() == 0 and asked[2] == "RideCar")
car.Parent = nil
local prompt = { KeyboardKeyCode = Enum.KeyCode.F }
R.services.ProximityPromptService.PromptShown:Fire(prompt)
ok("F while a prompt wants F: no punch", press() == 0)
R.services.ProximityPromptService.PromptHidden:Fire(prompt)
ok("...and again when it is gone", press() == 1)
loaded.UI.modalOpen = true
ok("F in a menu: nothing", press() == 0)
loaded.UI.modalOpen = false
ok("the pad's right trigger: a punch", press("ButtonR2") == 1)
me:SetAttribute("Gun", "pistol")
ok("...not with a gun out", press("ButtonR2") == 0 and press() == 0)
me:SetAttribute("Gun", nil)
for _, w in ipairs({ { "a card over the game", function(on) cover = on end }, { "a lock game", function(on) lock = on end }, { "a holy place", function(on) holy = on end }, { "a seat", function(on) hum.p.SeatPart = on and root or false end } }) do
	w[2](true)
	local n = press()
	w[2](false)
	ok("no punch: " .. w[1], n == 0)
end
ok("a holy place says why, once", toasts == 1)
R.run(1)
local n = sent
for _ = 1, 30 do key("F") R.run(0.1) end
ok("30 presses in 3 s: at most one per 0.45 s", sent - n >= 5 and sent - n <= 7, sent - n)

-- the phone's button
local b = holder:FindFirstChild("PunchButton")
ok("phone: the button hangs beside SPRINT", b ~= nil and b.Visible)
R.run(1)
n = sent
b.InputBegan:Fire({ UserInputType = Enum.UserInputType.Touch })
ok("...a finger down punches", sent == n + 1)
me:SetAttribute("Gun", "pistol")
local hid = not b.Visible
me:SetAttribute("Gun", nil)
ok("...hidden with a gun out (FIRE is there)", hid and b.Visible)
R.run(1)

-- turned to the officer beside him, not to a citizen
person(5, V(3, 0, -3), X, {})
person(6, V(3, 0, 3), X, { Officer = 1 })
press()
local look = root.CFrame.LookVector
ok("he turns to the one he may hit", look.Z > 0.6 and look.X > 0.6)
put(me, V(), X)
R.run(1)

-- sounds and street
sounds, scared, bins = {}, 0, 0
press() R.run(0.3)
ok("into the air: a swing, people near run, a bin is tried", #sounds == 1 and sounds[1] == "PunchSwing" and scared == 1 and bins == 1)
wall, sounds = 3, {}
press() R.run(0.3)
wall = nil
ok("a wooden wall sounds like wood", sounds[2] == "PunchWood", table.concat(sounds, " "))
local box = part("Cover", V(3, 0, 0), workspace, Enum.Material.Metal)
box.p._tags = { Punchable = true }
workspace.p.wallPart, wall, sounds = box, 3, {}
press()
wire.OnClientEvent:Fire(me, box)
R.run(0.2)
ok("a Punchable thing: once, on the server's word, and it gives a little", #sounds == 2 and sounds[2] == "PunchMetal" and math.abs(box.CFrame.Position.X - 3) < 0.3, table.concat(sounds, " "))
R.run(0.3)
ok("...and is back in its place", box.CFrame.Position.X == 3)
wall = nil

-- the move, R15 and R6: where the fist, the head and the feet are, on top of a walk
local A = CFrame.Angles
local function joint(c, class, name, from, c0) local j = rawNew(class) j.Name = name j.p.C0, j.p.Transform, j.p.from = c0, CFrame.identity, from if class == "AnimationConstraint" then j.p.Attachment0 = { CFrame = c0 } end j.Parent = c return j end
local T = CFrame.new
local BODIES = {
	R15 = { "Motor6D", { "Root", nil, T(0, 0, 0) }, { "Waist", "Root", T(0, 0.5, 0) }, { "Neck", "Waist", T(0, 1.2, 0) }, { "RightShoulder", "Waist", T(1.2, 0.8, 0) }, { "LeftShoulder", "Waist", T(-1.2, 0.8, 0) }, { "RightElbow", "RightShoulder", T(0, -0.9, 0) }, { "LeftElbow", "LeftShoulder", T(0, -0.9, 0) }, { "RightHip", "Root", T(0.5, -0.4, 0) }, { "LeftHip", "Root", T(-0.5, -0.4, 0) }, hand = V(0, -1, 0) },
	R6 = { "Motor6D", { "RootJoint", nil, A(-math.pi / 2, 0, math.pi) }, { "Neck", "RootJoint", T(0, 1, 0) * A(-math.pi / 2, 0, math.pi) }, { "Right Shoulder", "RootJoint", T(1, 0.5, 0) * A(0, math.pi / 2, 0) }, { "Left Shoulder", "RootJoint", T(-1, 0.5, 0) * A(0, -math.pi / 2, 0) }, { "Right Hip", "RootJoint", T(1, -1, 0) * A(0, math.pi / 2, 0) }, { "Left Hip", "RootJoint", T(-1, -1, 0) * A(0, -math.pi / 2, 0) }, hand = V(0, -1.6, 0) },
}
BODIES["R15 with the newer joints"] = { table.unpack(BODIES.R15) }
BODIES["R15 with the newer joints"][1], BODIES["R15 with the newer joints"].hand = "AnimationConstraint", BODIES.R15.hand
for name, body in pairs(BODIES) do
	local who = person(20, V(50, 0, 0), X, {})
	local c, j = who.Character, {}
	for i = 2, #body do local d = body[i] j[d[1]] = joint(c, body[1], d[1], d[2], d[3]) end
	-- a part's place in the root's own axes (a joint's C1 = the turn of its C0)
	local function place(n) local q = j[n] return (q.p.from and place(q.p.from) or CFrame.identity) * q.C0 * q.Transform * q.C0.Rotation:Inverse() end
	local function hand(side) local e = j[side .. "Elbow"] and side .. "Elbow" or j[side .. "Shoulder"] and side .. "Shoulder" or side .. " Shoulder" return place(e) * body.hand end
	local function walk(t) for n2, q in pairs(j) do q.p.Transform = A(0, 0, (n2:find("Hip") or n2:find("Shoulder")) and 0.4 * math.sin(t * 9) or 0) end end
	local function swing(animator)
		walk(0)
		wire.OnClientEvent:Fire(who, nil)
		local best, side, neck, jump, last = 0, nil, 1, 0, nil
		for i = 1, 24 do
			if animator then walk(i / 60) end
			step:Fire(1 / 60)
			for _, s in ipairs({ "Right", "Left" }) do
				local d = hand(s) - V(s == "Right" and 1.2 or -1.2, 0, 0)
				if -d.Z > best then best, side = -d.Z, s end
			end
			neck = math.min(neck, place("Neck").LookVector:Dot(V(0, 0, -1)))
			local h = hand("Right")
			if last then jump = math.max(jump, (h - last).Magnitude) end
			last = h
		end
		return best, side, neck, jump
	end
	local reach, first, neck, jump = swing(true)
	R.run(1)
	local _, second = swing(true)
	R.run(1)
	ok(name .. ": the fist goes out in front, right and left in turn, the head stays on him", reach > 1.9 and reach < 4 and first ~= second and neck > 0.95, string.format("%.1f studs, %s then %s, head %.2f, %.1f studs a frame", reach, first, second, neck, jump))
	-- far away the Animator doesn't write every frame: nothing may add up, and all is as before after it
	local far = swing(false)
	local same = true
	for n2, q in pairs(j) do local w = A(0, 0, 0) same = same and (q.Transform.XVector - w.XVector).Magnitude < 1e-6 and (q.Transform.ZVector - w.ZVector).Magnitude < 1e-6 and q.Transform.Position.Magnitude < 1e-6 end
	ok("..." .. "and leaves no trace", same and math.abs(far - reach) < 0.8, string.format("%.1f", far))
	R.run(1)
	table.remove(players)
end

-- pushed: how far, and never over an edge
local function shove(edge)
	put(me, V(), X)
	local floor = workspace.p.Raycast
	workspace.p.Raycast = function(_, from, d) if d.Y < -1 then return from.X < edge and { Position = from + d } or nil end end
	me:SetAttribute("Punched", V(7, 0, 0))
	local up = false
	for _ = 1, 60 do
		local mover
		for _, k in ipairs(root:GetDescendants()) do if k.ClassName == "LinearVelocity" then mover = k end end
		if mover then
			up = up or mover.MaxAxesForce.Y ~= 0 or mover.VectorVelocity.Y ~= 0
			local at = root.Position + mover.VectorVelocity * (1 / 60)
			root.p.Position = at
		end
		step:Fire(1 / 60)
	end
	me:SetAttribute("Punched", nil)
	workspace.p.Raycast = floor
	local left = #root:GetDescendants()
	return root.Position.X, up, left
end
local far, up, left = shove(1e9)
ok("pushed 7 studs, along the ground", math.abs(far - 7) < 0.6 and not up and left == 0, string.format("%.1f studs", far))
ok("...on his feet, and the states are as before", hum.p.states.FallingDown == true and hum.p.states.Ragdoll == true and hum.Health == 100)
local short = shove(4)
ok("...never over an edge 4 studs away", short < 4, string.format("%.1f studs", short))

-- slow meanwhile (client/Sprint)
put(me, V(), X)
R.run(0.3)
local walkSpeed = hum.WalkSpeed
me:SetAttribute("Punched", V(0, 0, 0))
R.run(0.3)
local slowed = hum.WalkSpeed
me:SetAttribute("Punched", nil)
R.run(0.3)
ok("half speed while it lasts, then the old speed", walkSpeed == 16 and slowed == 8 and hum.WalkSpeed == 16, walkSpeed .. " > " .. slowed .. " > " .. hum.WalkSpeed)
finish()
