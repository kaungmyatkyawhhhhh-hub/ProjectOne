-- the wait in GrowthFX before the real body is shown again, cut out of the patched script and run on a made-up clock: lune run reveal.luau <folder with ReplicatedStorage.Shared.VFX.GrowthFX.luau> [today]
local fs, luau, process = require("@lune/fs"), require("@lune/luau"), require("@lune/process")
local src = fs.readFile(process.args[1] .. "/ReplicatedStorage.Shared.VFX.GrowthFX.luau"):gsub("\r\n", "\n")
if process.args[2] ~= "today" then for _, e in require("../edits") do if e[1]:match("GrowthFX$") then for _, p in e[2] do local a, b = src:find(p[1], 1, true) assert(a and not src:find(p[1], b + 1, true)) src = src:sub(1, a - 1) .. p[2] .. src:sub(b + 1) end end end end
local a, b = assert(src:find("\t\tlocal info = serverInfo\n", 1, true)), assert(src:find("\t\t-- 4. the reveal", 1, true))
local part = luau.load("return function(serverInfo, st, character, oldVersion, toShown, fromShown, player, GrowthSpurts, os, task)\n" .. src:sub(a, b - 1) .. "\nend")()
local fails = 0
-- on = when the size is on; version = when BodyVersion comes; both in seconds after the server's answer. -> when the body is shown
local function run(name, spurts, on, version, switch, from, to, gone)
	local t, before = 0, if spurts == 1 then 0 else 6 local st = {}
	part({ spurts = spurts }, st, { GetAttribute = function() return if t >= version then 2 else 1 end, Parent = if gone then nil else true }, 1, 2, 1, { GetAttribute = function() return if on and t >= on then before + 6 else before end },
		{ FirstGrowthSince = function() return switch end, FirstGrowth = { trunk = { 6 } } }, { clock = function() return t end }, { wait = function(s) t += math.max(s or 0, 1 / 60) end })
	local ok = t >= from - 1e-6 and t <= to + 0.04 if not ok then fails += 1 end
	print(string.format("%s  %s: shown %.2f s after the server's answer", if ok then "PASS" else "FAIL", name, t))
end
run("quick phone, the size is on before BodyVersion", 1, 0.3, 0.37, 1, 0.47, 0.5)
run("a child who tapped, the size is on after 1.2 s", 1, 1.2, 0.37, 1, 1.2, 1.25)
run("slow connection, the size is on after 1.9 s", 1, 1.9, 0.37, 1, 1.9, 1.95)
run("the size never comes: not longer than 2 s more", 1, nil, 0.37, 1, 2.4, 2.5)
run("growth 2: as today", 2, 1.2, 0.37, 1, 0.47, 0.5)
run("switch off: as today", 1, 1.2, 0.37, nil, 0.47, 0.5)
run("the character is gone: no waiting", 1, nil, 0.37, 1, 0.47, 0.5, true)
print(if fails == 0 then "== ALL PASS" else "== " .. fails .. " FAIL")
