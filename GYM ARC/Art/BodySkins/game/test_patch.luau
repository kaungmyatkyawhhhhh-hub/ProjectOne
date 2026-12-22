-- lune run test_patch.luau <StageBodyClient source> : hooks match exactly once, the result compiles, and the plan covers every part and stage
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local src = fs.readFile(process.args[1])
src = src:gsub("\r\n", "\n")
local here = process.args[2] or "game/"
local hooks = luau.load(luau.compile(fs.readFile(here .. "patch_hooks.luau")))()
local bad = 0
local function check(ok, what) print((ok and "PASS  " or "FAIL  ") .. what) if not ok then bad += 1 end end
for i, p in hooks.StageBodyClient do
	local a, b = string.find(src, p[1], 1, true)
	check(a ~= nil and string.find(src, p[1], b + 1, true) == nil, "hook " .. i .. " matches once")
	if a then src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1) end
end
local ok, err = pcall(luau.compile, src)
check(ok, "patched StageBodyClient compiles " .. (ok and "" or tostring(err)))
local mod = fs.readFile(here .. "BodySkin.luau")
check(pcall(luau.compile, mod), "BodySkin compiles")
local BodySkin = luau.load(luau.compile(mod), { environment = { game = { GetService = function() return {} end } } })()
local function plan(p, s, c) local a, b = BodySkin.Plan(p, s, c) return tostring(a) .. (b and "+stock shape" or "") end
for stage = 0, 25 do
	for _, side in { "Left", "Right" } do
		for _, n in { "UpperArm", "LowerArm", "LowerLeg" } do
			local want = if stage == 0 then "Stock+stock shape" else n
			if plan(side .. n, stage, false) ~= want then check(false, side .. n .. " stage " .. stage .. " got " .. plan(side .. n, stage, false)) end
		end
		for _, n in { "Hand", "Foot" } do if plan(side .. n, stage, false) ~= "Stock+stock shape" then check(false, side .. n .. " stage " .. stage) end end
	end
	for _, n in { "UpperTorso", "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "Head" } do if plan(n, stage, false) ~= "nil" then check(false, n .. " must keep its clothes") end end
	if plan("LeftUpperArm", stage, true) ~= "nil" then check(false, "a sleeve must stay on") end
end
check(bad == 0, "every arm, hand, lower leg and foot is dressed at stages 0-25; torso, thighs, head and sleeves are left alone")
print(bad == 0 and "ALL PASS" or bad .. " FAILED")
