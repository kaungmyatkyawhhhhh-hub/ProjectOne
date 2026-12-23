-- lune run test_patch.luau <StageBodyClient source> : hooks match exactly once, the result compiles, and the plan covers every part and stage
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local src = fs.readFile(process.args[1])
src = src:gsub("\r\n", "\n")
local here = process.args[2] or "game/"
local hooks = luau.load(luau.compile(fs.readFile(here .. "patch_hooks.luau")))()
local bad = 0
local function check(ok, what) print((ok and "PASS  " or "FAIL  ") .. what) if not ok then bad += 1 end end
for i, p in hooks.StageBodyClient do
	if p[3] and not string.find(src, p[1], 1, true) then p = { p[3], p[4] } end
	local a, b = string.find(src, p[1], 1, true)
	check(a ~= nil and string.find(src, p[1], b + 1, true) == nil, "hook " .. i .. " matches once")
	if a then src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1) end
end
local ok, err = pcall(luau.compile, src)
check(ok, "patched StageBodyClient compiles " .. (ok and "" or tostring(err)))
local mod = fs.readFile(here .. "BodySkin.luau")
check(pcall(luau.compile, mod), "BodySkin compiles")
-- the module really runs, on stand-in instances (Lune's Instance): find the skin, pick the mesh, put the surface on
local rbx = require("@lune/roblox")
local New = rbx.Instance.new
local function make(class, name, parent) local i = New(class) i.Name = name i.Parent = parent return i end
local RS = make("Folder", "RS")
make("Folder", "Body", make("Folder", "Config", make("Folder", "Shared", RS)))
local Body = { BodySkins = true }
local kit = make("Folder", "BodySkinKit", RS)
local skin = make("Folder", "Alter_Inferno", make("Folder", "Skins", kit))
for _, n in { "UpperArm", "LowerArm", "LowerLeg", "Stock" } do make("SurfaceAppearance", n, skin):SetAttribute("Sheet", n) end
local bare = make("Folder", "StockBare", kit)
local LIMB, ENDS, REST = { "UpperArm", "LowerArm", "LowerLeg" }, { "Hand", "Foot" }, { "UpperTorso", "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "Head" }
for _, side in { "Left", "Right" } do for _, l in { LIMB, ENDS } do for _, n in l do make("MeshPart", side .. n, bare) end end end
local BodySkin = luau.load(luau.compile(mod), { environment = { game = { GetService = function() return RS end }, require = function() return Body end } })()
local wrong = 0
local function same(got, want, what) if got ~= want then wrong += 1 print("      " .. what .. ": got " .. tostring(got) .. ", want " .. tostring(want)) end end
local function dress(part, stage, covered)
	local p = New("MeshPart") p.Name = part
	make("SurfaceAppearance", "old", p)
	local done = BodySkin.Dress(skin, p, stage, covered)
	local kids = p:GetChildren()
	same(#kids, 1, part .. " surfaces")
	return done and kids[1]:GetAttribute("Sheet") or (kids[1].Name == "old" and "untouched" or "?"), BodySkin.Mesh(part, stage, covered)
end
for stage = 0, 25 do
	for _, side in { "Left", "Right" } do
		for _, covered in { false, true } do
			for _, n in LIMB do
				local sheet, mesh = dress(side .. n, stage, covered)
				same(sheet, if covered then "untouched" elseif stage == 0 then "Stock" else n, side .. n .. " stage " .. stage)
				same(mesh ~= nil, stage == 0 and not covered, side .. n .. " stock shape, stage " .. stage)
			end
			for _, n in ENDS do
				local sheet, mesh = dress(side .. n, stage, covered)
				same(sheet, "Stock", side .. n) same(mesh and mesh.Name, side .. n, side .. n .. " shape")
			end
		end
	end
	for _, n in REST do same((dress(n, stage, false)), "untouched", n) end
end
check(wrong == 0, "BodySkin.Dress / Mesh: right surface and shape on arms, hands, lower legs, feet at stages 0-25; torso, thighs, head, sleeves untouched; hands and feet dressed under long clothes")
check(BodySkin.For("Alter_Inferno") ~= nil and BodySkin.For("Alter_Other") == nil and BodySkin.For(nil) == nil and #BodySkin.Meshes() == 10, "For finds only the new skins; 10 shapes to preload")
Body.BodySkins = false check(BodySkin.For("Alter_Inferno") == nil, "switch off = old skins") Body.BodySkins = true
bare.Parent = nil check(BodySkin.For("Alter_Inferno") == nil and #BodySkin.Meshes() == 0, "half a kit = old skins, no error")
kit.Parent = nil check(BodySkin.For("Alter_Inferno") == nil, "no kit = old skins")
print(bad == 0 and "ALL PASS (skinUp, buildPieces and the AlterSkinClient hooks still need a Studio Play)" or bad .. " FAILED")
