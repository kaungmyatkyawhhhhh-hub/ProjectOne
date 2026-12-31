-- test_client.lua: the player's own side of the guns on a fake clock (client/GunsClient, GunShop, ToolFx, all real; the server and Roblox's
-- own item bar are stand-ins). Started by test_guns.py. arg: 1 = folder of converted files, 2 = roblox.lua; PHONE=1: a phone
local DIR = arg[1]
local R = dofile(arg[2])
local PHONE = os.getenv("PHONE") == "1"
R.width, R.height, R.inset = PHONE and 667 or 1366, PHONE and 375 or 768, 58
R.cam.p.ViewportSize = Vector2.new(R.width, R.height)
local bad, checks = 0, 0
local function check(ok, what) checks = checks + 1 if not ok then bad = bad + 1 print("FAIL  " .. what) end end
local UIS = R.services.UserInputService
UIS.TouchEnabled, UIS.KeyboardEnabled = PHONE, not PHONE
workspace.p._loose = true
R.cam.p.CFrame = setmetatable({}, { __index = function(_, k) if k == "Position" then return Vector3.new(0, 5, 12) elseif k == "LookVector" then return Vector3.new(0, 0, -1) end end, __mul = function(a) return a end })
rawset(R.cam.p, "ViewportPointToRay", function() return { Origin = Vector3.new(0, 5, 12), Direction = Vector3.new(0, 0, -1) } end)
local me = R.player
local silent = setmetatable({}, { __index = function(_, k) if type(k) == "string" and k:sub(1, 2) == "on" then return nil end return function() end end })
local sounds, toasts, sent = {}, {}, {}
local function played(k) for _, s in ipairs(sounds) do if s == k then return true end end return false end
local foot, driving = { active = true }, false
local mods = {
	Audio = setmetatable({ stationName = function() return "City FM" end, play = function(k) sounds[#sounds + 1] = k return { Stop = function() sounds[#sounds + 1] = k .. " stops" end } end, ui = function(k) sounds[#sounds + 1] = "UI" .. k end }, getmetatable(silent)),
	SoundPlay = setmetatable({ has = function() return false end, pitch = function() return 1 end }, getmetatable(silent)),
	Driving = setmetatable({ isDriving = function() return driving end }, getmetatable(silent)), OnFoot = foot,
	RobCards = { covered = function() return false end, isLock = function() return false end }, YangonStreetLife = { scare = function() end },
	HolyPlaces = { at = function() return false end },
	Frame = { Connect = function(f) return R.services.RunService.RenderStepped:Connect(f) end },
}
for _, n in ipairs({ "CarSkin", "CarBuilder", "WorldFx", "Minimap", "Activities", "CameraLook", "Police", "HousingClient", "DayCycle", "PhotoMode", "Traffic", "Pedestrians", "MainMenu" }) do mods[n] = silent end
function require(name)
	if mods[name] ~= nil then return mods[name] end
	local f = io.open(DIR .. "/" .. name .. ".lua")
	if not f then mods[name] = silent return silent end
	local text = f:read("a") f:close()
	local keep = script
	script = { Parent = keep.Parent, Name = name, WaitForChild = keep.WaitForChild, FindFirstChild = keep.FindFirstChild }
	mods[name] = assert(load(text, "@" .. name .. ".lua"))()
	script = keep
	return mods[name]
end
local C = require("Config")
C.activeMap = function() return "Yangon" end
C.Guns = { On = true }
local G, UI = require("GunData"), require("UI")
require("PackKit").flat = true -- (no camera here)
UI.init()
UI.toast = function(s) toasts[#toasts + 1] = s end
UI.popup = function() end
local money = 50000
UI.getCash = function() return money end
-- the body
local root = Instance.new("Part") root.Name = "HumanoidRootPart" root.p.Position = Vector3.new(0, 3, 0)
local body = Instance.new("Model") body.p._loose = false body.Name = "Me" root.Parent = body me.p.Character = body

-- effects: the stand-in doesn't know their properties
local newInstance = Instance.new
Instance.new = function(c, parent)
	local o = newInstance(c, parent)
	if c == "ParticleEmitter" or c == "Beam" or c == "WeldConstraint" or c == "Attachment" or c == "PointLight" or c == "Tool" then o.p._loose = true end
	return o
end
R.services.RunService.PreSimulation = R.services.RunService.RenderStepped
local bent = 0
FRAME = setmetatable({ ToObjectSpace = function(a) return a end, Inverse = function(a) return a end, Lerp = function(a) bent = bent + 1 return a end }, { __mul = function(a) return a end })
for _, n in ipairs({ "LeftShoulder", "RightShoulder" }) do
	local j = newInstance("Motor6D", body) j.Name = n j.p._loose = true j.p.C0 = { Rotation = FRAME } j.p.Transform = FRAME
end
-- the tool in his hand, with the pieces of the 3D kit
local tool
local function hand(id)
	if tool then tool:Destroy() tool = nil end
	if not id then return end
	tool = Instance.new("Tool") tool.p._loose = false
	tool.p.Grip = setmetatable({}, { __index = function() return Vector3.new(0, 0, 1) end })
	local h = Instance.new("Part", tool) h.Name = "Handle" h.p.Position = Vector3.new(0, 3, 0)
	Instance.new("Attachment", h).Name = "Muzzle"
	Instance.new("Part", h).Name = "Flash"
	if id == "monsoon" then Instance.new("Part", h).Name = "ShotgunPump" end
	for _, d in ipairs(tool:GetDescendants()) do if d.p.ClassName == "Part" then d.p.CFrame = FRAME end end
	tool.Parent = body
end

-- the server
local answers = {}
local function server(what, a)
	answers[#answers + 1] = what .. (a and ":" .. tostring(a) or "")
	if what == "pick" then hand(a) me:SetAttribute("Gun", a) return { ok = true, out = true }
	elseif what == "all" then return { ok = true } end
end
R.remote("GunCall", server) local shot = R.remote("GunShot") R.remote("GunPush") R.remote("GunFx")
shot.p.FireServer = function(_, d) sent[#sent + 1] = d end
local function last() return answers[#answers] end
-- Roblox's item bar: shown or not; use(id) = he presses a slot (nil: puts it away), and the server says yes
local shows = true
local dealer = R.services.StarterGui
dealer.GetCoreGuiEnabled = function() return shows end
dealer.SetCoreGuiEnabled = function(_, _, on) shows = on end
local function use(id) hand(id) me:SetAttribute("Gun", id) R.run(0.4) end
local function count() return R.gui:FindFirstChild("Bullets", true) end
local function hold(on)
	if PHONE then
		local b = R.gui:FindFirstChild("FireButton", true)
		local input = { UserInputType = Enum.UserInputType.Touch, Position = Vector2.new(1, 1) }
		if on then hold_ = input b.InputBegan:Fire(input) else UIS.InputEnded:Fire(hold_) end
	else (on and UIS.InputBegan or UIS.InputEnded):Fire({ KeyCode = Enum.KeyCode.Unknown, UserInputType = Enum.UserInputType.MouseButton1, Position = Vector2.new(1, 1) }, false) end
end
require("GunsClient").init()
R.run(1)
check(shows and count() == nil, "he carries nothing: nothing built, Roblox's bar left alone")

workspace:SetAttribute("GunReload", true)
me:SetAttribute("GunBag", "cuffs,kite") me:SetAttribute("Officer", 1) R.run(0.5)
check(shows, "on foot: the item bar shows")
sounds = {} use("kite") check(played("GunDraw") and count().Visible and count().Text == "8", "out: its sound and its bullets")
if PHONE then check(count().Parent.Name == "FireButton" and R.gui:FindFirstChild("ReloadButton", true).Visible, "phone: they stand in FIRE, RELOAD beside it") end
sounds = {} use("cuffs") check(played("CuffsDraw") and not count().Visible, "handcuffs: their sound, no bullets")
sounds = {} use(nil) check(played("GunDraw") and not count().Visible, "away: a sound, no bullets")
local n
mods.RobCards.covered = function() return true end R.run(0.5) check(not shows, "a window open: no item bar")
mods.RobCards.covered = function() return false end R.run(0.5) check(shows, "...closed: back")
shows = false R.run(0.5) check(shows, "another page switched it off and forgot it: back")
driving, foot.active = true, false R.run(0.5) check(not shows, "in the car: no item bar")
shows = true R.run(0.5) check(not shows, "the dealer's page switches it on again: off") driving, foot.active = false, true R.run(0.5) check(shows, "on foot again")
mods.HolyPlaces.at = function() return true end R.run(0.5) check(not shows, "near a pagoda: no item bar") mods.HolyPlaces.at = function() return false end R.run(0.5)
me:SetAttribute("GunBag", "cuffs,kite,stungun,monsoon") R.run(0.3)

-- firing: the stun gun once, then it counts down; the handcuffs once per press
use("stungun") sent, sounds = {}, {}
hold(true) R.run(1) hold(false)
check(#sent == 1 and played("StunShot") and played("StunLoad"), "stun gun held for 1 s: one shot, " .. #sent)
local word = count()
check(word.Visible and tonumber(word.Text) and tonumber(word.Text) >= 5, "...its seconds: " .. word.Text)
R.run(6) check(not word.Visible and played("StunReady"), "...loaded again, with its sound")
use("cuffs") sent, toasts = {}, {}
hold(true) R.run(1) hold(false)
check(#sent == 0 and #toasts == 1 and toasts[1] == "Get closer first", "handcuffs, nobody there: one word, " .. #toasts)
use("kite") sent = {}
hold(true) R.run(1.05) hold(false)
check(#sent >= 3 and #sent <= 4, "the Kite held for a second: " .. #sent)
check(tonumber(count().Text) == 8 - #sent, "...and that many bullets less: " .. count().Text)
use(nil)

-- side changes, and an arrest
me:SetAttribute("Officer", nil) me:SetAttribute("GunBag", "monsoon,padauk") R.run(0.5) toasts = {}
me:SetAttribute("Lockup", 5) me:SetAttribute("GunBag", nil) R.run(0.5) me:SetAttribute("Lockup", nil) R.run(0.5)
check(#toasts == 1 and toasts[1] == "Your guns wait in the gun store", "out of the lockup: he hears where his guns are")
me:SetAttribute("Lockup", 5) R.run(0.5) me:SetAttribute("Lockup", nil) R.run(0.5) check(#toasts == 1, "...only when he had some")
me:SetAttribute("GunBag", "monsoon,padauk") R.run(0.5)

-- the shop
local function push(m) R.push("GunPush", m) R.run(0.5) end
local function title_() for _, d in ipairs(R.gui:GetDescendants()) do local x = d.p.Text if x == "GUN STORE" or x == "LOCKER ROOM" then return x end end end
local function take() return R.gui:FindFirstChild("Take", true) end
push({ kind = "store", state = { own = { kite = true }, has = {} } })
check(title_() == "GUN STORE" and R.gui:FindFirstChild("stungun", true) == nil, "GUN STORE; no stun gun for a robber")
check(take() ~= nil and R.gui:FindFirstChild("Price", true).Text == UI.formatCash(G.Guns.monsoon.price), "opens on the first one he doesn't have")
R.gui:FindFirstChild("padauk", true).Activated:Fire() R.run(0.3)
n, toasts = #answers, {}
take().Activated:Fire() R.run(0.3)
check(#answers == n and toasts[1] == "Not enough cash" and take() ~= nil, "too dear: a word, no question to the server, the page stays")
R.gui:FindFirstChild("monsoon", true).Activated:Fire() R.run(0.3) sounds = {}
take().Activated:Fire() R.run(0.5)
check(last() == "pick:monsoon" and played("GunBought") and take() == nil, "bought: its own sound, the page closes")
push({ kind = "store", state = { own = { kite = true, monsoon = true, cicada = true, padauk = true }, has = { kite = true, monsoon = true, cicada = true } } })
check(R.gui:FindFirstChild("Price", true).Text == "OWNED", "owns all: OWNED") check(R.gui:FindFirstChild("TakeAll", true) == nil, "one left in the store: no TAKE ALL")
take().Activated:Fire() R.run(0.5) check(last() == "pick:padauk", "...TAKE")
push({ kind = "store", state = { own = { kite = true, monsoon = true }, has = {} } })
R.gui:FindFirstChild("kite", true).Activated:Fire() R.run(0.3) toasts = {}
R.gui:FindFirstChild("TakeAll", true).Activated:Fire() R.run(0.5)
check(last() == "all" and take() == nil and #toasts == 0, "two in the store: TAKE ALL")
me:SetAttribute("Officer", 1) push({ kind = "store", locker = true, state = { own = { kite = true }, has = { kite = true } } })
check(title_() == "LOCKER ROOM" and R.gui:FindFirstChild("Price", true).Text == UI.formatCash(G.Guns.stungun.price), "the police's locker: the stun gun is for sale")
take().Activated:Fire() R.run(0.5) check(last() == "pick:stungun", "...and bought") me:SetAttribute("Officer", nil)

-- every message has something to see and to hear
for _, m in ipairs({ { kind = "safe", seconds = 4 }, { kind = "stunned" }, { kind = "cuffNo", why = "fast" }, { kind = "cuffNo", why = "far" }, { kind = "cuffNo", why = "dazed" }, { kind = "cuffed" }, { kind = "cuffLost" }, { kind = "shield", left = 3, max = 5 }, { kind = "dazed", seconds = 6 } }) do
	sounds, toasts = {}, {} push(m)
	check(#sounds > 0 and #toasts == 1, m.kind .. " " .. tostring(m.why) .. ": seen and heard")
end
sounds = {} push({ kind = "cuffDone" }) check(played("CuffsLock"), "arrested: the lock's click")
use("monsoon") R.run(3) sent, sounds = {}, {} hold(true) R.run(0.1) hold(false) R.run(1)
check(#sent == 1 and played("GunHeavy") and played("GunPump"), "the Monsoon: its shot, then its pump")
me:SetAttribute("Stunned", workspace:GetServerTimeNow() + 2) R.run(0.3)
check(root:FindFirstChildOfClass("Attachment") ~= nil and played("StunSparks") and R.gui:FindFirstChild("StunEdge", true) ~= nil, "stunned: sparks on him, a blue edge on his screen")
me:SetAttribute("Stunned", nil) R.run(4) check(root:FindFirstChildOfClass("Attachment") == nil, "...and gone")
me:SetAttribute("Cuffed", 5) R.run(0.5) local both = bent me:SetAttribute("Cuffed", nil) R.run(0.3) local after = bent R.run(0.5)
check(both >= 8 and bent == after, "cuffed: both arms come forward, and are let go again")
print(string.format("%s: %d checks, %d wrong", PHONE and "phone" or "pc", checks, bad))
os.exit(bad == 0 and 0 or 1, true)
