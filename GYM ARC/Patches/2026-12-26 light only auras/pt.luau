-- the patch on fake scripts holding the live copies: must give new/, a second run writes nothing, a spoiled base writes nothing. Then a dry run of LightAura on stand-ins.
local fs, luau = require("@lune/fs"), require("@lune/luau")
local base = {} for _, f in fs.readDir("base") do base[f:gsub("%.luau$", "")] = fs.readFile("base/" .. f) end
local function world(spoil)
	local function n(k) return { Name = k, Source = if spoil and k == "DragonAura" then base[k]:gsub("wearing", "waering") else base[k] } end
	local VFX = { AuraVFX = n("AuraVFX"), LoadedAura = n("LoadedAura"), NorthStarFX = n("NorthStarFX"), PolarisCompass = n("PolarisCompass"), DragonAura = n("DragonAura"), LiftKits = { NorthStar = n("NorthStar") } }
	function VFX:FindFirstChild(k) return rawget(self, k) end
	local SP = { AuraClient = n("AuraClient"), InventoryClient = n("InventoryClient") }
	function SP:FindFirstChild(k) return rawget(self, k) end
	return { VFX = VFX, Config = { GlowUI = n("GlowUI"), Auras = n("Auras") } }, { StarterPlayerScripts = SP }, { Server = { PlayerData = n("PlayerData"), AuraService = n("AuraService"), ActionService = n("ActionService") } }
end
local code = fs.readFile("patch.luau")
local function run(S, SP, SS)
	local env = { game = { GetService = function(_, k) return if k == "ReplicatedStorage" then { Shared = S } elseif k == "StarterPlayer" then SP elseif k == "ServerScriptService" then SS else { UpdateSourceAsync = function(_, at, fn) at.Source = fn(at.Source) end } end },
		loadstring = function(t) local ok, e = pcall(luau.compile, t) return if ok then function() end else nil, if ok then nil else e end,
		Instance = { new = function() return setmetatable({}, { __newindex = function(t, k, v) rawset(t, k, v) if k == "Parent" then v[t.Name] = t end end }) end } }
	return luau.load(luau.compile(code), { environment = env, injectGlobals = true })()
end
local bad = 0
local S, SP, SS = world() print(run(S, SP, SS))
local all = { S.Config.GlowUI, S.Config.Auras, S.VFX.AuraVFX, S.VFX.LoadedAura, S.VFX.NorthStarFX, S.VFX.PolarisCompass, S.VFX.DragonAura, S.VFX.LiftKits.NorthStar, SP.StarterPlayerScripts.AuraClient, SP.StarterPlayerScripts.InventoryClient, SS.Server.PlayerData, SS.Server.AuraService, SS.Server.ActionService }
for _, m in all do if m.Source ~= fs.readFile("new/" .. m.Name .. ".luau") then bad += 1 print("DIFFERENT", m.Name) end end
print("second time:", run(S, SP, SS))
local a, b, c = world(true) print("spoiled:", (run(a, b, c):sub(1, 120):gsub("\n", " | "))) if a.VFX.AuraVFX.Source ~= base.AuraVFX then bad += 1 print("WROTE ANYWAY") end
-- dry run
local R = require("@lune/roblox")
local stepFn, attrs, ghost = nil, { TestAuraLight = true }, 0
local function sig() return { Connect = function(_, f) stepFn = f return { Disconnect = function() stepFn = nil end } end } end
local Inst = { new = function(k) local o = R.Instance.new(k) return o end }
local ws = R.Instance.new("Folder")
local wsp = setmetatable({ GetAttribute = function(_, k) return attrs[k] end, FindFirstChild = function(_, k) return ws:FindFirstChild(k) end }, {})
local ok, err = pcall(function()
	local src = fs.readFile("LightAura.luau"):gsub('(%a[%w_]*) = ""', '%1 = "rbxassetid://1"'):gsub("folder.Parent = workspace", "folder.Parent = WS")
	local GlowUI = { Switch = {}, On = function() return true end }
	local mods = { GlowUI = GlowUI, Theme = { ReducedMotion = function() return false end }, LowEnd = { IsLowEnd = function() return false end }, Style = { AuraHues = { Red = { hue = 0 } } } }
	local Shared = { Config = { GlowUI = "GlowUI", Style = "Style" }, UI = { Theme = "Theme" }, LowEnd = "LowEnd" }
	local env = setmetatable({ script = { Parent = { Parent = Shared, FindFirstChild = function() return nil end } }, require = function(k) return mods[k] or error("no module") end, workspace = wsp, WS = ws, Instance = Inst,
		game = { GetService = function(_, k) return if k == "RunService" then { IsStudio = function() return true end, RenderStepped = sig() } elseif k == "Players" then { GetPlayerFromCharacter = function() return nil end } else { TouchEnabled = false } end } }, { __index = function(_, k) return R[k] end })
	for _, k in { "Color3", "UDim2", "Vector2", "Vector3", "CFrame", "Enum", "NumberRange", "NumberSequence", "NumberSequenceKeypoint", "ColorSequence" } do env[k] = R[k] end
	local L = luau.load(luau.compile(src), { environment = env, injectGlobals = true })()
	local ch = R.Instance.new("Model")
	local function part(n, y, sx, sy, sz) return { Name = n, Size = R.Vector3.new(sx, sy, sz), Position = R.Vector3.new(0, y, 0), CFrame = R.CFrame.new(0, y, 0), LocalTransparencyModifier = 0, Parent = true } end
	local body = { HumanoidRootPart = part("HumanoidRootPart", 3, 2, 2, 1), UpperTorso = part("UpperTorso", 3.4, 2, 1.6, 1), Head = part("Head", 4.7, 1.2, 1.2, 1.2), RightUpperArm = part("RightUpperArm", 3.4, 1, 1.2, 1) }
	local fake = { FindFirstChild = function(_, k) return body[k] end, FindFirstChildOfClass = function() return { HipHeight = 2 } end }
	-- (stand-ins can't hold real instances: the adornee and the spark point are skipped)
	local realNew = Inst.new
	Inst.new = function(k) local o = realNew(k) return setmetatable({}, { __index = function(_, p) if p == "Destroy" then return function() ghost += 1 end end return o[p] end, __newindex = function(_, p, v) if p == "Adornee" or p == "Parent" then return end o[p] = v end }) end
	for look in L.Looks do
		assert(L.Use(look), look .. " not used") assert(L.Use(look .. "@Red")) local h = assert(L.Build(fake, look .. "@Red", nil), look)
		h:SetPower(1) stepFn(0.1) h:Burst() stepFn(0.1) h:SetLOD(1) h:SetLOD(2) stepFn(0.1) print(look, #h._cards .. " cards", h._cards[1].card.Size.X.Scale // 0.01 / 100 .. " studs") h:Destroy()
	end
	assert(stepFn == nil, "loop still runs") GlowUI.Switch.AuraLight = false attrs.TestAuraLight = nil assert(not L.Use("elemental"), "off is not off") assert(not L.Use("ember"))
end)
if not ok then bad += 1 print("DRY RUN: " .. tostring(err)) end
print(if bad == 0 then "PASS" else "FAIL")
