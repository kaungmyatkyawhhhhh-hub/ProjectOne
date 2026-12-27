--[[
	PhotoMode (owner, 2026-10-30, from the research: Driving Empire's photo mode, Midnight Racing's
	car meets): O (or Settings > Photo mode) hides every screen and lets you frame your car.
	  * drag to turn round the car (or you), scroll / + - to come closer or go back
	  * TIME: morning, noon, evening or night (Config.Look.Times, owner 27 Dec); FOV; BLUR: depth of field on the car; HIDE: the bar too (tap
	    anywhere to bring it back); EXIT
	It's all on your own screen: nobody else sees the time or the camera change.
	(27 Dec, owner: "if i posted on social media ... they think its real life") It opens the way a car photographer stands:
	low, some way off, a long lens, three quarters from the front; the street behind is soft, the car is sharp all over.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local StarterGui = game:GetService("StarterGui")

local UI = require(script.Parent:WaitForChild("UI"))
local Pack = require(script.Parent:WaitForChild("PackKit"))
local Driving = require(script.Parent:WaitForChild("Driving"))
local DayCycle = require(script.Parent:WaitForChild("DayCycle"))
local LookFx = require(script.Parent:WaitForChild("LookFx"))
local LowEnd = require(script.Parent:WaitForChild("LowEnd"))
local Config = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Config"))

local PhotoMode = {}
local TIMES = { "Morning", "Noon", "Evening", "Night" }

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local kit = UI.kit

local open = false
local gui: ScreenGui? = nil
local hidden: { [ScreenGui]: boolean } = {}
local conns: { RBXScriptConnection } = {}
local dof: DepthOfFieldEffect? = nil
local yaw, pitch, dist = 0, 0.25, 22
local fov = 30
local blur = true
local timeAt = 0 -- which of TIMES; 0 = the game's own time
local oldFov = 70
local closedAt = 0
local Studio = RunService:IsStudio()
local ground = RaycastParams.new()
ground.FilterType = Enum.RaycastFilterType.Include
ground.IgnoreWater = true

local function target(): BasePart?
	local root = Driving.getRoot()
	if root then
		return root
	end
	local character = player.Character
	return if character then character:FindFirstChild("HumanoidRootPart") :: BasePart? else nil
end

function PhotoMode.isOpen(): boolean
	return open
end

function PhotoMode.close()
	if not open then
		return
	end
	open = false
	closedAt = os.clock()
	for _, c in conns do
		c:Disconnect()
	end
	table.clear(conns)
	if gui then
		gui:Destroy()
		gui = nil
	end
	for g, was in hidden do
		if g.Parent then
			g.Enabled = was
		end
	end
	table.clear(hidden)
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
	end)
	if dof then
		dof:Destroy()
		dof = nil
	end
	DayCycle.override = nil
	LookFx.photo = false
	player:SetAttribute("PhotoOpen", nil)
	LookFx.apply()
	LowEnd.applyWorld()
	camera.FieldOfView = oldFov
	Driving.cameraHold = false
	Driving.photoOpen = false
	camera.CameraType = Enum.CameraType.Custom
end

function PhotoMode.open()
	local t = target()
	if open or not t or UI.screen():FindFirstChild("HandGame") then -- (his hands are full: client/HandGames)
		return
	end
	open = true
	ground.FilterDescendantsInstances = { workspace.Terrain, Config.mapRoot() }
	oldFov = camera.FieldOfView
	-- every screen away (kept to put back as they were)
	for _, g in player.PlayerGui:GetChildren() do
		if g:IsA("ScreenGui") then
			hidden[g] = g.Enabled
			g.Enabled = false
		end
	end
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	end)
	Driving.cameraHold = true
	Driving.photoOpen = true -- (a standing car is photographed empty: Driving/Render photoEmpty)
	player:SetAttribute("PhotoOpen", true) -- (CarFinish: its night lamps over the car go down)
	LookFx.photo = true -- (sun shadows, glow and full reflections, in low-end mode too)
	LookFx.apply()
	camera.CameraType = Enum.CameraType.Scriptable
	local look = t.CFrame.LookVector -- (three quarters from the front, 28 degrees off the nose)
	yaw = math.atan2(look.X, look.Z) + 0.5
	pitch, dist, fov, blur = 0.07, 21, 30, true
	timeAt = 0
	local d = Instance.new("DepthOfFieldEffect")
	d.Name = "PhotoDof"
	d.InFocusRadius = 12
	d.NearIntensity = 0 -- (blur in front made the nose soft)
	d.FarIntensity = 0.24 -- (27 Dec: 0.3 drew a halo round the roof, 0.1 showed every repeated tree; this looks like a real lens)
	d.Parent = Lighting
	dof = d

	-- the bar along the bottom
	local g = Instance.new("ScreenGui")
	g.Name = "PhotoMode"
	g.ResetOnSpawn = false
	g.IgnoreGuiInset = true
	g.DisplayOrder = 50
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	g.Parent = player.PlayerGui
	gui = g
	local compact = camera.ViewportSize.X < 760
	-- (24 Dec) the kit's tile, with the buttons in a row on it (the row in a frame of its own: a list straight in the tile
	-- would lay out the tile's weave too)
	local wide = if compact then 652 else 684
	local b: any = Pack.piece("tile", 2.5, { Name = "Bar", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(wide, 60), Active = true, Parent = g })
	local row = kit.new("Frame", { Name = "Row", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 0.96), ZIndex = 2, Parent = b })
	kit.new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, if compact then 6 else 12), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Center, Parent = row })
	local sc = kit.new("UIScale", { Parent = b })
	sc.Scale = math.min(if UI.isTouch then 1 else 1.25, (camera.ViewportSize.X - 20) / wide)
	local at = 0
	local function button(style: string, words: string, w: number, parent: any): (any, any)
		at += 1
		return Pack.button(style, words, if #words == 1 then 20 else 14, { Name = words, LayoutOrder = at, Size = UDim2.fromOffset(w, 44), Parent = parent })
	end
	local timeLabel: TextLabel
	local fovLabel: TextLabel
	local function group(name: string, minus: () -> (), plus: () -> ()): TextLabel
		at += 1
		local f = kit.new("Frame", { BackgroundTransparency = 1, LayoutOrder = at, Size = UDim2.fromOffset(160, 44), Parent = row })
		local l = Pack.text(name, 13, 0, { Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -88, 1, 0), Parent = f })
		Pack.fitLine(l, function()
			return Pack.textSize(13)
		end, 9)
		local m = button("dark", "-", 42, f)
		local p = button("dark", "+", 42, f)
		p.AnchorPoint, p.Position = Vector2.new(1, 0), UDim2.fromScale(1, 0)
		m.Activated:Connect(minus)
		p.Activated:Connect(plus)
		return l
	end
	local function setTime(step: number)
		if step ~= 0 then
			if timeAt == 0 then -- (from the game's own time: the next one that comes, or the one before)
				local now = DayCycle.hour()
				timeAt = if now < 8 or now >= 22 then 4 elseif now < 13 then 1 elseif now < 17.3 then 2 else 3
				if step < 0 then
					timeAt += 1
				end
			end
			timeAt = (timeAt - 1 + step) % #TIMES + 1
			DayCycle.override = Config.Look.Times[TIMES[timeAt]]
		end
		timeLabel.Text = if timeAt == 0 then "TIME" else TIMES[timeAt]:upper()
	end
	timeLabel = group("TIME", function()
		setTime(-1)
	end, function()
		setTime(1)
	end)
	setTime(0)
	fovLabel = group("FOV", function()
		fov = math.clamp(fov - 5, 15, 100)
		fovLabel.Text = "FOV " .. fov
	end, function()
		fov = math.clamp(fov + 5, 15, 100)
		fovLabel.Text = "FOV " .. fov
	end)
	fovLabel.Text = "FOV " .. fov
	local blurBtn, blurWord = button("pick", "BLUR ON", 106, row) -- (on = the kit's picked look)
	blurBtn.Activated:Connect(function()
		blur = not blur
		blurWord.Text = if blur then "BLUR ON" else "BLUR OFF"
		Pack.paint(blurBtn, if blur then "pick" else "dark")
		if dof then
			dof.Enabled = blur
		end
	end)
	local hideBtn = button("dark", "HIDE", 82, row)
	hideBtn.Activated:Connect(function()
		b.Visible = false
		-- (24 Dec: it was a toast, but photo mode puts the toasts' screen away too, so nobody saw it)
		local hint: any = Pack.text("Tap or click anywhere to bring the bar back", if UI.isTouch then 15 else 26, 4, { Name = "Hint", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.new(1, -40, 0, 36), Parent = g })
		task.delay(2.5, function()
			hint:Destroy()
		end)
	end)
	local exitBtn = button("red", "EXIT", 82, row)
	exitBtn.Activated:Connect(PhotoMode.close)
	if UI.isTouch then
		-- (on a phone: two buttons to come closer and go back)
		local zoom = kit.new("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.45, 0), Size = UDim2.fromOffset(48, 104), BackgroundTransparency = 1, Parent = g })
		local zin = Pack.button("tile", "+", 22, { Name = "In", Size = UDim2.fromOffset(48, 48), Parent = zoom })
		local zout = Pack.button("tile", "-", 22, { Name = "Out", Position = UDim2.fromOffset(0, 56), Size = UDim2.fromOffset(48, 48), Parent = zoom })
		zin.Activated:Connect(function()
			dist = math.clamp(dist * 0.8, 6, 90)
		end)
		zout.Activated:Connect(function()
			dist = math.clamp(dist * 1.25, 6, 90)
		end)
	end

	-- drag to turn, wheel to zoom
	local dragging: InputObject? = nil
	local last = Vector2.zero
	table.insert(conns, UserInputService.InputBegan:Connect(function(input, processed)
		if input.KeyCode == Enum.KeyCode.O or input.KeyCode == Enum.KeyCode.Escape then
			if not processed or input.KeyCode == Enum.KeyCode.Escape then
				PhotoMode.close()
			end
			return
		end
		if processed then
			return
		end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
			if not b.Visible then
				b.Visible = true
			end
			dragging = input
			last = Vector2.new(input.Position.X, input.Position.Y)
		end
	end))
	table.insert(conns, UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			dist = math.clamp(dist * (if input.Position.Z > 0 then 0.88 else 1.14), 6, 90)
		elseif dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dragging) then
			local p = Vector2.new(input.Position.X, input.Position.Y)
			local d = p - last
			last = p
			yaw -= d.X * 0.008
			pitch = math.clamp(pitch + d.Y * 0.006, -0.15, 1.35)
		end
	end))
	table.insert(conns, UserInputService.InputEnded:Connect(function(input)
		if dragging and (input == dragging or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2) then
			dragging = nil
		end
	end))
	table.insert(conns, RunService.RenderStepped:Connect(function()
		local part = target()
		if not part then
			PhotoMode.close()
			return
		end
		if Studio and typeof(player:GetAttribute("TestPhoto")) == "string" then -- "yaw,pitch,dist,fov", yaw 0 = the nose
			local v = string.split(player:GetAttribute("TestPhoto") :: string, ",")
			local l = part.CFrame.LookVector
			yaw = math.atan2(l.X, l.Z) + math.rad(tonumber(v[1]) or 0)
			pitch, dist, fov = math.rad(tonumber(v[2]) or 4), tonumber(v[3]) or dist, tonumber(v[4]) or fov
		end
		local inCar = Driving.getRoot() ~= nil
		local focus = part.Position + Vector3.new(0, if inCar then 0 else 0.6, 0)
		local offset = CFrame.Angles(0, yaw, 0) * CFrame.Angles(-pitch, 0, 0) * Vector3.new(0, 0, dist)
		camera.CameraType = Enum.CameraType.Scriptable
		local from = focus + offset
		-- (never under the road: with a long lens a low drag went through it)
		local floor = if from.Y < part.Position.Y + 2 then workspace:Raycast(Vector3.new(from.X, part.Position.Y + 3, from.Z), Vector3.new(0, -9, 0), ground) else nil
		if floor and from.Y < floor.Position.Y + 0.7 then
			from = Vector3.new(from.X, floor.Position.Y + 0.7, from.Z)
		end
		camera.CFrame = CFrame.lookAt(from, focus)
		camera.Focus = CFrame.new(focus)
		camera.FieldOfView = fov
		if dof then
			dof.FocusDistance = dist
			dof.InFocusRadius = if inCar then 12 else 5 -- (the whole car is sharp, whatever the lens)
		end
	end))
end

function PhotoMode.toggle()
	if open then
		PhotoMode.close()
	else
		PhotoMode.open()
	end
end

function PhotoMode.init()
	UserInputService.InputBegan:Connect(function(input, processed)
		-- O, or Shift + P (Driving Empire's free camera)
		local key = input.KeyCode == Enum.KeyCode.O or (input.KeyCode == Enum.KeyCode.P and UserInputService:IsKeyDown(Enum.KeyCode.LeftShift))
		if not processed and not open and key and UserInputService:GetFocusedTextBox() == nil and os.clock() - closedAt > 0.3 then
			PhotoMode.open()
		end
	end)
	UI.onPhotoButton = PhotoMode.open
end

return PhotoMode
