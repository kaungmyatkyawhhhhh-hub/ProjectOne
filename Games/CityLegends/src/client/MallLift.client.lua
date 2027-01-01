--[[
	MallLift (client, 2026-11-19): the floor picker inside a lift car (Models tagged "MallLift", run by the server's
	MallMovers). While the player stands in a car a small panel shows one big button per floor (B1, G, 1, 2, 3), the
	current floor lit; a tap sends MallLiftCall(lift, floor). Phone-first: 56 px buttons, bottom middle above the
	thumbstick zone. Checks twice a second, and only when a lift is within 80 studs.
]]
local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Pack = require(script.Parent:WaitForChild("PackKit"))
local Poses = require(script.Parent:WaitForChild("Poses")) :: any

local player = Players.LocalPlayer
local call = ReplicatedStorage:WaitForChild("MallLiftCall", 30)
if not call then
	return
end

local gui = Instance.new("ScreenGui")
gui.Name = "MallLiftPanel"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.DisplayOrder = 8
gui.Parent = player:WaitForChild("PlayerGui")

gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- (24 Dec) the kit's tile and square buttons
local panel = Pack.piece("tile")
panel.AnchorPoint = Vector2.new(0.5, 1)
local touch = game:GetService("UserInputService").TouchEnabled
panel.Position = UDim2.new(0.5, 0, 1, if touch then -20 else -150) -- (a phone: under the HUD's cards, between the stick and the jump button)
panel.Size = UDim2.fromOffset(100, 96) -- (its width: build)
panel.Parent = gui
Instance.new("UIScale", panel).Scale = if touch then 0.85 else 1.25 -- (a PC screen is bigger)
Pack.text("LIFT", 13, 0, { TextColor3 = Color3.fromRGB(200, 205, 218), Position = UDim2.fromOffset(0, 8), Size = UDim2.new(1, 0, 0, 16), ZIndex = 2, Parent = panel })
local row = Instance.new("Frame")
row.Position = UDim2.fromOffset(0, 29)
row.Size = UDim2.new(1, 0, 0, 56)
row.BackgroundTransparency = 1
row.ZIndex = 2
row.Parent = panel
local list = Instance.new("UIListLayout", row)
list.FillDirection = Enum.FillDirection.Horizontal
list.Padding = UDim.new(0, 8)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.HorizontalAlignment = Enum.HorizontalAlignment.Center

local current: Model? = nil
local buttons: { [number]: any } = {}
local words: { [number]: any } = {}
local asked: number? = nil -- the floor tapped last, lit until the lift is there

local function look(i: number, style: string)
	Pack.paint(buttons[i], style)
end

-- one lit button, like a real lift: the floor it goes to, else the floor it stands on
local function light(at: any)
	for i in buttons do
		look(i, if i == (asked or at) then "pick" else "dark")
	end
end

local function build(lift: Model)
	for _, b in buttons do
		b:Destroy()
	end
	buttons, asked = {}, nil
	local stops = lift:FindFirstChild("Stops")
	if not stops then
		return
	end
	local n = 0
	for _, s in stops:GetChildren() do
		local i = tonumber(s.Name:match("^Stop(%d+)$"))
		if i then
			local b, word = Pack.button("dark", s:GetAttribute("Label") or tostring(i), 22, { LayoutOrder = i, Size = UDim2.fromOffset(56, 56), Parent = row })
			buttons[i], words[i] = b, word
			n += 1
			b.Activated:Connect(function()
				call:FireServer(lift, i)
				-- (1 Jan 2027: his hand goes to the wall beside the doors)
				local wall = lift:FindFirstChild("Car")
				wall = wall and wall:FindFirstChild("CarDoorR")
				local c = player.Character
				local root = c and c:FindFirstChild("HumanoidRootPart")
				if wall and wall:IsA("BasePart") and root and root:IsA("BasePart") then
					local to = wall.Position - root.Position
					Poses.play(player, "press", root.Position + Vector3.new(to.X, 0, to.Z).Unit * 1.9 + Vector3.new(0, 0.5, 0))
				end
				asked = i
				light(i)
			end)
		end
	end
	panel.Size = UDim2.fromOffset(n * 64 - 8 + 24, 96)
end

local function carOf(lift: Model): BasePart?
	local car = lift:FindFirstChild("Car")
	return car and (car.PrimaryPart or car:FindFirstChild("Floor")) :: BasePart?
end

local function inside(lift: Model, root: BasePart): boolean
	local f = carOf(lift)
	if not f then
		return false
	end
	local rel = f.CFrame:PointToObjectSpace(root.Position)
	return math.abs(rel.X) < f.Size.X / 2 and math.abs(rel.Z) < f.Size.Z / 2 and rel.Y > -1 and rel.Y < (lift:GetAttribute("CarHeight") or 8)
end

local function refresh(lift: Model)
	local at = lift:GetAttribute("At")
	if asked == at then
		asked = nil
	end
	light(at)
end

while true do
	task.wait(0.5)
	local c = player.Character
	local root = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
	local found: Model? = nil
	if root then
		for _, lift in CollectionService:GetTagged("MallLift") do
			local f = carOf(lift)
			if f and (f.Position - root.Position).Magnitude < 80 and inside(lift, root) then
				found = lift
				break
			end
		end
	end
	if found ~= current then
		current = found
		if found then
			build(found)
		end
		gui.Enabled = found ~= nil
	end
	if current then
		refresh(current)
	end
end
