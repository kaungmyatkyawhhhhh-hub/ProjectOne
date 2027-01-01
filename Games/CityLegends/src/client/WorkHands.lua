--!strict
--[[
	WorkHands (client, 1 Jan 2027): the hands on the real thing. Stand still at the counter, the power box or the gum: the camera goes
	close to it and you tap the thing itself (mouse: click; gamepad: left and right, then the right trigger). Walk, and you are out
	again. No plate with buttons. set(scene) with every new state; step(dt) every frame; clear().
	  scene = { id, at = place, reach, eye = CFrame, fov, things = { { part, press = fn, name } }, next = the one that glows }
]]
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local UI = require(script.Parent:WaitForChild("UI")) :: any
local Pad = require(script.Parent:WaitForChild("WorkPad")) :: any

local Hands = {}
local player = Players.LocalPlayer
type Thing = { part: BasePart, press: () -> (), name: string? }
local scene: any = nil
local up = false -- the camera is ours
local from, age, fov = CFrame.identity, 0, 70
local still, walk = 0, 0
local glow: Highlight? = nil
local pick = 0 -- the gamepad's choice
local hidden: { [BasePart]: number } = {}
local lastTap = 0

local function bodyOff()
	local c = player.Character
	if c then
		for _, d in c:GetDescendants() do
			if d:IsA("BasePart") then
				if not hidden[d] then
					hidden[d] = d.LocalTransparencyModifier
				end
				d.LocalTransparencyModifier = 1
			end
		end
	end
end

local function out()
	if not up then
		return
	end
	up = false
	for d, was in hidden do
		d.LocalTransparencyModifier = was
	end
	table.clear(hidden)
	local cam = workspace.CurrentCamera
	if cam.CameraType == Enum.CameraType.Scriptable then
		cam.CFrame, cam.FieldOfView = from, fov
		cam.CameraType = Enum.CameraType.Custom
	end
	if glow then
		glow.Enabled = false
	end
end

function Hands.isUp(): boolean
	return up
end

function Hands.set(s: any)
	if scene and (not s or s.id ~= scene.id) then
		out()
		still = 0
	end
	scene = s
	pick = 0
end

function Hands.clear()
	out()
	scene = nil
	if glow then
		glow:Destroy()
		glow = nil
	end
end

local function press(t: Thing)
	if os.clock() - lastTap > 0.12 then
		lastTap = os.clock()
		t.press()
	end
end

-- what the thumb means: the thing nearest to the tap, within a thumb's width
local function tapped(at: Vector2)
	local s = scene
	if not up or not s or UI.modalOpen then
		return
	end
	local cam = workspace.CurrentCamera
	local best, bestD = nil, math.max(46, cam.ViewportSize.Y * 0.11)
	for _, t in s.things do
		if t.part.Parent then
			local p, seen = cam:WorldToScreenPoint(t.part.Position)
			local d = (Vector2.new(p.X, p.Y) - at).Magnitude
			if seen and d < bestD then
				best, bestD = t, d
			end
		end
	end
	if best then
		press(best)
	end
end

function Hands.step(dt: number)
	local s = scene
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not s or not h or not r or UI.modalOpen then
		out()
		still = 0
		return
	end
	local near = Vector3.new(r.Position.X - s.at.X, 0, r.Position.Z - s.at.Z).Magnitude < s.reach
	local moves = h.MoveDirection.Magnitude > 0.1
	local cam = workspace.CurrentCamera
	if not up then
		still = if near and not moves then still + dt else 0
		if still > 0.3 and cam.CameraType == Enum.CameraType.Custom then
			up, age, walk = true, 0, 0
			from, fov = cam.CFrame, cam.FieldOfView
		end
		return
	end
	walk = if moves then walk + dt else 0
	if not near or walk > 0.25 then
		out()
		still = -0.3
		return
	end
	age += dt
	local k = 1 - (1 - math.min(1, age / 0.35)) ^ 3
	if cam.CameraType == Enum.CameraType.Custom then
		cam.CameraType = Enum.CameraType.Scriptable
	end
	cam.CFrame = from:Lerp(s.eye, k)
	cam.FieldOfView = fov + ((s.fov or 50) - fov) * k
	bodyOff()
	-- the one that comes next glows, as the machines do in a good kitchen
	local want = s.things[if pick > 0 then pick else s.next or 0]
	local part = if want and want.part.Parent then want.part else nil
	if part and not glow then
		local g = Instance.new("Highlight")
		g.FillColor, g.OutlineColor = Pad.GREEN, Color3.new(1, 1, 1)
		g.OutlineTransparency = 0.1
		g.DepthMode = Enum.HighlightDepthMode.Occluded
		g.Parent = workspace
		glow = g
	end
	if glow then
		glow.Enabled = part ~= nil
		glow.Adornee = part
		glow.FillTransparency = 0.62 + 0.2 * math.sin(os.clock() * 5)
	end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not up or not scene then
		return
	end
	local n = #scene.things
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		tapped(Vector2.new(input.Position.X, input.Position.Y))
	elseif input.KeyCode == Enum.KeyCode.DPadRight and n > 0 then
		pick = pick % n + 1
	elseif input.KeyCode == Enum.KeyCode.DPadLeft and n > 0 then
		pick = (pick - 2) % n + 1
	elseif input.KeyCode == Enum.KeyCode.ButtonR2 and scene.things[pick] then
		press(scene.things[pick])
	end
end)
UserInputService.TouchTap:Connect(function(places, processed)
	if not processed and places[1] then
		tapped(places[1])
	end
end)

return Hands
