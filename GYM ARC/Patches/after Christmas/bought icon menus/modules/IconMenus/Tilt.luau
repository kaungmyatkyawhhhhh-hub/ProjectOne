-- Tilt idea from UI PACK (SLICE), free kit. The code is our own.
-- IconMenus.Tilt: the real 3D tilt from the owner's recording. The open window hangs on an unseen plate in front of the camera and turns in true perspective.
-- Mouse: the side under the mouse sinks back. Finger: it leans towards the last touch and goes flat again, never while scrolling. It pops open in 0.6 s.
-- Own switch: Config/GlowUI Tilt3D. Off, Reduced Motion or a controller = the flat window, same layout. One loop, only for the open window.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = script.Parent.Parent.Parent
local GlowUI = require(Shared.Config.GlowUI)
local Glow = require(script.Parent.Parent.Glow)
local Kit = require(script.Parent.Parent.Kit)
local Layout = require(script.Parent.Parent.Layout)

local Tilt = {}
Tilt.Max = { Mouse = Vector2.new(10, 7), Finger = Vector2.new(4, 3) } -- degrees: sideways, up and down
Tilt.Away = 2 -- studs in front of the camera (near, so no wall stands between). It looks the same at any distance: the plate grows with it
Tilt.Edge = 0.98 -- nothing passes this share of the half screen
Tilt.Open, Tilt.Close, Tilt.From, Tilt.Lean = 0.6, 0.24, 0.3, 0.45 -- seconds, seconds, first size, seconds a finger's lean stays
function Tilt.Wanted(): boolean return GlowUI.On("Tilt3D") and not Glow.Still() and not Kit.UsingGamepad() end

-- the size while it opens: a little past full, then back (Back easing)
function Tilt.Pop(t: number): number
	local u = math.clamp(t, 0, 1) - 1
	return Tilt.From + (1 - Tilt.From) * (1 + 2.70158 * u ^ 3 + 1.70158 * u ^ 2)
end
-- a point of the plate (x, y = share of its half) after the turn (radians; + = the right / the lower side sinks), in half screens; ax, ay = half screen at 1 stud
function Tilt.Point(x: number, y: number, yaw: number, pitch: number, ax: number, ay: number, push: number): (number, number)
	local px, py = x * ax, y * ay
	local qy, z = py * math.cos(pitch), py * math.sin(pitch)
	local qx = px * math.cos(yaw) - z * math.sin(yaw)
	z = px * math.sin(yaw) + z * math.cos(yaw)
	local far = 1 + push + z
	return qx / far / ax, qy / far / ay
end
-- share = how much of the half screen the window fills. How far the plate steps back so the corner that comes towards you stays on the screen (so the far side sinks, the near side never grows)
function Tilt.Push(yaw: number, pitch: number, ax: number, ay: number, share: Vector2): number
	local push = 0
	for _, x in ipairs({ -share.X, share.X }) do
		for _, y in ipairs({ -share.Y, share.Y }) do
			local sx, sy = Tilt.Point(x, y, yaw, pitch, ax, ay, 0)
			local far = 1 + x * ax * math.sin(yaw) + y * ay * math.sin(pitch) * math.cos(yaw)
			push = math.max(push, (math.max(math.abs(sx), math.abs(sy)) / Tilt.Edge - 1) * far)
		end
	end
	return push
end

