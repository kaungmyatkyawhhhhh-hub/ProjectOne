-- Tilt idea from UI PACK (SLICE), free kit. The code is our own.
-- IconMenus.Tilt: the real 3D tilt from the owner's recording. The open window hangs on an unseen plate in front of the camera and turns in true perspective.
-- Mouse: the side you point at stays where it is, the far side sinks back. Finger: the same round the last tap, then flat again, never while scrolling. It pops open in 0.6 s.
-- Own switch: Config/GlowUI Tilt3D. Off, Reduced Motion or a controller = the flat window, same layout. One loop, only for the open window.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = script.Parent.Parent.Parent
local GlowUI = require(Shared.Config.GlowUI)
local Glow = require(script.Parent.Parent.Glow)
local Kit = require(script.Parent.Parent.Kit)
local Layout = require(script.Parent.Parent.Layout)
local Motion = require(script.Parent.Motion)
local LowEnd = require(Shared.LowEnd)

local Tilt = {}
Tilt.Max = { Mouse = Vector2.new(2, 1.5), Finger = Vector2.new(2.5, 2) } -- degrees: sideways, up and down (26 Dec, owner: "the 3d tilt is too intense rn", was 10, 7 and 4, 3; then the menus "overstimulated" them: 2, 1.5, and flat on touch devices and in low-end mode)
Tilt.Away = 2 -- studs in front of the camera (near, so no wall stands between). It looks the same at any distance: the plate grows with it
Tilt.Open, Tilt.Close, Tilt.From, Tilt.Lean = 0.6, 0.24, 0.3, 0.45 -- seconds, seconds, first size, seconds a finger's lean stays
function Tilt.Wanted(): boolean
	if LowEnd.IsLowEnd() or (UserInputService.TouchEnabled and not UserInputService.MouseEnabled) then return false end
	return GlowUI.On("Tilt3D") and not Glow.Still() and not Kit.UsingGamepad()
end
-- Coach Dex's tours and the tutorial darken the flat screen round one button: a window they still have to show opens flat, the next time it tilts
function Tilt.Pointing(gui: string, tab: string?): boolean
	local UIBus = require(script.Parent.Parent.UIBus)
	if UIBus.InTutorial() or UIBus.TourRunning then return true end
	local data = require(Shared.ClientData).Get()
	if not data or (type(data.settings) == "table" and data.settings.hints == "Off") then return false end
	local seen = type(data.guides) == "table" and type(data.guides.seen) == "table" and data.guides.seen or {}
	for _, tour in ipairs(require(Shared.Config.Guides).Tours) do
		if tour.gui == gui and (not tour.tab or tour.tab == tab) and not seen["Tour:" .. tour.id] then return true end
	end
	return false
end

-- the size while it opens: a little past full, then back (Back easing)
function Tilt.Pop(t: number): number
	local u = math.clamp(t, 0, 1) - 1
	return Tilt.From + (1 - Tilt.From) * (1 + 2.70158 * u ^ 3 + 1.70158 * u ^ 2)
