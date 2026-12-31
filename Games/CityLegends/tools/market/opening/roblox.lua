-- roblox.lua: a small stand-in for Roblox (values, instances, clock, services) so preview.lua can run the REAL client
-- modules under plain Lua 5.4 and write what they built as JSON (view.js lays it out like Roblox does).
local R = { mods = {}, width = 812, height = 375, inset = 58, now = 1000 }

local function class(t) t.__index = t return t end
local V2 = class({})
V2.__eq = function(a, b) return a.X == b.X and a.Y == b.Y end
V2.__add = function(a, b) return Vector2.new(a.X + b.X, a.Y + b.Y) end
V2.__sub = function(a, b) return Vector2.new(a.X - b.X, a.Y - b.Y) end
V2.__mul = function(a, b) if type(a) == "number" then a, b = b, a end if type(b) == "number" then return Vector2.new(a.X * b, a.Y * b) end return Vector2.new(a.X * b.X, a.Y * b.Y) end
V2.__div = function(a, b) return Vector2.new(a.X / b, a.Y / b) end
Vector2 = { new = function(x, y) return setmetatable({ X = x or 0, Y = y or 0, Magnitude = math.sqrt((x or 0) ^ 2 + (y or 0) ^ 2), kind = "Vector2" }, V2) end }
Vector2.zero, Vector2.one = Vector2.new(0, 0), Vector2.new(1, 1)
local V3 = class({ kind = "Vector3" })
V3.__eq = function(a, b) return a.X == b.X and a.Y == b.Y and a.Z == b.Z end
V3.__index = function(v, k)
	if k == "Magnitude" then return math.sqrt(v.X ^ 2 + v.Y ^ 2 + v.Z ^ 2) end
	if k == "Unit" then local m = math.max(1e-9, v.Magnitude) return Vector3.new(v.X / m, v.Y / m, v.Z / m) end
	if k == "Dot" then return function(a, b) return a.X * b.X + a.Y * b.Y + a.Z * b.Z end end
	return V3[k]
