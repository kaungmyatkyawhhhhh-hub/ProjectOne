"""python swap_test.py   RoadSwap29.luau in plain Lua 5.4 with a small made-up Studio: compiles, runs two batches in and out (29 Dec 2026)"""
import os, re, subprocess, sys, tempfile
from kit import ROOT
LUA = os.path.expanduser('~/OneDrive/Documents/lua-5.4.2_Win64_bin')


def plain(s):
    s = re.sub(r'\((\w+) :: any\)', r'\1', s)
    s = re.sub(r'([\w.]+) ([+-])= ', r'\1 = \1 \2 ', s)
    s = re.sub(r'if ([^\n]*?) then continue end', r'if \1 then goto next end', s)
    s = re.sub(r'(for [^\n]*? in )(?![^\n]*gmatch)([^\n]*?) do\b', r'\1iter(\2) do', s)
    out = []                                                     # "goto next" needs its label at the end of the loop
    for l in s.split('\n'):
        out.append(l)
    for i, l in enumerate(out):
        if 'goto next' in l:
            ind = re.match(r'\t*', l)[0]
            j = next(k for k in range(i, len(out)) if out[k] == ind[:-1] + 'end')
            out[j] = ind + '::next::\n' + out[j]
    return '\n'.join(out)


MOCK = r'''
function iter(t) return next, t end
local Inst = {}
Inst.__index = function(t, k)
	if Inst[k] then return Inst[k] end
	if k == "Parent" then return rawget(t, "_p") end
	if k == "Value" then return rawget(t, "_v") end
	for c in pairs(t._c) do if c.Name == k then return c end end
end
Inst.__newindex = function(t, k, v)
	if k == "Parent" then
		if t._p then t._p._c[t] = nil end
		rawset(t, "_p", v)
		if v then v._c[t] = true end
	elseif k == "Value" then rawset(t, "_v", v) else rawset(t, k, v) end
end
Instance = { new = function(c) return setmetatable({ _c = {}, _a = {}, Class = c, Name = c }, Inst) end }
function Inst:GetChildren() local o = {} for c in pairs(self._c) do o[#o + 1] = c end return o end
function Inst:GetDescendants() local o = {} for c in pairs(self._c) do o[#o + 1] = c for _, d in ipairs(c:GetDescendants()) do o[#o + 1] = d end end return o end
function Inst:FindFirstChild(n) for c in pairs(self._c) do if c.Name == n then return c end end end
function Inst:IsA(c) return self.Class == c end
function Inst:GetAttribute(k) return self._a[k] end
function Inst:SetAttribute(k, v) self._a[k] = v end
function Inst:GetFullName() return self.Name end
function Inst:Destroy() self.Parent = nil end
local waits = 0
task = { wait = function() waits = waits + 1 end }
workspace = { Yangon1to1 = { Roads = Instance.new("Folder") } }
local R, SS = workspace.Yangon1to1.Roads, Instance.new("ServerStorage")
game = { GetService = function() return SS end }
local M = Instance.new("Folder") M.Name = "Meshes" M.Parent = R
local function piece(cell, kind, id)
	local c = M:FindFirstChild("Cell_" .. cell)
	if not c then c = Instance.new("Model") c.Name = "Cell_" .. cell c.Parent = M end
	local p = Instance.new("MeshPart") p.Name = "RMesh" .. kind p.Color = "today" .. kind p.id = id p.Parent = c
	return p
end
for i = 1, 300 do piece(i .. "x1", "L", "old") piece(i .. "x1", "R", "old") end
local S = { place = function(h) local n = 0 for _, m in iter(h:GetDescendants()) do local k, c = m.Name:match("(%u+)_(%w+)s0") local p = piece(c, k, m.id) p.Color = "table" n = n + 1 end return n .. " placed" end }
local function pack(id, names) local h = Instance.new("Model") for _, n in ipairs(names) do local m = Instance.new("MeshPart") m.Name = n m.id = id m.Parent = h end return h end
local function look() local o = {} for _, p in ipairs(M:GetDescendants()) do if p.Class == "MeshPart" then local k = p.id .. p.Name .. p.Color o[k] = (o[k] or 0) + 1 end end local q = {} for k, v in pairs(o) do q[#q + 1] = k .. "=" .. v end table.sort(q) return table.concat(q, " ") end
local start = look()
local a = { name = "b", pieces = 2, list = "1x1 L\n2x1 L\n3x1 L", road = {}, median = {} }
local b = { name = "c1", pieces = 2, list = "1x1 L\n1x1 R", road = {}, median = {} }
print(X.go(S, a, { pack("B", { "L_1x1s0", "L_2x1s0" }) }))
local one = look() print(one)
print(X.go(S, a, {}), X.go(S, { name = "z", pieces = 3, list = "" }, {}))
print(X.go(S, b, { pack("C", { "L_1x1s0", "R_1x1s0" }) })) print(look()) print(X.state())
local r = X.undo("b") print(r) assert(r:find("first X.undo", 1, true))
r = X.done("c1") print(r) assert(r:find("first X.done", 1, true))
print(X.undo("c1")) assert(look() == one, look())
print(X.undo("b")) assert(look() == start, look()) print(X.state(), "waits", waits)
print(X.go(S, a, { pack("B", { "L_1x1s0", "L_2x1s0" }) }), X.done("b"), X.undo("b")) assert(look() == one)
-- driving boxes: a flat world of upright boxes, only heights count
local V = {} V.__index = function(t, k) if k == "Unit" then return t end return V[k] end
V.__add = function(a, b) return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end V.__sub = function(a, b) return Vector3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__mul = function(a, n) return Vector3.new(a.X * n, a.Y * n, a.Z * n) end function V:Cross() return self end
Vector3 = { new = function(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, V) end }
CFrame = { fromMatrix = function(p) return p end }
RaycastParams = { new = function() return {} end } Enum = { RaycastFilterType = { Include = 1 } }
local old = Instance.new("Folder") old.Name = "CollideOld" old.Parent = R
local function box(x, top, size, tag, name) local p = Instance.new("Part") p.Name = name p.Size = Vector3.new(size, 1, size) p.CFrame = Vector3.new(x, top - 0.5, 0) p:SetAttribute("RoadBox", tag) p.Parent = old return p end
workspace.Raycast = function(_, o, d) local best
	for _, p in ipairs(old:GetChildren()) do local c = p.CFrame local top = c.Y + 0.5
		if math.abs(c.X - o.X) < p.Size.X / 2 and top <= o.Y and top >= o.Y + d.Y and (not best or top > best.Position.Y) then best = { Instance = p, Position = Vector3.new(o.X, top, 0) } end end
	return best end
box(0, 11, 8, "R", "small") box(100, 11, 40, "R", "big") box(200, 11, 40, "P", "pave") box(300, 10, 8, "R", "right") box(400, 11, 8, nil, "other") box(500, 11, 8, "R", "smallOverIsland")
local e = { name = "e", pieces = 1, list = "5x1 R", road = {}, median = { { 500, 10, 0, 4, 4, 0, 0 } } }
for _, x in ipairs({ 0, 100, 200, 300, 400 }) do table.insert(e.road, { x, 10, 0, 4, 4, 0, 0 }) end
X.go(S, e, { pack("E", { "R_5x1s0" }) })
r = X.boxes(e) print(r)
assert(r:find("^2 boxes in, 1 were fine, 2 old boxes out %(1 small road boxes") and r:find("look at 3", 1, true))
print(X.undo("e")) assert(#old:GetChildren() == 6 and not R:FindFirstChild("CollideFix_Road29_e"))
'''
s = plain(open(os.path.join(ROOT, 'tools', 'road_surface', 'RoadSwap29.luau'), encoding='utf-8').read())
f = os.path.join(tempfile.gettempdir(), 'swap29_test.lua')
open(f, 'w', encoding='utf-8').write('X = (function()\n' + s + '\nend)\n' + MOCK.replace('local start = look()', 'X = X()\nlocal start = look()'))
print('compiles:', subprocess.run([os.path.join(LUA, 'luac54.exe'), '-p', f]).returncode == 0)
sys.exit(subprocess.run([os.path.join(LUA, 'lua.exe'), f]).returncode)
