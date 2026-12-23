-- Offline: lune run test_first_trainer_card_items_tour.luau <place folder> <patch folder>
local fs, luau, process, R = require("@lune/fs"), require("@lune/luau"), require("@lune/process"), require("@lune/roblox")
local place, patches = process.args[1], process.args[2]
local V2 = R.Vector2
local function read(n) return (fs.readFile(place .. "/src/" .. n .. ".luau"):gsub("\r\n", "\n")) end
local trainer, guides = { Name = "TrainerClient", Source = read(54) }, { Name = "Guides", Source = read(293) }
-- (TrainerClient sits at the 200 locals limit: this offline compiler refuses it even untouched, Studio's takes it. Only that
-- one error, at the same local, is let through; Studio's own loadstring decides when the patch runs)
local function problem(s) local good, e = pcall(luau.compile, s, { optimizationLevel = 0, debugLevel = 1 }) return if good then "none" else (tostring(e):match("syntax error: %d+: ([^\n]+)") or tostring(e)) end
local function compiles(s) local e = problem(s) return (e == "none" or (e:find("Out of local registers", 1, true) and e == problem(read(54)))) and s or nil end
local before = { trainer.Source, guides.Source }
luau.load(fs.readFile(patches .. "/8_first_trainer_card_items_tour.luau"), { environment = setmetatable({
	game = { StarterPlayer = { StarterPlayerScripts = { TrainerClient = trainer } }, ReplicatedStorage = { Shared = { Config = { Guides = guides } } } },
	loadstring = compiles }, { __index = _G }) })()
local pass = true
local function ok(name, good) pass = pass and good print(if good then "PASS" else "FAIL", name) end

local GLOBALS = { math = math, ipairs = ipairs, pairs = pairs, table = table, typeof = typeof, type = type, string = string, Vector2 = V2, UDim2 = R.UDim2, Color3 = R.Color3 }
local function env(t) for k, v in GLOBALS do if t[k] == nil then t[k] = v end end return t end
local RR = luau.load(read(294), { environment = env({}) })()
local kit = read(346)
local kitSrc = "local Kit = {}\n" .. kit:sub(kit:find("\nKit.Base = ", 1, true) + 1, kit:find("\nfunction Kit.ScaleFor", 1, true))
local Kit = luau.load(kitSrc .. kit:match("(function Kit%.ScaleFor.-\nend\n)") .. "Kit.TopbarGap = 8 return Kit", { environment = env({}) })()
-- the smallest gap between a card's bottom and the bar's top (mockup px); seen = the size the new screen reports
local function gap(src, size, seen, test)
	local s, worst = Kit.ScaleFor(size), 1e9
	local a, b = src:find("-- the dupe line's height under the stats", 1, true), src:find("-- a dark slot with a faint dashed outline", 1, true)
	for _, rarity in { "Common", "Rare", "Legendary", "Secret" } do for rows = 1, 4 do for _, new in { true, false } do for count = 1, 3 do
		local screen = { Screen = function() return size end }
		local layout = luau.load(src:sub(a, b - 1) .. "\nreturn layout", { environment = env({ RollReveal = RR, RR = RR.Card, Screen = RR.Screen, Kit = Kit,
			statsHeight = function() return rows * 20 + 5 end, isNewResult = function() return new end, require = function() return screen end,
			rollRoot = { FindFirstChildOfClass = function() return { Scale = s } end, AbsoluteSize = seen,
				Size = if test then R.UDim2.fromOffset(size.X / s, size.Y / s) else R.UDim2.fromScale(1 / s, 1 / s) },
			game = { GetService = function() return { GetGuiInset = function() return V2.new(0, 58) end, Shared = { UI = { Layout = 1 } } } end } }) })()
		local order = {}
		for i = 1, count do order[i] = { trainer = {}, result = {}, rarity = { id = rarity } } end
		layout(order)
		for _, o in order do worst = math.min(worst, size.Y / s - RR.Screen.barHeight - 8 - o.pos.Y.Offset - o.shape.h * o.scale / 2) end
	end end end end
	return worst
end
local fake = V2.new(800, 600)
for _, v in { V2.new(844, 390), V2.new(667, 375), V2.new(932, 430), V2.new(1920, 1080), V2.new(1366, 768) } do
	local g0, g1, n0, n1, t1 = gap(before[1], v, fake), gap(trainer.Source, v, fake), gap(before[1], v, v), gap(trainer.Source, v, v), gap(trainer.Source, v, v, true)
	print(string.format("%dx%d gap to the bar: first card %.0f -> %.0f, later cards %.0f -> %.0f", v.X, v.Y, g0, g1, n0, n1))
	if v.Y < 500 then ok("the first card ran under the bar before", g0 < 0) end
	ok("the first card stays above it now", g1 >= 8)
	ok("later cards are the same as before", math.abs(n0 - n1) < 0.01 and math.abs(t1 - n1) < 1)
end

-- the tour starts only with its first target on screen; tab = the open tab
local function starts(src, tab)
	local line = src:match('{ id = "Inventory", gui = "Inventory",[^\n]+\n[^\n]+')
	local when = line:match('when = "(.-)"') or line:match('target = "(.-)"')
	return when == "Root.Group.Panel.TitleRow.Tabs.Items" or when == "Root.Group.Panel.Body." .. tab
end
ok("before: Dex talks about Items on the Auras tab", starts(before[2], "Auras"))
ok("now he waits there", not starts(guides.Source, "Auras"))
ok("and talks on the Items tab", starts(guides.Source, "Items"))
ok("the page he waits for exists", read(17):find("pages[name] = New(\"Frame\", { Name = name,", 1, true) ~= nil and read(17):find("Parent = modal.body", 1, true) ~= nil)
print(if pass then "TEST PASS" else "TEST FAIL")
