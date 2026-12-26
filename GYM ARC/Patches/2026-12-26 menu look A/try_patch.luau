-- try the patch on fake scripts holding the old modules: must equal the new ones; a changed place must write nothing
local fs, luau = require("@lune/fs"), require("@lune/luau")
local function world(spoil)
	local kids, IM = {}, nil
	local function node(name, src) return { Name = name, Source = src } end
	local IconMenus = node("IconMenus", fs.readFile("OLD/IconMenus.luau"))
	for _, f in fs.readDir("OLD/IconMenus") do local n = f:gsub("%.luau$", "") IconMenus[n] = node(n, fs.readFile("OLD/IconMenus/" .. f)) end
	function IconMenus:FindFirstChild(n) return rawget(self, n) end
	if spoil then IconMenus.Walk.Source = IconMenus.Walk.Source:gsub("count", "cuont") end
	local S = { UI = { IconMenus = IconMenus }, Config = { IconArt = node("IconArt", fs.readFile("OLD/IconArt.luau")), GlowUI = node("GlowUI", fs.readFile("out/GlowUI.luau")), UI = node("UI", "local UI = {}\n\nreturn UI\n") } }
	return S
end
local code = fs.readFile("patch.luau")
local function run(S)
	local env = { game = { GetService = function(_, n) if n == "ReplicatedStorage" then return { Shared = S } end return { UpdateSourceAsync = function(_, at, fn) at.Source = fn(at.Source) end } end },
		loadstring = function(t) local ok, e = pcall(luau.compile, t) return if ok then function() end else nil, if ok then nil else e end,
		Instance = { new = function() return setmetatable({}, { __newindex = function(t, k, v) rawset(t, k, v) if k == "Parent" then v[t.Name] = t end end }) end } }
	return luau.load(luau.compile(code), { environment = env, injectGlobals = true })()
end
local S = world() print(run(S))
local bad = 0
for _, f in fs.readDir("modules/IconMenus") do local n = f:gsub("%.luau$", "") if S.UI.IconMenus[n].Source ~= fs.readFile("modules/IconMenus/" .. f) then bad += 1 print("DIFFERENT", n) end end
if S.UI.IconMenus.Source ~= fs.readFile("modules/IconMenus.luau") or S.Config.IconArt.Source ~= fs.readFile("modules/IconArt.luau") then bad += 1 print("DIFFERENT top") end
print("second time:", run(S))
local T = world(true) local before = T.UI.IconMenus.Dress.Source print("spoiled:", (run(T):gsub("\n", " | "):sub(1, 160))) if T.UI.IconMenus.Dress.Source ~= before then bad += 1 print("WROTE ANYWAY") end
print(if bad == 0 then "PASS" else "FAIL")
