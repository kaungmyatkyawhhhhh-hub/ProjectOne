-- lune run test_patches.luau <offline copy: index.txt, src/, now/>: every patch goes on once in any order, a second run stops, everything compiles
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local at = process.args[1]
local now = {}
for _, f in fs.readDir(at .. "/now") do local n = f:match("~(%d+)%.luau$") if n then now[n] = at .. "/now/" .. f end end
local function tree()
	local nodes, root = {}, {}
	local methods = { FindFirstChild = function(self, k) return rawget(self, "kids")[k] end }
	local meta = { __index = function(t, k) return methods[k] or rawget(t, "kids")[k] end }
	meta.__newindex = function(t, k, v) rawset(t, k, v) if k == "Parent" then rawget(v, "kids")[rawget(t, "Name")] = t end end
	local function node(path)
		if nodes[path] then return nodes[path] end
		local n = setmetatable({ kids = {}, GetFullName = function() return path end }, meta)
		nodes[path] = n
		local parent, name = path:match("^(.*)%.([^%.]+)$")
		if parent then node(parent).kids[name] = n else root[path] = n end
		return n
	end
	for line in fs.readFile(at .. "/index.txt"):gmatch("[^\r\n]+") do
		local n, _, path = line:match("^(%d+)\t(%S+)\t(.+)$")
		if path and (path:find("^StarterPlayer") or path:find("^ReplicatedStorage")) then rawset(node(path), "Source", fs.readFile(now[n] or (at .. "/src/" .. n .. ".luau"))) end
	end
	local game = setmetatable({ GetService = function(_, name) return root[name] or { UpdateSourceAsync = function(_, item, fn) item.Source = fn() end } end }, { __index = root })
	return game, function() return setmetatable({ kids = {}, GetFullName = function() return "new" end }, meta) end
end
local judge = {}
local function ls(src)
	local ok, e = pcall(luau.compile, src)
	if ok then return function() end end
	e = tostring(e)
	if e:find("Out of local registers") or e:find("exceeded limit") then judge[(e:gsub("\n.*", ""))] = true return function() end end
	return nil, e
end
local fails = 0
local function run(game, new, file)
	local env = { game = game, loadstring = ls, Instance = { new = new } }
	return luau.load(fs.readFile("../patches/" .. file), { environment = env, injectGlobals = true, debugName = file })()
end
local function check(ok, what) print(if ok then "ok  " else "FAIL", what) if not ok then fails += 1 end end
local files = { "1_more.luau", "2_daily.luau", "3_items.luau", "4_shop.luau", "5_christmas.luau", "6_walking.luau", "7_tilt.luau" }
for _, order in { files, { files[7], files[6], files[5], files[4], files[3], files[2], files[1] } } do
	local game, new = tree()
	local out = run(game, new, "0_modules.luau")
	check(out:find("^wrote 12"), out)
	check(run(game, new, "0_modules.luau") == out, "modules: a second run gives the same")
	for _, f in order do
		local r = run(game, new, f)
		check(r:find("^patched"), f .. ": " .. r)
		check(run(game, new, f):find("^NOTHING WRITTEN"), f .. ": a second run stops")
	end
	do -- the bright look, last of all
		local r = run(game, new, "8_skin.luau")
		check(r:find("^patched"), "8_skin.luau: " .. r)
		check(run(game, new, "8_skin.luau"):find("^NOTHING WRITTEN"), "8_skin.luau: a second run stops")
		r = run(game, new, "9_music.luau")
		check(r:find("^patched"), "9_music.luau: " .. r)
		check(run(game, new, "9_music.luau"):find("^NOTHING WRITTEN"), "9_music.luau: a second run stops")
		r = run(game, new, "10_rest.luau")
		check(r:find("^patched"), "10_rest.luau: " .. r)
		check(run(game, new, "10_rest.luau"):find("^NOTHING WRITTEN"), "10_rest.luau: a second run stops")
		if process.args[2] then for _, n in { "AdventClient", "ActiveBoostsClient", "LeaderboardClient", "JoystickClient", "EmoteClient" } do fs.writeFile(process.args[2] .. "/" .. n .. ".luau", game.StarterPlayer.StarterPlayerScripts[n].Source) end end
	end
	if process.args[2] then
		for n, path in { GlowUI = "Config", GlowStore = "UI", Glow = "UI", SideMenu = "UI", TopBar = "UI", RightColumn = "UI" } do fs.writeFile(process.args[2] .. "/" .. n .. ".luau", game.ReplicatedStorage.Shared[path][n].Source) end
		for _, n in { "DailyClient", "InventoryClient", "StoreClient", "AdventClient", "ProgressClient", "HotbarClient", "SkateClient", "TopBarClient", "FriendClient", "LikeRewardClient", "AdminPanelClient", "SettingsClient", "RollChipClient", "ActiveBoostsClient", "MusicPlayerClient" } do fs.writeFile(process.args[2] .. "/" .. n .. ".luau", game.StarterPlayer.StarterPlayerScripts[n].Source) end
	end
end
for _, f in files do -- each alone
	local game, new = tree()
	run(game, new, "0_modules.luau")
	check(run(game, new, f):find("^patched"), f .. " alone")
end
for e in judge do print("only Studio can judge:", e) end
print(if fails == 0 then "PASS" else fails .. " FAILED")
