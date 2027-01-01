"""dump_lanes.py (1 Jan 2027): the traffic's finished lane graph (shared/RivieraTraffic.build, the real one) as a file for bake_roads.py
and test_routes.py: build/swarm34/map/lanes.json = { lanes = [{road, way, lane, closed, pts}], dead = [[lane, piece]...], turns = [[lane, piece, lane, piece]] }
  python tools/map/dump_lanes.py"""
import glob, os, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
sys.dont_write_bytecode = True; sys.path.insert(0, ROOT + "/tools/ui_pack")
import luau
OUT = ROOT + "/build/swarm34/map/lanes.json"
LUA = r'''
local DIR, OUT = arg[1], arg[2]
local R = dofile(arg[3])
local silent = setmetatable({}, { __index = function() return function() end end })
local have = {}
local function parent() return setmetatable({}, { __index = function(_, k)
	if k == "WaitForChild" then return function(_, n) return n end end
	if k == "FindFirstChild" then return function(_, n) local f = io.open(DIR .. "/" .. n .. ".lua") if f then f:close() return n end end end
	return k end }) end
script = { Parent = parent(), FindFirstChild = function() end, WaitForChild = function(_, n) return n end }
function require(n)
	if have[n] then return have[n] end
	if n == "CityLayout" then have[n] = { buildGraph = function() return { all = {} } end } return have[n] end
	if n == "Config" then have[n] = { Traffic = { StreetLanes = 1 } } return have[n] end
	local f = assert(io.open(DIR .. "/" .. n .. ".lua"), n) local t = f:read("a") f:close()
	have[n] = assert(load(t, "@" .. n))() return have[n]
end
game = nil
local g = require("RivieraTraffic").build()
local at, o = {}, assert(io.open(OUT, "w"))
for li, row in pairs(g.rows) do for k, p in pairs(row) do at[p] = { li, k } end end
o:write('{"lanes":[')
for i, l in ipairs(g.lanesData) do
	if i > 1 then o:write(",\n") end
	local t = {} for j, v in ipairs(l.pts) do t[j] = string.format("%.1f", v) end
	o:write(string.format('{"road":%q,"way":%d,"lane":%d,"kind":%q,"closed":%s,"skip":%s,"y":%s,"pts":[%s]}', l.road or "", math.floor(l.way or 0), math.floor(l.lane or 0), l.kind or "", tostring(l.closed == true), tostring(l.skip == true), tostring(l.yangon == true), table.concat(t, ",")))
end
o:write('],\n"live":[')
local first = true
for li, row in pairs(g.rows) do for k, p in pairs(row) do if not g.dead[p] then
	o:write(first and "" or ",", "[" .. li .. "," .. k .. "]") first = false
end end end
o:write('],\n"links":[')
first = true
for li, row in pairs(g.rows) do for k, p in pairs(row) do if not g.dead[p] then
	for _, nx in ipairs(p.next) do
		local a, turn = at[nx], 0
		if not a then a = at[nx.next[1]] turn = 1 end
		if turn == 1 or a[1] ~= li or a[2] ~= k + 1 then o:write(first and "" or ",", string.format("[%d,%d,%d,%d]", li, k, a[1], a[2])) first = false end
	end
end end end
o:write("]}") o:close()
print(#g.all, #g.lanes)
'''
tmp = tempfile.mkdtemp()
try:
    for f in glob.glob(ROOT + "/src/shared/Riviera*.lua") + glob.glob(ROOT + "/src/shared/YangonLanes*.lua") + glob.glob(ROOT + "/src/shared/YangonDeckFix.lua"):
        n = os.path.basename(f)[:-4]
        t = open(f, encoding="utf-8").read()
        open(f"{tmp}/{n}.lua", "w", encoding="utf-8").write(t if "Lanes" in n else luau.convert(t, n)[0])
    open(tmp + "/run_.lua", "w", encoding="utf-8").write(LUA)
    sys.exit(subprocess.call(["lua", tmp + "/run_.lua", tmp, OUT, ROOT + "/tools/ui_pack/roblox.lua"]))
finally:
    shutil.rmtree(tmp, True)
