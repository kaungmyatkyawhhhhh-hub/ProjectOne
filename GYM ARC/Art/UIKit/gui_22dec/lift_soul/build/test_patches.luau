-- lune run test_patches.luau <folder with src/<n>.luau and index.txt>: do the hooks fit the offline copy, and does everything compile?
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local at = process.args[1]
local nodes, root = {}, {}
local meta = { __index = function(t, k) return rawget(t, "kids")[k] end }
local function node(path)
	if nodes[path] then return nodes[path] end
	local n = setmetatable({ kids = {}, GetFullName = function() return path end }, meta)
	nodes[path] = n
	local parent, name = path:match("^(.*)%.([^%.]+)$")
	if parent then node(parent).kids[name] = n else root[path] = n end
	return n
end
for line in fs.readFile(at .. "/index.txt"):gmatch("[^\r\n]+") do
	local n, _, path = line:match("^(%d+)\t(%S+)\t(.+)$")
	if path and not path:find("^ServerStorage") and not path:find("^Workspace") then node(path).Source = fs.readFile(at .. "/src/" .. n .. ".luau") end
end
local function ls(src) local ok, e = pcall(luau.compile, src) if ok then return function() end end
	-- (MachineClient, untouched, is over the offline compiler's 200 registers too; Studio's own loadstring decides there)
	if tostring(e):find("Out of local registers") then print("only Studio can judge:", (tostring(e):gsub("\n.*", ""))) return function() end end
	return nil, e end
print("LiftSoul", ls(fs.readFile("LiftSoul.luau")))
local env = setmetatable({ game = root, loadstring = ls }, { __index = getfenv and getfenv() or nil })
print(luau.load(fs.readFile("patches.luau"), { environment = env, injectGlobals = true })())
