-- lune run apply_pages.luau <folder with GlowUI, GlowStore of today> <folder with the money session's StoreClient> <out>: patch 13 on copies, on top of the shop settings patch; a second run must stop
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local a, m, out = process.args[1], process.args[2], process.args[3]
local meta = { __index = function(t, k) return rawget(t, "kids")[k] end }
local function node(name, kids, src) return setmetatable({ Name = name, Source = src, kids = kids or {}, GetFullName = function() return name end, FindFirstChild = function(self, k) return rawget(self, "kids")[k] end }, meta) end
local ui, store, client = node("GlowUI", nil, fs.readFile(a .. "/GlowUI.luau")), node("GlowStore", nil, fs.readFile(a .. "/GlowStore.luau")), node("StoreClient", nil, fs.readFile(m .. "/StoreClient.luau"))
local services = { ReplicatedStorage = node("RS", { Shared = node("Shared", { Config = node("Config", { GlowUI = ui }), UI = node("UI", { GlowStore = store }) }) }), StarterPlayer = node("SP", { StarterPlayerScripts = node("SPS", { StoreClient = client }) }),
	ScriptEditorService = { UpdateSourceAsync = function(_, item, fn) item.Source = fn() end } }
local function run() return luau.load(fs.readFile("../patches/13_shop_pages.luau"), { environment = { game = { GetService = function(_, n) return services[n] end }, loadstring = function(s) local ok, e = pcall(luau.compile, s) if ok then return function() end end return nil, tostring(e) end }, injectGlobals = true })() end
print(run())
print("again:", (run():sub(1, 60)))
for _, n in { ui, store, client } do fs.writeFile(out .. "/" .. n.Name .. ".luau", n.Source) end
