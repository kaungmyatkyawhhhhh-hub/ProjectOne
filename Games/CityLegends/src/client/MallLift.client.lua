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
panel.AutomaticSize = Enum.AutomaticSize.X
panel.Size = UDim2.fromOffset(0, 92)
panel.Parent = gui
Instance.new("UIScale", panel).Scale = if touch then 0.85 else 1.25 -- (a PC screen is bigger)
local pad = Instance.new("UIPadding", panel)
pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 12), UDim.new(0, 12), UDim.new(0, 8), UDim.new(0, 10)
Pack.text("LIFT", 13, 3, { TextColor3 = Color3.fromRGB(200, 205, 218), Size = UDim2.new(1, 0, 0, 16), Parent = panel })
local row = Instance.new("Frame")
row.Position = UDim2.fromOffset(0, 20)
row.AutomaticSize = Enum.AutomaticSize.X
row.Size = UDim2.fromOffset(0, 56)
row.BackgroundTransparency = 1
row.Parent = panel
local list = Instance.new("UIListLayout", row)
list.FillDirection = Enum.FillDirection.Horizontal
list.Padding = UDim.new(0, 8)
list.SortOrder = Enum.SortOrder.LayoutOrder

local current: Model? = nil
local buttons: { [number]: any } = {}
local words: { [number]: any } = {}
local asked: number? = nil -- the floor tapped last, blue until the lift is there

local function look(i: number, style: string)
	Pack.paint(buttons[i], style, nil, "blue")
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
	for _, s in stops:GetChildren() do
		local i = tonumber(s.Name:match("^Stop(%d+)$"))
		if i then
			local b, word = Pack.button("dark", s:GetAttribute("Label") or tostring(i), 22, { LayoutOrder = i, Size = UDim2.fromOffset(56, 56), Parent = row })
			buttons[i], words[i] = b, word
			look(i, "dark")
			b.Activated:Connect(function()
				call:FireServer(lift, i)
				asked = i
				look(i, "pick")
			end)
		end
	end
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
	for i in buttons do
		look(i, if i == at then "green" elseif i == asked then "pick" else "dark")
	end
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
