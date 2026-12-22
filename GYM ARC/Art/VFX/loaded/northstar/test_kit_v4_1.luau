-- lune run test_kit_v4.luau : NorthStar_v4_1.luau on a fake clock (no Studio)
local fs, luau, rbx = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox")
local clock, step, deferred, alive, calm, peak = 100, nil, {}, {}, false, 0
local function inst(class) local o = { Class = class } function o:Destroy() alive[o] = nil end if class == "Part" or class == "Model" then alive[o] = true end return o end
local function count() local n = 0 for _ in alive do n += 1 end return n end
local FX = { Images = { ground = "rbxassetid://1", bloom = "rbxassetid://2" } }
local BIG = { Piece = function() return { parts = {}, pose = function() return {} end } end }
local vfx = { WaitForChild = function(_, n) return n end }
local RS = { Shared = { VFX = vfx } }
local services = { RunService = { RenderStepped = { Connect = function(_, f) step = f return { Disconnect = function() step = nil end } end } },
	Players = { LocalPlayer = {} }, ReplicatedStorage = RS }
local E = setmetatable({ BulkMoveMode = { FireCFrameChanged = 1 } }, { __index = rbx.Enum })
local env = { game = { GetService = function(_, n) return services[n] end }, os = { clock = function() return clock end }, Instance = { new = inst },
	workspace = { FindFirstChild = function() return nil end, BulkMoveTo = function() end }, require = function(n) return n == "NorthStarBig" and BIG or FX end,
	Color3 = rbx.Color3, Vector3 = rbx.Vector3, Vector2 = rbx.Vector2, UDim2 = rbx.UDim2, CFrame = rbx.CFrame, Enum = E,
	task = { defer = function(f) table.insert(deferred, f) end, spawn = function(f) f() end } }
local Kit = luau.load(luau.compile(fs.readFile("NorthStar_v4_1.luau")), { environment = env, injectGlobals = true, debugName = "kit" })()
local api = { floorAt = function() return rbx.Vector3.new(0, 0, 0) end, look = function() return calm, calm and 0.65 or 1, calm and 0.7 or 1 end,
	bodyScale = function() return 1 end, folder = function() return true end }
local who = { Parent = true, Name = "a" }
local fails = 0
local function check(name, ok, got) if not ok then fails += 1 end print((ok and "PASS " or "FAIL ") .. name .. "  " .. tostring(got)) end
local function play(...)
	for _, k in { ... } do Kit[k](who, nil, api, true) end
	local d = deferred deferred = {} for _, f in d do f() end
	peak = count()
	local t0, frames = clock, 0
	while step and frames < 400 do step() clock += 1 / 60 frames += 1 end
	return clock - t0, #d
end
local t = play("Rep") check("rep under 0.3 s (+1 frame)", t <= 0.3 + 1 / 60, t) check("rep = 4 flat plates", peak == 4, peak)
local t2, n = play("Rep", "Finish", "Critical") check("three moments on one frame = one play", n == 1, n)
check("release 0.7 s", t2 > 0.65 and t2 < 0.75, t2) check("release = 5 plates + 8 sparks", peak == 13, peak)
calm = true local t3 = play("Critical") check("reduced motion ends, no chalk, 4 sparks", t3 < 1.1 and peak == 8, peak)
play("Rep") check("reduced motion rep: no chalk", peak == 3, peak)
check("nothing left alive or running", count() == 0 and step == nil, count())
print(fails == 0 and "ALL PASS" or fails .. " FAILED")
