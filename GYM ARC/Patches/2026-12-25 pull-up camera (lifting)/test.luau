-- lune run test : OwnBodyCameraClient in a fake world, then the four files compile
local fs, luau = require("@lune/fs"), require("@lune/luau")
for _, f in { "OwnBodyCameraClient.luau", "patch.luau", "check.luau", "trace.luau" } do luau.compile(fs.readFile(f)) end
local step
local function attrs(t) t.a = {} function t:GetAttribute(k) return self.a[k] end return t end
local function part(on) local p = { Parent = true, CanCollide = on, Anchored = false } function p:IsA() return true end return p end
local function body()
	local c = { UpperTorso = part(true), LowerTorso = part(true), Head = part(true), LeftHand = part(false), HumanoidRootPart = part(false) }
	function c:FindFirstChild(n) return rawget(self, n) end
	return c
end
local me, RS = attrs({}), attrs({})
me.Character = body()
local services = { Players = { LocalPlayer = me }, ReplicatedStorage = RS, RunService = { BindToRenderStep = function(_, _, _, f) step = f end } }
luau.load(fs.readFile("OwnBodyCameraClient.luau"), { environment = { game = { GetService = function(_, n) return services[n] end },
	Enum = { RenderPriority = { Camera = { Value = 200 } } } }, injectGlobals = true })()
local n = 0
local function is(c, want, what)
	local got = c.UpperTorso.CanCollide and c.LowerTorso.CanCollide and c.Head.CanCollide
	local none = not (c.UpperTorso.CanCollide or c.LowerTorso.CanCollide or c.Head.CanCollide)
	assert(if want then got else none, "FAIL " .. what) n += 1
end
local c = me.Character
step() is(c, true, "walking")
me.a.OnMachine = true step() is(c, true, "on, not held yet")
c.HumanoidRootPart.Anchored = true step() is(c, false, "held")
c.UpperTorso.CanCollide = true step() is(c, false, "the Humanoid turned it on again")
RS.a.OwnBodyClear = false step() is(c, true, "switched off")
RS.a.OwnBodyClear = true step() is(c, false, "switched on")
me.a.OnMachine = nil c.HumanoidRootPart.Anchored = false step() is(c, true, "got off")
me.a.OnMachine = true c.HumanoidRootPart.Anchored = true step() is(c, false, "second visit")
me.Character = nil step() is(c, true, "no character")
local b = body() me.Character = b me.a.OnMachine = nil step() is(b, true, "respawned")
assert(b.LeftHand.CanCollide == false, "FAIL a hand was turned on")
print(n .. " of 10 pass, 4 files compile")
