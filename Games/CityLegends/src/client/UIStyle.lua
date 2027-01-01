--[[
	UIStyle (client)
	One finish for every screen in the game (owner, 2026-10-24: "make all the UI looks
	professionally made by a game development studio"). The menus are built by many scripts with
	the old Gotham fonts; this pass runs over everything in PlayerGui, now and as it's made:

	  * type: Montserrat (the 3D Ui Pack's letters) in four weights, mapped from the Gotham weights
	    the scripts ask for, so headings, labels and numbers read as one family;
	  * panels (24 Dec, the approved black outline look): square corners, a soft top-to-bottom sheen and a thick
	    dark outline (accent outlines - selections, warnings - are left as they are);
	  * old buttons (a TextButton with a UICorner) get the kit's picture (PackKit.skin); colour swatches stay plain;
	  * buttons: they sink to 90% under a press and spring back; under a mouse they grow up to 5%.

	World signs and the car clusters (SurfaceGuis in the world) are not touched.
]]

local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local Pack = require(script.Parent:WaitForChild("PackKit"))

local UIStyle = {}
UIStyle.pressed = nil :: any -- the button pressed last and when (UI.setCash: the coins fly from it)
UIStyle.pressedAt = -99

local FAMILY = "rbxasset://fonts/families/Montserrat.json"
local MONO = "rbxasset://fonts/families/RobotoMono.json"

local WEIGHT: { [Enum.Font]: Enum.FontWeight } = {
	[Enum.Font.GothamBlack] = Enum.FontWeight.Heavy,
	[Enum.Font.GothamBold] = Enum.FontWeight.Bold,
	[Enum.Font.GothamMedium] = Enum.FontWeight.Medium,
	[Enum.Font.Gotham] = Enum.FontWeight.Regular,
	[Enum.Font.SourceSansBold] = Enum.FontWeight.Bold,
	[Enum.Font.SourceSans] = Enum.FontWeight.Regular,
}

local done: { [Instance]: boolean } = setmetatable({}, { __mode = "k" }) :: any
local fontsWork = pcall(function()
	return Font.new(FAMILY, Enum.FontWeight.Bold)
end)

local function styleText(t: any)
	if not fontsWork then
		return
	end
	local ok, font = pcall(function()
		return t.Font
	end)
	if not ok then
		return
	end
	local w = WEIGHT[font]
	if w then
		t.FontFace = Font.new(FAMILY, w)
	elseif font == Enum.Font.RobotoMono or font == Enum.Font.Code then
		t.FontFace = Font.new(MONO, Enum.FontWeight.Medium)
	end
end

-- a panel: a dark, mostly opaque frame with rounded corners
local function isPanel(f: GuiObject): boolean
	if f.BackgroundTransparency > 0.45 or not f:FindFirstChildOfClass("UICorner") then
		return false
	end
	local c = f.BackgroundColor3
	return math.max(c.R, c.G, c.B) < 0.22 and f.AbsoluteSize.X > 40 and f.AbsoluteSize.Y > 24
end

-- the kit has square corners; a real circle (a dot, a round map) stays round
local function square(f: GuiObject)
	local c = f:FindFirstChildOfClass("UICorner")
	if not c or c.CornerRadius.Scale > 0 or c.CornerRadius.Offset <= 3 then
		return
	end
	local w, h = f.AbsoluteSize.X, f.AbsoluteSize.Y
	if math.abs(w - h) < 2 and w < 30 then
		return
	end
	c.CornerRadius = UDim.new(0, 2)
end

local function plainLine(s: UIStroke): boolean
	local _, sat = s.Color:ToHSV()
	return s.Color == Config.Theme.Stroke or (sat < 0.2 and s.Transparency > 0.6)
end

local function stylePanel(f: GuiObject)
	square(f)
	if not f:FindFirstChildOfClass("UIGradient") then
		local g = Instance.new("UIGradient")
		g.Rotation = 90
		g.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(206, 210, 222))
		g.Parent = f
	end
	local s = f:FindFirstChildOfClass("UIStroke")
	if s and plainLine(s) then
		s.Color = Pack.INK
		s.Transparency = 0
		s.Thickness = if f.AbsoluteSize.Y > 150 then 3 else 1.5
		s.LineJoinMode = Enum.LineJoinMode.Miter
	end
end

-- an old plain button: the kit's picture. A colour to pick (no words, nothing in it) or a rarity tile (its own
-- gradient) keeps its look, square
local function skinOld(b: any)
	if b:GetAttribute("Skin") or b.BackgroundTransparency > 0.5 or not b:FindFirstChildOfClass("UICorner") then
		return
	end
	if b:FindFirstChildOfClass("UIGradient") or (b.Text == "" and not b:FindFirstChildWhichIsA("GuiObject")) then
		square(b)
		return
	end
	Pack.skin(b)
end

local function styleButton(b: GuiButton)
	local scale = b:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	scale.Parent = b
	local info = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local back = TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local grow = TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	b.MouseButton1Down:Connect(function()
		UIStyle.pressed, UIStyle.pressedAt = b, os.clock()
		-- (2 Jan 2027) 8 px at most: a whole card at 0.9 slid its button away under the mouse, and the click was lost
		TweenService:Create(scale, info, { Scale = math.max(0.9, 1 - 8 / math.max(1, b.AbsoluteSize.X, b.AbsoluteSize.Y)) }):Play()
	end)
	local function release()
		TweenService:Create(scale, back, { Scale = 1 }):Play()
	end
	b.MouseButton1Up:Connect(release)
	b.MouseLeave:Connect(release)
	-- (24 Dec) under a mouse it grows a little, never into its neighbour: 6 px at most
	b.MouseEnter:Connect(function()
		if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and b.Active and b.Interactable and not GuiService.ReducedMotionEnabled then
			TweenService:Create(scale, grow, { Scale = 1 + math.min(0.05, 6 / math.max(1, b.AbsoluteSize.X)) }):Play()
		end
	end)
end

local function style(d: Instance)
	if done[d] then
		return
	end
	if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
		done[d] = true
		styleText(d :: any)
	end
	local own = d:IsA("GuiButton") and d:FindFirstChildOfClass("UIScale")
	if d:IsA("GuiButton") and (not own or own.Name == "Pop") then -- ("Pop": PackKit's, for a card that popped in)
		done[d] = true
		styleButton(d)
	end
	if d:IsA("TextButton") then
		task.defer(function()
			if d.Parent then
				skinOld(d)
			end
		end)
	end
	if d:IsA("Frame") then
		-- (sized once laid out)
		task.defer(function()
			if d.Parent and not done[d] and isPanel(d) then
				done[d] = true
				stylePanel(d)
			end
		end)
	end
end

function UIStyle.init()
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	for _, d in pg:GetDescendants() do
		style(d)
	end
	pg.DescendantAdded:Connect(style)
end

return UIStyle
