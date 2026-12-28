-- lune run test_swap.luau : swap_back.luau on the set of build.luau (what is in the place) gives the same bodies as build_back.luau from nothing
local roblox, fs, luau = require("@lune/roblox"), require("@lune/fs"), require("@lune/luau")
local I, V3, CF = roblox.Instance, roblox.Vector3, roblox.CFrame
local rig = I.new("Model") rig.Name = "GS0"
local function part(class, name, size, at) local p = I.new(class) p.Name = name p.Size = size p.CFrame = at p.Parent = rig return p end
part("Part", "HumanoidRootPart", V3.new(2, 2, 1), CF.new(0, 2.1654, 0))
local function vec(t, x) return V3.new(t[1] * x, t[2], t[3]) end
local later = {}
for name, t in require("../2026-12-26 body v19/test/stock_rig") do
	local middle = t[3] == "Waist" or t[3] == "Root" or t[3] == "Neck"
	for side, x in (if middle then { [""] = 1 } else { Right = 1, Left = -1 }) do
		table.insert(later, { part("MeshPart", side .. name, vec(t[1], 1), CF.new(vec(t[2], x))), side .. t[3], t, x, if middle or string.find(t[6], "Torso") then t[6] else side .. t[6] })
	end
end
for _, l in later do local m = I.new("Motor6D") m.Name = l[2] m.C0 = CF.new(vec(l[3][4], l[4])) m.C1 = CF.new(vec(l[3][5], l[4])) m.Part0 = rig[l[5]] m.Part1 = l[1] m.Parent = l[1] end
local fails = 0
local function same(what, ok, more) if not ok then fails += 1 end if not ok or more then print(if ok then "PASS" else "FAIL", what, more or "") end end
local RS, on = { BodyStagesR15 = { GS0 = rig } }, nil
local folders
local function run(file, change)
	local env = { game = { ReplicatedStorage = RS, ServerStorage = {} }, workspace = { GetAttribute = function() return true end }, Instance = { new = function(c) local i = I.new(c) if c == "Folder" and not folders then folders = i end return i end },
		Vector3 = V3, CFrame = CF, task = { wait = function() end }, ipairs = ipairs, pairs = pairs, assert = assert, string = string, math = math, table = table, tostring = tostring, print = print }
	function env.game:GetObjects(url) -- a made-up upload: the two torsos, half as big as needed (the script sets the size)
		local g = tonumber(string.match(url, "%d+$")) local m = I.new("Model")
		for _, l in { "UpperTorso", "UpperTorso_L" } do local p = I.new("MeshPart") p.Name = string.format("s%02d_%s", g, l) p.MeshId = "rbxassetid://9" .. g .. #l p.Parent = m end
		return { m }
	end
	folders = nil
	local out = luau.load(change((fs.readFile(file):gsub("\r\n", "\n"))), { environment = env })()
	return folders, out
end
local shapeless = function(s) return (s:gsub("local TRY, SHAPES = true, true", "local TRY, SHAPES = true, false")) end
local old, want = run("build.luau", shapeless), run("build_back.luau", shapeless)
RS.BodyStagesV19 = old
local ids = {} for g = 1, 25 do ids[g] = tostring(g) end
local seen
roblox.implementMethod("MeshPart", "ApplyMesh", function(p, m) p.MeshId = m.MeshId end)
local _, out = run("swap_back.luau", function(s)
	s = s:gsub("local IDS = %b{}", "local IDS = {" .. table.concat(ids, ",") .. "}"):gsub("mesh%.MeshSize%.Unit", "size.Unit"):gsub("mesh%.CFrame%.Rotation:FuzzyEq%(CFrame%.identity, 1e%-3%)", "true")
	return (s:gsub("if not TRY then now:Destroy%(%) set%.Parent = RS end", "RS.after = set")) end)
print(out)
local new, parts = RS.after, 0
for g = 0, 25 do
	local a, b = want["GS" .. g], new["GS" .. g]
	local da, db = a:GetDescendants(), b:GetDescendants()
	same("GS" .. g .. " as many things", #da == #db)
	for i, x in da do local y = db[i]
		same(g .. " " .. x.Name, x.Name == y.Name and x.ClassName == y.ClassName)
		if x:IsA("BasePart") then parts += 1 same(g .. " " .. x.Name .. " size and place", (x.Size - y.Size).Magnitude < 1e-3 and (x.CFrame.Position - y.CFrame.Position).Magnitude < 1e-3)
			local p, q = x:GetAttribute("ShoulderSize"), y:GetAttribute("ShoulderSize") same(g .. " " .. x.Name .. " bar size", (p == nil) == (q == nil) and (p == nil or (p - q).Magnitude < 1e-3))
		elseif x:IsA("Motor6D") then same(g .. " " .. x.Name .. " joint", (x.C0.Position - y.C0.Position).Magnitude < 2e-3 and (x.C1.Position - y.C1.Position).Magnitude < 2e-3)
		elseif x:IsA("Attachment") then same(g .. " " .. x.Parent.Name .. "." .. x.Name, (x.Position - y.Position).Magnitude < 2e-3) end end
end
print(fails == 0 and "== ALL PASS" or "== " .. fails .. " FAIL", parts .. " parts compared")
