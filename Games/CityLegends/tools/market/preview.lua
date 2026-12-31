-- Draws the Night Market and crate screens without Studio (preview.py starts this): the REAL client modules on the REAL
-- server modules, with a small stand-in for Roblox around them. Writes one HTML page per screen.
-- arg: 1 = src folder, 2 = data.lua, 3 = strings.lua, 4 = out folder
local SRC, DATA, WORDS, OUT = arg[1], arg[2], arg[3], arg[4]
local cars, parts, cats = dofile(DATA)
local words = dofile(WORDS)
local byId = {}
for _, c in ipairs(cars) do byId[c.Id] = c end

---------------------------------------------------------------------
-- values
---------------------------------------------------------------------
local function class(t) t.__index = t return t end
local V2 = class({}) Vector2 = { new = function(x, y) return setmetatable({ X = x, Y = y }, V2) end }
local V3 = class({}) V3.__sub = function(a, b) return { Magnitude = math.sqrt((a.X - b.X) ^ 2 + (a.Y - b.Y) ^ 2 + (a.Z - b.Z) ^ 2) } end
Vector3 = { new = function(x, y, z) return setmetatable({ X = x, Y = y, Z = z }, V3) end }
UDim = { new = function(s, o) return { Scale = s, Offset = o } end }
UDim2 = {
	new = function(a, b, c, d) return { X = UDim.new(a, b), Y = UDim.new(c, d) } end,
	fromOffset = function(x, y) return UDim2.new(0, x, 0, y) end,
	fromScale = function(x, y) return UDim2.new(x, 0, y, 0) end,
}
local C3 = class({})
function C3:Lerp(o, k) return Color3.new(self.R + (o.R - self.R) * k, self.G + (o.G - self.G) * k, self.B + (o.B - self.B) * k) end
Color3 = {
	new = function(r, g, b) return setmetatable({ R = r or 0, G = g or 0, B = b or 0 }, C3) end,
	fromRGB = function(r, g, b) return Color3.new(r / 255, g / 255, b / 255) end,
	fromHex = function(s) s = s:gsub("#", "") return Color3.fromRGB(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16)) end,
}
local function keypoints(name)
	return { new = function(t, v) assert(t >= 0 and t <= 1, name .. " keypoint time " .. t) return { Time = t, Value = v } end }
