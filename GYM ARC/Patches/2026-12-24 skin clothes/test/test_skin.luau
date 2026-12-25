-- Offline test: a skin goes on, comes off, never loads. Runs the game's own StageBodyClient (v4806, checksum as in the place) in the small Roblox
-- stand-in of the vanished-body patch, before and after edits.luau. Run in this folder: lune run test_skin.luau old|new|off|v4825 [many|slow] (many: pile-up, never loads, other players, 20 in a server)
local fs, luau, roblox, process = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox"), require("@lune/process")
local W = require("../../2026-12-23 vanished body/test/world")
local WHICH = process.args[1] or "new"
local BODIES = if process.args[2] == "bodies" then process.args[3] or "fix" else process.env.BODIES -- (BODIES=fix in front of an older test: that test with the bodies patch in) (../../2026-12-26 bodies before the publish: today | fix; v4935 is "today") (up here since 25 Dec: body() reads it, and got nothing before)
local CONFIG = "../../2026-12-23 vanished body/test/config/" -- (the game's own config modules, place copy 23 Dec 08:26)
local V3, CF = roblox.Vector3, roblox.CFrame
local new, now, wait = W.new, W.now, W.task.wait

local longest = 0 -- the longest wait in Keeper.WarmUp since it was set to 0
local modules, builtin = {}, { "math", "table", "string", "pairs", "ipairs", "type", "tostring", "tonumber", "setmetatable", "getmetatable", "next", "select", "unpack", "pcall", "error", "assert", "print", "utf8", "bit32", "coroutine", "rawget", "rawset" }
local G = { math = math, table = table, string = string, pairs = pairs, ipairs = ipairs, type = type, tostring = tostring, tonumber = tonumber, setmetatable = setmetatable, getmetatable = getmetatable, next = next, select = select, unpack = unpack,
	pcall = pcall, error = error, assert = assert, print = print, utf8 = utf8, bit32 = bit32, coroutine = coroutine, rawget = rawget, rawset = rawset }
local RS, SPS = new("Folder", nil, "ReplicatedStorage"), nil
local Players = new("Players", nil, "Players")
local shared = new("Folder", RS, "Shared") local config = new("Folder", shared, "Config")
local warns = {}
local services = { Players = Players, ReplicatedStorage = RS, Workspace = W.Workspace, RunService = W.RunService, ContentProvider = W.ContentProvider, Stats = W.Stats, CollectionService = { GetTagged = function() return {} end } }
local gameT = setmetatable({ GetService = function(_, n) return services[n] end }, { __index = function(_, k) return services[k] end })
local instanceT = { new = function(class, parent) return new(class, parent) end }
local function env(scriptNode)
	local e = table.clone(G)
	for k, v in pairs(roblox) do e[k] = v end
	e.Instance, e.game, e.workspace, e.task, e.os, e.script = instanceT, gameT, W.Workspace, W.task, W.os, scriptNode
	e.typeof = function(v) return if W.is(v) then "Instance" else typeof(v) end
	e.warn = function(...) table.insert(warns, table.concat({ ... }, " ")) end
	e.__fuzzy = function(a, b) return (a:ToObjectSpace(b).LookVector - V3.new(0, 0, -1)).Magnitude < 2e-3 end
	e.__slow = function() return W.slowSwaps == true end
	e.__wfc = function(i, n, t) local t0 = W.now() while not i:FindFirstChild(n) and W.now() - t0 < t do W.task.wait() end return i:FindFirstChild(n) end -- (REALWAIT=1: WaitForChild waits like Roblox's)
	e.RaycastParams = { new = function() return {} end }
	if scriptNode and scriptNode.Name == "StageBodyClient" then -- (one forced error inside load)
		e.string = setmetatable({ match = function(s, p) if W.throw and p == "(%d%d%d%d+)%D*$" then W.throw = nil error("forced error") end return string.match(s, p) end }, { __index = string })
	end
	e.require = function(m) assert(modules[m], "no module " .. tostring(m)) if type(modules[m]) == "function" then modules[m] = modules[m]() end return modules[m] end
	return e
end
local function code(src, name, scriptNode) return luau.load(src, { debugName = name, environment = env(scriptNode), injectGlobals = false }) end
local function module(parent, name, src) local n = new("ModuleScript", parent, name) modules[n] = if type(src) == "string" then code(src, name, n) else src return n end
local FIRST = process.env.FIRST -- (FIRST=on or off in front of any test: the first growth's patch is in, ../../after Christmas/first growth, its switch on or off)
local function firstGrowth(path, src)
	if FIRST then src = src:gsub("\r\n", "\n") for _, e in require("../../after Christmas/first growth/edits") do if e[1] == path then for i, p in e[2] do
		local a, b = src:find(p[1], 1, true) assert(a, path .. " first growth " .. i .. ": not found") assert(not src:find(p[1], b + 1, true), path .. " first growth " .. i .. ": twice")
		src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1) end end end end
	return src
end
for _, file in ipairs(fs.readDir(CONFIG)) do -- every config module of the game, run only when something asks for it
	local n = string.match(file, "^([%w_]+)%.luau$")
	if n then module(config, n, function() local m = config[n] return code(firstGrowth("ReplicatedStorage.Shared.Config." .. n, fs.readFile(CONFIG .. file)), n, m)() end) end
end
if FIRST == "on" then config.GrowthSpurts:SetAttribute("FirstGrowth", 1) end
local req = env(nil).require
local Muscles, Body, Trainers = req(config.Muscles), req(config.Body), req(config.Trainers)
module(shared, "MuscleRig", { OnFlash = function() end, TrainingOf = function() return nil end, Decode = function(text)
	local t, i = {}, 0
	if type(text) ~= "string" then return t end
	for v in string.gmatch(text, "[^,]+") do i += 1 if Muscles.List[i] then t[Muscles.List[i].id] = tonumber(v) or 0 end end
	return t
end })

-- the stage rigs with their real mesh numbers (sizes are round numbers: not what is tested)
local IDS = require("../../2026-12-23 vanished body/test/meshids")
local PARTS = { "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftHand", "RightHand", "LeftFoot", "RightFoot" }
local JOINTS = { Root = "LowerTorso", Waist = "UpperTorso", Neck = "Head", LeftShoulder = "LeftUpperArm", RightShoulder = "RightUpperArm", LeftElbow = "LeftLowerArm", RightElbow = "RightLowerArm", LeftWrist = "LeftHand", RightWrist = "RightHand",
	LeftHip = "LeftUpperLeg", RightHip = "RightUpperLeg", LeftKnee = "LeftLowerLeg", RightKnee = "RightLowerLeg", LeftAnkle = "LeftFoot", RightAnkle = "RightFoot" }
local function joints(model) for j, p in pairs(JOINTS) do new("Motor6D", model[p], j, { C0 = CF.new(0, 0.5, 0), C1 = CF.new(0, -0.3, 0), Part0 = model.HumanoidRootPart, Part1 = model[p] }) end end
local stages = new("Folder", RS, "BodyStagesR15")
for g, ids in pairs(IDS) do
	local rig = new("Model", stages, "GS" .. g) new("Part", rig, "HumanoidRootPart", { CFrame = CF.new(0, 3, 0) })
	local bare = new("Folder", rig, "Bare")
	for n, id in pairs(ids) do
		local isBare = string.sub(n, 1, 2) == "B_"
		new("MeshPart", if isBare then bare else rig, if isBare then string.sub(n, 3) else n, { MeshId = "rbxassetid://" .. id, Size = V3.new(1 + g / 25, 1, 1 + g / 25), CFrame = CF.new(0, 3, 0) })
	end
	joints(rig)
end
local function look(share, mult) local o = {} for i, m in ipairs(Muscles.List) do o[i] = string.format("%.3f", math.min(1, share * (mult and mult[m.group] or 1))) end return table.concat(o, ",") end
local function body(parent, name, opts)
	local c = new("Model", nil, name)
	new("Part", c, "HumanoidRootPart", { Size = V3.new(2, 2, 1), CFrame = CF.new(opts.x or 0, 3, 0) })
	local h = new("Humanoid", c, "Humanoid", { Health = 100, HipHeight = 2, RigType = roblox.Enum.HumanoidRigType.R15, CameraOffset = V3.new() })
	new("NumberValue", h, "BodyHeightScale", { Value = 1 })
	new("MeshPart", c, "Head", { MeshId = "rbxassetid://" .. opts.head })
	for i, p in ipairs(PARTS) do new("MeshPart", c, p, { MeshId = "rbxassetid://" .. (900000 + i) }) end -- (the server's stock parts)
	joints(c)
	new("Shirt", c, if BODIES then Body.SafeClothes.ShirtName else "Shirt", { ShirtTemplate = Body.SafeClothes.Shirt }) new("Pants", c, if BODIES then Body.SafeClothes.PantsName else "Pants", { PantsTemplate = Body.SafeClothes.Pants })
	if opts.hair then new("MeshPart", new("Accessory", c, "Pal Hair"), "Handle", { MeshId = "https://assetdelivery.roblox.com/v1/asset/?id=" .. opts.hair }) end
	c:SetAttribute("BlockyBody", true) c:SetAttribute("BodyVersion", 2)
	if opts.look then c:SetAttribute("MuscleG", opts.look) end
	c.Parent = parent
	return c
end
local NPC_HEAD, MY_HEAD, HAIR = "123480233606534", "115222697710464", "83293901"
local npcs, trainers = new("Folder", W.Workspace, "NPCs"), new("Folder", W.Workspace, "LocalTrainers") new("Folder", W.Workspace, "HallStatues")
body(npcs, "Riley", { x = 40, head = NPC_HEAD, look = look(0.5), hair = HAIR }) body(npcs, "Kira", { x = 60, head = NPC_HEAD, look = look(0.9), hair = HAIR })
body(npcs, "NoodleNed", { x = 50, head = NPC_HEAD, look = look(0.12) }) body(npcs, "Dante", { x = 70, head = NPC_HEAD, look = look(1) })
local lou for _, t in ipairs(Trainers.List) do if t.id == "MoneyCoach" then lou = t end end
body(trainers, "MoneyCoach", { x = 5, head = NPC_HEAD, look = look(lou.look.muscle, Trainers.BuildOf(lou)) })
local me = new("Player", Players, "me")
local char = body(W.Workspace, "me", { head = MY_HEAD, hair = HAIR })
local ALL = { me }
Players.LocalPlayer, me.Character = me, char
getmetatable(Players).__index = (function(old) return function(i, k)
	if i == Players then
		if k == "GetPlayers" then return function() return ALL end end
		if k == "GetPlayerFromCharacter" then return function(_, c) for _, p in ipairs(ALL) do if p.Character == c then return p end end return nil end end
	end
	return old(i, k)
end end)(getmetatable(Players).__index)
local function grow(stage) me:SetAttribute("MuscleG", look(Muscles.CurveShare(stage))) end


-- pictures: [number] = seconds its download takes (nil = never comes). As filmed in Play on 24 Dec: an image that is loaded ahead only sets the
-- status to Success. A skin fetches its pictures itself 1.5 s after it is put on a piece in the world (Loading), and is drawn when they have come;
-- they stay as long as one skin with them is worn by anything.
local PIC, status, drawn = {}, {}, {}
local SLOW = {} -- [number of the colour picture] = so much later the side pictures come
local LINE = {} -- [number] = the time its line is back: an image asked for before that fails
local OWN = {} -- [number] = the skin's own download, where it takes longer than PIC
local STUCK = {} -- [number] = the status Roblox keeps giving for it, whatever is true
local quiet = {} -- [number] = true: drawn like any other, but the skin's own download never shows in the status (Frost Titan, seen in Play)
local S = roblox.Enum.AssetFetchStatus
local meshLoad = W.ContentProvider.PreloadAsync
function W.ContentProvider.PreloadAsync(self, list, cb)
	if not (list[1] and W.is(list[1]) and list[1].ClassName == "ImageLabel") then return meshLoad(self, list, cb) end
	local left = #list
	for _, image in ipairs(list) do
		local n = W.key(image.Image)
		if LINE[n] and LINE[n] > now() then status[n] = S.Loading W.task.delay(1, function() status[n] = S.Failure left -= 1 end) continue end -- (no line at this moment)
		W.task.delay((PIC[n] or 2) * (if quiet[n] then #list else 1), function() status[n] = if PIC[n] then S.Success else S.Failure image.IsLoaded = PIC[n] ~= nil if cb then cb(image.Image, status[n]) end left -= 1 end)
	end
	while left > 0 do W.task.wait() end
end
function W.ContentProvider.GetAssetFetchStatus(_, id) return STUCK[W.key(id)] or status[W.key(id)] or (if string.find(id, "888%d%d%d%d") then S.None else S.Success) end
local since = {} -- [number] = when a skin with it was first seen in the world
local function look4skins()
	local seen = {}
	for _, d in W.Workspace:GetDescendants() do
		if d:IsA("SurfaceAppearance") and d.ColorMap and string.find(tostring(d.ColorMap), "8888%d%d%d") then seen[W.key(d.ColorMap)] = true end
	end
	for n in table.clone(since) do if not seen[n] then since[n], drawn[n] = nil, nil end end
	for n in seen do
		since[n] = since[n] or now()
		local t = now() - since[n]
		if drawn[n] or t < 1.5 then continue end
		if PIC[n] == 0 then drawn[n] = true continue end -- (in memory: no download shows)
		if quiet[n] then drawn[n] = PIC[n] and t >= 1.5 + (OWN[n] or PIC[n]) or nil continue end
		-- (Black Marble in the Shop, filmed: colour in, the other pictures later, and only then, 0.6 s on, was it on the body)
		local side = tostring(tonumber(n) + 1000) local slow = SLOW[n] or 0
		if PIC[n] then status[side] = if t >= 1.5 + (OWN[n] or PIC[n]) + slow then S.Success else S.Loading end
		if PIC[n] and t >= 1.5 + (OWN[n] or PIC[n]) + slow + 0.6 then drawn[n] = true end
		if PIC[n] and t >= 1.5 + (OWN[n] or PIC[n]) then status[n] = S.Success else status[n] = if PIC[n] or t < 4 then S.Loading else S.Failure end
	end
end
local skins, count = new("Folder", RS, "SkinStages"), 0
local function skin(name, seconds)
	for _, n in { name, name .. "_T" } do
		count += 1
		local id = tostring(8888000 + count) PIC[id] = seconds PIC[tostring(8889000 + count)] = seconds
		new("SurfaceAppearance", skins, n, { ColorMap = "rbxassetid://" .. id, Color = roblox.Color3.new(1, 1, 1) }):SetAttribute("Pictures", id .. "," .. 8889000 + count .. ",,")
	end
end
skin("Alter_Ruby", 4) skin("Alter_Gold", 1.5) skin("Alter_Jade", 3) skin("Alter_Never", nil) skin("Alter_Iron", 2) skin("Alter_Lava", 4) skin("Alter_Ice", 2) skin("Alter_FrostTitan", 1) skin("Alter_Steel", 2) skin("Alter_BlackMarble", 1)

local EDITS
local function patched(path, src)
	for _, e in EDITS do
		if e[1] ~= path then continue end
		for i, p in e[2] do
			local a, b = src:find(p[1], 1, true) assert(a, path .. " edit " .. i .. ": not found") assert(not src:find(p[1], b + 1, true), path .. " edit " .. i .. ": twice")
			src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1)
		end
	end
	return src
end
local function read(f) return (fs.readFile(f):gsub("\r\n", "\n")) end
local NEW = WHICH ~= "old"
local SPAWN = if process.args[2] == "spawn" then process.args[3] or "fix" else nil -- (../../2026-12-24 dressed at spawn: today | client | fix)
local V19 = process.env.V19 -- (V19=on or off in front of any test: the new bodies are in, their switch on or off; bare = switch on, body script not changed)
if process.env.OLDREAL then require("../../2026-12-26 body v19/test/more/oldrigs")(new, RS, roblox, code(read("../../2026-12-26 body v19/build_rigs.luau"), "build_rigs0", new("ModuleScript", nil, "x"))()) end
local newSet = if V19 then require("../../2026-12-26 body v19/test/set_up")(new, RS, V19 ~= "off", code(read("../../2026-12-26 body v19/build_rigs.luau"), "build_rigs", new("ModuleScript", nil, "build_rigs"))()) else nil
EDITS = require("../edits")
local function use(path, src)
	if NEW then src = patched(path, src) end
	if SPAWN and SPAWN ~= "today" or BODIES then EDITS = require("../../2026-12-24 dressed at spawn/edits") src = patched(path, src) EDITS = require("../edits") end
	if BODIES == "fix" then EDITS = require("../../2026-12-26 bodies before the publish/edits") src = patched(path, src) EDITS = require("../edits") end
	if V19 and V19 ~= "bare" then EDITS = require("../../2026-12-26 body v19/edits") src = patched(path, src) EDITS = require("../edits") src = firstGrowth(path, src) end
	return src
end
local Outfit = req(module(shared, "DarkOutfit", use("ReplicatedStorage.Shared.DarkOutfit", read("../../2026-12-24 dark outfit/DarkOutfit.luau"))))
module(shared, "BodyMeshKeeper", read("../../2026-12-23 vanished body/BodyMeshKeeper.luau"))
if NEW then
	local src = read(if WHICH == "v4825" then "SkinReady_v4825.luau" else "../SkinReady.luau")
	if BODIES then src = use("ReplicatedStorage.Shared.SkinReady", src) end
	local m = module(shared, "SkinReady", src) if WHICH == "off" then m:SetAttribute("Off", true) end
end
if SPAWN and SPAWN ~= "today" or BODIES then
	local src = read("../../2026-12-24 dressed at spawn/DressedFirst.luau")
	if BODIES then src = use("ReplicatedStorage.Shared.DressedFirst", src) end
	module(shared, "DressedFirst", src)
end
local toolsF = new("Folder", RS, "Tools")
local Doctor = req(module(toolsF, "GymArcDoctorOutfit", read(if SPAWN or BODIES then "../../2026-12-24 dressed at spawn/GymArcDoctorOutfit.luau" else "../GymArcDoctorOutfit.luau")))
local src = use("StarterPlayer.StarterPlayerScripts.StageBodyClient", read("StageBodyClient_v4806.luau"))
src = src:gsub("os%.clock%(%) %- t0 > 0%.008", "__slow()") -- (slow phone: every swapped piece takes a frame)
src = src:gsub("a%.Rotation:FuzzyEq%(b%.Rotation, 1e%-3%)", "__fuzzy(a, b)")

local fails = 0
local function say(ok, name, text) if not ok then fails += 1 end print((if ok then "PASS  " else "FAIL  ") .. name .. "  " .. (text or "")) end
local errors = {} -- (25 Dec) a script error is a FAIL, printed once each; the forced one is part of a test
function W.onError(text) if errors[text] or string.find(text, "forced error", 1, true) then return end errors[text] = true say(false, "SCRIPT ERROR", text) end
local function server() local c = me.Character Outfit.Put(me, c, c:FindFirstChildOfClass("Shirt")) end -- what BodyService does after every change
local function wear(alter) me:SetAttribute("Alter", alter) server() end
local function row(f, ...) local r f(function(s, code, who, text) if not r or r[1] == "PASS" then r = { s, code .. " " .. who .. ": " .. text } end end, ...) return r[1] == "PASS", r[2] end
local function chest() local x = me.Character.UpperTorso:FindFirstChildOfClass("SurfaceAppearance") return x and x.Name or "clothes" end
local bare = 0 -- frames with a skin on the chest that is not drawn yet, whatever the status says
local eyes = W.RunService.PreRender:Connect(function()
	look4skins()
	local c = me.Character local x = c and c:FindFirstChild("UpperTorso") and c.UpperTorso:FindFirstChildOfClass("SurfaceAppearance")
	if x and not drawn[W.key(x.ColorMap)] then bare += 1 end
end)
-- every frame of a stretch: never a skin on the chest whose picture is not here, never bare legs
local function watch(name, seconds, want, act)
	local t0, wrong, text = now(), 0, nil
	local unseen = 0 -- (BODIES: a new body waits out of sight for its real shape, NotSeen; half a second is the most)
	bare = 0
	if act then act() end
	while now() - t0 < seconds do wait() local ok, t = row(Doctor.Check) if not ok and BODIES and unseen < 30 and me.Character:GetAttribute("NotSeen") then unseen += 1 elseif not ok then wrong += 1 text = text or string.format("%.2f s: %s", now() - t0, t) end end
	say(wrong == 0 and bare == 0 and chest() == want, name, bare .. " bare, " .. wrong .. " wrong frames, ends in " .. chest() .. (if text then " | " .. text else ""))
end
grow(12) RS:SetAttribute("DarkOutfit", true) server() W.started = true
if process.env.REALWAIT then src = src:gsub("ReplicatedStorage:WaitForChild%(NEW_SET%.name, 10%)", "__wfc(ReplicatedStorage, NEW_SET.name, 10)"):gsub('new:WaitForChild%("GS25", 10%)', '__wfc(new, "GS25", 10)') end
code(src, "StageBodyClient", new("LocalScript", nil, "StageBodyClient"))()
wait(6)
if process.args[2] == "bodies" then
	(if process.env.MORE then function(c) c.newSet = newSet require("../../2026-12-26 body v19/test/more/" .. process.env.MORE)(c, newSet) end elseif process.args[4] == "v19" then function(c) require("../../2026-12-26 body v19/test/scenes")(c, newSet) end else require("../../2026-12-26 bodies before the publish/test/scenes"))({ W = W, new = new, now = now, wait = wait, roblox = roblox, RS = RS, shared = shared, config = config, Players = Players, ALL = ALL, me = me, body = body, look = look, grow = grow,
		module = module, code = code, use = use, read = read, req = req, say = say, Body = Body, Outfit = Outfit, status = status, drawn = drawn, PIC = PIC, LINE = LINE, OWN = OWN, SLOW = SLOW, STUCK = STUCK, skins = skins, skin = skin, toolsF = toolsF, services = services, fix = BODIES == "fix",
		MY_HEAD = MY_HEAD, NPC_HEAD = NPC_HEAD, HAIR = HAIR, warns = warns })
	print("== bodies " .. BODIES .. ": " .. (if fails == 0 then "ALL PASS" else fails .. " FAIL")) W.run = false process.exit(0)
end
if SPAWN then
	local SKIN, safe = roblox.Color3.new(0.88, 0.66, 0.47), Body.SafeClothes
	local function swap(c) for _, x in c:GetChildren() do if x:IsA("Shirt") or x:IsA("Pants") then x:Destroy() elseif x:IsA("MeshPart") then x.Color = SKIN end end end
	local function dress(p) local c = p.Character
		local s = new("Shirt", c, safe.ShirtName, { ShirtTemplate = safe.Shirt, Color3 = roblox.Color3.new(1, 1, 1) }) new("Pants", c, safe.PantsName, { PantsTemplate = safe.Pants }) Outfit.Put(p, c, s) end
	-- the server's steps as filmed: the avatar comes in its own clothes; `swapAt` s later the body swap takes them off; the game's come `gap` s after that
	local function spawnBody(p, swapAt, gap)
		if p.Character then p.Character:Destroy() end
		local c = body(W.Workspace, p.Name, { head = MY_HEAD, hair = HAIR })
		c:SetAttribute("BodyVersion", nil) for _, x in c:GetChildren() do if x:IsA("MeshPart") then x.Color = SKIN elseif x:IsA("Shirt") then x.ShirtTemplate = "rbxassetid://144076358" end end
		p.Character = c p.CharacterAdded:Fire(c)
		wait(swapAt) swap(c)
		if (SPAWN == "today" or SPAWN == "client") and gap == 0 then gap = 0.35 end -- (without the server's part of the fix)
		if gap > 0 then wait(gap) end
		dress(p) wait(0.35) c:SetAttribute("BodyVersion", 1)
	end
	local function round(name, seconds, act)
		local lines = {}
		W.task.spawn(function() Doctor.Spawn(function(...) table.insert(lines, { ... }) end, seconds) lines.done = true end)
		act() while not lines.done do wait() end
		for _, l in ipairs(lines) do say(l[1] == "PASS", name, l[3] .. ": " .. l[4]) end
		if #lines == 0 then say(false, name, "no line") end
	end
	round("respawn", 6, function() spawnBody(me, 0.28, 0) end)
	round("the server is slow: the swap comes after 3 s", 8, function() spawnBody(me, 3, 0) end)
	round("respawn with a late dresser (0.35 s after a late swap)", 8, function() spawnBody(me, 1.5, 0.35) end)
	local kid = new("Player", Players, "kid") kid:SetAttribute("MuscleG", look(0.5)) table.insert(ALL, kid) Players.PlayerAdded:Fire(kid)
	round("another player joins", 7, function() spawnBody(kid, 0.28, 0) end)
	round("another player respawns", 7, function() spawnBody(kid, 0.28, 0) end)
	round("a big body in a skin respawns", 9, function() me:SetAttribute("Alter", "Alter_Gold") spawnBody(me, 0.28, 0) end)
	me:SetAttribute("Alter", nil) wait(3) say(row(Doctor.Check))
	-- somebody is there while the tank and the shorts are still loading here (you join second, nothing in memory): two veils at once
	local function unseen(p) local n = {} for _, d in p.Character:GetDescendants() do if (d:IsA("BasePart") or d:IsA("Decal")) and d.Name ~= "HumanoidRootPart" and d.Transparency >= 1 then table.insert(n, d.Name) end end return #n == 0, table.concat(n, ",") end
	for i, times in { { 0.4, 0.6 }, { 3, 3 } } do
		local second = new("Player", Players, "second" .. i) second:SetAttribute("MuscleG", look(0.5)) table.insert(ALL, second) Players.PlayerAdded:Fire(second)
		status["17424992648"], status["97403092995181"] = S.Loading, S.Loading
		W.task.delay(times[1], function() status["17424992648"] = nil end) W.task.delay(times[2], function() status["97403092995181"] = nil end)
		local most, last, gone = 0, nil, false
		local see = W.RunService.PreRender:Connect(function() local x = second.Character local torso = x and x:FindFirstChild("UpperTorso") if gone or not torso then return end
			if torso.Transparency >= 1 then last = last or now() most = math.max(most, now() - last) else last = nil end end)
		spawnBody(second, 0.28, 0) wait(6) gone = true
		local ok, n = unseen(second) say(ok and most <= 1.3, "you join second, pictures after " .. times[1] .. " and " .. times[2] .. " s: the body is seen", string.format("hidden %.2f s at a time, at the end hidden: %s", most, if ok then "nothing" else n))
	end
	-- (onboarding, 24 Dec) somebody's body streams out while it is not shown yet, or is shown in dark, and the same body comes back
	for i, t in { { 0.15, 3, nil, "in its hidden second" }, { 1.6, 5, 3, "while it is shown in dark" } } do
		local far = new("Player", Players, "far" .. i) far:SetAttribute("MuscleG", look(0.5)) table.insert(ALL, far) Players.PlayerAdded:Fire(far)
		if t[3] then status["17424992648"] = S.Loading W.task.delay(t[3], function() status["17424992648"] = nil end) end
		local t0 = now() W.task.spawn(spawnBody, far, 0.28, 0) wait(t[1]) local x = far.Character x.Parent = nil
		while now() - t0 < t[2] do wait() end x.Parent = W.Workspace wait(3)
		local ok, n = unseen(far) say(ok, "a body streams out " .. t[4] .. " and comes back: it is seen", if ok then "" else "hidden: " .. n)
		say(x.UpperTorso.Color.R > 0.5, "the same body: skin colour round the tank", tostring(x.UpperTorso.Color)) say(row(Doctor.Check))
		far.Character = nil x:Destroy()
	end
	-- somebody respawns again within the hidden second: nothing is written wrong, the new body is seen
	do local quick = new("Player", Players, "quick") quick:SetAttribute("MuscleG", look(0.5)) table.insert(ALL, quick) Players.PlayerAdded:Fire(quick)
		W.task.spawn(spawnBody, quick, 9, 0) wait(0.2) spawnBody(quick, 0.28, 0) wait(3) local ok, n = unseen(quick) say(ok, "two respawns in a row: the second body is seen", if ok then "" else n) say(row(Doctor.Check)) end
	-- a gym fit comes off: its shirt goes, the tank comes with the server's next round
	local function naked() local c = me.Character local t = c.UpperTorso return t.Transparency < 1 and not c:FindFirstChildOfClass("Shirt") and math.max(t.Color.R, t.Color.G, t.Color.B) > 0.3 end
	local count = 0 local eye = W.RunService.PreRender:Connect(function() if naked() then count += 1 end end)
	local c = me.Character c[safe.ShirtName]:Destroy() wait(0.9) local s = new("Shirt", c, safe.ShirtName, { ShirtTemplate = safe.Shirt }) Outfit.Put(me, c, s) wait(2)
	say(count == 0, "a gym fit comes off, the tank 0.9 s later", count .. " bare frames") say(row(Doctor.Check))
	c[safe.ShirtName]:Destroy() wait(4) local shown = c.UpperTorso.Transparency < 1
	s = new("Shirt", c, safe.ShirtName, { ShirtTemplate = safe.Shirt }) Outfit.Put(me, c, s) wait(2)
	say(count == 0 and shown, "no shirt for 4 s: seen again after 1 s, in dark", count .. " bare frames, " .. (if shown then "seen" else "still hidden")) say(row(Doctor.Check))
	say(math.abs(c.UpperTorso.Color.R - c.Head.Color.R) < 0.02 and c.UpperTorso.Transparency == 0 and c.Head.Transparency == 0, "the chest under the tank has the skin colour again, nothing stays hidden", tostring(c.UpperTorso.Color))
	-- a bought gym fit goes on over the tank, its picture is new here: the tank goes, the fit's picture comes 2.5 s later
	do
		local bareFit = 0 status["555001"] = S.Loading W.task.delay(2.5, function() status["555001"] = S.Success end)
		local w = W.RunService.PreRender:Connect(function() local x = me.Character local t = x.UpperTorso if status["555001"] == S.Loading and not x:FindFirstChild(safe.ShirtName) and t.Transparency < 1 and math.max(t.Color.R, t.Color.G) > 0.3 then bareFit += 1 end end)
		new("Shirt", me.Character, "GymArcFit", { ShirtTemplate = "rbxassetid://555001" }) wait(0.5) me.Character[safe.ShirtName]:Destroy() wait(5)
		local ok, n = unseen(me) say(bareFit == 0 and ok, "a new gym fit over the tank", bareFit .. " bare frames, hidden at the end: " .. (if ok then "nothing" else n))
		me.Character.GymArcFit:Destroy() local s2 = new("Shirt", me.Character, safe.ShirtName, { ShirtTemplate = safe.Shirt }) Outfit.Put(me, me.Character, s2) wait(2)
	end
	-- the tank's picture never comes
	status["17424992648"] = S.Loading
	c = nil spawnBody(me, 0.28, 0) wait(1.5) c = me.Character
	say(c.UpperTorso.Transparency < 1 and math.max(c.UpperTorso.Color.R, c.UpperTorso.Color.G) < 0.3, "the tank's picture hangs: seen after 1 s with a dark chest", tostring(c.UpperTorso.Color))
	status["17424992648"] = nil wait(2) say(row(Doctor.Check)) say(math.abs(c.UpperTorso.Color.R - c.Head.Color.R) < 0.02, "its picture came: skin colour under the tank again")
	eye:Disconnect()
	for _, w in warns do print("warn: " .. w) end
	print("== spawn " .. SPAWN .. ": " .. (if fails == 0 then "ALL PASS" else fails .. " FAIL")) W.run = false process.exit(0)
end
if process.args[2] == "many" then -- (coordinator, 24 Dec) no pile-up, a skin that never loads, other players: the same way as my own body
	code(use("StarterPlayer.StarterPlayerScripts.AlterSkinClient", read("AlterSkinClient_v4806.luau")), "AlterSkinClient", new("LocalScript", nil, "AlterSkinClient"))()
	local function folders() local n = 0 for _, d in W.Workspace:GetChildren() do if d.Name == "SkinReady" then n += 1 end end return n end
	local most, wrongs, first = 0, 0, nil
	-- every frame: on every body in the gym, no part wears a skin that is not drawn yet, and nobody has lost shirt or pants
	W.RunService.PreRender:Connect(function()
		most = math.max(most, folders())
		for _, p in ipairs(ALL) do
			local c = p.Character
			if not (c and c.Parent) then continue end
			local why = if not (c:FindFirstChildOfClass("Shirt") and c:FindFirstChildOfClass("Pants")) then "no clothes" else nil
			for _, d in c:GetDescendants() do if d:IsA("SurfaceAppearance") and string.find(tostring(d.ColorMap), "8888%d%d%d") and not drawn[W.key(d.ColorMap)] then why = "bare " .. d.Parent.Name break end end
			if why then wrongs += 1 first = first or string.format("%s %s in %s, %.1f s", p.Name, why, tostring(p:GetAttribute("Alter")), now()) end
		end
	end)
	local function done(name, ok, text) say(ok and wrongs == 0, name, text .. ", " .. wrongs .. " wrong frames" .. (if first then " (first: " .. first .. ")" else "")) wrongs, first, most = 0, nil, 0 end
	local function on(p) local x = p.Character.UpperTorso:FindFirstChildOfClass("SurfaceAppearance") return x and x.Name or "clothes" end
	local function join(name, x, alter)
		local p = new("Player", Players, name)
		p:SetAttribute("MuscleG", look(0.5)) p:SetAttribute("Alter", alter)
		p.Character = body(W.Workspace, name, { x = x, head = NPC_HEAD, hair = HAIR, look = look(0.5) })
		table.insert(ALL, p) Outfit.Put(p, p.Character, p.Character:FindFirstChildOfClass("Shirt"))
		Players.PlayerAdded:Fire(p)
		return p
	end
	local function leave(p) table.remove(ALL, table.find(ALL, p)) p.Character:Destroy() p:Destroy() end
	-- 1. my own body, eight skins one after the other
	local list = { "Alter_Ruby", "Alter_Gold", "Alter_Jade", "Alter_Iron", "Alter_Lava", "Alter_Ice", "Alter_Steel", "Alter_BlackMarble" }
	for _, n in list do wear(n) wait(0.3) end
	wait(12) done("eight skins in 2.4 s", chest() == "Alter_BlackMarble_T", "ends in " .. chest() .. ", at most " .. most .. " pieces")
	wait(35) say(folders() == (if NEW then 1 else 0), "35 s later only the worn skin has a piece", folders() .. " pieces")
	wear(nil) wait(35) say(folders() == 0, "skin off: no piece is left", folders() .. " pieces")
	-- 2. somebody else: joins in a skin, swaps, never loads, comes back in one, leaves while it loads
	most = 0
	local kid = join("kid", 12, "Alter_Ruby") wait(14) done("another player joins in a skin", on(kid) == "Alter_Ruby_T", "ends in " .. on(kid))
	kid:SetAttribute("Alter", "Alter_Gold") wait(10) done("another player swaps skins", on(kid) == "Alter_Gold_T", "ends in " .. on(kid))
	kid:SetAttribute("Alter", nil) wait(6) done("another player takes it off", on(kid) == "clothes", "ends in " .. on(kid))
	kid:SetAttribute("Alter", "Alter_Never") wait(70) done("another player's skin never loads, 70 s", on(kid) == "clothes" and folders() == (if NEW then 1 else 0), "ends in " .. on(kid) .. ", " .. folders() .. " piece (its own; the two skins before are gone)")
	kid:SetAttribute("Alter", "Alter_Lava") wait(1) leave(kid) wait(36) done("another player leaves while it loads", folders() == 0, folders() .. " pieces left")
	-- 3. a full server: 19 others, each in a skin of its own, all in at once; then all gone
	for i = 1, 19 do skin("Alter_P" .. i, 1 + i % 4) end
	local crowd = {} for i = 1, 19 do crowd[i] = join("p" .. i, 4 + i * 2, "Alter_P" .. i) end
	wait(40) local inSkin = 0 for i, p in crowd do if on(p) == "Alter_P" .. i .. "_T" then inSkin += 1 end end
	done("19 players in 19 skins", inSkin == 19 and (not NEW or folders() == 19), inSkin .. " in their skin, " .. folders() .. " pieces, at most " .. most)
	for _, p in crowd do leave(p) end
	wait(36) say(folders() == 0, "all have left: no piece is left", folders() .. " pieces")
	for _, w in warns do print("warn: " .. w) end
	print("== " .. WHICH .. " many: " .. (if fails == 0 then "ALL PASS" else fails .. " FAIL")) W.run = false process.exit(0)
end
if process.args[2] == "slow" then -- (review, 24 Dec) a slow line: the skin comes late, but the chest is never bare
	local function each(name, f) for _, n in { name, name .. "_T" } do f(string.split(skins[n]:GetAttribute("Pictures"), ",")[1], skins[n]) end end
	local function hush(name, one, own, back) each(name, function(p, s) -- (Frost Titan's kind: three pictures a half, no status; its own download takes all three)
		local a, b = tostring(tonumber(p) + 2000), tostring(tonumber(p) + 3000) s:SetAttribute("Pictures", p .. "," .. a .. "," .. b .. ",")
		for _, n in { p, a, b } do quiet[n], PIC[n], LINE[n] = true, one, back end OWN[p] = own end) end
	each("Alter_Ruby", function(p) PIC[p], SLOW[p] = 6, 20 end)
	watch("colour after 6 s, the other pictures 20 s later", 40, "Alter_Ruby_T", function() wear("Alter_Ruby") end)
	watch("skin off", 4, "clothes", function() wear(nil) end)
	each("Alter_Gold", function(p) PIC[p], SLOW[p] = 16, 3 end)
	watch("colour after 16 s, the others 3 s later", 45, "Alter_Gold_T", function() wear("Alter_Gold") end)
	watch("skin off", 4, "clothes", function() wear(nil) end)
	each("Alter_Jade", function(p) PIC[p], SLOW[p] = 2, 1e9 end)
	watch("one picture hangs for good: the clothes stay", 80, "clothes", function() wear("Alter_Jade") end)
	watch("skin off", 4, "clothes", function() wear(nil) end)
	for i, one in { 1, 3, 4, 7 } do local name = ({ "Alter_FrostTitan", "Alter_Ice", "Alter_Iron", "Alter_Lava" })[i] hush(name, one, one * 3)
		local t0, on = now(), nil local eye = W.RunService.PreRender:Connect(function() if not on and chest() == name .. "_T" then on = now() - t0 end end)
		watch("no status, " .. one .. " s a picture", 60, name .. "_T", function() wear(name) end) print(string.format("      on after %.1f s", on or -1))
		watch("skin off", 4, "clothes", function() wear(nil) end) end
	hush("Alter_Steel", 1, 3, now() + 12)
	watch("no status, the line drops for 12 s: on when it is back", 50, "Alter_Steel_T", function() wear("Alter_Steel") end)
	-- (coordinator, 24 Dec) a skin somebody owns goes on in the end: it tries again by itself, without a respawn
	watch("skin off", 4, "clothes", function() wear(nil) end)
	each("Alter_BlackMarble", function(p) PIC[p], SLOW[p] = 2, 70 end)
	watch("one picture hangs for 70 s and then comes: the skin goes on", 110, "Alter_BlackMarble_T", function() wear("Alter_BlackMarble") end)
	watch("skin off", 4, "clothes", function() wear(nil) end)
	skin("Alter_Cut", 2) each("Alter_Cut", function(p) quiet[p], LINE[p] = true, now() + 100 PIC[tostring(tonumber(p) + 1000)] = 2 end)
	watch("no line for 100 s: on by itself when it is back", 150, "Alter_Cut_T", function() wear("Alter_Cut") end)
	print("== " .. WHICH .. " slow: " .. (if fails == 0 then "ALL PASS" else fails .. " FAIL")) W.run = false process.exit(0)
end
say(row(Doctor.Check))
bare = 0 say(row(Doctor.TryOn, "Alter_Ruby", 9)) say(bare == 0, "really drawn in every frame", bare .. " bare frames")
watch("tried off: the clothes are back", 3, "clothes")
watch("a skin bought and worn", 9, "Alter_Gold_T", function() wear("Alter_Gold") end)
watch("another skin on top: the old one stays until the new one is here", 9, "Alter_Jade_T", function() wear("Alter_Jade") end)
watch("a growth spurt in a skin", 8, "Alter_Jade_T", function() grow(16) end)
watch("respawn in a skin", 9, "Alter_Jade_T", function()
	char:Destroy() char = body(W.Workspace, "me", { head = MY_HEAD, hair = HAIR }) me.Character = char server() me.CharacterAdded:Fire(char)
end)
watch("a skin whose picture never comes: the old one stays", 12, "Alter_Jade_T", function() wear("Alter_Never") end)
watch("skin off", 4, "clothes", function() wear(nil) end)
watch("never comes, from clothes: the clothes stay", 40, "clothes", function() wear("Alter_Never") end)
watch("put on and off again while it loads", 6, "clothes", function() wear("Alter_Iron") wait(0.7) wear(nil) end)
if NEW and WHICH ~= "off" then
	-- its status says Success from an image loaded ahead (MuscleRig does that for arms and legs): not believed
	for _, n in { "Alter_Ice", "Alter_Ice_T" } do status[string.split(skins[n]:GetAttribute("Pictures"), ",")[1]] = S.Success end
	watch("an old Success is not believed", 8, "Alter_Ice_T", function() wear("Alter_Ice") end)
	for _, n in { "Alter_FrostTitan", "Alter_FrostTitan_T" } do local p = string.split(skins[n]:GetAttribute("Pictures"), ",")[1] PIC[p], quiet[p] = 1, true end
	watch("a skin whose status never says anything (Frost Titan) goes on too", 14, "Alter_FrostTitan_T", function() wear("Alter_FrostTitan") end)
	-- the arms' picture was in memory already, only the chest is fetched: no long wait
	wear("Alter_Never") -- (an unknown skin in between: Frost Titan stays on)
	do local p = string.split(skins.Alter_Steel:GetAttribute("Pictures"), ",")[1] status[p], drawn[p], PIC[p] = S.Success, true, 0 end
	watch("half of the skin was here already: on without the long wait", 6, "Alter_Steel_T", function() wear("Alter_Steel") end)
	for _, n in { "Alter_BlackMarble", "Alter_BlackMarble_T" } do SLOW[string.split(skins[n]:GetAttribute("Pictures"), ",")[1]] = if n == "Alter_BlackMarble_T" then 2 else 0 end
	watch("the side pictures come later than the colour (Black Marble)", 9, "Alter_BlackMarble_T", function() wear("Alter_BlackMarble") end)
	watch("skin off again", 4, "clothes", function() wear(nil) end)
	-- a full gym on a slow phone: a body's turn comes only every 8 s. The picture came in between and must still count
	local Ready = req(shared.SkinReady)
	Ready.Is("Alter_Lava") wait(9) say(Ready.Is("Alter_Lava"), "a slow round of bodies: the picture that came is not forgotten")
	-- every swapped piece takes a frame: the skin goes on once and stays, the clothes come back once and stay
	W.slowSwaps = true
	wait(2) say(row(Doctor.TryOn, "Alter_Lava", 8)) wait(4) say(row(Doctor.Check))
	W.slowSwaps = false
end
-- today's look (switch off): white tank + black shorts; the outfit check must say FAIL there, so look at the chest only
RS:SetAttribute("DarkOutfit", nil) server() wait(2)
local early, t0 = 0, now()
wear("Alter_Iron")
bare = 0 while now() - t0 < 8 do wait() end early = bare
say(early == 0 and chest() == "Alter_Iron_T", "switch off, a skin goes on", early .. " bare frames, ends in " .. chest())
wear(nil) wait(3) say(chest() == "clothes" and me.Character.LeftUpperLeg:FindFirstChild("ShortsFlat") ~= nil, "switch off, skin off", chest())
-- install, then remove: every script is the old one again
if NEW and WHICH ~= "off" then
	for _, x in { { "ReplicatedStorage.Shared.DarkOutfit", "../../2026-12-24 dark outfit/DarkOutfit.luau" }, { "StarterPlayer.StarterPlayerScripts.StageBodyClient", "StageBodyClient_v4806.luau" } } do
		local old = read(x[2]) local back, why = patched(x[1], old), nil
		for _, e in require("../edits") do
			if e[1] ~= x[1] then continue end
			for i, p in e[2] do
				local a, b = back:find(p[2], 1, true)
				if not a or p[2] == "" or back:find(p[2], b + 1, true) then why = why or "edit " .. i .. (if a then ": new text found twice" else ": new text not found") break end
				back = back:sub(1, a - 1) .. p[1] .. back:sub(b + 1)
			end
		end
		say(not why and back == old, "install and remove: " .. x[1]:match("%w+$") .. " as it was", why)
	end
end
if NEW and WHICH ~= "off" then wait(45) say(not W.Workspace:FindFirstChild("SkinReady"), "nobody wears a skin for a while: no piece is left") end
for _, w in warns do print("warn: " .. w) end
print("== " .. WHICH .. ": " .. (if fails == 0 then "ALL PASS" else fails .. " FAIL"))
W.run = false
process.exit(0)
