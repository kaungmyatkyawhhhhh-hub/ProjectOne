-- fake.lua: just enough Roblox for the prison's own scripts under plain Lua 5.4: vectors, frames, instances with attributes and
-- signals, a clock that the test moves (task.*). dofile it, then F.load(name, path) and F.run(seconds). A property or method that
-- nobody gave an instance is nil, a method that does not matter (Play, Destroy ...) does nothing.
local F = { now = 1000, mods = {}, paths = {} }
math.clamp = function(x, a, b) return x < a and a or x > b and b or x end
math.round = function(x) return math.floor(x + 0.5) end
math.sign = function(x) return x > 0 and 1 or x < 0 and -1 or 0 end
table.clear = function(t) for k in pairs(t) do t[k] = nil end end
table.find = function(t, x) for i, v in ipairs(t) do if v == x then return i end end end
table.create = function(n, x) local t = {} for i = 1, x ~= nil and n or 0 do t[i] = x end return t end
-- (what luau.py leaves behind: joining words, `words {x}`, and a loop over a table without pairs, in order like Luau's)
local format = string.format
string.format = function(f, ...)
	local a = table.pack(...)
	local i = 0
	for kind in f:gsub("%%%%", ""):gmatch("%%[-+ #0-9.]*(%a)") do i = i + 1 if kind == "d" and type(a[i]) == "number" then a[i] = math.floor(a[i]) end end
	return format(f, table.unpack(a, 1, a.n))
end
local function plain(x) return math.type(x) == "float" and x == math.floor(x) and format("%d", x) or tostring(x) end
function __cat(a, b) return plain(a) .. plain(b) end
function __fmt(...) local o = {} for i, x in ipairs({ ... }) do o[i] = plain(x) end return table.concat(o) end
function __iter(a, b, c)
	if type(a) ~= "table" or b ~= nil then return a, b, c end
	return next, a, nil
end

---------------------------------------------------------------------
local V = {}
local function vec(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V) end
V.__index = function(a, k)
	if k == "Magnitude" then return math.sqrt(a.X * a.X + a.Y * a.Y + a.Z * a.Z) end
	if k == "Unit" then local m = math.sqrt(a.X * a.X + a.Y * a.Y + a.Z * a.Z) return vec(a.X / m, a.Y / m, a.Z / m) end
	return V[k]
end
V.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V.__sub = function(a, b) return vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V.__unm = function(a) return vec(-a.X, -a.Y, -a.Z) end
V.__mul = function(a, b)
	if type(a) == "number" then a, b = b, a end
	if type(b) == "number" then return vec(a.X * b, a.Y * b, a.Z * b) end
	return vec(a.X * b.X, a.Y * b.Y, a.Z * b.Z)
end
V.__div = function(a, b) return vec(a.X / b, a.Y / b, a.Z / b) end
V.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
function V:Dot(b) return self.X * b.X + self.Y * b.Y + self.Z * b.Z end
function V:Cross(b) return vec(self.Y * b.Z - self.Z * b.Y, self.Z * b.X - self.X * b.Z, self.X * b.Y - self.Y * b.X) end
function V:Lerp(b, t) return vec(self.X + (b.X - self.X) * t, self.Y + (b.Y - self.Y) * t, self.Z + (b.Z - self.Z) * t) end
Vector3 = { new = vec, zero = vec(), one = vec(1, 1, 1), xAxis = vec(1, 0, 0), yAxis = vec(0, 1, 0), zAxis = vec(0, 0, 1) }

local C = {}
local function frame(p, x, y, z) return setmetatable({ Position = p, XVector = x, YVector = y, ZVector = z }, C) end
local function turn(c, a) local x, y, z = c.XVector, c.YVector, c.ZVector return vec(x.X * a.X + y.X * a.Y + z.X * a.Z, x.Y * a.X + y.Y * a.Y + z.Y * a.Z, x.Z * a.X + y.Z * a.Y + z.Z * a.Z) end
C.__index = function(c, k)
	if k == "X" or k == "Y" or k == "Z" then return c.Position[k] end
	if k == "RightVector" then return c.XVector elseif k == "UpVector" then return c.YVector elseif k == "LookVector" then return -c.ZVector end
	if k == "Rotation" then return frame(vec(), c.XVector, c.YVector, c.ZVector) end
	return C[k]
end
C.__mul = function(a, b)
	if getmetatable(b) == C then return frame(a.Position + turn(a, b.Position), turn(a, b.XVector), turn(a, b.YVector), turn(a, b.ZVector)) end
	return a.Position + turn(a, b)
end
C.__add = function(a, b) return frame(a.Position + b, a.XVector, a.YVector, a.ZVector) end
C.__sub = function(a, b) return a + b * -1 end
function C:PointToObjectSpace(p) local d = p - self.Position return vec(d:Dot(self.XVector), d:Dot(self.YVector), d:Dot(self.ZVector)) end
function C:PointToWorldSpace(p) return self * p end
function C:VectorToWorldSpace(p) return turn(self, p) end
function C:VectorToObjectSpace(d) return vec(d:Dot(self.XVector), d:Dot(self.YVector), d:Dot(self.ZVector)) end
function C:Inverse()
	local x, y, z = self.XVector, self.YVector, self.ZVector
	local o = frame(vec(), vec(x.X, y.X, z.X), vec(x.Y, y.Y, z.Y), vec(x.Z, y.Z, z.Z))
	return o + turn(o, self.Position) * -1
end
function C:Lerp(b, t)
	local z = self.ZVector:Lerp(b.ZVector, t).Unit
	local x = self.YVector:Lerp(b.YVector, t):Cross(z).Unit
	return frame(self.Position:Lerp(b.Position, t), x, z:Cross(x), z)
end
local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
CFrame = { identity = frame(vec(), X, Y, Z) }
CFrame.new = function(a, b, c) return frame(type(a) == "table" and a or vec(a, b, c), X, Y, Z) end
CFrame.fromMatrix = function(p, x, y, z) return frame(p, x, y, z or x:Cross(y)) end
local function about(k, a)
	local c, s = math.cos(a), math.sin(a)
	local function r(q) return q * c + k:Cross(q) * s + k * (k:Dot(q) * (1 - c)) end
	return frame(vec(), r(X), r(Y), r(Z))
end
CFrame.Angles = function(x, y, z) return about(X, x) * about(Y, y) * about(Z, z) end
CFrame.lookAt = function(p, to, up) local z = (p - to).Unit local x = (up or Y):Cross(z).Unit return frame(p, x, z:Cross(x), z) end
typeof = function(a) local m = getmetatable(a) return m == V and "Vector3" or m == C and "CFrame" or (type(a) == "table" and rawget(a, "_i")) and "Instance" or type(a) end

-- plain values: what they hold does not matter here
local function value(kind) return setmetatable({}, { __index = function(_, k) return function(...) return { kind = kind, k, ... } end end }) end
Color3, UDim2, UDim, Vector2, ColorSequence, NumberSequence, NumberSequenceKeypoint, NumberRange, TweenInfo, Font, Rect = value("Color3"), value("UDim2"), value("UDim"), value("Vector2"), value("ColorSequence"), value("NumberSequence"), value("NumberSequenceKeypoint"), value("NumberRange"), value("TweenInfo"), value("Font"), value("Rect")
RaycastParams = { new = function() return { FilterDescendantsInstances = {} } end }
Enum = setmetatable({}, { __index = function(t, k)
	local e = setmetatable({}, { __index = function(u, n) local item = { Name = n, EnumType = k, Value = 200 } rawset(u, n, item) return item end })
	rawset(t, k, e)
	return e
end })
Random = { new = function(seed) local r = {} function r:NextNumber(a, b) return (a or 0) + math.random() * ((b or 1) - (a or 0)) end function r:NextInteger(a, b) return math.random(a, b) end return r end }

---------------------------------------------------------------------
-- the clock
---------------------------------------------------------------------
local jobs = {}
local function at(when, co, ...) jobs[#jobs + 1] = { when = when, co = co, args = table.pack(...), n = #jobs } end
local function go(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then F.errors[#F.errors + 1] = tostring(err) .. "\n" .. debug.traceback(co) end
end
F.errors = {}
task = {}
local function thread(f, ...) if type(f) == "thread" then return f end return coroutine.create(f) end
task.spawn = function(f, ...) local co = thread(f) go(co, ...) return co end
task.defer = function(f, ...) local co = thread(f) at(F.now, co, ...) return co end
task.delay = function(s, f, ...) local co = thread(f) at(F.now + s, co, ...) return co end
task.wait = function(s) local t = F.now at(F.now + math.max(s or 0, 1 / 60), coroutine.running()) coroutine.yield() return F.now - t end
task.cancel = function(co) for i = #jobs, 1, -1 do if jobs[i].co == co then table.remove(jobs, i) end end end
-- frame(dt) is called 60 times a second when given
function F.run(seconds, frameOf)
	local till = F.now + seconds
	while F.now < till do
		F.now = F.now + 1 / 60
		if frameOf then frameOf(1 / 60) end
		local due = {}
		for i = #jobs, 1, -1 do
			if jobs[i].when <= F.now + 1e-9 then due[#due + 1] = table.remove(jobs, i) end
		end
		table.sort(due, function(a, b) return a.when < b.when or a.when == b.when and a.n < b.n end)
		for _, j in ipairs(due) do go(j.co, table.unpack(j.args, 1, j.args.n)) end
	end
end
os.clock = function() return F.now end
time, tick = os.clock, os.clock

---------------------------------------------------------------------
-- instances
---------------------------------------------------------------------
local function signal()
	local s = { list = {} }
	function s:Connect(f) local c = { f = f } s.list[#s.list + 1] = c function c:Disconnect() for i, x in ipairs(s.list) do if x == c then table.remove(s.list, i) return end end end return c end
	s.Once = function(self, f) local c c = self:Connect(function(...) c:Disconnect() f(...) end) return c end
	s.connect = s.Connect
	function s:Fire(...) for _, c in ipairs({ table.unpack(s.list) }) do task.spawn(c.f, ...) end end
	function s:Wait() local co = coroutine.running() local c c = s:Connect(function(...) c:Disconnect() at(F.now, co, ...) end) return coroutine.yield() end
	return s
end
F.signal = signal
local M, tags, taggedIn = {}, {}, {}
local EVENTS = { ChildAdded = true, ChildRemoved = true, Activated = true, Triggered = true, OnClientEvent = true, PlayerAdded = true, PlayerRemoving = true, CharacterAdded = true, InputBegan = true, InputEnded = true, InputChanged = true, Died = true, Stepped = true, Heartbeat = true, RenderStepped = true, PreSimulation = true, PromptShown = true, MouseButton1Down = true, Ended = true, Destroying = true, PreAnimation = true }
local PARTS = { Part = true, MeshPart = true, Seat = true }
local I = {}
local function inst(class, name, parent)
	local o = setmetatable({ _i = true, _p = { ClassName = class, Name = name or class }, _a = {}, _kids = {}, _s = {} }, I)
	if PARTS[class] then o._p.CFrame, o._p.Size, o._p.Transparency, o._p.CanCollide, o._p.LocalTransparencyModifier, o._p.MaterialVariant = CFrame.identity, vec(1, 1, 1), 0, true, 0, "" end
	if class == "Attachment" then o._p.CFrame = CFrame.identity end
	if parent then o.Parent = parent end
	return o
end
F.inst = inst
Instance = { new = function(class, parent) return inst(class, nil, parent) end }
I.__index = function(o, k)
	local p = rawget(o, "_p")
	if k == "Position" and p.CFrame then return p.CFrame.Position end
	if k == "WorldPosition" and p.CFrame then local up = p.Parent and p.Parent._p.CFrame return up and up * p.CFrame.Position or p.CFrame.Position end
	if p[k] ~= nil then return p[k] end
	if EVENTS[k] then p[k] = signal() return p[k] end
	if M[k] then return M[k] end
	for _, c in ipairs(o._kids) do if c._p.Name == k then return c end end
	return nil
end
I.__newindex = function(o, k, x)
	local p = o._p
	if k == "Parent" then
		if p.Parent then for i, c in ipairs(p.Parent._kids) do if c == o then table.remove(p.Parent._kids, i) break end end end
		p.Parent = x
		if x then x._kids[#x._kids + 1] = o if rawget(x._p, "ChildAdded") then x.ChildAdded:Fire(o) end end
		return
	elseif k == "Position" or k == "WorldPosition" then
		p.CFrame = CFrame.new(x)
		return
	elseif k == "CFrame" then
		assert(getmetatable(x) == C and x.Position.X == x.Position.X, "a broken CFrame for " .. tostring(p.Name))
	end
	F.writes = (F.writes or 0) + 1
	p[k] = x
end
function M:GetAttribute(k) return self._a[k] end
function M:SetAttribute(k, x)
	if self._a[k] == x then return end
	self._a[k] = x
	if self._s[k] then self._s[k]:Fire() end
end
function M:GetAttributes() return self._a end
function M:GetAttributeChangedSignal(k) self._s[k] = self._s[k] or signal() return self._s[k] end
function M:GetPropertyChangedSignal(k) self._s["." .. k] = self._s["." .. k] or signal() return self._s["." .. k] end
function M:FindFirstChild(n, deep) for _, c in ipairs(self._kids) do if c._p.Name == n then return c end if deep then local d = c:FindFirstChild(n, true) if d then return d end end end end
function M:FindFirstChildOfClass(n) for _, c in ipairs(self._kids) do if c._p.ClassName == n then return c end end end
M.FindFirstChildWhichIsA = M.FindFirstChildOfClass
function M:WaitForChild(n) return assert(self:FindFirstChild(n), "no child " .. n .. " in " .. tostring(self._p.Name)) end
function M:GetChildren() return { table.unpack(self._kids) } end
function M:GetDescendants() local out = {} local function walk(o) for _, c in ipairs(o._kids) do out[#out + 1] = c walk(c) end end walk(self) return out end
function M:IsA(c) local k = self._p.ClassName return k == c or c == "Instance" or c == "BasePart" and PARTS[k] == true or c == "Light" and (k == "PointLight" or k == "SpotLight" or k == "SurfaceLight") or c == "GuiObject" and (k == "Frame" or k == "ImageLabel") end
function M:Clone() local o = inst(self._p.ClassName) for k, x in pairs(self._p) do if k ~= "Parent" and not (type(x) == "table" and x.list) then o._p[k] = x end end for k, x in pairs(self._a) do o._a[k] = x end for _, c in ipairs(self._kids) do c:Clone().Parent = o end return o end
function M:Destroy() self.Parent = nil self._p.destroyed = true if rawget(self._p, "Destroying") then self.Destroying:Fire() end end
function M:IsDescendantOf(a) local p = self._p.Parent while p do if p == a then return true end p = p._p.Parent end return false end
function M:GetPivot() local r = self._p.PrimaryPart or self:FindFirstChild("HumanoidRootPart") or self return r.CFrame end
function M:PivotTo(cf) local r = self._p.PrimaryPart or self:FindFirstChild("HumanoidRootPart") or self r.CFrame = cf end
function M:AddTag(t) tags[t] = tags[t] or {} tags[t][self] = true if taggedIn[t] then taggedIn[t]:Fire(self) end end
function M:HasTag(t) return tags[t] ~= nil and tags[t][self] == true end
for _, n in ipairs({ "Play", "Stop", "Pause", "Move", "ClearAllChildren", "Emit", "ChangeState", "SetStateEnabled", "SetNetworkOwner" }) do M[n] = function() end end
function M:GetNetworkPing() return self._p.ping or 0.05 end
function M:RequestStreamAroundAsync() end
function M:LoadCharacterAsync() if self.onLoad then self.onLoad() end end
function M:FireClient(...) if self._p.sent then self._p.sent(...) end end
function M:InvokeServer(...) return self._p.asked(...) end
F.M = M

game, workspace = inst("DataModel", "game"), inst("Workspace", "Workspace")
workspace.Parent = game
workspace.Terrain = inst("Terrain", "Terrain")
workspace.CurrentCamera = inst("Camera", "Camera", workspace)
workspace.CurrentCamera.CFrame, workspace.CurrentCamera.CameraType, workspace.CurrentCamera.FieldOfView = CFrame.identity, Enum.CameraType.Custom, 70
function M:GetServerTimeNow() return F.now end
function M:Raycast() return nil end
function M:Spherecast() return nil end
local services = { Workspace = workspace }
local function service(name)
	if not services[name] then services[name] = inst(name, name, game) end
	return services[name]
end
M.GetService = function(_, name) return service(name) end
F.service = service
local cs = service("CollectionService")
cs._p.GetTagged = function(_, t) local out = {} for o in pairs(tags[t] or {}) do out[#out + 1] = o end return out end
cs._p.GetInstanceAddedSignal = function(_, t) taggedIn[t] = taggedIn[t] or signal() return taggedIn[t] end
cs._p.GetInstanceRemovedSignal = function() return signal() end
local players = service("Players")
F.players = {}
players._p.GetPlayers = function() return { table.unpack(F.players) } end
local RS = service("ReplicatedStorage")
F.Shared = inst("Folder", "Shared", RS)
service("RunService")._p.IsStudio = function() return false end
service("RunService")._p.IsClient = function() return true end
F.binds = {}
service("RunService")._p.BindToRenderStep = function(_, name, _, f) F.binds[name] = f end
service("RunService")._p.UnbindFromRenderStep = function(_, name) F.binds[name] = nil end

---------------------------------------------------------------------
-- modules: F.put(folder, name, path of the converted file | a table); script.Parent works
---------------------------------------------------------------------
function F.put(folder, name, what)
	local m = inst("ModuleScript", name, folder)
	F.mods[m] = { path = type(what) == "string" and what or nil, value = type(what) ~= "string" and what or nil }
	return m
end
function require(m)
	local e = assert(F.mods[m], "require of something else: " .. tostring(m and m._p and m._p.Name))
	if e.value == nil then
		local env = setmetatable({ script = m }, { __index = _G })
		e.value = assert(loadfile(e.path, "t", env))()
	end
	return e.value
end
warn = function(...) local t = {} for i, x in ipairs({ ... }) do t[i] = tostring(x) end F.errors[#F.errors + 1] = table.concat(t, " ") end
return F