end
ColorSequenceKeypoint, NumberSequenceKeypoint = keypoints("colour"), keypoints("number")
local function sequence(kp, limit)
	return { new = function(a, b)
		local k = a
		if type(a) ~= "table" or a.R then k = { kp.new(0, a), kp.new(1, b or a) } end
		assert(#k >= 2 and #k <= limit, "keypoints: " .. #k)
		assert(k[1].Time == 0 and k[#k].Time == 1, "a sequence runs from 0 to 1")
		for i = 2, #k do assert(k[i].Time >= k[i - 1].Time, "keypoints out of order") end
		return { Keypoints = k }
	end }
end
ColorSequence, NumberSequence = sequence(ColorSequenceKeypoint, 20), sequence(NumberSequenceKeypoint, 20)
Font = { new = function(f, w) return { Family = f, Weight = w } end }
CFrame = { new = function() return {} end, lookAt = function() return {} end }
Enum = setmetatable({}, { __index = function(t, k)
	local e = setmetatable({}, { __index = function(e2, n) local v = k .. "." .. n rawset(e2, n, v) return v end })
	rawset(t, k, e)
	return e
end })
table.find = function(t, v) for i, x in ipairs(t) do if x == v then return i end end end
Random = { new = function() return { NextNumber = function() return math.random() end, NextInteger = function(_, a, b) return math.random(a, b) end } end }

---------------------------------------------------------------------
-- time: nothing really waits. run(t) moves the clock
---------------------------------------------------------------------
local now, queue = 1000, {}
local epoch = 1766570400 - 1000
local function later(t, co, ...) table.insert(queue, { at = now + (t or 0), co = co, a = { ... }, n = #queue }) end
local function go(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then error(debug.traceback(co, err), 0) end
end
task = {
	spawn = function(f, ...) go(type(f) == "function" and coroutine.create(f) or f, ...) end,
	delay = function(t, f, ...) later(t, coroutine.create(f), ...) end,
	wait = function(t) later(math.max(t or 0, 0.016), coroutine.running()) coroutine.yield() return t end,
}
local function run(t)
	local stop = now + t
	while true do
		local best
		for i, q in ipairs(queue) do if q.at <= stop and (not best or q.at < queue[best].at) then best = i end end
		if not best then break end
		local q = table.remove(queue, best)
		now = math.max(now, q.at)
		go(q.co, table.unpack(q.a))
	end
	now = stop
end
os.clock = function() return now end
os.time = function() return math.floor(epoch + now) end
local function signal()
	local s = { f = {} }
	function s:Connect(f) local c = { f = f } table.insert(s.f, c) function c:Disconnect() c.f = nil end return c end
	function s:Fire(...) for _, c in ipairs({ table.unpack(s.f) }) do if c.f then task.spawn(c.f, ...) end end end
	return s
end

---------------------------------------------------------------------
-- instances
---------------------------------------------------------------------
local PROPS = {}
for k in ("Name Parent Active AnchorPoint AutoButtonColor AutomaticSize BackgroundColor3 BackgroundTransparency BorderSizePixel ClipsDescendants Position Size Rotation Visible ZIndex LayoutOrder Text TextColor3 TextSize TextScaled TextWrapped RichText FontFace TextXAlignment TextYAlignment TextTransparency TextTruncate Image ImageColor3 ImageTransparency ImageRectOffset ImageRectSize ScaleType Ambient LightColor LightDirection CurrentCamera CFrame FieldOfView CornerRadius Color Thickness ApplyStrokeMode Transparency Scale MaxTextSize MinTextSize FillDirection VerticalAlignment HorizontalAlignment Padding SortOrder DisplayOrder Enabled ResetOnSpawn ZIndexBehavior ScreenInsets ClipToDeviceSafeArea LineJoinMode"):gmatch("%S+") do PROPS[k] = true end
local M = {}
local mt = {}
mt.__index = function(o, k)
	if M[k] then return M[k] end
	local d = rawget(o, "p")
	if d[k] ~= nil then return d[k] end
	if k == "Activated" or k == "MouseEnter" or k == "MouseLeave" then d[k] = signal() return d[k] end
	if k == "AbsoluteSize" or k == "AbsolutePosition" then
		local x, y, w, h = o:_abs()
		return k == "AbsoluteSize" and Vector2.new(w, h) or Vector2.new(x, y)
	end
	if k == "Enabled" or k == "Visible" then return true end
	if k == "AncestryChanged" then d[k] = signal() return d[k] end
	if k == "Parent" then return nil end
	for _, c in ipairs(d._kids) do if c.p.Name == k then return c end end
	if PROPS[k] then return nil end
	error(d.ClassName .. " has no " .. tostring(k), 2)
end
mt.__newindex = function(o, k, v)
	local d = rawget(o, "p")
	assert(PROPS[k], "unknown property " .. tostring(k) .. " on " .. d.ClassName)
	if k == "Parent" then
		assert(not d._dead or v == nil, "parent of a destroyed " .. d.ClassName)
		if d.Parent then local kids = d.Parent.p._kids local i = table.find(kids, o) if i then table.remove(kids, i) end end
		if v then table.insert(v.p._kids, o) end
	end
	d[k] = v
end
Instance = { new = function(c) return setmetatable({ p = { ClassName = c, Name = c, _kids = {}, _attr = {}, _sig = {} } }, mt) end }
function M:Destroy() for _, c in ipairs({ table.unpack(self.p._kids) }) do c:Destroy() end self.Parent = nil self.p._dead = true end
function M:ClearAllChildren() for _, c in ipairs({ table.unpack(self.p._kids) }) do c:Destroy() end end
function M:FindFirstChild(n) for _, c in ipairs(self.p._kids) do if c.p.Name == n then return c end end end
function M:WaitForChild(n) return assert(self:FindFirstChild(n), "no child " .. n) end
function M:GetChildren() return { table.unpack(self.p._kids) } end
function M:IsA(c) return self.p.ClassName == c end
function M:GetAttribute(k) return self.p._attr[k] end
function M:SetAttribute(k, v) self.p._attr[k] = v end
function M:GetPropertyChangedSignal(k) self.p._sig[k] = self.p._sig[k] or signal() return self.p._sig[k] end
function M:GetAttributeChangedSignal() return signal() end
local SCREEN = { 812, 375, 0, 0 }
function M:_abs()
	if self.p.ClassName == "ScreenGui" then return SCREEN[3], SCREEN[4], SCREEN[1], SCREEN[2] end
	local px, py, pw, ph = 0, 0, SCREEN[1], SCREEN[2]
	if self.p.Parent then px, py, pw, ph = self.p.Parent:_abs() end
	local s, a, q = self.p.Size or UDim2.fromOffset(0, 0), self.p.AnchorPoint or Vector2.new(0, 0), self.p.Position or UDim2.fromOffset(0, 0)
	local w, h = s.X.Scale * pw + s.X.Offset, s.Y.Scale * ph + s.Y.Offset
	return px + q.X.Scale * pw + q.X.Offset - a.X * w, py + q.Y.Scale * ph + q.Y.Offset - a.Y * h, w, h
end

---------------------------------------------------------------------
-- services, modules
---------------------------------------------------------------------
local playerGui = Instance.new("Folder") playerGui.Name = "PlayerGui"
local me = Instance.new("Player") playerGui.Parent = me
me.p.UserId, me.p.Character = 1, false
me.Parent = Instance.new("Folder")
local lang = "en"
local calm = false
workspace = Instance.new("Workspace")
workspace.p.GetServerTimeNow = function() return epoch + now end
workspace.p.CurrentCamera = { ViewportSize = Vector2.new(812, 375) }
local yangon = Instance.new("Folder") yangon.Name = "Yangon1to1" yangon.Parent = workspace

local remotesFolder = Instance.new("Folder") remotesFolder.Name = "Remotes"
local ctx = { care = { onBought = function() end }, getCar = function() return nil end }
function ctx.remote(_, name)
	local r = remotesFolder:FindFirstChild(name)
	if not r then
		r = Instance.new("Remote") r.Name = name r.Parent = remotesFolder
		local s = signal()
		r.p.OnClientEvent = s
		r.p.OnServerEvent = signal()
		r.p.FireAllClients = function(_, m) s:Fire(m) end
		r.p.FireClient = function(_, _, m) s:Fire(m) end
		r.p.InvokeServer = function(self, ...) return self.p.OnServerInvoke(me, ...) end
	end
	return r
end
PROPS.OnServerInvoke = true
local prompt = signal()
local inputBegan = signal()
local store = {}
local services = {
	Players = { LocalPlayer = me, PlayerAdded = signal(), PlayerRemoving = signal(), GetPlayers = function() return { me } end },
	RunService = { IsStudio = function() return true end },
	GuiService = setmetatable({ TopbarInset = { Min = Vector2.new(108, 0) } }, { __index = function(_, k) if k == "ReducedMotionEnabled" then return calm end end }),
	UserInputService = { InputBegan = inputBegan },
	MarketplaceService = { PromptProductPurchaseFinished = prompt, PromptProductPurchase = function() end },
	DataStoreService = { GetDataStore = function() return { GetAsync = function(_, k) return store[k] end, UpdateAsync = function(_, k, f) store[k] = f(store[k]) return store[k] end } end },
	PolicyService = { GetPolicyInfoForPlayerAsync = function() return { ArePaidRandomItemsRestricted = false } end },
}
local modFolder = setmetatable({}, { __index = function() return nil end })
modFolder.WaitForChild = function(_, name) return name end
services.ReplicatedStorage = { WaitForChild = function(_, n) return n == "Remotes" and remotesFolder or modFolder end, FindFirstChild = function(_, n) return remotesFolder end }
game = { GetService = function(_, name) return assert(services[name], name) end }
script = { Parent = modFolder }

local profile = { Loaded = true, Cash = 24500000, Owned = { toyoka_ae86 = true }, Level = 5 }
local UI = { kit = {}, isTouch = true }
local function money(n) local s = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "") return "$" .. s end
UI.formatCash = money
UI.getCash = function() return profile.Cash end
UI.toast = function(t) print("   toast: " .. t) end
UI.popup = function(t, n) print("   popup: " .. t .. " " .. n) end
function UI.kit.new(c, props, children)
	local i, parent = Instance.new(c), nil
	for k, v in pairs(props or {}) do if k == "Parent" then parent = v else i[k] = v end end
	for _, ch in ipairs(children or {}) do ch.Parent = i end
	i.Parent = parent
	return i
end
function UI.kit.tween(o, _, props) for k, v in pairs(props) do assert(not o.p._dead, "tween on a destroyed " .. o.p.ClassName) o[k] = v end end
function UI.kit.icon(_, parent, size, color)
	local k = size / 32
	local canvas = UI.kit.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size), Parent = parent })
	for _, b in ipairs({ { 9, 9, 13, 7, 3 }, { 3, 14, 26, 8, 3 }, { 6.5, 19.5, 7, 7, 3.5 }, { 18.5, 19.5, 7, 7, 3.5 } }) do
		UI.kit.new("Frame", { BackgroundColor3 = color, Position = UDim2.fromOffset(b[1] * k, b[2] * k), Size = UDim2.fromOffset(b[3] * k, b[4] * k), Parent = canvas }, { UI.kit.new("UICorner", { CornerRadius = UDim.new(0, b[5] * k) }) })
	end
	return canvas
end
function UI.classBadgeFor(_, _, props)
	return UI.kit.new("TextLabel", { Text = "A 712", TextSize = props.Height * 0.8, FontFace = Font.new("", "FontWeight.ExtraBold"), TextColor3 = Color3.new(1, 1, 1), BackgroundColor3 = Color3.fromHex("#c0392b"), Size = UDim2.fromOffset(props.Height * 2.75, props.Height), Position = props.Position, Parent = props.Parent })
end
local PlayerData = { storeName = "X", get = function() return profile end, save = function() return true end, snapshot = function() return {} end }
function PlayerData.addCash(_, n) profile.Cash = math.max(0, math.floor(profile.Cash + n)) end
local soundless = setmetatable({}, { __index = function() return function() end end })
-- (PackKit in short: flat pieces. Pictures of the real look: python tools/ui_pack/preview.py out market)
local Pack = {}
function Pack.paint(b, name) b.BackgroundColor3 = Color3.fromHex(name == "gold" and "#ffc12e" or "#1c202c") end
function Pack.piece(name, _, props, class)
	local i = UI.kit.new(class or "Frame", props)
	i.BackgroundTransparency = (name == "edge" or name == "rays") and 1 or 0
	Pack.paint(i, name)
	return i
end
function Pack.fit(t, size, least) t.TextScaled = true UI.kit.new("UITextSizeConstraint", { MaxTextSize = size, MinTextSize = least or 7, Parent = t }) end
function Pack.bar(props) local f = UI.kit.new("Frame", props) return f, UI.kit.new("Frame", { Parent = f }) end
local mods = {
	PackKit = Pack, UI = UI, Audio = soundless, LowEnd = { on = false }, PlayerData = PlayerData,
	CarSkin = { apply = function() end }, CarBuilder = { build = function() return nil end },
	Driving = { getModel = function() return nil end }, Minimap = { setWaypoint = function() print("   waypoint set") end, getWaypoint = function() return nil end },
	PartArt = setmetatable({}, { __index = function() return "part" end }),
	Cars = { List = cars, ById = byId, Swapped = {}, StarterId = "toyoka_ae86", get = function(id) return assert(byId[id], id) end },
	CarStats = { requiredLevel = function() return 1 end, fits = function() return false end },
	CarLevels = { priceFor = function(_, id) return byId[id].Price end },
	Config = { partCash = function(l) return math.floor(l * 2.5 / 10 + 0.5) * 10 end },
	PartData = { Parts = parts, Cats = cats },
	Plates = { BAG_MAX = 20, price = function() return 400000, { "four 7s" } end, ideas = function(r, n) local t = {} for i = 1, n do t[i] = "9E-" .. r:NextInteger(1000, 9999) end return t end,
		draw = function(f, t) UI.kit.new("TextLabel", { Text = t, TextSize = 20, FontFace = Font.new("", "FontWeight.ExtraBold"), TextColor3 = Color3.new(0, 0, 0), BackgroundColor3 = Color3.new(1, 1, 1), Size = UDim2.fromScale(1, 1), Parent = f }) end },
	Strings = { lang = function() return lang end, get = function(k, ...)
		local e = assert(words[k], "no string " .. k)
		local s = lang == "my" and e[2] or e[1]
		if select("#", ...) > 0 then return string.format(s, ...) end
		return s
	end },
}
function require(name)
	if not mods[name] then
		for _, d in ipairs({ "shared", "client", "server" }) do
			local f = io.open(SRC .. "/" .. d .. "/" .. name .. ".lua")
			if f then f:close() mods[name] = assert(loadfile(SRC .. "/" .. d .. "/" .. name .. ".lua"))() return mods[name] end
		end
		error("no module " .. name)
	end
	return mods[name]
end

---------------------------------------------------------------------
-- the page
---------------------------------------------------------------------
local ART = nil
local function rgba(c, a) return string.format("rgba(%.0f,%.0f,%.0f,%.3f)", c.R * 255, c.G * 255, c.B * 255, a) end
local function at(seq, t, mix)
	local k = seq.Keypoints
	for i = 2, #k do
		if t <= k[i].Time then
			local d = k[i].Time - k[i - 1].Time
			return mix(k[i - 1].Value, k[i].Value, d == 0 and 1 or (t - k[i - 1].Time) / d)
		end
	end
	return k[#k].Value
end
local function css(o)
	local p = o.p
	local _, _, w, h = o:_abs()
	local x, y = o:_abs()
	local px, py = p.Parent:_abs()
	local s = { string.format("left:%.2fpx;top:%.2fpx;width:%.2fpx;height:%.2fpx;z-index:%d", x - px, y - py, w, h, p.ZIndex or 1) }
	local grad, stroke, radius, scale
	for _, c in ipairs(p._kids) do
		local q = c.p
		if q.ClassName == "UIGradient" then grad = q elseif q.ClassName == "UIStroke" then stroke = q elseif q.ClassName == "UICorner" then radius = q.CornerRadius elseif q.ClassName == "UIScale" then scale = q.Scale end
	end
	local alpha = 1 - (p.BackgroundTransparency or 0)
	local base = p.BackgroundColor3 or Color3.new(1, 1, 1)
	if grad and alpha > 0 then
		local times = {}
		for _, seq in ipairs({ grad.Color or false, grad.Transparency or false }) do if seq then for _, k in ipairs(seq.Keypoints) do times[#times + 1] = k.Time end end end
		table.sort(times)
		local stops = {}
		for _, t in ipairs(times) do
			local c = grad.Color and at(grad.Color, t, function(a, b, k) return a:Lerp(b, k) end) or Color3.new(1, 1, 1)
			local tr = grad.Transparency and at(grad.Transparency, t, function(a, b, k) return a + (b - a) * k end) or 0
			stops[#stops + 1] = rgba(Color3.new(c.R * base.R, c.G * base.G, c.B * base.B), alpha * (1 - tr)) .. string.format(" %.2f%%", t * 100)
		end
		s[#s + 1] = "background:linear-gradient(" .. ((grad.Rotation or 0) + 90) .. "deg," .. table.concat(stops, ",") .. ")"
	elseif alpha > 0 then
		s[#s + 1] = "background:" .. rgba(base, alpha)
	end
	if radius then s[#s + 1] = "border-radius:" .. (radius.Offset + radius.Scale * math.min(w, h)) .. "px" end
	if stroke then s[#s + 1] = "box-shadow:0 0 0 " .. stroke.Thickness .. "px " .. rgba(stroke.Color, 1) end
	if p.ClipsDescendants then s[#s + 1] = "overflow:hidden" end
	if scale then s[#s + 1] = "transform:scale(" .. scale .. ")" end
	return table.concat(s, ";"), w, h
end
local targets = {}
local function draw(o, out, k)
	local p = o.p
	if p.Visible == false or not p.Size and p.ClassName ~= "TextLabel" then return end
	if p.ClassName:sub(1, 2) == "UI" or p.ClassName == "Camera" then return end
	local style, w, h = css(o)
	for _, c in ipairs(p._kids) do if c.p.ClassName == "UIScale" then k = k * c.p.Scale end end
	local list
	for _, c in ipairs(p._kids) do if c.p.ClassName == "UIListLayout" then list = c.p end end
	if list then style = style .. ";display:flex;align-items:center;gap:" .. list.Padding.Offset .. "px" end
	if p.AutomaticSize then style = style:gsub("width:[^;]*", "width:auto"):gsub("height:[^;]*", "height:100%%") .. ";position:relative;left:0;top:0" end
	local flow = p.AutomaticSize and ';position:static' or ''
	out[#out + 1] = '<div class="b" style="' .. style .. '"' .. (p.ClassName == "TextButton" and string.format(' data-tap="%.0fx%.0f"', w * k, h * k) or "") .. ">"
	if p.ClassName == "TextButton" and not o:FindFirstChild("Pad") and (w * k < 43.5 or h * k < 43.5) then targets[#targets + 1] = string.format("%s %.0f x %.0f", p.Name, w * k, h * k) end
	if p.ClassName == "ViewportFrame" then out[#out + 1] = '<div class="vp">3D car</div>' end
	if p.ClassName == "ImageLabel" then
		if p.ImageRectSize then
			local f = math.min(w / p.ImageRectSize.X, h / p.ImageRectSize.Y)
			out[#out + 1] = string.format('<div class="b" style="left:50%%;top:50%%;width:%dpx;height:%dpx;transform:translate(-50%%,-50%%) scale(%.4f);background:url(sheet.png) -%dpx -%dpx%s"></div>', p.ImageRectSize.X, p.ImageRectSize.Y, f, p.ImageRectOffset.X, p.ImageRectOffset.Y, p.ImageColor3.R < 0.5 and ";filter:brightness(0)" or "")
		else
			out[#out + 1] = '<div class="b" style="left:8%;top:8%;width:84%;height:84%;border-radius:50%;background:' .. rgba(p.ImageColor3, 0.6) .. '"></div>'
		end
	end
	if p.Text and p.Text ~= "" then
		local max
		for _, c in ipairs(p._kids) do if c.p.ClassName == "UITextSizeConstraint" then max = c.p.MaxTextSize end end
		local weight = ({ ["FontWeight.ExtraBold"] = 800, ["FontWeight.Bold"] = 700, ["FontWeight.Medium"] = 500 })[p.FontFace and p.FontFace.Weight] or 700
		local align = ({ ["TextXAlignment.Left"] = "left", ["TextXAlignment.Right"] = "right" })[p.TextXAlignment] or "center"
		local t = p.Text
		if p.RichText then t = t:gsub('<font color="(#%x+)">', '<span style="color:%1">'):gsub("</font>", "</span>") else t = t:gsub("&", "&amp;"):gsub("<", "&lt;") end
		out[#out + 1] = string.format('<div class="t%s" data-max="%s" style="color:%s%s;font-weight:%d;text-align:%s"><span>%s</span></div>', p.TextScaled and " fit" or "", max or p.TextSize, rgba(p.TextColor3 or Color3.new(1, 1, 1), 1), flow, weight, align, t)
	end
	for _, c in ipairs(p._kids) do draw(c, out, k) end
	out[#out + 1] = "</div>"
end
local function page(name)
	local out = {}
	targets = {}
	for _, g in ipairs(playerGui.p._kids) do
		if g.p.Enabled ~= false then
			out[#out + 1] = string.format('<div class="b" style="left:%dpx;top:%dpx;width:%dpx;height:%dpx">', SCREEN[3], SCREEN[4], SCREEN[1], SCREEN[2])
			for _, c in ipairs(g.p._kids) do draw(c, out, 1) end
			out[#out + 1] = "</div>"
		end
	end
	local f = assert(io.open(OUT .. "/" .. name .. ".html", "w"))
	f:write(table.concat(out, "\n"))
	f:close()
	if #targets > 0 then print(name .. ": small touch targets: " .. table.concat(targets, ", ")) end
end

-- press the button whose text has these words
local function press(what)
	local hit
	local function look(o)
		for _, c in ipairs(o.p._kids) do
			if c.p.Visible ~= false then
				if c.p.ClassName == "TextButton" or c.p.ClassName == "ImageButton" then
					for _, l in ipairs(c.p._kids) do if l.p.Text and l.p.Text == what then hit = c end end
				end
				look(c)
			end
		end
	end
	look(playerGui)
	assert(hit, "no button " .. what)
	hit.Activated:Fire()
end
local function S(k, ...) return mods.Strings.get(k, ...) end

---------------------------------------------------------------------
-- the screens
---------------------------------------------------------------------
require("NightMarket").init(ctx)
require("Crates").init(ctx)
run(5)
local Windows = require("Windows")
Windows.changed = function(open, covered) UI.modalOpen, UI.overlayOpen = open, covered end
local Night, Shop = require("NightMarketUI"), require("CrateShopUI")
run(1)
CrateArtOn = require("CrateArt")
local sizes = { { "phone", 724, 354, 44, 0 }, { "small", 667, 375, 0, 0 }, { "pc", 1600, 900, 0, 0 } }
for _, sz in ipairs(sizes) do
	SCREEN = { sz[2], sz[3], sz[4], sz[5] }
	CrateArtOn.sheet = sz[1] == "small" and "" or "sheet"
	for _, l in ipairs({ "en", "my" }) do
		lang = l
		local tag = sz[1] .. "_" .. l .. "_"
		profile.Cash = 24500000
		profile.Owned = { toyoka_ae86 = true }
		profile.Crates = nil
		me:SetAttribute("TestCrateRoll", nil)
		calm = false
		-- the Night Market: open, ask once, buy
		assert(Night.open(nil, nil, function(r) print("   bought " .. r.slot .. " " .. r.id) end), "the Night Market did not open")
		run(1)
		page(tag .. "night")
		press(S("common.buy"))
		run(0.5)
		page(tag .. "night_sure")
		press(S("nm.sure"))
		run(0.5)
		page(tag .. "night_bought")
		inputBegan:Fire({ KeyCode = Enum.KeyCode.Escape })
		run(1)
		assert(not Night.isOpen() and UI.overlayOpen == false and #playerGui.p._kids == 0, "the Night Market did not close")
		-- the crates
		Shop.open(nil)
		run(1)
		page(tag .. "crates")
		press("%")
		run(0.1)
		page(tag .. "odds")
		press(S("odds.back"))
		me:SetAttribute("TestCrateRoll", "Hypercar")
		local before = profile.Cash
		press("1x")
		run(1.45)
		page(tag .. "opening")
		press(S("crate.skip"))
		run(1)
		page(tag .. "one")
		assert(profile.Cash < before, "the crate was free")
		press(S("crate.ok"))
		me:SetAttribute("TestCrateRoll", nil)
		calm = true
		press("3x")
		run(1)
		page(tag .. "three")
		inputBegan:Fire({ KeyCode = Enum.KeyCode.Escape })
		run(1)
		page(tag .. "crates_after")
		inputBegan:Fire({ KeyCode = Enum.KeyCode.Escape })
		run(1)
		assert(not Shop.isOpen() and #playerGui.p._kids == 0, "the shop did not close")
	end
end
-- the switched-off Skyfreight: the card, the chances and the question, when the owner turns it on
SCREEN, lang, calm = { 724, 354, 44, 0 }, "en", false
local sky = require("SkyfreightRules")
sky.Enabled = true
Shop.open(nil)
run(1)
page("phone_en_sky")
press("%") -- (the last one: Skyfreight's)
run(0.1)
page("phone_en_sky_odds")
press(S("odds.back"))
press("1x")
page("phone_en_sky_ask")
inputBegan:Fire({ KeyCode = Enum.KeyCode.Escape }) -- (the question)
inputBegan:Fire({ KeyCode = Enum.KeyCode.Escape })
run(1)
assert(not Shop.isOpen(), "Escape does not leave")
-- the menu under it closes meanwhile: it stays closed and no screen counts as open
local menu = Instance.new("ScreenGui")
menu.Parent = playerGui
local menuOpen = true
local menuLetGo = Windows.hold("menu")
Shop.open(menu, function() return menuOpen end)
assert(menu.Enabled == false and Shop.isOpen(), "the menu under it still shows")
inputBegan:Fire({ KeyCode = Enum.KeyCode.Escape })
assert(menu.Enabled == true and UI.modalOpen == true, "back to the menu")
Shop.open(menu, function() return menuOpen end)
menuOpen = false
menuLetGo()
inputBegan:Fire({ KeyCode = Enum.KeyCode.Escape })
assert(menu.Enabled == false and UI.modalOpen == false, "a closed menu came back")
menu.Enabled = true
Shop.open(menu, function() return menuOpen end)
assert(not Shop.isOpen(), "opened over a closed menu")
print("all screens drawn")
