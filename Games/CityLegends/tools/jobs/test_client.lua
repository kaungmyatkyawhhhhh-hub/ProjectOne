-- test_client.lua: the real client files of the hands-on jobs on the stand-in Roblox: every view of every job through WorkClient,
-- frames in between, the job taken away in the middle of each. An error in any of them fails.
local sent = {}
local function ok(w, v, d) print((v and "ok   " or "FAIL ") .. w .. (v and "" or "  " .. tostring(d))) if not v then bad = bad + 1 end end
local V = Vector3.new
local char = Instance.new("Model") char.p._loose = true
local root = Instance.new("Part") root.Name = "HumanoidRootPart" root.Position = V(34951, 48, 25424) root.Parent = char
local torso = Instance.new("Part") torso.Name = "UpperTorso" torso.Parent = char
R.player.p._loose = true R.player.p.Character = char
R.services.UserInputService.TouchTap = { Connect = function() end }
local cs = R.services.CollectionService or {} R.services.CollectionService = setmetatable({ GetTagged = function() return R.lamps or {} end }, { __index = cs })
workspace.p.Raycast = function(_, from) return { Position = from - V(0, 2, 0) } end
local W, D = require("WorkClient"), require("WorkData")
R.remote("WorkCall", function(what, arg) sent[#sent + 1] = what return { ok = true } end)
R.remote("WorkPush") R.remote("PlaceCall", function() return { ok = true, price = 1 } end) R.remote("JobCall", function() return { ok = true } end)
local UI = require("UI") UI.init() UI.showHud(true)
W.init()
local Pad = require("WorkPad")
local function push(m) R.push("WorkPush", m) R.run(0.4) end
local t = workspace:GetServerTimeNow()
local box = D.Boxes[1].pos
local VIEWS = {
	cafe = { { phase = "go", pos = D.cafe.Work }, { phase = "clock", n = 5 }, { phase = "make", drink = 1, table = 2, done = 0, guest = 5, row = 0 }, { phase = "make", drink = 1, table = 2, done = 1, guest = 5, row = 0 }, { phase = "pour", drink = 1, table = 2, pourAt = t, pourTime = 1.5, line = 0.7, guest = 5 }, { phase = "carry", drink = 1, table = 2, guest = 5 }, { phase = "rest" }, { phase = "make", drink = 2, table = 3, done = 0, guest = 6, row = 1, changed = true }, { phase = "make", drink = 2, table = 3, done = 2, guest = 6, row = 1, noIce = true }, { phase = "slip", n = 5, lost = 0, cash = 900, bonus = 80, rank = { n = 2, share = 0.4 } } },
	epc = { { phase = "call", calls = { { pos = box, far = 300 }, { pos = box, far = 900, extra = 160, secs = 30 } }, untilAt = t + 12 }, { phase = "drive", pos = box, yaw = 20 }, { phase = "fix", pos = box, yaw = 20, main = true, fuse = true, fused = false, wires = true, left = { 1, 2, 3, 4 }, right = { 4, 3, 2, 1 }, joined = { 0, 0, 0, 0 }, read = { -1, 0, 230, -1, -1, -1 } },
		{ phase = "fix", pos = box, main = false, fuse = true, fused = true, wires = true, left = { 1, 2, 3, 4 }, right = { 4, 3, 2, 1 }, joined = { 4, 0, 0, 0 }, read = { 230, 0, 1, 1, 1, 1 } }, { phase = "on", pos = box, main = false, fuse = false, fused = false, wires = false, left = {}, right = {}, joined = {}, read = {}, onAt = t, mid = 0.5 }, { phase = "kick", pos = box }, { phase = "rest", pos = box } },
	fire = { { phase = "call", calls = { { pos = box, far = 300 } }, untilAt = t + 12 }, { phase = "drive", pos = V(0, 0, 0), what = "oil" }, { phase = "fight", pos = V(0, 0, 0), what = "oil", at = { V(0, 0, 0), V(3, 0, 0), V(0, 0, 3), V(-3, 0, 0), V(0, 0, -3), V(2, 0, 2) } }, { phase = "fight", gas = V(0, 0, 9), pos = V(0, 0, 0), what = "oil", tool = "water", at = { V(0, 0, 0), V(3, 0, 0), V(0, 0, 3), V(-3, 0, 0), V(0, 0, -3), V(2, 0, 2) } }, { phase = "rest" } },
	janitor = { { phase = "clean", mess = { { kind = "spill", pos = D.janitor.Spots[1], left = 20 }, { kind = "litter", pos = D.janitor.Spots[2], left = 1 }, { kind = "gum", pos = D.janitor.Spots[3], left = 3 } }, holding = 0, ends = t + 50, done = 0 },
		{ phase = "clean", mess = { { kind = "spill", pos = D.janitor.Spots[1], left = 0 }, { kind = "litter", pos = D.janitor.Spots[2], left = 1 }, { kind = "gum", pos = D.janitor.Spots[3], left = 3 } }, holding = 2, ends = t + 50, done = 1, needle = { what = "throw", at = t, mid = 0.5 } }, { phase = "rest", lost = true } },
	dealer = { { phase = "drive", room = "sr_ttas", guest = 9, goal = "in", car = "toyoka_ae86" }, { phase = "drive", room = "sr_ttas", guest = 9, goal = "brake", car = "toyoka_ae86" }, { phase = "find", room = "sr_ttas", clues = { { k = "class", v = "SUV" }, { k = "over", v = 90000 } }, specs = 6, guest = 9, wrong = 0 }, { phase = "deal", room = "sr_ttas", clues = {}, sum = 110, more = 40, face = 3, guest = 9 }, { phase = "rest", room = "sr_ttas" } },
	valet = { { phase = "key", what = "in", hotel = "sedona", guest = 3, car = "toyoka_ae86", price = 250000, pos = V(0, 0, 0), to = CFrame.new(V(0, 0, 0)) }, { phase = "park", what = "in", hotel = "sedona", guest = 3, pos = V(0, 0, 0), to = CFrame.new(V(0, 0, 0)) }, { phase = "park", ready = true, what = "in", hotel = "sedona", guest = 3, pos = V(0, 0, 0), to = CFrame.new(V(0, 0, 0)) }, { phase = "rest", what = "in", hotel = "sedona", guest = 3 },
		{ phase = "fetch", what = "bag", hotel = "melia", guest = 4, pos = V(0, 0, 0) }, { phase = "push", what = "bag", hotel = "melia", guest = 4, pos = V(0, 0, 0) }, { phase = "fetch", fell = true, what = "bag", hotel = "melia", guest = 4, pos = V(0, 0, 0) }, { phase = "key", what = "out", hotel = "melia", guest = 5, pos = V(0, 0, 0), to = CFrame.new(V(0, 0, 0)) }, { phase = "slip", n = 3, lost = 1, cash = 700, bonus = 40 } },
}
-- presses every button that is on the plate
local function pressAll()
	local hud = UI.screen():FindFirstChild("HUD")
	local frame = hud:FindFirstChild("WorkPad")
	local n, list = 0, {}
	for _, b in ipairs(frame:GetDescendants()) do if b:IsA("GuiButton") or b.ClassName == "TextButton" or b.ClassName == "ImageButton" then list[#list + 1] = b end end
	for _, b in ipairs(list) do b.Activated:Fire() n = n + 1 R.run(0.1) end
	return n
end
-- the things themselves: on the bench and in the box, tapped
local Hands = require("WorkHands")
local scene, set = nil, Hands.set
Hands.set = function(s) scene = s set(s) end
local function tapThings()
	local n = 0
	for _, x in ipairs(scene and scene.things or {}) do x.press() R.run(0.1) n = n + 1 end
	return n
end
local tapped = {}
for _, id in ipairs({ "cafe", "epc", "fire", "janitor", "dealer", "valet" }) do
	local all = 0
	for i, v in ipairs(VIEWS[id]) do
		sent = {}
		push({ kind = "task", job = id, view = v })
		if v.phase == "fight" and v.tool then
			require("WorkPads2").hose = true R.run(0.5) push({ kind = "flames", hp = { 0, 50, 100, 20, 30, 40 }, tank = 0, burnt = 70, wrong = true })
			local s = 0 for _, x in ipairs(sent) do if x == "spray" then s = s + 1 end end
			ok("fire: the held hose asks about five times a second", s >= 2 and s <= 6, s)
		end
		tapped[id] = (tapped[id] or 0) + tapThings()
		all = all + pressAll()
	end
	ok(id .. ": every view drawn, " .. all .. " buttons pressed", all > 0)
	push({ kind = "task", job = id, view = VIEWS[id][#VIEWS[id] > 2 and 2 or 1] })
	push({ kind = "task" })
	ok(id .. ": the job is over, the plate is away", not Pad.shown())
end
for _, id in ipairs({ "cafe", "epc" }) do ok(id .. ": the things themselves can be tapped (" .. tapped[id] .. ")", tapped[id] >= 6, tapped[id]) end
push({ kind = "task", job = "cafe", view = VIEWS.cafe[3] }) push({ kind = "task", bye = { phase = "slip", n = 1, lost = 0, cash = 90, bonus = 0, bye = true } })
ok("gone home in the middle: the slip stands a moment", Pad.shown()) R.run(7) ok("and goes by itself", not Pad.shown())
for _, k in ipairs({ "away", "fell", "bump", "dropped", "gasbang" }) do push({ kind = k }) end
push({ kind = "over" }) push({ kind = "lost" }) push({ kind = "late" }) push({ kind = "walked" })
require("PlacesClient").init() R.run(0.5)
local folder = workspace:FindFirstChild("PlacePrompts")
ok("a prompt before each of the shop fronts", folder and #folder:GetChildren() == #require("PlaceUses").List)
for _, e in ipairs(R.errors or {}) do ok("error", false, e) end
