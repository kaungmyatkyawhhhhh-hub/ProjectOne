-- Offline test: a skin goes on, comes off, never loads. Runs the game's own StageBodyClient (v4806, checksum as in the place) in the small Roblox
-- stand-in of the vanished-body patch, before and after edits.luau. Run in this folder: lune run test_skin.luau old|new|off|v4825 [many|slow] (many: pile-up, never loads, other players, 20 in a server)
local fs, luau, roblox, process = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox"), require("@lune/process")
local W = require("../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-23 vanished body/test/world")
local WHICH = process.args[1] or "new"
local BODIES = if process.args[2] == "bodies" then process.args[3] or "fix" else process.env.BODIES -- (BODIES=fix in front of an older test: that test with the bodies patch in) (../../2026-12-26 bodies before the publish: today | fix; v4935 is "today") (up here since 25 Dec: body() reads it, and got nothing before)
local CONFIG = "../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-23 vanished body/test/config/" -- (the game's own config modules, place copy 23 Dec 08:26)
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
for _, file in ipairs(fs.readDir(CONFIG)) do -- every config module of the game, run only when something asks for it
	local n = string.match(file, "^([%w_]+)%.luau$")
	if n then module(config, n, function() local m = config[n] return code(fs.readFile(CONFIG .. file), n, m)() end) end
end
local req = env(nil).require
local Muscles, Body, Trainers = req(config.Muscles), req(config.Body), req(config.Trainers)
module(shared, "MuscleRig", { OnFlash = function() end, TrainingOf = function() return nil end, Decode = function(text)
	local t, i = {}, 0
	if type(text) ~= "string" then return t end
	for v in string.gmatch(text, "[^,]+") do i += 1 if Muscles.List[i] then t[Muscles.List[i].id] = tonumber(v) or 0 end end
	return t
end })

-- the stage rigs with their real mesh numbers (sizes are round numbers: not what is tested)
local IDS = require("../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-23 vanished body/test/meshids")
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
if process.env.OLDREAL then require("../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-26 body v19/test/more/oldrigs")(new, RS, roblox, code(read("../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-26 body v19/build_rigs.luau"), "build_rigs0", new("ModuleScript", nil, "x"))()) end
local newSet = if V19 then require("../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-26 body v19/test/set_up")(new, RS, V19 ~= "off", code(read("../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-26 body v19/build_rigs.luau"), "build_rigs", new("ModuleScript", nil, "build_rigs"))()) else nil
EDITS = require("../../../../../Patches/2026-12-24 skin clothes/test/../edits")
local function use(path, src)
	if NEW then src = patched(path, src) end
	if SPAWN and SPAWN ~= "today" or BODIES then EDITS = require("../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-24 dressed at spawn/edits") src = patched(path, src) EDITS = require("../../../../../Patches/2026-12-24 skin clothes/test/../edits") end
	if BODIES == "fix" then EDITS = require("../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-26 bodies before the publish/edits") src = patched(path, src) EDITS = require("../../../../../Patches/2026-12-24 skin clothes/test/../edits") end
	if V19 and V19 ~= "bare" then EDITS = require("../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-26 body v19/edits") src = patched(path, src) EDITS = require("../../../../../Patches/2026-12-24 skin clothes/test/../edits") end
	if process.args[4] ~= "plain" then EDITS = require("../edits") src = patched(path, src) EDITS = require("../../../../../Patches/2026-12-24 skin clothes/test/../edits") end
	return src
end
local vfx = new("Folder", shared, "VFX")
local BodySkin = req(module(vfx, "BodySkin", (fs.readFile("../BodySkin.luau"):gsub("\r\n", "\n"))))
local kit = new("Folder", RS, "BodySkinKit") local kitSkins = new("Folder", kit, "Skins")
for i, n in { "Inferno", "Frostbite" } do
	local f = new("Folder", kitSkins, "Alter_" .. n) f:SetAttribute("On", true) skin("Alter_" .. n, 1)
	for j, sheet in { "UpperArm", "LowerArm", "StockRightArm", "StockLeftArm", "StockRightFoot", "StockLeftFoot" } do
		local id = tostring(8888500 + i * 10 + j) PIC[id] = 2 PIC[tostring(tonumber(id) + 1000)] = 2
		new("SurfaceAppearance", f, sheet, { ColorMap = "rbxassetid://" .. id, Color = roblox.Color3.new(1, 1, 1) }):SetAttribute("Pictures", id .. "," .. tonumber(id) + 1000 .. ",,,")
	end
end
local Outfit = req(module(shared, "DarkOutfit", use("ReplicatedStorage.Shared.DarkOutfit", read("../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-24 dark outfit/DarkOutfit.luau"))))
module(shared, "BodyMeshKeeper", read("../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-23 vanished body/BodyMeshKeeper.luau"))
if NEW then
	local src = read(if WHICH == "v4825" then "../../../../../Patches/2026-12-24 skin clothes/test/SkinReady_v4825.luau" else "../../../../../Patches/2026-12-24 skin clothes/test/../SkinReady.luau")
	if BODIES then src = use("ReplicatedStorage.Shared.SkinReady", src) end
	local m = module(shared, "SkinReady", src) if WHICH == "off" then m:SetAttribute("Off", true) end
end
if SPAWN and SPAWN ~= "today" or BODIES then
	local src = read("../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-24 dressed at spawn/DressedFirst.luau")
	if BODIES then src = use("ReplicatedStorage.Shared.DressedFirst", src) end
	module(shared, "DressedFirst", src)
end
local toolsF = new("Folder", RS, "Tools")
local Doctor = req(module(toolsF, "GymArcDoctorOutfit", read(if SPAWN or BODIES then "../../../../../Patches/2026-12-24 skin clothes/test/../../2026-12-24 dressed at spawn/GymArcDoctorOutfit.luau" else "../../../../../Patches/2026-12-24 skin clothes/test/../GymArcDoctorOutfit.luau")))
local src = use("StarterPlayer.StarterPlayerScripts.StageBodyClient", read("../../../../../Patches/2026-12-24 skin clothes/test/StageBodyClient_v4806.luau"))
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
-- sizes 1 and up get hands and feet of their own here (the live set has them), so wearing a skin must swap them to stock, and taking it off must swap back
for _, g in RS.BodyStagesR15:GetChildren() do if g.Name ~= "GS0" then for _, d in g:GetDescendants() do
	if d:IsA("MeshPart") and (string.find(d.Name, "Hand", 1, true) or string.find(d.Name, "Foot", 1, true)) then d.MeshId = "rbxassetid://" .. (771000 + #d.Name + (if string.find(d.Name, "Left", 1, true) then 50 else 0)) end end end end
local stageNow = 1

code(src, "StageBodyClient", new("LocalScript", nil, "StageBodyClient"))()
RS.BodyStagesR15:SetAttribute("NewBodies", true) wait(4)
local LIMB = { "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm" } local ENDS = { "LeftHand", "RightHand", "LeftFoot", "RightFoot" }
local REST = { "UpperTorso", "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg" }
local function sheetOf(p) for _, c in me.Character[p]:GetChildren() do if c:IsA("SurfaceAppearance") then return c.Name .. (if c.Name == "BodySkin" then ":" .. tostring(c:GetAttribute("Skin")) else ""), c end end return "none" end
local function count(p) local n = 0 for _, c in me.Character[p]:GetChildren() do if c:IsA("SurfaceAppearance") then n += 1 end end return n end
local function state(skinName) -- nil = right; else what is wrong
	for _, l in { LIMB, ENDS } do for _, p in l do
		local s = sheetOf(p)
		if skinName and s ~= "BodySkin:" .. skinName then return p .. " wears " .. s end
		if not skinName and string.find(s, "BodySkin", 1, true) then return p .. " still wears " .. s end
		if count(p) > 1 then return p .. " two surfaces" end
	end end
	for _, p in REST do if string.find(sheetOf(p), "BodySkin", 1, true) or string.find(sheetOf(p), "SkinStage", 1, true) then return p .. " wears " .. sheetOf(p) end end
	for _, p in ENDS do local m, stockId = W.key(me.Character[p].MeshId), W.key(RS.BodyStagesR15.GS0[p].MeshId)
		if skinName and m ~= stockId then return p .. " not the stock shape: " .. m end
		local set = RS:FindFirstChild("BodyStagesV19") or RS.BodyStagesR15 -- (bodies' new set, where it is in)
		local ownId = W.key(set["GS" .. stageNow][p].MeshId)
		if not skinName and m ~= ownId then return p .. " not its own shape: " .. m .. " instead of " .. ownId end end
	if not Outfit.Shown(me.Character) then return "the clothes are off" end
	return nil
end
local function sizes() local t = {} for _, p in PARTS do t[p] = me.Character[p].Size end return t end
local function sameSizes(a, b) for p, v in a do if (v - b[p]).Magnitude > 0.01 then return p .. " " .. tostring(v) .. " -> " .. tostring(b[p]) end end return nil end
-- steady: after it is right it stays right in every frame, and nothing is built again and again
local function steady(skinName, seconds) local made, bad, first = {}, 0, nil local t0 = now()
	local n = 0 while now() - t0 < seconds do wait() local w = state(skinName) if w then bad += 1 first = first or w end local _, c = sheetOf("LeftFoot") if c and not made[c] then made[c] = true n += 1 end end
	return bad == 0 and n <= 1, bad .. " wrong frames, " .. n .. " surfaces on the foot" .. (if first then " | " .. first else "") end
for _, stage in { 0, 1, 12, 25 } do
	wear(nil) stageNow = stage grow(stage) wait(8)
	local before = sizes()
	wear("Alter_Inferno") local t0 = now() local torn = nil
	while state("Alter_Inferno") and now() - t0 < 25 do wait() local h, a = sheetOf("LeftHand"), sheetOf("LeftUpperArm") if (string.find(h, "BodySkin", 1, true) == nil) ~= (string.find(a, "BodySkin", 1, true) == nil) then torn = h .. " / " .. a end end
	say(state("Alter_Inferno") == nil, "size " .. stage .. ": Inferno on", string.format("after %.1f s %s", now() - t0, state("Alter_Inferno") or ""))
	say(torn == nil, "size " .. stage .. ": all parts in the same frame", torn)
	local ok, text = steady("Alter_Inferno", 6) say(ok, "size " .. stage .. ": stays on", text)
	local d = sameSizes(before, sizes()) say(d == nil, "size " .. stage .. ": body keeps its size", d)
end
stageNow = 20 grow(20) wait(8) say(state("Alter_Inferno") == nil, "a growth spurt while worn", state("Alter_Inferno"))
wear("Alter_Frostbite") wait(8) say(state("Alter_Frostbite") == nil, "Inferno -> Frostbite", state("Alter_Frostbite"))
wear(nil) wait(8) say(state(nil) == nil, "taken off", state(nil))
wear("Alter_Ruby") wait(12) say(sheetOf("UpperTorso") ~= "none" and not Outfit.Shown(me.Character), "an old skin still works", sheetOf("UpperTorso"))
wear("Alter_Inferno") wait(12) say(state("Alter_Inferno") == nil, "Ruby -> Inferno: clothes back, new skin on", state("Alter_Inferno"))
wear("Alter_Ruby") wait(12) say(string.find(sheetOf("LeftHand"), "BodySkin", 1, true) == nil and not Outfit.Shown(me.Character), "Inferno -> Ruby", sheetOf("LeftHand"))
wear("Alter_Inferno") wait(10) kitSkins.Alter_Inferno:SetAttribute("On", false) wait(14)
say(string.find(sheetOf("LeftHand"), "BodySkin", 1, true) == nil and sheetOf("LeftHand") ~= "none", "switch off while worn: back to the old Inferno", sheetOf("LeftHand"))
kitSkins.Alter_Inferno:SetAttribute("On", true) wait(14) say(state("Alter_Inferno") == nil, "switch on again", state("Alter_Inferno"))
RS.BodyStagesR15:SetAttribute("NewBodies", nil) wait(14) say(string.find(sheetOf("LeftHand"), "BodySkin", 1, true) == nil and sheetOf("LeftHand") ~= "none", "old bodies: the old Inferno", sheetOf("LeftHand"))
RS.BodyStagesR15:SetAttribute("NewBodies", true) wait(14) say(state("Alter_Inferno") == nil, "new bodies again", state("Alter_Inferno"))
for i = 1, 5 do
	local c = body(nil, "me", { head = MY_HEAD, hair = HAIR }) me.Character:Destroy() c.Parent = W.Workspace me.Character = c server() wait(6)
	say(state("Alter_Inferno") == nil, "respawn " .. i, state("Alter_Inferno"))
end
for _, w in warns do print("warn: " .. w) end
say(#warns == 0, "no warnings")
print(if fails == 0 then "ALL PASS" else fails .. " FAILED") process.exit(if fails == 0 then 0 else 1)
