-- lune run test_kit.luau : runs NorthStar_v3.luau on a fake clock (no Studio). Checks length, one moment per frame, chip counts, pooling.
local fs, luau, rbx = require("@lune/fs"), require("@lune/luau"), require("@lune/roblox")
local clock, step, deferred, made = 100, nil, {}, 0
local calm, touch = false, false
local function part(name)
	local p = { Name = name, Size = rbx.Vector3.new(2, 0.1, 2), Transparency = 0, Parent = true }
	function p:Clone() made += 1 return part(name) end
	function p:GetAttribute() return rbx.Vector3.new(0, 0.02, 0) end
	return p
end
local lib = {}
function lib:GetChildren() return {} end
function lib:FindFirstChild(n) self[n] = self[n] or part(n) return self[n] end
local gear = { WaitForChild = function() return lib end }
local empty = { FindFirstChild = function() return nil end, CurrentCamera = { CFrame = rbx.CFrame.new(0, 10, 20) } }
local services = { ContentProvider = {},
	RunService = { RenderStepped = { Connect = function(_, f) step = f return { Disconnect = function() step = nil end } end } },
	Players = { LocalPlayer = {} }, UserInputService = setmetatable({ MouseEnabled = true }, { __index = function(_, k) return k == "TouchEnabled" and touch end }),
	ReplicatedStorage = { WaitForChild = function() return gear end },
}
local env = { game = { GetService = function(_, n) return services[n] end }, workspace = empty, os = { clock = function() return clock end },
	Color3 = rbx.Color3, Vector3 = rbx.Vector3, CFrame = rbx.CFrame, Enum = rbx.Enum, UserSettings = function() error("n/a") end,
	task = { defer = function(f) table.insert(deferred, f) end, spawn = function() end } }
local Kit = luau.load(luau.compile(fs.readFile("NorthStar_v3.luau")), { environment = env, injectGlobals = true, debugName = "kit" })()
local parts
local api = { floorAt = function() return rbx.Vector3.new(0, 0, 0) end, look = function() return calm, calm and 0.65 or 1, calm and 0.7 or 1 end,
	bodyScale = function() return 1 end, folder = function() return true end }
local who = { Parent = true, Name = "a", FindFirstChild = function() return nil end }
local fails = 0
local function check(name, ok, got) if not ok then fails += 1 end print((ok and "PASS " or "FAIL ") .. name .. "  " .. tostring(got)) end
local function play(...)
	for _, k in { ... } do Kit[k](who, nil, api, true) end
	local d = deferred deferred = {} for _, f in d do f() end
	local t0, frames = clock, 0
	while step and frames < 400 do step() clock += 1 / 60 frames += 1 end
	return clock - t0, #d
end
local t = play("Rep") check("rep under 0.3 s (+1 frame)", t <= 0.3 + 1 / 60, t) check("rep parts: star 5 + chips 6", made == 11, made)
made = 0 play("Rep") check("second rep reuses every part", made == 0, made)
made = 0 local t2, n = play("Rep", "Finish", "Critical") check("three moments on one frame = one play", n == 1, n)
check("release 0.7 s", t2 > 0.65 and t2 < 0.75, t2) check("release adds 2 arcs + chips to 16 at most", made <= 6 + 10, made)
calm = true made = 0 local t3 = play("Critical") check("reduced motion ends", t3 < 1.1, t3)
calm = false check("nothing left running", step == nil, step == nil)
print(fails == 0 and "ALL PASS" or fails .. " FAILED")