end
V3.__add = function(a, b) return Vector3.new(a.X + b.X, a.Y + b.Y, a.Z + b.Z) end
V3.__sub = function(a, b) return Vector3.new(a.X - b.X, a.Y - b.Y, a.Z - b.Z) end
V3.__mul = function(a, b) if type(a) == "number" then a, b = b, a end if type(b) == "number" then return Vector3.new(a.X * b, a.Y * b, a.Z * b) end return Vector3.new(a.X * b.X, a.Y * b.Y, a.Z * b.Z) end
V3.__div = function(a, b) return Vector3.new(a.X / b, a.Y / b, a.Z / b) end
V3.__unm = function(a) return a * -1 end
Vector3 = { new = function(x, y, z) return setmetatable({ X = x or 0, Y = y or 0, Z = z or 0 }, V3) end }
Vector3.zero, Vector3.one = Vector3.new(), Vector3.new(1, 1, 1)
Vector3.xAxis, Vector3.yAxis, Vector3.zAxis = Vector3.new(1, 0, 0), Vector3.new(0, 1, 0), Vector3.new(0, 0, 1)
UDim = { new = function(s, o) return { Scale = s or 0, Offset = o or 0, kind = "UDim" } end }
local U2 = class({ kind = "UDim2" })
U2.__add = function(a, b) return UDim2.new(a.X.Scale + b.X.Scale, a.X.Offset + b.X.Offset, a.Y.Scale + b.Y.Scale, a.Y.Offset + b.Y.Offset) end
U2.__sub = function(a, b) return UDim2.new(a.X.Scale - b.X.Scale, a.X.Offset - b.X.Offset, a.Y.Scale - b.Y.Scale, a.Y.Offset - b.Y.Offset) end
UDim2 = { new = function(a, b, c, d) if type(a) == "table" then return setmetatable({ X = a, Y = b }, U2) end return setmetatable({ X = UDim.new(a, b), Y = UDim.new(c, d) }, U2) end }
UDim2.fromOffset = function(x, y) return UDim2.new(0, x, 0, y) end
UDim2.fromScale = function(x, y) return UDim2.new(x, 0, y, 0) end
local C3 = class({ kind = "Color3" })
C3.__eq = function(a, b) return a.R == b.R and a.G == b.G and a.B == b.B end
function C3:Lerp(o, k) return Color3.new(self.R + (o.R - self.R) * k, self.G + (o.G - self.G) * k, self.B + (o.B - self.B) * k) end
function C3:ToHSV() local a, b = math.max(self.R, self.G, self.B), math.min(self.R, self.G, self.B) return 0, a > 0 and (a - b) / a or 0, a end
function C3:ToHex() return ("%02x%02x%02x"):format(math.floor(self.R * 255 + 0.5), math.floor(self.G * 255 + 0.5), math.floor(self.B * 255 + 0.5)) end
Color3 = {
	new = function(r, g, b) return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, C3) end,
	fromRGB = function(r, g, b) return Color3.new(r / 255, g / 255, b / 255) end,
	fromHex = function(s) s = s:gsub("#", "") return Color3.fromRGB(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16)) end,
	fromHSV = function(_, _, v) return Color3.new(v, v, v) end,
}
local function keypoints(name) return { new = function(t, v) assert(t >= 0 and t <= 1, name .. " keypoint time " .. t) return { Time = t, Value = v } end } end
ColorSequenceKeypoint, NumberSequenceKeypoint = keypoints("colour"), keypoints("number")
local function sequence(kp) return { new = function(a, b)
	local k = a
	if type(a) ~= "table" or a.R then k = { kp.new(0, a), kp.new(1, b or a) } end
	assert(#k >= 2 and #k <= 20, "keypoints: " .. #k)
	assert(k[1].Time == 0 and k[#k].Time == 1, "a sequence runs from 0 to 1")
	for i = 2, #k do assert(k[i].Time >= k[i - 1].Time, "keypoints out of order") end
	return { Keypoints = k, kind = "Sequence" }
end } end
ColorSequence, NumberSequence = sequence(ColorSequenceKeypoint), sequence(NumberSequenceKeypoint)
Rect = { new = function(a, b, c, d) return { Min = Vector2.new(a, b), Max = Vector2.new(c, d), kind = "Rect" } end }
NumberRange = { new = function(a, b) return { Min = a, Max = b or a } end }
Font = { new = function(f, w, s) return { Family = f, Weight = w, Style = s, kind = "Font" } end, fromEnum = function(e) return { Family = e.Name, kind = "Font" } end }
TweenInfo = { new = function(t, style, dir, rep) return { Time = t or 1, RepeatCount = rep or 0 } end }
-- anything 3D: answers every question with itself
local any
local anyMt = { __index = function(_, k) if k == "Magnitude" or k == "X" or k == "Y" or k == "Z" then return 1 end return any end, __call = function() return any end, __add = function() return any end, __sub = function() return any end, __mul = function() return any end, __unm = function() return any end, __newindex = function() end, __div = function() return any end, __iter = true }
any = setmetatable({}, anyMt)
R.any = any
CFrame = setmetatable({ identity = any }, { __index = function() return function() return any end end })
RaycastParams = { new = function() return {} end }
OverlapParams = { new = function() return {} end }
Region3, Ray, PhysicalProperties, NumberPose = { new = function() return any end }, { new = function() return any end }, { new = function() return any end }, nil
Enum = setmetatable({}, { __index = function(t, k)
	local e = setmetatable({}, { __index = function(e2, n)
		if n == "GetEnumItems" then return function() return {} end end
		local v = setmetatable({ Name = n, Value = 0, kind = "Enum" }, { __tostring = function() return "Enum." .. k .. "." .. n end })
		rawset(e2, n, v)
		return v
	end })
	rawset(t, k, e)
	return e
end })
Random = { new = function() local r r = { NextNumber = function(_, a, b) return (a or 0) + math.random() * ((b or 1) - (a or 0)) end, NextInteger = function(_, a, b) return math.random(a, b) end } return r end }
DateTime = { now = function() return { UnixTimestamp = 1 } end }

-- Luau's library on Lua 5.4
table.find = function(t, v, i) for n = i or 1, #t do if t[n] == v then return n end end end
table.clone = function(t) local o = {} for k, v in pairs(t) do o[k] = v end return setmetatable(o, getmetatable(t)) end
table.clear = function(t) for k in pairs(t) do t[k] = nil end end
table.create = function(n, v) local t = {} if v ~= nil then for i = 1, n do t[i] = v end end return t end
table.freeze = function(t) return t end
table.isfrozen = function() return false end
math.clamp = function(x, a, b) assert(a <= b, "clamp " .. a .. " > " .. b) return math.max(a, math.min(b, x)) end
math.round = function(x) return x >= 0 and math.floor(x + 0.5) or math.ceil(x - 0.5) end
math.sign = function(x) return x > 0 and 1 or x < 0 and -1 or 0 end
math.pow = function(a, b) return a ^ b end
math.atan2 = math.atan
math.log10 = function(x) return math.log(x, 10) end
math.noise = function() return 0 end
string.split = function(s, d) local o, p = {}, 1 while true do local a, b = s:find(d or ",", p, true) if not a then o[#o + 1] = s:sub(p) return o end o[#o + 1] = s:sub(p, a - 1) p = b + 1 end end
local fmt = string.format
string.format = function(f, ...)
	local a = table.pack(...)
	local i = 0
	for spec in f:gsub("%%%%", ""):gmatch("%%[-+ #0-9.]*(%a)") do i = i + 1 if (spec == "d" or spec == "x" or spec == "X") and type(a[i]) == "number" then a[i] = math.floor(a[i]) end end
	return fmt(f, table.unpack(a, 1, a.n))
end
bit32 = { band = function(a, b) return a & b end, bor = function(a, b) return a | b end, bxor = function(a, b) return a ~ b end, lshift = function(a, b) return (a << b) & 0xffffffff end, rshift = function(a, b) return a >> b end, bnot = function(a) return ~a & 0xffffffff end }
unpack = table.unpack
function __cat(a, b) if type(a) == "number" and a == math.floor(a) then a = fmt("%d", a) end if type(b) == "number" and b == math.floor(b) then b = fmt("%d", b) end return a .. b end
local tostr = tostring
tostring = function(v) if type(v) == "number" and v == math.floor(v) and v < 1e15 and v > -1e15 then return fmt("%d", v) end return tostr(v) end
function __fmt(...) local o = {} for i, v in ipairs({ ... }) do o[i] = tostring(v) end return table.concat(o) end
function __iter(a, b, c)
	if a == any then return function() end end
	if type(a) == "table" and not getmetatable(a) or (type(a) == "table" and b == nil and not (getmetatable(a) or {}).__call) then
		-- (lists in order first, like Luau)
		local n = #a
		local i, k = 0, nil
		return function()
			if i < n then i = i + 1 return i, a[i] end
			local v
			repeat k, v = next(a, k) until k == nil or not (math.type(k) == "integer" and k >= 1 and k <= n)
			return k, v
		end
	end
	return a, b, c
end
typeof = function(v)
	if type(v) ~= "table" then return type(v) end
	local m = getmetatable(v)
	if m == V3 then return "Vector3" end
	if rawget(v, "p") then return "Instance" end
	return v.kind or "table"
end
warn = function(...) print("WARN", ...) end

---------------------------------------------------------------------
-- time: nothing really waits. R.run(t) moves the clock and draws frames
---------------------------------------------------------------------
local queue, serial = {}, 0
local function later(t, co, ...) serial = serial + 1 queue[#queue + 1] = { at = R.now + (t or 0), n = serial, co = co, a = table.pack(...) } end
local function go(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then error(debug.traceback(co, tostr(err)), 0) end
end
task = {
	spawn = function(f, ...) local co = type(f) == "function" and coroutine.create(f) or f go(co, ...) return co end,
	defer = function(f, ...) local co = type(f) == "function" and coroutine.create(f) or f later(0, co, ...) return co end,
	delay = function(t, f, ...) local co = type(f) == "function" and coroutine.create(f) or f later(t, co, ...) return co end,
	wait = function(t) later(math.max(t or 0, 0.016), coroutine.running()) coroutine.yield() return t or 0.016 end,
	cancel = function(co) for i = #queue, 1, -1 do if queue[i].co == co then table.remove(queue, i) end end end,
}
wait, spawn, delay = task.wait, task.spawn, task.delay
os.clock = function() return R.now end
os.time = function() return math.floor(1766570400 + R.now) end
tick = os.time
local function signal()
	local s = { f = {} }
	function s:Connect(f) local c = { f = f, Connected = true } s.f[#s.f + 1] = c function c:Disconnect() c.f = nil c.Connected = false end return c end
	s.Once = function(self, f) local c c = self:Connect(function(...) c:Disconnect() f(...) end) return c end
	function s:Wait() local co = coroutine.running() self:Once(function(...) go(co, ...) end) return coroutine.yield() end
	function s:Fire(...) for _, c in ipairs({ table.unpack(s.f) }) do if c.f then task.spawn(c.f, ...) end end end
	return s
end
R.signal = signal
R.frameConns = function() local n = 0 for _, c in ipairs(R.rendered.f) do if c.f then n = n + 1 end end for _ in pairs(R.bound) do n = n + 1 end return n end
local rendered, beat = signal(), signal()
R.bound = {}
R.rendered = rendered
function R.run(t)
	local stop = R.now + t
	while R.now < stop - 1e-6 do
		local nextFrame = math.min(stop, R.now + (R.step or 0.1))
		local frame0 = R.now
		while true do
			local best
			for i, q in ipairs(queue) do if q.at <= nextFrame and (not best or q.at < queue[best].at or (q.at == queue[best].at and q.n < queue[best].n)) then best = i end end
			if not best then break end
			local q = table.remove(queue, best)
			R.now = math.max(R.now, q.at)
			go(q.co, table.unpack(q.a, 1, q.a.n))
		end
		R.now = nextFrame
		rendered:Fire(nextFrame - frame0)
		for _, f in pairs(table.clone(R.bound)) do f(nextFrame - frame0) end
		if R.onFrame then R.onFrame() end
		beat:Fire(0.1)
	end
end

---------------------------------------------------------------------
-- instances: a property nobody listed is a typo
---------------------------------------------------------------------
local PROPS = {}
for k in ([[Name Parent Active AnchorPoint AutoButtonColor AutoLocalize AutomaticSize BackgroundColor3 BackgroundTransparency BorderSizePixel BorderColor3
ClipsDescendants Position Size Rotation Visible ZIndex LayoutOrder Selectable Text TextColor3 TextSize TextScaled TextWrapped RichText Font FontFace LineHeight
TextXAlignment TextYAlignment TextTransparency TextTruncate TextStrokeColor3 TextStrokeTransparency Image ImageColor3 ImageTransparency ImageRectOffset
ImageRectSize ScaleType SliceCenter SliceScale TileSize Ambient LightColor LightDirection CurrentCamera CFrame FieldOfView CornerRadius Color Thickness
ApplyStrokeMode LineJoinMode Transparency Scale MaxTextSize MinTextSize MaxSize MinSize AspectRatio AspectType DominantAxis FillDirection VerticalAlignment
HorizontalAlignment Padding SortOrder Wraps CellSize CellPadding FillDirectionMaxCells StartCorner PaddingLeft PaddingRight PaddingTop PaddingBottom
DisplayOrder Enabled ResetOnSpawn ZIndexBehavior ScreenInsets ClipToDeviceSafeArea IgnoreGuiInset Offset Value CanvasSize ScrollBarThickness ScrollBarImageColor3
ScrollBarImageTransparency AutomaticCanvasSize ScrollingDirection ScrollingEnabled CanvasPosition Modal PlaceholderText ClearTextOnFocus GroupTransparency GroupColor3
NextSelectionUp NextSelectionDown NextSelectionLeft NextSelectionRight SelectionImageObject SelectionOrder SelectionGroup Selected HorizontalFlex VerticalFlex ItemLineAlignment TopImage
BottomImage MidImage Material Anchored ElasticBehavior PlaceholderColor3 Focus CameraType AlwaysOnTop StudsOffset MaxDistance Adornee LightInfluence Interactable SizeConstraint MaxVisibleGraphemes Offset Brightness Contrast Saturation TintColor CanCollide CanQuery CanTouch CastShadow MaterialVariant Range Angle Shadows Face SizingMode PixelsPerStud CelestialBodiesShown StarCount SkyboxUp SkyboxDn SkyboxLf SkyboxRt SkyboxFt SkyboxBk Density Haze Glare FocusDistance InFocusRadius NearIntensity FarIntensity]]):gmatch("%S+") do PROPS[k] = true end
local GUI = { Frame = 1, TextLabel = 1, TextButton = 1, TextBox = 1, ImageLabel = 1, ImageButton = 1, ScrollingFrame = 1, ViewportFrame = 1, CanvasGroup = 1, VideoFrame = 1 }
local BUTTON = { TextButton = 1, ImageButton = 1 }
local function isA(c, want)
	if want == "Light" then return c == "SpotLight" or c == "PointLight" or c == "SurfaceLight" end
	return c == want or want == "Instance" or (want == "GuiObject" or want == "GuiBase2d") and GUI[c] ~= nil or want == "GuiButton" and BUTTON[c] ~= nil or want == "LayerCollector" and (c == "ScreenGui" or c == "SurfaceGui") or want == "UIComponent" and c:sub(1, 2) == "UI"
end
local EVENTS = { PromptTriggered = true, PromptShown = true, PromptHidden = true,}
for k in ("Activated MouseEnter MouseLeave MouseButton1Down MouseButton1Up MouseButton1Click InputBegan InputEnded InputChanged ChildAdded ChildRemoved DescendantAdded DescendantRemoving AncestryChanged Destroying FocusLost Event OnClientEvent Changed SelectionGained SelectionLost CharacterAdded AttributeChanged Stopped Ended OnTeleport Idled TouchPinch WindowFocusReleased WindowFocused"):gmatch("%S+") do EVENTS[k] = true end
EVENTS.CharacterRemoving = true
local DEF = {
	BackgroundTransparency = function() return 0 end, Visible = function() return true end, Enabled = function() return true end, ZIndex = function() return 1 end, Rotation = function() return 0 end,
	Position = function() return UDim2.new(0, 0, 0, 0) end, Size = function() return UDim2.new(0, 0, 0, 0) end, AnchorPoint = function() return Vector2.new(0, 0) end, Text = function() return "" end, TextSize = function() return 8 end,
	TextTransparency = function() return 0 end, ImageTransparency = function() return 0 end, Transparency = function() return 0 end, BackgroundColor3 = function() return Color3.new(1, 1, 1) end, TextColor3 = function() return Color3.new(0, 0, 0) end,
	ImageColor3 = function() return Color3.new(1, 1, 1) end, Color = function() return Color3.new(0, 0, 0) end, Scale = function() return 1 end, Thickness = function() return 1 end, LayoutOrder = function() return 0 end, TextScaled = function() return false end,
	RichText = function() return false end, TextWrapped = function() return false end, Font = function() return Enum.Font.SourceSans end, TextXAlignment = function() return Enum.TextXAlignment.Center end, TextYAlignment = function() return Enum.TextYAlignment.Center end,
	AutomaticSize = function() return Enum.AutomaticSize.None end, Image = function() return "" end, CanvasPosition = function() return Vector2.new(0, 0) end, Offset = function() return Vector2.new(0, 0) end, Value = function() return 0 end, ClipsDescendants = function() return false end, TextStrokeTransparency = function() return 1 end,
	Selectable = function() return true end, Active = function() return false end, Volume = function() return 0 end,
}
local M, mt = {}, {}
local function abs(o)
	local p = rawget(o, "p")
	if not GUI[p.ClassName] then return 0, 0, R.width, R.height end
	local px, py, pw, ph = abs(p.Parent or R.gui)
	local s, a, q = o.Size, o.AnchorPoint, o.Position
	local w, h = s.X.Scale * pw + s.X.Offset, s.Y.Scale * ph + s.Y.Offset
	return px + q.X.Scale * pw + q.X.Offset - a.X * w, py + q.Y.Scale * ph + q.Y.Offset - a.Y * h, w, h
end
mt.__index = function(o, k)
	local f = M[k]
	if f then return f end
	local d = rawget(o, "p")
	local v = d[k]
	if v ~= nil then return v end
	if EVENTS[k] then d[k] = signal() return d[k] end
	if k == "AbsoluteSize" or k == "AbsolutePosition" then local x, y, w, h = abs(o) return k == "AbsoluteSize" and Vector2.new(w, h) or Vector2.new(x, y) end
	if k == "TextBounds" then return Vector2.new(#o.Text * o.TextSize * 0.45, o.TextSize) end
	if k == "Parent" then return nil end
	for _, c in ipairs(d._kids) do if c.p.Name == k then return c end end
	if DEF[k] then return DEF[k]() end
	if PROPS[k] then return nil end
	if d._loose then return any end
	error(d.ClassName .. " " .. tostr(d.Name) .. " has no " .. tostr(k), 2)
end
mt.__newindex = function(o, k, v)
	local d = rawget(o, "p")
	if not PROPS[k] and not d._loose then error("unknown property " .. tostr(k) .. " on " .. d.ClassName, 2) end
	if (k == "Text") then assert(type(v) == "string" or type(v) == "number", "Text = " .. tostr(v)) v = tostring(v) end
	if (k == "Size" or k == "Position") and GUI[d.ClassName] then assert(getmetatable(v) == U2, k .. " needs a UDim2") end
	if k == "Parent" then
		assert(not d._dead or v == nil, "parent of a destroyed " .. d.ClassName)
		if d.Parent then local kids = d.Parent.p._kids local i = table.find(kids, o) if i then table.remove(kids, i) end end
		if v then table.insert(v.p._kids, o) end
		d.Parent = v
		if v and rawget(v.p, "ChildAdded") then v.ChildAdded:Fire(o) end
		return
	end
	local old = d[k]
	d[k] = v
	if old ~= v and d._sig[k] then d._sig[k]:Fire() end
end
Instance = { new = function(c, parent) local o = setmetatable({ p = { ClassName = c, Name = c, _kids = {}, _attr = {}, _sig = {}, _asig = {} } }, mt) if parent then o.Parent = parent end return o end }
function M:Destroy() if self.p._dead then return end if rawget(self.p, "Destroying") then self.p.Destroying:Fire() end for _, c in ipairs({ table.unpack(self.p._kids) }) do c:Destroy() end self.Parent = nil self.p._dead = true end
function M:ClearAllChildren() for _, c in ipairs({ table.unpack(self.p._kids) }) do c:Destroy() end end
function M:Clone() local o = Instance.new(self.p.ClassName) for k, v in pairs(self.p) do if k:sub(1, 1) ~= "_" and k ~= "Parent" and not EVENTS[k] then o.p[k] = v end end for _, c in ipairs(self.p._kids) do c:Clone().Parent = o end return o end
function M:FindFirstChild(n, deep) for _, c in ipairs(self.p._kids) do if c.p.Name == n then return c end end if deep then for _, c in ipairs(self.p._kids) do local f = c:FindFirstChild(n, true) if f then return f end end end end
function M:FindFirstChildOfClass(n) for _, c in ipairs(self.p._kids) do if c.p.ClassName == n then return c end end end
function M:FindFirstChildWhichIsA(n) for _, c in ipairs(self.p._kids) do if isA(c.p.ClassName, n) then return c end end end
function M:FindFirstAncestorOfClass(n) local a = self.p.Parent while a do if a.p.ClassName == n then return a end a = a.p.Parent end end
function M:FindFirstAncestorWhichIsA(n) local a = self.p.Parent while a do if isA(a.p.ClassName, n) then return a end a = a.p.Parent end end
function M:WaitForChild(n, t) local c = self:FindFirstChild(n) if c then return c end if t then return nil end error("no child " .. n .. " in " .. self.p.Name, 2) end
function M:GetChildren() return { table.unpack(self.p._kids) } end
function M:GetDescendants() local o = {} local function w(x) for _, c in ipairs(x.p._kids) do o[#o + 1] = c w(c) end end w(self) return o end
function M:IsDescendantOf(a) if a == game then return not self.p._dead and self.p.Parent ~= nil end local x = self.p.Parent while x do if x == a then return true end x = x.p.Parent end return false end
function M:IsA(c) return isA(self.p.ClassName, c) end
function M:GetAttribute(k) return self.p._attr[k] end
function M:SetAttribute(k, v) self.p._attr[k] = v if self.p._asig[k] then self.p._asig[k]:Fire() end end
function M:GetPropertyChangedSignal(k) self.p._sig[k] = self.p._sig[k] or signal() return self.p._sig[k] end
function M:Fire(...) if self.p.Event then self.p.Event:Fire(...) end end
function M:GetAttributeChangedSignal(k) self.p._asig[k] = self.p._asig[k] or signal() return self.p._asig[k] end
function M:Play() end
function M:CaptureFocus() end

---------------------------------------------------------------------
-- services
---------------------------------------------------------------------
R.gui = Instance.new("Folder")
R.gui.Name = "PlayerGui"
R.player = Instance.new("Player")
R.player.p._loose = false
for k, v in pairs({ UserId = 1, DisplayName = "Kaung", LocaleId = "en-us", Character = false }) do R.player.p[k] = v end
R.gui.Parent = R.player
workspace = Instance.new("Workspace")
workspace.p.GetServerTimeNow = function() return os.time() end
workspace.p.Raycast = function() return nil end
local cam = Instance.new("Camera")
cam.p._loose = true
cam.p.ViewportSize = Vector2.new(R.width, R.height)
cam.p.CFrame, cam.p.Focus = any, any
workspace.p.CurrentCamera = cam
R.cam = cam
R.remotes = Instance.new("Folder")
R.remotes.Name = "Remotes"
function R.remote(name, answer)
	local r = Instance.new("RemoteFunction")
	r.p.Name = name
	r.p.InvokeServer = function(_, ...) return answer and answer(...) end
	r.p.FireServer = function() end
	r.Parent = R.remotes
	return r
end
function R.push(name, ...) R.remotes:FindFirstChild(name).OnClientEvent:Fire(...) end
local shared = setmetatable({ WaitForChild = function(_, n) return n end, FindFirstChild = function(_, n) return n end }, { __index = function(_, k) return k end })
local repl = Instance.new("Folder")
repl.p.Name = "ReplicatedStorage"
R.repl = repl
local function loose(t) return setmetatable(t or {}, { __index = function(x, k) if type(k) == "string" and (EVENTS[k] or k:find("Changed$") or k:find("Finished$") or k:find("Added$") or k:find("Removing$")) then x[k] = signal() return x[k] end return function() return nil end end }) end
R.services = {
	Workspace = workspace,
	Players = loose({ LocalPlayer = R.player, GetPlayers = function() return { R.player } end }),
	ReplicatedStorage = setmetatable({ WaitForChild = function(_, n) if n == "Remotes" then return R.remotes end if n == "Shared" then return shared end return repl:FindFirstChild(n) end, FindFirstChild = function(_, n) if n == "Remotes" then return R.remotes end return repl:FindFirstChild(n) end }, {}),
	RunService = { IsStudio = function() return false end, IsClient = function() return true end, IsServer = function() return false end, RenderStepped = rendered, Heartbeat = beat, Stepped = beat, PreRender = rendered, BindToRenderStep = function(_, n, _, f) assert(not R.bound[n], "bound twice: " .. n) R.bound[n] = f end, UnbindFromRenderStep = function(_, n) if not R.bound[n] then error("not bound: " .. n) end R.bound[n] = nil end },
	GuiService = loose({ TopbarInset = Rect.new(108, 0, 812, 58), GetGuiInset = function() return Vector2.new(0, R.inset), Vector2.new(0, 0) end, ReducedMotionEnabled = false, SelectedObject = false }),
	UserInputService = loose({ GetMouseLocation = function() return Vector2.new(400, 300) end, TouchEnabled = true, KeyboardEnabled = false, GamepadEnabled = false, MouseEnabled = false, InputBegan = signal(), InputEnded = signal(), InputChanged = signal(), IsKeyDown = function() return false end, GetLastInputType = function() return R.lastInput or Enum.UserInputType.Touch end, GetFocusedTextBox = function() return nil end }),
	TweenService = { Create = function(_, o, info, props) return { Completed = signal(), Cancel = function() end, Pause = function() end, Play = function(self)
		if info.RepeatCount ~= 0 then return end
		assert(not o.p._dead, "tween on a destroyed " .. o.p.ClassName)
		for k, v in pairs(props) do assert(PROPS[k], "tween of " .. k) end
		task.delay(info.Time, function() if not o.p._dead then for k, v in pairs(props) do o[k] = v end end self.Completed:Fire(Enum.PlaybackState.Completed) end)
	end } end },
	CollectionService = loose({ GetTagged = function() return {} end, GetInstanceAddedSignal = function() return signal() end, GetInstanceRemovedSignal = function() return signal() end }),
	MarketplaceService = loose({ GetProductInfo = function(_, id) return { PriceInRobux = R.price and R.price(id) or 499 } end, PromptGamePassPurchase = function(_, _, id) print("   prompt pass " .. id) end, PromptProductPurchase = function(_, _, id) print("   prompt product " .. id) end }),
	StarterGui = loose({ SetCore = function() end, SetCoreGuiEnabled = function() end }),
	SoundService = Instance.new("Folder"),
	Lighting = Instance.new("Lighting"),
	ContentProvider = loose({}),
	HapticService = loose({}),
	ProximityPromptService = loose({}),
	SocialService = loose({}),
	AnalyticsService = loose({}),
	ContextActionService = loose({}),
	TextService = loose({ GetTextSize = function(_, t, s) return Vector2.new(#t * s * 0.45, s) end }),
	MaterialService = Instance.new("Folder"),
	Stats = loose({}),
	Debris = loose({}),
	HttpService = loose({}),
	Teams = loose({}),
}
R.services.Lighting.p._loose = true
game = setmetatable({ GetService = function(_, n) return assert(R.services[n], "service " .. n) end, PlaceId = 1, JobId = "" }, { __index = function(_, k) return R.services[k] end })
script = { Parent = shared, Name = "x", FindFirstChild = shared.FindFirstChild, WaitForChild = shared.WaitForChild }

---------------------------------------------------------------------
-- out: the tree as JSON
---------------------------------------------------------------------
local function j(v)
	local t = type(v)
	if t == "string" then return '"' .. v:gsub('[%c"\\]', function(c) return fmt("\\u%04x", c:byte()) end) .. '"' end
	if t == "number" then return (v ~= v or v == math.huge or v == -math.huge) and "0" or fmt("%.9g", v) end
	if t == "boolean" then return tostr(v) end
	local m = getmetatable(v)
	if v.kind == "Vector2" then return "[" .. j(v.X) .. "," .. j(v.Y) .. "]" end
	if v.kind == "UDim" then return "[" .. j(v.Scale) .. "," .. j(v.Offset) .. "]" end
	if m == U2 then return "[" .. j(v.X.Scale) .. "," .. j(v.X.Offset) .. "," .. j(v.Y.Scale) .. "," .. j(v.Y.Offset) .. "]" end
	if m == C3 then return fmt('[%d,%d,%d]', math.floor(v.R * 255 + .5), math.floor(v.G * 255 + .5), math.floor(v.B * 255 + .5)) end
	if v.kind == "CFrame" then local o = {} for i = 1, 12 do o[i] = fmt("%.9g", v[i]) end return "[" .. table.concat(o, ",") .. "]" end
	if m == V3 then return "[" .. j(v.X) .. "," .. j(v.Y) .. "," .. j(v.Z) .. "]" end
	if v.kind == "Rect" then return "[" .. j(v.Min.X) .. "," .. j(v.Min.Y) .. "," .. j(v.Max.X) .. "," .. j(v.Max.Y) .. "]" end
	if v.kind == "Enum" then return j(v.Name) end
	if v.kind == "Font" then return "[" .. j(v.Family or "") .. "," .. j(v.Weight and v.Weight.Name or "Regular") .. "]" end
	if v.kind == "Sequence" then local o = {} for i, k in ipairs(v.Keypoints) do o[i] = "[" .. j(k.Time) .. "," .. j(k.Value) .. "]" end return "[" .. table.concat(o, ",") .. "]" end
	return "null"
end
function R.json(o, tr)
	local d, out = o.p, {}
	for k, v in pairs(d) do
		if PROPS[k] and k ~= "Parent" and not (type(v) == "table" and rawget(v, "p")) then
			if k == "Text" and tr and not o.RichText and d.ClassName ~= "TextBox" then local t = tr(v) if t ~= v then out[#out + 1] = '"En":' .. j(v) end v = t end
			out[#out + 1] = '"' .. k .. '":' .. j(v)
		end
	end
	table.sort(out)
	local kids = {}
	for i, c in ipairs(d._kids) do if c.p.ClassName ~= "Sound" then kids[#kids + 1] = R.json(c, tr) end end
	return '{"c":"' .. d.ClassName .. '",' .. table.concat(out, ",") .. (#out > 0 and "," or "") .. '"kids":[' .. table.concat(kids, ",") .. "]}"
end
-- real CFrames
local CF = {}
CF.__index = function(c, k)
	if k == "Position" then return Vector3.new(c[1], c[2], c[3]) end
	if k == "LookVector" then return Vector3.new(-c[6], -c[9], -c[12]) end
	return CF[k]
end
local function cf(...) return setmetatable({ kind = "CFrame", ... }, CF) end
CF.__mul = function(a, b)
	if getmetatable(b) == V3 then return Vector3.new(a[1] + a[4] * b.X + a[5] * b.Y + a[6] * b.Z, a[2] + a[7] * b.X + a[8] * b.Y + a[9] * b.Z, a[3] + a[10] * b.X + a[11] * b.Y + a[12] * b.Z) end
	local p = a * Vector3.new(b[1], b[2], b[3])
	local o = { p.X, p.Y, p.Z }
	for i = 0, 2 do for k = 0, 2 do o[4 + i * 3 + k] = a[4 + i * 3] * b[4 + k] + a[5 + i * 3] * b[7 + k] + a[6 + i * 3] * b[10 + k] end end
	return cf(table.unpack(o))
end
function CF:Inverse()
	local t = cf(0, 0, 0, self[4], self[7], self[10], self[5], self[8], self[11], self[6], self[9], self[12])
	local p = t * Vector3.new(-self[1], -self[2], -self[3])
	t[1], t[2], t[3] = p.X, p.Y, p.Z
	return t
end
function CF:PointToObjectSpace(v) return self:Inverse() * v end
R.realCFrame = {
	new = function(x, y, z) if type(x) == "table" then x, y, z = x.X, x.Y, x.Z end return cf(x or 0, y or 0, z or 0, 1, 0, 0, 0, 1, 0, 0, 0, 1) end,
	Angles = function(a, b, c)
		local function rot(i, t) local s, k = math.sin(t), math.cos(t) if i == 1 then return cf(0, 0, 0, 1, 0, 0, 0, k, -s, 0, s, k) elseif i == 2 then return cf(0, 0, 0, k, 0, s, 0, 1, 0, -s, 0, k) end return cf(0, 0, 0, k, -s, 0, s, k, 0, 0, 0, 1) end
		return rot(1, a) * rot(2, b) * rot(3, c)
	end,
	lookAt = function(p, l)
		local z = (p - l).Unit
		local x = Vector3.new(z.Z, 0, -z.X).Unit
		local y = Vector3.new(z.Y * x.Z - z.Z * x.Y, z.Z * x.X - z.X * x.Z, z.X * x.Y - z.Y * x.X)
		return cf(p.X, p.Y, p.Z, x.X, y.X, z.X, x.Y, y.Y, z.Y, x.Z, y.Z, z.Z)
	end,
}
return R
