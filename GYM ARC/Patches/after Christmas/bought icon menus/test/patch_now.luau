-- lune run patch_now.luau <patches/x.luau> <folder with live copies> [out folder]: does the patch find every piece exactly once in those copies, and does the result compile? Writes nothing in the game
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local patch, at, out = process.args[1], process.args[2], process.args[3]
local source, new = {}, {}
for _, f in fs.readDir(at) do if f:sub(-5) == ".luau" then source[f:sub(1, -6)] = fs.readFile(at .. "/" .. f) end end
local function item(path, name) return setmetatable({ path = path, GetFullName = function() return name end }, { __index = function(_, k)
	if k == "Source" then return source[path] or error("no copy of " .. path) end
	return item(if name == "Config" then "Config_" .. k else k, k) end, __newindex = function(_, _, v) new[path] = v end }) end
local env = { game = { GetService = function(_, s) return if s == "ScriptEditorService" then { UpdateSourceAsync = function(_, i, fn) new[i.path] = fn() end } else item(s, s) end },
	loadstring = function(s) local ok, e = pcall(luau.compile, s) return if ok then true else nil, e end }
print(luau.load(fs.readFile(patch), { environment = env, injectGlobals = true })())
if out then for path, text in new do fs.writeFile(out .. "/" .. path .. ".luau", text) end end
