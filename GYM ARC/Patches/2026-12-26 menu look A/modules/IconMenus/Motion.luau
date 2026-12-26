-- IconMenus.Motion: what moves in every window. The ideas are the owner's tower defense menus (24 Dec), the code is ours.
-- One light over the ONE main button every 3 s, pictures that float against the tilt, bars that fill, coins that fly from your tap to your money, a big band.
-- Reduced Motion: nothing moves by itself. Slow device (under 38 frames): only what answers a tap. One loop for the whole game.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local UI = script.Parent.Parent
local IconArt = require(UI.Parent.Config.IconArt)
local Paint = require(script.Parent.Paint)
local INK, WHITE = Color3.fromHex(Paint.Look.Ink), Color3.new(1, 1, 1)

local Motion = { Every = 3, Coins = 7, Hover = 1.05, Press = 0.92 }
local beat = 1 / 60 -- (how long a frame takes, on average)
local function New(class: string, props: { [string]: any }, parent: Instance?): any
	local item = Instance.new(class)
	if item:IsA("GuiObject") then item.BackgroundTransparency, item.BorderSizePixel = 1, 0 end
	for key, value in pairs(props) do (item :: any)[key] = value end
	item.Parent = parent
	return item
end
function Motion.Still(): boolean return require(UI.Theme).ReducedMotion() == true end
function Motion.Rich(): boolean return beat < 1 / 38 and not Motion.Still() end
local function go(item: Instance, seconds: number, goal, style: Enum.EasingStyle?, way: Enum.EasingDirection?, wait: number?): Tween
	local tween = TweenService:Create(item, TweenInfo.new(seconds, style or Enum.EasingStyle.Quad, way or Enum.EasingDirection.Out, 0, false, wait or 0), goal)
	tween:Play()
	return tween
end

-- the window that is open now: the tilted plate, or a flat one
function Motion.Open(): Instance?
	local player = Players.LocalPlayer
	local all = player and player:FindFirstChildOfClass("PlayerGui")
	if not all then return nil end
	local tilted = all:FindFirstChild("MenuPlate")
	if tilted then return tilted end
	if player:GetAttribute("WindowOpen") ~= true then return nil end
	for _, gui in ipairs(all:GetChildren()) do if gui:IsA("ScreenGui") and gui.Enabled and gui:GetAttribute("KitWindow") then return gui end end
	return nil
end
local function shown(item: Instance?, root: Instance): boolean
	while item and item ~= root do
		if item:IsA("GuiObject") and not item.Visible then return false end
		item = item.Parent
	end
	return item == root
end

------------------------------------------------------------------ the light over the one main button
-- the green button that is clearly the biggest (three equal ones, or a page of switches: none is the main one)
function Motion.Main(root: Instance): GuiObject?
	local best, most, second = nil, 0, 0
	for _, face in ipairs(root:GetDescendants()) do
		if face:GetAttribute("Go") == true and face:IsA("GuiObject") and shown(face, root) then
			if face.Parent and face.Parent.Name == "Main" then return face end
			local size = face.AbsoluteSize.X * face.AbsoluteSize.Y
			if size > most then best, most, second = face, size, most elseif size > second then second = size end
		end
	end
	return if most > second * 1.15 then best else nil