end
local count = 0
local open = 0 -- tilted windows open now (one can open while another closes)
-- name labels, your own white outline and the phone's joystick + jump button are drawn over a tilted window: gone while one is open
-- (JoystickClient keeps GuiService.TouchControlsEnabled on, so only the joystick's own screen is hidden here)
local seen: number? = nil
local pad: ScreenGui? = nil
local askers = {}
-- the names over people's heads are gone while a window (tilted or flat) asks for it
function Tilt.Names(who: string, away: boolean)
	askers[who] = if away then true else nil
	local body = Players.LocalPlayer.Character
	local human = body and body:FindFirstChildOfClass("Humanoid")
	local rim = body and body:FindFirstChild("PlayerOutline")
	if rim then rim.Enabled = next(askers) == nil end -- (it is drawn through a window)
	if not human then return end
	if next(askers) then
		if human.NameDisplayDistance > 0 then seen, human.NameDisplayDistance = human.NameDisplayDistance, 0 end
	elseif seen then
		human.NameDisplayDistance = seen
		seen = nil
	end
end
local function calm(on: boolean)
	Tilt.Names("tilted", on)
	local gui = Players.LocalPlayer:FindFirstChild("PlayerGui")
	if on and not pad then
		local touch = gui and gui:FindFirstChild("TouchGui")
		if touch and touch.Enabled then pad, touch.Enabled = touch, false end
	elseif not on and pad then
		pad.Enabled = true
		pad = nil
	end
end
local function plate(size: Vector2, away: () -> ())
	count += 1
	local bind = "MenuPlate" .. count
	local p = { size = size }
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

	-- the finger: where it was let go, and when; a finger that moves is scrolling. While it is down the window stands still:
	-- a window that leans under the finger turns the tap into a drag, and the button never hears it
	local finger = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	local touch, touched, moved, down = nil, 0, false, false
	local links = {}
	if finger then
		table.insert(links, UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Touch then return end
			-- (Roblox counts a tap from under its top bar and past the notch; the screen itself starts earlier)
			touch, touched, moved, down = Vector2.new(input.Position.X, input.Position.Y) - game:GetService("GuiService"):GetInsetArea(Enum.ScreenInsets.None).Min, os.clock(), false, true
		end))
		table.insert(links, UserInputService.InputChanged:Connect(function(input)
			if touch and input.UserInputType == Enum.UserInputType.Touch and (Vector2.new(input.Position.X, input.Position.Y) - game:GetService("GuiService"):GetInsetArea(Enum.ScreenInsets.None).Min - touch).Magnitude > 10 then moved = true end
		end))
		table.insert(links, UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then touched, down = os.clock(), false end
		end))
	end
	local now, began, ended, icon = Vector2.zero, os.clock(), nil, nil
	-- the place under the mouse (or the last tap), -1 to 1 of the screen
	local function place(at: Vector2): Vector2 return Vector2.new(math.clamp(at.X / p.size.X * 2 - 1, -1, 1), math.clamp(at.Y / p.size.Y * 2 - 1, -1, 1)) end
	local function step(dt: number)
		local camera = workspace.CurrentCamera
		if not camera then return end
		local t = (os.clock() - began) / Tilt.Open
		local out = if ended then (os.clock() - ended) / Tilt.Close else 0
		if out >= 1 then p.destroy() return end
		local view = camera.ViewportSize
		local want, most = Vector2.zero, if finger then Tilt.Max.Finger else Tilt.Max.Mouse
		if t >= 1 and not ended and not UserInputService:GetFocusedTextBox() and not Kit.UsingGamepad() then
			local at = if not finger then UserInputService:GetMouseLocation() elseif touch and not moved and not down and os.clock() - touched < Tilt.Lean then touch else nil
			if at then want = place(at) end
		end
		local held = if finger then down else UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
		if not held then now = now:Lerp(want, 1 - math.exp(-dt * 4)) end
		-- (a finger has no mouse to follow, so there the window also swings in from the side)
		local swing = if finger then 4 * (1 - math.clamp(t, 0, 1)) ^ 2 else 0
		local yaw, pitch = math.rad(swing - now.X * most.X), math.rad(-now.Y * most.Y)
		local size1 = Tilt.Pop(t) * (1 - out * out * 0.7)
		local ay = math.tan(math.rad(camera.FieldOfView / 2))
		local ax = ay * view.X / view.Y
		if face.Parent ~= camera then face.Parent, dim.Parent = camera, camera end
		face.Size = Vector3.new(2 * Tilt.Away * ax * p.size.X / view.X * size1, 2 * Tilt.Away * ay * p.size.Y / view.Y * size1, 0.05)
		-- (its front looks at the camera; 0.025 = half its thickness)
		-- the window turns round the place under the mouse: that button stays where it is and as big as it is, the far side sinks. So nothing slides away from the mouse and nothing leaves the screen
		local turned = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
		local spot = Vector3.new(now.X * ax * p.size.X / view.X, -now.Y * ay * p.size.Y / view.Y, 0) * Tilt.Away * size1
		face.CFrame = camera.CFrame * CFrame.new(0, 0, -Tilt.Away) * CFrame.new(spot - turned * spot) * turned * CFrame.Angles(0, math.pi, 0) * CFrame.new(0, 0, 0.025)
		dim.Size = Vector3.new(8 * ax * Tilt.Away, 8 * ay * Tilt.Away, 0.05)
		dim.CFrame = camera.CFrame * CFrame.new(0, 0, -Tilt.Away * 1.8)
		dim.Transparency = 1 - 0.5 * math.clamp(t * 3, 0, 1) * (1 - out)
		-- the pictures stand in front of their cards: they move against the turn (a finger has no mouse: a small slow sway)
		if t > 1 and not ended and not held and Motion.Rich() then
			if finger then Motion.Drift(gui, 0.5 * math.sin(t * 0.9), 0.4 * math.sin(t * 0.7 + 1)) else Motion.Drift(gui, now.X * 0.5, now.Y * 0.5) end
		end
		-- the title's picture floats a little
		if not (icon and icon.Parent) then icon = gui:FindFirstChild("TitleIcon", true) end
		if icon and t > 1 then icon.Rotation = (icon:GetAttribute("Lean") or 0) + math.sin((t - 1) * 1.1) * 5 end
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

local function backdropOf(modal, on: boolean)
	local back = modal.gui:FindFirstChild("Backdrop")
	if back then back.Visible = on end
	-- (flat screens always draw over a tilted window: UI/TopBar takes its row away while this is set)
	open += if on then -1 else 1
	Players.LocalPlayer:SetAttribute("MenuTilted", if open > 0 then true else nil)
	calm(open > 0)
end
-- an older window hangs on the same plate: its whole root moves over when it opens and back when it is closed
-- FLAT: your live body stands beside these two (the plate's dark sheet would lie over it); the admin's panel stays plain
local FLAT = { MusclesScreen = true, GeneticsScreen = true, AdminPanel = true }
function Tilt.Old(modal)
	local gui, root = modal.gui, modal.root
	if FLAT[gui.Name] then return end
	local p = nil
	local function back()
		local was = p
		if not was then return end
		p = nil
		root.Parent = gui
		backdropOf(modal, true)
		was.destroy()
	end
	local function look()
		if not gui.Enabled then return back() end
		if p or not modal.isOpen() or not root.Visible or not Tilt.Wanted() or Tilt.Pointing(gui.Name) then return end
		for _, item in ipairs(gui:GetChildren()) do if item:IsA("Frame") and string.sub(item.Name, 1, 4) == "Icon" then return end end -- (a new window has its own plate)
		local size = Layout.Screen()
		p = plate(size, function() modal.close() end)
		root.ZIndex, root.Parent = 5, p.gui
		backdropOf(modal, false)
	end
	gui:GetPropertyChangedSignal("Enabled"):Connect(look)
	Layout.OnViewport(function()
		if not p then return end
		p.size = Layout.Screen()
		p.gui.CanvasSize = p.size
	end)
end

function Tilt.Attach(modal, holder: Frame, shut: () -> ())
	local api, p, flat = {}, nil, false
	local function backdrop(on: boolean) backdropOf(modal, on) end
	function api.active(): boolean return p ~= nil end
	-- fresh = the window opens now (else it is drawn again: a flat one stays flat until it closes)
	function api.start(fresh: boolean, tab: string?)
		if fresh then flat = false end
		if flat or Tilt.Pointing(modal.gui.Name, tab) then
			flat = true
			api.stop()
			return
		end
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
