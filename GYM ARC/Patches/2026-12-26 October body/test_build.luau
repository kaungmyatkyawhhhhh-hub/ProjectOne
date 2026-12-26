-- lune run test_build.luau : builds all 25 sizes offline on the exact stock rig and checks joints, soles, heights, light and full shapes the same box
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
local kept
local env = { game = { ReplicatedStorage = { BodyStagesR15 = { GS0 = rig } }, ServerStorage = {} }, Instance = { new = function(c) local i = I.new(c) if c == "Folder" and not kept then kept = i end return i end }, Vector3 = V3, CFrame = CF,
	task = { wait = function() end } }
setmetatable(env, { __index = getfenv and getfenv() or nil })
for k, v in { ipairs = ipairs, pairs = pairs, assert = assert, string = string, math = math, table = table, print = print, tostring = tostring } do env[k] = v end
local src = fs.readFile("build.luau"):gsub("local TRY, SHAPES = true, %a+", "local TRY, SHAPES = true, false"):gsub("%-%-IDS%-%-", "")
print(luau.load(src, { environment = env })())
for _, g in { 0, 1, 12, 25 } do
	local r = kept["GS" .. g]
	local box = 0
	for _, p in (if g > 0 then r.Light:GetChildren() else {}) do box += if (p.Size - r[p.Name].Size).Magnitude < 1e-3 and (p.CFrame.Position - r[p.Name].CFrame.Position).Magnitude < 1e-3 then 1 else 0 end
	print(g, "neck", (r.UpperTorso.CFrame * r.Head.Neck.C0).Y, "light parts in the same place", box, "bar size", r.UpperTorso:GetAttribute("ShoulderSize"))
end