local count = 0
local open = 0 -- tilted windows open now (one can open while another closes)
local function plate(size: Vector2, away: () -> ())
	count += 1
	local bind = "MenuPlate" .. count
	local p = { size = size, share = Vector2.new(Tilt.Edge, Tilt.Edge) }
	local function part(name: string, seen: number): Part
		local item = Instance.new("Part")
		item.Name, item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery, item.CastShadow, item.Transparency = name, true, false, false, false, false, seen
		item.Color, item.Material = Color3.new(0, 0, 0), Enum.Material.SmoothPlastic
		item.Parent = workspace.CurrentCamera
		return item
	end
	local face, dim = part("MenuPlate", 1), part("MenuDim", 1) -- (the dim: a dark sheet behind the window, it works at graphics 1 too)
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Adornee, gui.Face, gui.AlwaysOnTop, gui.LightInfluence = "MenuPlate", face, Enum.NormalId.Front, true, 0
	gui.ResetOnSpawn, gui.ZIndexBehavior, gui.SizingMode, gui.CanvasSize = false, Enum.ZIndexBehavior.Sibling, Enum.SurfaceGuiSizingMode.FixedSize, size
	-- (a tap beside the window closes it and never reaches the world)
	Glow.New("TextButton", { Name = "Shade", Text = "", AutoButtonColor = false, Selectable = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 1 }, gui).Activated:Connect(away)
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	p.gui = gui

	-- the finger: where it went down, and when; a finger that moves is scrolling
	local finger = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	local touch, touched, moved = nil, 0, false
	local links = {}
	if finger then
		table.insert(links, UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch then return end
			touch, touched, moved = Vector2.new(input.Position.X, input.Position.Y), os.clock(), false
		end))
		table.insert(links, UserInputService.InputChanged:Connect(function(input)
			if touch and input.UserInputType == Enum.UserInputType.Touch and (Vector2.new(input.Position.X, input.Position.Y) - touch).Magnitude > 10 then moved = true end
		end))
	end
	local now, began, ended, icon = Vector2.zero, os.clock(), nil, nil
	local function step(dt: number)
		local camera = workspace.CurrentCamera
		if not camera then return end
		local t = (os.clock() - began) / Tilt.Open
		local out = if ended then (os.clock() - ended) / Tilt.Close else 0
		if out >= 1 then p.destroy() return end
		local view = camera.ViewportSize
		local want, most = Vector2.zero, if finger then Tilt.Max.Finger else Tilt.Max.Mouse
		if t >= 1 and not ended and not UserInputService:GetFocusedTextBox() and not Kit.UsingGamepad() then
			local at = if not finger then UserInputService:GetMouseLocation() elseif touch and not moved and os.clock() - touched < Tilt.Lean then touch else nil
			if at then want = Vector2.new(math.clamp(at.X / view.X * 2 - 1, -1, 1), math.clamp(at.Y / view.Y * 2 - 1, -1, 1)) end
		end
		now = now:Lerp(want, 1 - math.exp(-dt * 7))
		-- (a finger has no mouse to follow, so there the window also swings in from the side)
		local swing = if finger then 4 * (1 - math.clamp(t / 1.6, 0, 1)) ^ 2 else 0
		local yaw, pitch = math.rad(now.X * most.X + swing), math.rad(now.Y * most.Y)
		local size1 = Tilt.Pop(t) * (1 - out * out * 0.7)
		local ay = math.tan(math.rad(camera.FieldOfView / 2))
		local ax = ay * view.X / view.Y
		local away = Tilt.Away * (1 + Tilt.Push(yaw, pitch, ax, ay, p.share * math.min(size1, 1)))
		if face.Parent ~= camera then face.Parent, dim.Parent = camera, camera end
		face.Size = Vector3.new(2 * Tilt.Away * ax * p.size.X / view.X * size1, 2 * Tilt.Away * ay * p.size.Y / view.Y * size1, 0.05)
		-- (its front looks at the camera; 0.025 = half its thickness)
		face.CFrame = camera.CFrame * CFrame.new(0, 0, -away) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0) * CFrame.Angles(0, math.pi, 0) * CFrame.new(0, 0, 0.025)
		dim.Size = Vector3.new(8 * ax * Tilt.Away, 8 * ay * Tilt.Away, 0.05)
		dim.CFrame = camera.CFrame * CFrame.new(0, 0, -Tilt.Away * 1.8)
		dim.Transparency = 1 - 0.7 * math.clamp(t * 3, 0, 1) * (1 - out)
		-- the title's picture floats a little
		if not (icon and icon.Parent) then icon = gui:FindFirstChild("TitleIcon", true) end
		if icon and t > 1 then icon.Rotation = math.sin((t - 1) * 1.1) * 5 end
	end
	function p.destroy()
		RunService:UnbindFromRenderStep(bind)
		for _, link in ipairs(links) do link:Disconnect() end
		gui:Destroy()
		face:Destroy()
		dim:Destroy()
	end
	function p.close() ended = os.clock() end
	step(0)
	-- (after the camera has moved, or the window would shake behind it)
	RunService:BindToRenderStep(bind, Enum.RenderPriority.Last.Value, step)
	return p
end

function Tilt.Attach(modal, holder: Frame, shut: () -> ())
	local api, p = {}, nil
	local function backdrop(on: boolean)
		local back = modal.gui:FindFirstChild("Backdrop")
		if back then back.Visible = on end
		-- (flat screens always draw over a tilted window: UI/TopBar takes its row away while this is set)
		open += if on then -1 else 1
		Players.LocalPlayer:SetAttribute("MenuTilted", if open > 0 then true else nil)
	end
	function api.active(): boolean return p ~= nil end
	-- how much of the screen the window fills (1 = to the edge): a small one can turn without stepping back
	function api.fills(x: number, y: number)
		if p then p.share = Vector2.new(math.min(x, Tilt.Edge), math.min(y, Tilt.Edge)) end
	end
	function api.start()
		local size = Layout.Screen()
		if not p then
			if not Tilt.Wanted() then return end
			local mine
			mine = plate(size, function() if p == mine then shut() end end)
			p = mine
			holder.Parent = p.gui
			backdrop(false)
		end
		p.size, p.gui.CanvasSize, holder.Size = size, size, UDim2.fromOffset(size.X, size.Y)
	end
	-- shrink = the window closes: its picture gets small and goes; else it is gone at once (an old window takes over)
	function api.stop(shrink: boolean?)
		local was = p
		if not was then return end
		p = nil
		if shrink then
			local ghost = Glow.New("Frame", { Name = "Closing", Size = holder.Size, ZIndex = 5 }, was.gui)
			ghost.Interactable = false
			for _, child in ipairs(holder:GetChildren()) do child.Parent = ghost end
		end
		holder.Size, holder.Parent = UDim2.fromScale(1, 1), modal.gui
		backdrop(true)
		if shrink then was.close() else was.destroy() end
	end
	return api
end
return Tilt