end
function Motion.Sweep(face: GuiObject)
	local light = New("Frame", { Name = "Shine", BackgroundColor3 = WHITE, BackgroundTransparency = 0, Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), ZIndex = 30001 }, face)
	local fade = New("UIGradient", { Rotation = 18, Offset = Vector2.new(-1, 0), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1), NumberSequenceKeypoint.new(0.5, 0.45), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) }) }, light)
	go(fade, 0.8, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Connect(function() light:Destroy() end)
end

------------------------------------------------------------------ pictures float against the tilt (Tilt asks each frame)
local floats = setmetatable({}, { __mode = "k" })
function Motion.Float(item: GuiObject, by: number) floats[item] = { by = by } end
function Motion.Drift(gui: Instance, x: number, y: number)
	for item, f in pairs(floats) do
		if item:IsDescendantOf(gui) then
			if item.Position ~= f.last then f.at = item.Position end -- (somebody else moved it: that is its place now)
			item.Position = f.at + UDim2.fromOffset(-x * f.by, -y * f.by * 0.7)
			f.last = item.Position
		end
	end
end

------------------------------------------------------------------ bars fill smoothly: from what they showed before; from nothing when the window opens
local shares, running = {}, setmetatable({}, { __mode = "k" })
function Motion.Fresh() table.clear(shares) end
function Motion.Fill(part: GuiObject, key: string, share: number, least: number)
	local from = shares[key] or 0
	shares[key] = share
	local goal = UDim2.fromScale(math.max(share, least), 1)
	if running[part] then running[part]:Cancel() running[part] = nil end
	if math.abs(share - from) < 0.01 or Motion.Still() then part.Size = goal return end
	part.Size = UDim2.fromScale(math.max(from, least), 1)
	running[part] = go(part, 0.45, { Size = goal })
end

------------------------------------------------------------------ money
-- where the last tap or click was, in pixels of the whole screen
local tap, tapped = Vector2.zero, -10
local function layer(): (Instance, Vector2)
	local open = Motion.Open()
	if open and open.Name == "MenuPlate" then return open, Vector2.zero end -- (it tilts with the window)
	local all = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gui = all:FindFirstChild("MenuMotion")
	if not gui then
		gui = New("ScreenGui", { Name = "MenuMotion", DisplayOrder = 90, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
		gui:SetAttribute("Dressed", true)
		gui.Parent = all
	end
	return gui, gui.AbsolutePosition
end
-- your money in the open window: the number in the title bar
local function purse(root: Instance?): Vector2?
	for _, name in ipairs({ "Amount", "Coins" }) do
		local item = root and root:FindFirstChild(name, true)
		if item and item:IsA("GuiObject") and shown(item, root :: Instance) and item.AbsoluteSize.X > 0 then
			local corner = if (root :: Instance).Name == "MenuPlate" then Vector2.zero else (root :: any).AbsolutePosition
			return item.AbsolutePosition - corner + Vector2.new(if name == "Amount" then -14 else 14, item.AbsoluteSize.Y / 2)
		end
	end
	return nil
end
local flew = -10
-- coins jump out of the place you tapped and fly to your money; a window that shows no money: they jump up and fade
function Motion.Fly(from: Vector2?)
	if os.clock() - flew < 1 then return end
	flew = os.clock()
	if Motion.Still() then return end
	local at, home, to = from or tap, layer(), purse(Motion.Open())
	local s = math.clamp(workspace.CurrentCamera.ViewportSize.Y / 420, 1, 1.8)
	for i = 1, if beat < 1 / 38 then Motion.Coins else 3 do
		local coin = New("ImageLabel", { Name = "FlyCoin", Image = IconArt.Get("coins") or "", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(at.X, at.Y), Size = UDim2.fromOffset(26 * s, 26 * s), ZIndex = 32000 }, home)
		local out = at + Vector2.new(math.random(-46, 46), math.random(-44, 14)) * s
		go(coin, 0.16, { Position = UDim2.fromOffset(out.X, out.Y) })
		task.delay(0.16 + i * 0.03, function()
			local last
			if to then last = go(coin, 0.3, { Position = UDim2.fromOffset(to.X, to.Y), Size = UDim2.fromOffset(16 * s, 16 * s) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			else last = go(coin, 0.45, { Position = UDim2.fromOffset(out.X, out.Y - 60 * s), ImageTransparency = 1 }) end
			last.Completed:Connect(function() coin:Destroy() end)
		end)
	end
end
-- "+2K" rises from the tap
function Motion.Plus(text: string)
	local home = layer()
	local s = math.clamp(workspace.CurrentCamera.ViewportSize.Y / 420, 1, 1.8)
	local word = New("TextLabel", { Name = "Plus", Text = text, FontFace = Paint.Font, TextSize = 30 * s, TextColor3 = Color3.fromHex("#FFE14F"), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(tap.X, tap.Y - 34 * s), Size = UDim2.fromOffset(200, 40), ZIndex = 32001 }, home)
	word:SetAttribute("KeepLook", true)
	local edge = New("UIStroke", { Color = INK, Thickness = 2.4 * s, LineJoinMode = Enum.LineJoinMode.Round }, word)
	if not Motion.Still() then go(word, 0.8, { Position = UDim2.fromOffset(tap.X, tap.Y - 74 * s) }) end
	go(word, 0.3, { TextTransparency = 1 }, nil, nil, 0.7).Completed:Connect(function() word:Destroy() end)
	go(edge, 0.3, { Transparency = 1 }, nil, nil, 0.7)
end
-- the number in the title bar counts up from what it showed last
local last: number? = nil
function Motion.Money(label: TextLabel)
	local ok, now = pcall(function() return require(UI.Parent.ClientData).Get().coins end)
	if not ok or type(now) ~= "number" then return end
	local from, text = last, label.Text
	last = now
	if not from or from >= now or Motion.Still() then return end
	task.spawn(function()
		local short, began = require(UI.Kit).Short, os.clock()
		while label.Parent do
			local a = math.min((os.clock() - began) / 0.6, 1)
			if a >= 1 then break end
			label.Text = short(math.floor(from + (now - from) * (1 - (1 - a) ^ 2)))
			RunService.RenderStepped:Wait()
		end
		if label.Parent then label.Text = text end
	end)
end

------------------------------------------------------------------ the big band: opens from the middle, the word lands on it. Only for a big moment
local turn = 0
function Motion.Band(text: string, color: Color3)
	turn += 1
	local mine, all = turn, Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local old = all:FindFirstChild("MenuBand")
	if old then old:Destroy() end
	local gui = New("ScreenGui", { Name = "MenuBand", DisplayOrder = 95, ResetOnSpawn = false, ScreenInsets = Enum.ScreenInsets.None, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	gui:SetAttribute("Dressed", true)
	gui.Parent = all
	local s = math.clamp(workspace.CurrentCamera.ViewportSize.Y / 420, 0.9, 1.8)
	local still = Motion.Still()
	local band = New("Frame", { Name = "Band", BackgroundColor3 = INK, BackgroundTransparency = 0.12, ClipsDescendants = true, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.44), Size = UDim2.new(if still then 1 else 0.2, 0, 0, 86 * s) }, gui)
	if not Paint.A then New("ImageLabel", { Name = "Brushed", Image = IconArt.Shape.brushed, ImageTransparency = 0.6, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(Paint.Look.Brushed.tile * s, Paint.Look.Brushed.tile * s), Size = UDim2.fromScale(1, 1) }, band) end
	for _, y in ipairs({ 0, 1 }) do New("Frame", { Name = "Edge", BackgroundColor3 = color, BackgroundTransparency = 0, AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.new(1, 0, 0, 5 * s), ZIndex = 2 }, band) end
	local word = New("TextLabel", { Name = "Word", Text = Paint.Caps(text), FontFace = Paint.Font, TextSize = 48 * s, TextColor3 = WHITE, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.44, 5 * s), Size = UDim2.new(1, 0, 0, 60 * s), ZIndex = 3 }, gui)
	New("UIStroke", { Color = INK, Thickness = 4 * s, LineJoinMode = Enum.LineJoinMode.Round }, word)
	if not still then
		local size = New("UIScale", { Scale = 1.5 }, word)
		go(band, 0.2, { Size = UDim2.new(1, 0, 0, 86 * s) })
		go(size, 0.2, { Scale = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	task.delay(1.4, function()
		if mine ~= turn then return end
		word:Destroy()
		if not still then
			go(band, 0.12, { Size = UDim2.new(0, 0, 0, 86 * s) })
			task.wait(0.12)
		end
		gui:Destroy()
	end)
end

------------------------------------------------------------------ once, when Kit is ready
local started = false
function Motion.Start(Kit)
	if started or not RunService:IsClient() then return end
	started = true
	RunService.Heartbeat:Connect(function(dt) beat += (math.min(dt, 0.2) - beat) * 0.03 end)
	UserInputService.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then tap, tapped = UserInputService:GetMouseLocation(), os.clock()
		elseif input.UserInputType == Enum.UserInputType.Touch then tap, tapped = Vector2.new(input.Position.X, input.Position.Y) - game:GetService("GuiService"):GetInsetArea(Enum.ScreenInsets.None).Min, os.clock() end
	end)
	-- (a claim in an open window: the same coins, but to the money of that window)
	local burst = Kit.CoinBurst
	function Kit.CoinBurst(from)
		if not Motion.Open() then return burst(from) end
		Kit.LastCoinFly = os.clock()
		Motion.Fly(if os.clock() - tapped < 2.5 then nil else workspace.CurrentCamera.ViewportSize / 2)
	end
	task.spawn(function()
		local data = require(UI.Parent.ClientData)
		local had = nil
		data.Changed:Connect(function(path)
			if type(path) ~= "table" or path[1] ~= "coins" then return end
			local now = data.Get().coins
			local more = if type(now) == "number" and type(had) == "number" then now - had else 0
			had = now
			if more > 0 and os.clock() - tapped < 2.5 and Motion.Open() then
				Motion.Fly()
				Motion.Plus("+" .. Kit.Short(more))
			end
		end)
		local ok, now = pcall(function() return data.Get().coins end)
		if ok then had = now end
	end)
	task.spawn(function()
		while true do
			task.wait(Motion.Every)
			local root = if Motion.Rich() and not Paint.A then Motion.Open() else nil
			local face = root and Motion.Main(root)
			if face then Motion.Sweep(face) end
		end
	end)
end
return Motion
