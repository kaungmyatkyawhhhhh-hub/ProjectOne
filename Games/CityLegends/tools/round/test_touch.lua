-- test_touch.lua: a phone player on foot on a fake clock: the REAL client/UI, Sprint, OnFoot, Punch, GunsClient, RobCards, the goal under
-- the map and the prison card run on tools/ui_pack/roblox.lua. Plays the stick, the lock, the buttons; writes every state's screen as JSON
-- (test_touch.py measures and draws them). Started by test_touch.py. arg: 1 = converted modules, 2 = roblox.lua, 3 = out folder
local DIR, OUT = arg[1], arg[3]
local R = dofile(arg[2])
local function env(k) return tonumber(os.getenv(k)) end
local TAG, LANG, PHONE = os.getenv("TAG"), os.getenv("GAMELANG") or "en", os.getenv("PHONE") ~= "0"
local W, H, L, RI, B, TOP = env("W"), env("H"), env("L"), env("RI"), env("B"), 58 -- (the screen, the notch left and right, the home bar, Roblox's top bar)
R.width, R.height, R.inset = W, H, TOP
R.cam.p.ViewportSize = Vector2.new(W, H)
local bad, checks = 0, 0
local function ok(what, good, more)
	checks = checks + 1
	if not good then bad = bad + 1 print("FAIL  " .. TAG .. ": " .. what .. (more ~= nil and "  [" .. tostring(more) .. "]" or "")) end
end

---------------------------------------------------------------------
-- the stand-in learns: where things really are (UIScale, safe areas), Roblox's stick and jump button, render steps, who lies under a finger
---------------------------------------------------------------------
local mt = getmetatable(Instance.new("Frame"))
getmetatable(UDim2.new(0, 0, 0, 0)).__eq = function(a, b) return a.X.Scale == b.X.Scale and a.X.Offset == b.X.Offset and a.Y.Scale == b.Y.Scale and a.Y.Offset == b.Y.Offset end
local was = mt.__index
local function rect(o)
	local p = rawget(o, "p")
	if p.ClassName == "ScreenGui" then
		if p.ScreenInsets and p.ScreenInsets.Name == "None" then return 0, 0, W, H, 1 end
		local core = not p.IgnoreGuiInset
		return L, core and TOP or 0, W - L - RI, H - B - (core and TOP or 0), 1
	elseif not p.Parent or not was(o, "IsA")(o, "GuiObject") then return 0, 0, W, H, 1 end
	local x, y, w, h, k = rect(p.Parent)
	local s = o:FindFirstChildOfClass("UIScale")
	local own = k * (s and s.Scale or 1)
	local z, a, q = o.Size, o.AnchorPoint, o.Position
	-- (offsets grow with the scales over it, its own scale only its size)
	local nw = (z.X.Scale * w / k + z.X.Offset) * own
	local nh = (z.Y.Scale * h / k + z.Y.Offset) * own
	return x + q.X.Scale * w + q.X.Offset * k - a.X * nw, y + q.Y.Scale * h + q.Y.Offset * k - a.Y * nh, nw, nh, own
end
mt.__index = function(o, k)
	if k == "AbsoluteSize" or k == "AbsolutePosition" then
		local x, y, w, h = rect(o)
		return k == "AbsoluteSize" and Vector2.new(w, h) or Vector2.new(x, y)
	elseif k == "SeatPart" then return rawget(o, "p").SeatPart end
	return was(o, k)
end
R.gui.p.GetGuiObjectsAtPosition = function(_, x, y)
	local found = {}
	local function walk(o)
		for _, c in ipairs(o:GetChildren()) do
			local p = rawget(c, "p")
			if p.ClassName == "ScreenGui" then if c.Enabled ~= false then walk(c) end
			elseif c:IsA("GuiObject") and c.Visible then
				local a, b, w, h = rect(c)
				if x >= a and x <= a + w and y >= b and y <= b + h then found[#found + 1] = c end
				walk(c)
			end
		end
	end
	walk(R.gui)
	return found
end
local RS, UIS = R.services.RunService, R.services.UserInputService
UIS.TouchEnabled, UIS.KeyboardEnabled = PHONE, not PHONE
RS.PreSimulation = RS.RenderStepped
R.services.StarterPlayer = { CharacterWalkSpeed = 16 }
setmetatable(R.services, { __index = function() return Instance.new("Folder") end })
R.services.GuiService.MenuIsOpen = false
local bound = {}
RS.BindToRenderStep = function(_, name, _, f) assert(not bound[name], name .. " bound twice") bound[name] = f end
RS.UnbindFromRenderStep = function(_, name) assert(bound[name], name .. " was not bound") bound[name] = nil end

local newInstance = Instance.new -- (effects: any property)
Instance.new = function(c, parent)
	local o = newInstance(c, parent)
	if ({ ParticleEmitter = 1, Attachment = 1, PointLight = 1, Beam = 1 })[c] then o.p._loose = true end
	return o
end

local me = R.player
me.p.Name = "Me"
workspace.p._loose = true
local body = Instance.new("Model") body.p._loose = false body.Name = "Me" body.Parent = workspace me.p.Character = body
local hum, root = Instance.new("Humanoid"), Instance.new("Part")
hum.p._loose, root.p._loose = true, true
for k, v in pairs({ Health = 100, Sit = false, WalkSpeed = 16, MoveDirection = Vector3.new(0, 0, 0), FloorMaterial = Enum.Material.Concrete, CameraOffset = Vector3.new(0, 0, 0) }) do hum.p[k] = v end
root.Name, root.p.Position, root.p.Anchored, root.p.CFrame = "HumanoidRootPart", Vector3.new(0, 3, 0), false, R.any
hum.Parent, root.Parent = body, body
local cam = R.cam
cam.p.CameraType, cam.p.FieldOfView = Enum.CameraType.Custom, 70

-- Roblox's own controls in every frame: the thumb's way, or "stand still"; then what is bound after them
local finger = nil -- the touch on the stick
local start = nil
local jumped = 0
me.p.Move = function(_, v) hum.p.MoveDirection = v end
RS.RenderStepped:Connect(function()
	local d = finger and finger.Position - start
	me.p.Move(me, d and d.Magnitude > 2 and Vector3.new(d.X / d.Magnitude, 0, d.Y / d.Magnitude) or Vector3.new(0, 0, 0))
	for _, f in pairs(bound) do f(0.1) end
end)
-- its buttons (PlayerModule, Dec 2026: TouchJump on a small screen)
local function robloxPad()
	local g = Instance.new("ScreenGui") g.Name = "TouchGui"
	local f = Instance.new("Frame", g) f.Name, f.Size, f.BackgroundTransparency = "TouchControlFrame", UDim2.fromScale(1, 1), 1
	g.Parent = R.gui
	return g, f
end
local function robloxPlaces(j) j.Size = UDim2.fromOffset(70, 70) j.Position = UDim2.new(1, -95, 1, -90) end
local function robloxJump(g, f)
	local j = Instance.new("ImageButton") j.Name, j.BackgroundTransparency = "JumpButton", 1
	robloxPlaces(j) j.Parent = f
	g.DescendantAdded:Fire(j)
	return j
end

---------------------------------------------------------------------
-- the modules
---------------------------------------------------------------------
local silent = setmetatable({}, { __index = function(_, k) if type(k) == "string" and k:sub(1, 2) == "on" then return nil end return function() end end })
local sounds, driving = {}, false
local mods = {
	Audio = setmetatable({ stationName = function() return "City FM" end, play = function(k) sounds[#sounds + 1] = k return { Stop = function() end } end, ui = function(k) sounds[#sounds + 1] = "UI" .. k end, click = function() sounds[#sounds + 1] = "click" end }, getmetatable(silent)),
	SoundPlay = setmetatable({ has = function() return false end, pitch = function() return 1 end }, getmetatable(silent)),
	Driving = setmetatable({ cameraMode = "Chase", isDriving = function() return driving end, getSpeed = function() return 0 end, isEngineOn = function() return true end, attach = function() driving = true end, camFx = { shake = 1, head = 1, blur = true, fov = 80, speed = true }, keys = {} }, getmetatable(silent)),
	HolyPlaces = { at = function() return false end }, LowEnd = { on = true }, YangonStreetLife = { scare = function() end, punchBin = function() end },
	Frame = { Connect = function(f) return RS.RenderStepped:Connect(f) end }, Activities = silent, ActivityData = { dispatch = {}, races = {} },
}
for _, n in ipairs({ "CarSkin", "CarBuilder", "WorldFx", "Minimap", "CameraLook", "Police", "HousingClient", "DayCycle", "PhotoMode", "Traffic", "Pedestrians", "MainMenu", "HandGames", "PrisonBits", "ToolFx" }) do mods[n] = silent end
local DOOR = { JailClient = "JailClient.t = { card = function() card = buildCard() card.Visible = true timeText.Text = 'OUT IN 1:24' hintText.Text = 'Find the drain, the cable or the truck' bailText.Text = 'PAY BAIL $4,000' return card end }" }
function require(name)
	if mods[name] ~= nil then return mods[name] end
	local f = io.open(DIR .. "/" .. name .. ".lua")
	if not f then mods[name] = silent return silent end
	local text = f:read("a") f:close()
	if DOOR[name] then local at = select(2, text:find(".*\nreturn ")) text = text:sub(1, at - 7) .. DOOR[name] .. "\n" .. text:sub(at - 6) end
	local keep = script
	script = { Parent = keep.Parent, Name = name, WaitForChild = keep.WaitForChild, FindFirstChild = keep.FindFirstChild }
	mods[name] = assert(load(text, "@" .. name .. ".lua"))()
	script = keep
	return mods[name]
end
local Strings = require("Strings")
Strings.setLang(LANG)
local Pack = require("PackKit")
Pack.flat = true
for k, v in pairs({ sheet = "ui_glass", icons = "ui_glyphs1", icons2 = "ui_glyphs2", icons3 = "ui_glyphs3", icons4 = "ui_glyphs4", mat = "ui_mat", window = "ui_window", dots = "ui_dots", dialFace = "ui_dial_face" }) do Pack.IDS[k] = v end
local C = require("Config")
C.activeMap = function() return "Yangon" end
C.Guns, C.Punch = { On = true }, true

-- the server
local asked = {}
R.remote("GunCall", function(what, a)
	asked[#asked + 1] = what .. (a and ":" .. tostring(a) or "")
	return true
end)
local shots, punches = 0, 0
R.remote("GunShot").p.FireServer = function() shots = shots + 1 end
R.remote("GunPush") R.remote("GunFx")
R.remote("Punch").p.FireServer = function() punches = punches + 1 end
R.remote("GoalsCall", function() return { done = 12, total = 33, next = { text = "Get a medal at a speed trap", have = 0, need = 1, cash = 1200 }, path = {}, tasks = {}, tasksIn = 30000, streak = { day = 3, readyIn = 0, rewards = { 4000, 8000, 12000, 16000, 20000, 25000, "car" } } } end)
for _, n in ipairs({ "GoalsPush", "JailCall", "JailPush" }) do R.remote(n) end
for _, n in ipairs({ "EnterCar", "RideCar", "ExitCar" }) do R.remote(n, function() asked[#asked + 1] = n return true end) end

local UI = require("UI")
local mm = Instance.new("ScreenGui") mm.Name, mm.IgnoreGuiInset, mm.DisplayOrder = "Minimap", true, 9 mm.Parent = R.gui
UI.init()
local k = Pack.scaleNow()
local touch = UI.isTouch
do -- (Minimap.lua's layout; the map itself is the real city)
	local size, edge = (touch and 96 or 218) * k, (touch and 14 or 36) * k
	mm:SetAttribute("Bottom", edge + size)
	local disc = Pack.new("Frame", { Name = "Map", BackgroundColor3 = Color3.fromRGB(16, 20, 28), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -edge, 0, edge), Size = UDim2.fromOffset(size, size), Parent = mm })
	Pack.new("UICorner", { CornerRadius = UDim.new(0.5, 0), Parent = disc })
	Pack.piece("rim", nil, { Size = UDim2.fromScale(1, 1), Parent = disc })
end
UI.showHud(true) UI.setCash(50011100, true) UI.setProgress(61, 610, 1000) UI.setStreak(3, "$12,000", 0)
UI.setCarHud({ letter = "R", pi = 874, level = 7, xp = 30, need = 100 })
require("GoalsClient").init()
local OnFoot, Sprint, Punch, Guns, Cards = require("OnFoot"), require("Sprint"), require("Punch"), require("GunsClient"), require("RobCards")
OnFoot.init()
OnFoot.footMode()
Punch.init()
local padGui, padFrame, jump
if touch then padGui, padFrame = robloxPad() jump = robloxJump(padGui, padFrame) end
Guns.init()
-- Roblox's own item bar (its BackpackScript, 1 Jan 2027): squares of 60 with 5 between them, 5 over the bottom edge, in the middle; on a
-- screen under 1024 only 3, the rest behind the little arrow. It hides with SetCoreGuiEnabled
local itemsOn = true
R.services.StarterGui.GetCoreGuiEnabled = function() return itemsOn end
R.services.StarterGui.SetCoreGuiEnabled = function(_, _, on) itemsOn = on end
local hot = Instance.new("ScreenGui") hot.Name, hot.DisplayOrder = "RobloxHotbar", 20 hot.Parent = R.gui
local hotIds = {}
R.services.RunService.RenderStepped:Connect(function()
	local ids = {}
	for id in (itemsOn and me:GetAttribute("GunBag") or ""):gmatch("[^,]+") do if #ids < (touch and 3 or 10) then ids[#ids + 1] = id end end
	if table.concat(ids, ",") == table.concat(hotIds, ",") then return end
	hotIds = ids hot:ClearAllChildren()
	for i, id in ipairs(ids) do
		local b = Instance.new("ImageButton") b.Name, b.Image = "Slot" .. i, require("GunData").Icons[id]
		b.BackgroundColor3, b.BackgroundTransparency = Color3.fromRGB(30, 32, 36), 0.4
		b.Size = UDim2.fromOffset(60, 60) b.Position = UDim2.new(0.5, (i - 1 - #ids / 2) * 65 + 2, 1, -65) b.Parent = hot
		b.Activated:Connect(function() me:SetAttribute("Gun", me:GetAttribute("Gun") ~= id and id or nil) end)
	end
end)
R.run(3)

local cars = Instance.new("Folder") cars.Name = "PlayerCars" cars.Parent = workspace
local car = Instance.new("Model") car.Name = "Me" car.p._loose = false
car.p.GetPivot = function() return { Position = Vector3.new(6, 0, 0) } end
local function atCar(on) car.Parent = on and cars or nil R.run(0.5) end
local function find(n) return R.gui:FindFirstChild(n, true) end
local function shown(n)
	local o = type(n) == "string" and find(n) or n
	if type(o) ~= "table" then return false end
	while o and rawget(o, "p").ClassName ~= "ScreenGui" do if o.Visible == false then return false end o = o.Parent end
	return o ~= nil and o.Enabled ~= false
end
local function page(name)
	local f = assert(io.open(OUT .. "/" .. TAG .. "_" .. LANG .. "_" .. name .. ".json", "w"))
	f:write(R.json(R.gui, LANG == "my" and Strings.tr or nil))
	f:close()
end
local function newTouch(x, y) return { UserInputType = Enum.UserInputType.Touch, UserInputState = Enum.UserInputState.Begin, KeyCode = Enum.KeyCode.Unknown, Position = Vector2.new(x, y) } end
local function heard(n) for _, s in ipairs(sounds) do if s == n then return true end end return false end

---------------------------------------------------------------------
if not touch then -- a keyboard: everything as it was
	ok("no phone buttons", UI.footPad == nil and find("PunchButton") == nil and find("RunLock") == nil)
	atCar(true)
	ok("GET IN with its key where it was", shown("ActionPill") and find("ActionPill").Text ~= nil and find("GetIn") == nil)
	atCar(false)
	me:SetAttribute("GunBag", "kite,monsoon") R.run(0.6)
	me:SetAttribute("Gun", "kite") R.run(0.6)
	ok("the item bar, and the bullets beside the mouse; no FIRE button", shown("Slot1") and shown("Slot2") and shown("Bullets") and find("Bullets").Text == "8" and not shown("FireButton"))
	me:SetAttribute("Gun", nil) R.run(0.6)
	ok("put away: no bullets", not shown("Bullets"))
	start, finger = Vector2.new(0, 0), { Position = Vector2.new(0, -20) } -- (W held)
	R.run(1) ok("walks", Sprint.k < 0.05)
	UIS.InputBegan:Fire({ KeyCode = Enum.KeyCode.LeftShift, UserInputType = Enum.UserInputType.Keyboard }, false) R.run(1)
	ok("Shift: runs", Sprint.k > 0.9)
	UIS.InputEnded:Fire({ KeyCode = Enum.KeyCode.LeftShift, UserInputType = Enum.UserInputType.Keyboard }, false) R.run(1.5)
	ok("let go: walks", Sprint.k < 0.05)
	UIS.InputBegan:Fire({ KeyCode = Enum.KeyCode.ButtonL3, UserInputType = Enum.UserInputType.Gamepad1 }, false) R.run(1)
	ok("the pad's L3: runs", Sprint.k > 0.9)
	print(string.format("%s: %d checks, %d wrong", TAG, checks, bad))
	os.exit(bad == 0 and 0 or 1, true)
end

---------------------------------------------------------------------
-- the run on the stick
---------------------------------------------------------------------
local homeX, homeY = L + 66, H - B - 56 -- (where Roblox draws the stick before the first touch)
local function down(x, y)
	finger = newTouch(x or homeX, y or homeY)
	start = finger.Position
	UIS.InputBegan:Fire(finger, true) R.run(0.1)
end
local function slide(dx, dy) finger.Position = start + Vector2.new(dx * k, dy * k) UIS.InputChanged:Fire(finger, true) end
local function up() local f = finger f.UserInputState = Enum.UserInputState.End finger = nil UIS.InputEnded:Fire(f, true) end
local function lit() local m = find("RunLock") return shown(m) and m:FindFirstChild("Glow").Visible end
local function runs() return Sprint.k > 0.9 end
local function still() return Sprint.k < 0.05 and hum.p.MoveDirection.Magnitude < 0.05 and next(bound) == nil and not shown("RunLock") end
down() slide(0, -30) R.run(1)
ok("the stick to its end: he walks", not runs() and hum.p.MoveDirection.Magnitude > 0.9 and not shown("RunLock"))
slide(0, -60) R.run(1)
ok("...pushed on: he runs, the lock shows, not lit", runs() and shown("RunLock") and not lit())
page("run")
slide(0, -45) R.run(0.5) ok("...a little back: still runs (no flicker at the edge)", runs())
slide(0, -30) R.run(1.5) ok("...back: he walks", not runs() and Sprint.k < 0.05 and not shown("RunLock"))
slide(0, -60) R.run(1) up() R.run(1.5) ok("let go before the lock: he stops", still())
for _, way in ipairs({ { 60, 0, "right" }, { -50, -30, "left" }, { 0, 58, "toward the camera" } }) do
	down() slide(way[1], way[2]) R.run(1)
	local mark = shown("RunLock")
	up() R.run(1.5) ok("runs " .. way[3] .. " too, without a lock", not mark and still())
end
local function lock()
	sounds = {}
	down() slide(0, -60) R.run(0.3) slide(3, -104) R.run(0.3)
	local on = lit()
	up() R.run(2)
	return on
end
ok("slid on: the lock lights up", lock())
ok("...let go: he runs by himself, straight ahead", runs() and hum.p.MoveDirection.Z == -1 and next(bound) ~= nil and lit())
ok("...with one sound", heard("UITab"))
page("locked")
R.run(5) ok("...and goes on", runs())
UIS.InputBegan:Fire(newTouch(W - RI - 200, H * 0.4), false) R.run(0.3) ok("a finger that looks around: he runs on", runs() and next(bound) ~= nil)
down() R.run(1) ok("the stick touched again: he stops", next(bound) == nil and not runs() and not shown("RunLock")) up()
R.run(1)
local HUDVISIBLE = find("HUD")
for _, c in ipairs({
	{ "stun gun or handcuffs", function(on) me:SetAttribute("Slow", on and 0.01 or nil) end },
	{ "a menu", function(on) UI.modalOpen = on end },
	{ "Roblox's menu", function(on) R.services.GuiService.MenuIsOpen = on end },
	{ "in the car", function(on) driving = on UI.setOnFoot(not on) end },
	{ "a screen that freezes him", function(on) hum.p.WalkSpeed = on and 0 or 16 end },
	{ "another camera", function(on) cam.p.CameraType = on and Enum.CameraType.Scriptable or Enum.CameraType.Custom end },
	{ "knocked out", function(on) hum.p.Health = on and 0 or 100 end },
	{ "a hand game", function(on) find("Pills").Visible = not on end },
	{ "the HUD away", function(on) UI.showHud(not on) end },
	{ "a new body", function(on) if on then me.CharacterAdded:Fire(body) end end },
}) do
	lock()
	local ran = runs()
	c[2](true) R.run(0.3)
	local free = next(bound) == nil
	c[2](false) R.run(2)
	ok("the lock lets go: " .. c[1], ran and free and still(), (ran and "ran" or "never ran") .. (free and "" or ", held on"))
end
-- a high thumb: the lock stands beside the money and the level, not on them
down(L + 0.2 * (W - L - RI), H * 0.62) slide(0, -64) R.run(0.5) page("runhigh") up() R.run(1.5)
-- on Roblox's item bar in the stick's field: a press, not a step
me:SetAttribute("GunBag", "kite,monsoon,cicada,padauk") R.run(0.6)
lock()
local s = find("Slot1")
local at, size = s.AbsolutePosition, s.AbsoluteSize
UIS.InputBegan:Fire(newTouch(at.X + size.X / 2, at.Y + size.Y / 2), true) R.run(0.3)
ok("an item pressed while locked: he runs on", next(bound) ~= nil and runs())
down() up() R.run(1.5)
me:SetAttribute("GunBag", nil) R.run(0.6)

---------------------------------------------------------------------
-- the buttons
---------------------------------------------------------------------
local turned = Vector2.new(0, 0)
UI.turnCamera = function(d) turned = turned + d end
local function drag(name, dx, dy)
	local b = find(name)
	local t = newTouch(b.AbsolutePosition.X + 5, b.AbsolutePosition.Y + 5)
	b.InputBegan:Fire(t) UIS.InputBegan:Fire(t, true) R.run(0.2)
	turned = Vector2.new(0, 0)
	for i = 1, 5 do t.Position = t.Position + Vector2.new(dx / 5, dy / 5) UIS.InputChanged:Fire(t, true) R.run(0.1) end
	local got = turned
	UIS.InputEnded:Fire(t, true) R.run(0.2)
	t.Position = t.Position + Vector2.new(50, 0) UIS.InputChanged:Fire(t, true)
	return got, turned.X == got.X
end
page("foot")
ok("empty hands: PUNCH, JUMP; no GET IN, no RELOAD, no items, no old tiles", shown("PunchButton") and shown(jump) and not shown("GetIn") and not shown("ReloadButton") and not shown("Slot1") and not shown("ActionPill") and find("SprintButton") == nil)
local got, stops = drag("PunchButton", 50, -20)
ok("PUNCH hits, the same finger turns the camera", punches == 1 and got.X >= 39 and got.Y <= -15 and stops, got.X .. ", " .. got.Y)

-- JUMP: Roblox's own, moved back whenever Roblox moves it, dressed again when it is new
local jx, jy, jw = rect(jump)
ok("JUMP wears our look", jump:FindFirstChild("Disc") ~= nil and jump.ImageTransparency == 1)
robloxPlaces(jump) local x2, y2 = rect(jump)
ok("Roblox puts JUMP back: it comes to its place again", x2 == jx and y2 == jy and jw >= 55, jw)
jump.ImageRectOffset = Vector2.new(146, 146) local dark = jump.Disc.BackgroundColor3.R < 0.7
jump.ImageRectOffset = Vector2.new(1, 146) ok("JUMP pressed: darker", dark and jump.Disc.BackgroundColor3.R == 1)
padGui:Destroy() padGui, padFrame = robloxPad() R.run(0.2) jump = robloxJump(padGui, padFrame) R.run(0.2) x2, y2 = rect(jump)
ok("a new JUMP is dressed and placed too", jump:FindFirstChild("Disc") ~= nil and x2 == jx and y2 == jy)

atCar(true)
ok("at his car: GET IN", shown("GetIn") and find("GetIn").Word.Text == "GET IN" and not shown("ActionPill"))
page("car")
sounds = {} asked = {}
find("GetIn").Activated:Fire() R.run(0.3)
ok("...pressed: in the car, with its click; the round buttons go", asked[1] == "EnterCar" and heard("click") and not shown("GetIn") and not shown("PunchButton"))
UI.setAction("GET OUT", "F") ok("in the car GET OUT stands where it was", shown("ActionPill"))
driving = false OnFoot.footMode() atCar(false)
hum.p.SeatPart = { Name = "RideSeat1" } hum.p.WalkSpeed = 0 R.run(0.4)
ok("riding along: GET OUT is there, PUNCH is not", shown("GetIn") and find("GetIn").Word.Text == "GET OUT" and not shown("PunchButton"))
page("ride")
hum.p.SeatPart, hum.p.WalkSpeed = nil, 16 R.run(0.4)

me:SetAttribute("GunBag", "kite") R.run(0.6)
ok("one gun put away: the item bar, and PUNCH", shown("Slot1") and find("Slot2") == nil and shown("PunchButton") and not shown("FireButton"))
page("gun1away")
find("Slot1").Activated:Fire() R.run(0.6)
ok("...one tap: out, FIRE instead of PUNCH", me:GetAttribute("Gun") == "kite" and shown("FireButton") and not shown("PunchButton") and find("FireButton").Word.Text == "FIRE")
ok("no RELOAD while the server doesn't know it", not shown("ReloadButton"))
page("gun1")
shots = 0
got, stops = drag("FireButton", -40, 25)
ok("the thumb holds FIRE and aims", shots >= 1 and got.X <= -39 and got.Y >= 24 and stops, shots .. " shots, " .. got.X .. ", " .. got.Y)
R.run(1) local n = shots R.run(1) ok("...let go: no more shots", shots == n)
workspace:SetAttribute("GunReload", true) R.run(0.5)
ok("RELOAD with a gun out", shown("ReloadButton"))
local left = tonumber(find("Bullets").Text)
asked = {} sounds = {}
find("ReloadButton").Activated:Fire() R.run(0.2)
ok("...asks the server, says so", asked[1] == "reload:kite" and heard("UITab") and find("Bullets").Text == "...", left .. " left, " .. find("Bullets").Text)
R.run(3) ok("...a full magazine", tonumber(find("Bullets").Text) > left)
asked = {} find("ReloadButton").Activated:Fire() R.run(0.2) ok("...full: nothing to ask", #asked == 0)

me:SetAttribute("Officer", 1) me:SetAttribute("Gun", nil) me:SetAttribute("GunBag", "cuffs,kite,stungun,monsoon") R.run(0.6)
page("four")
local function out(i, word, load)
	find("Slot" .. i).Activated:Fire() R.run(0.6)
	ok("slot " .. i .. ", one tap: " .. word, shown("FireButton") and find("FireButton").Word.Text == word and shown("ReloadButton") == load and not shown("PunchButton"), find("FireButton").Word.Text)
end
out(3, "ZAP", false) page("zap")
out(1, "CUFF", false) page("cuffs")
atCar(true)
out(2, "FIRE", true) page("full")
atCar(false)
-- the prison: no guns; his fists stay (the ways out need them)
me:SetAttribute("Officer", nil) me:SetAttribute("GunBag", nil) me:SetAttribute("Gun", nil) me:SetAttribute("Lockup", 90)
local card = require("JailClient").t.card()
R.run(0.6)
ok("in prison: PUNCH and JUMP, no gun, no bar", shown("PunchButton") and shown(jump) and not shown("Slot1") and not shown("FireButton"))
page("prison")
card.Visible = false me:SetAttribute("Lockup", nil)
-- a job's lock card and a hand game: nothing of ours under them
me:SetAttribute("GunBag", "kite,monsoon") me:SetAttribute("Gun", "kite") atCar(true)
Cards.lock({ k = 1, n = 3, t0 = os.clock(), zone = 0.5, half = 0.1, sweep = 2 }, function() end) R.run(0.6)
ok("the lock card: our buttons are away", not shown("FireButton") and not shown("Slot1") and not shown("GetIn") and not shown("ReloadButton") and not shown("PunchButton"))
page("lockcard")
print(string.format("%s: %d checks, %d wrong", TAG, checks, bad))
os.exit(bad == 0 and 0 or 1, true)
