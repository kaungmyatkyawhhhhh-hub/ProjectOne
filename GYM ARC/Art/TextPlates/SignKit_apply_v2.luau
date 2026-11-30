local function child(parent, class, props)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

local function clearDeco(obj)
	for _, c in ipairs(obj:GetChildren()) do
		if c:IsA("UIStroke") or c:IsA("UIGradient") then c:Destroy() end
	end
end

-- (30 Nov, owner: "it just revamped the text, not the fonts or anything or details") v2: the sign face is plate ART
-- (two 9-sliced PNGs drawn from SVG: a top-lit face with an inner shadow, a gloss band and a bottom lip, and a bevelled
-- rim), every title gets a darker DEPTH copy under it (TextDepthClient keeps its words in step), sub-lines are upright
-- Builder Sans ExtraBold, and outlines are 5% / 3.5% of the text height in ink #080C14.
local ART = { Fill = "rbxassetid://109634047000681", Rim = "rbxassetid://116202457466589" }
local SUB_FONT2 = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold)
local PLAIN_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold)
local INK2 = Color3.fromHex("#080C14")
-- the depth copy's colour for a fill: gold words get bronze, everything else slate
local function depthFor(c: Color3): Color3
	local h, sat = c:ToHSV()
	if sat > 0.25 and h > 0.07 and h < 0.17 then return Color3.fromHex("#82500D") end
	return Color3.fromHex("#39475B")
end
local OURS = { SignPanel = true, SignRim = true, CaneIcon = true, CoinIcon = true }

-- restyle one SurfaceGui with a theme
function SignKit.Apply(sg: SurfaceGui, theme)
	local canvas = sg.AbsoluteSize
	if canvas.X < 2 or canvas.Y < 2 then return false end
	for _, name in ipairs({ "SignPanel", "SignRim" }) do
		local old = sg:FindFirstChild(name); if old then old:Destroy() end
	end
	for _, d in ipairs(sg:GetDescendants()) do
		if d.Name == "TitleDepth" and d:GetAttribute("DepthOf") then d:Destroy() end
	end
	local labels = {}
	for _, d in ipairs(sg:GetDescendants()) do
		if d:IsA("TextLabel") and d.Name ~= "TitleShadow" then table.insert(labels, d) end
	end
	if #labels == 0 then return false end
	-- the title is the tallest label
	table.sort(labels, function(a, b) return a.AbsoluteSize.Y > b.AbsoluteSize.Y end)
	local h0 = labels[1].AbsoluteSize.Y

	-- the plate: the face (tinted with the theme's panel colour; the picture's middle grey is 0.54) and the rim on top
	local short = math.min(canvas.X, canvas.Y)
	local rimPx = math.clamp(short * 0.05, 3, 16)
	local slice = rimPx / 14 -- the rim is 14 px wide in the 512 x 256 picture
	local p = theme.panel
	local mid = if theme.plain then 0.62 else 0.54
	local tint = Color3.new(math.min(1, p.R / mid), math.min(1, p.G / mid), math.min(1, p.B / mid))
	local panel = child(sg, "ImageLabel", { Name = "SignPanel", BackgroundTransparency = 1, Image = ART.Fill, ImageColor3 = tint,
		ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(60, 70, 452, 190), SliceScale = slice,
		Size = UDim2.fromScale(1, 1), ZIndex = 0 })
	child(sg, "ImageLabel", { Name = "SignRim", BackgroundTransparency = 1, Image = ART.Rim, ImageColor3 = theme.rim,
		ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(60, 60, 452, 196), SliceScale = slice,
		Size = UDim2.fromScale(1, 1), ZIndex = 1 })
	panel:SetAttribute("SignKit", true)

	-- hide old backgrounds that would cover the plate (plain frames/labels behind the text)
	for _, d in ipairs(sg:GetDescendants()) do
		if d:IsA("GuiObject") and not OURS[d.Name] then
			if d:IsA("TextLabel") or (d:IsA("Frame") and not d:FindFirstChildWhichIsA("UICorner") and d.Name ~= "PriceRow" and d.Name ~= "Ribbon") then
				d.BackgroundTransparency = 1
			end
			if d.ZIndex < 2 then d.ZIndex = 2 end
		end
		if d:IsA("ImageLabel") and not OURS[d.Name] and d.Image ~= "" then
			-- old plate textures / backgrounds: the plate replaces them
			local big = d.AbsoluteSize.X > canvas.X * 0.7 and d.AbsoluteSize.Y > canvas.Y * 0.6
			if big then d.ImageTransparency = 1 end
		end
	end

	local CollectionService = game:GetService("CollectionService")
	for i, l in ipairs(labels) do
		local isTitle = (i == 1) or (l.AbsoluteSize.Y >= h0 * 0.8)
		clearDeco(l)
		l.TextStrokeTransparency = 1
		l.BackgroundTransparency = 1
		if not l.RichText then l.Text = string.upper(l.Text) end
		local textH = if l.TextScaled then l.AbsoluteSize.Y * 0.8 else l.TextSize
		if l.ZIndex < 3 then l.ZIndex = 3 end
		if isTitle then
			l.FontFace = if theme.plain then PLAIN_FONT else TITLE_FONT
			l.TextColor3 = Color3.new(1, 1, 1)
			child(l, "UIGradient", { Rotation = 90, Color = ColorSequence.new(theme.title[1], theme.title[2]) })
			local px = math.clamp(textH * 0.05, 1.5, 9)
			child(l, "UIStroke", { Color = INK2, Thickness = px, LineJoinMode = Enum.LineJoinMode.Round })
			-- the depth copy: the same words, 7% lower, darker, with the same outline (not on the plain street signs, and
			-- not in a list layout, where a copy can't sit under its label)
			local listed = l.Parent:FindFirstChildWhichIsA("UIListLayout") or l.Parent:FindFirstChildWhichIsA("UIGridLayout")
			if not theme.plain and textH >= 14 and not listed then
				local depth = Instance.new("TextLabel")
				depth.Name = "TitleDepth"
				depth:SetAttribute("DepthOf", l.Name)
				depth.BackgroundTransparency = 1
				depth.RichText, depth.FontFace = false, l.FontFace
				depth.Text = if l.RichText then (l.Text:gsub("<[^>]->", "")) else l.Text
				depth.TextScaled, depth.TextSize, depth.TextWrapped = l.TextScaled, l.TextSize, l.TextWrapped
				depth.TextXAlignment, depth.TextYAlignment = l.TextXAlignment, l.TextYAlignment
				depth.AnchorPoint, depth.Size, depth.Rotation = l.AnchorPoint, l.Size, l.Rotation
				depth.Position = l.Position + UDim2.fromOffset(0, math.max(2, math.floor(textH * 0.07 + 0.5)))
				depth.TextColor3 = depthFor(theme.title[2])
				depth.ZIndex = l.ZIndex - 1
				depth.Visible = l.Visible
				local limit = l:FindFirstChildOfClass("UITextSizeConstraint"); if limit then limit:Clone().Parent = depth end
				child(depth, "UIStroke", { Color = INK2, Thickness = px, LineJoinMode = Enum.LineJoinMode.Round })
				depth.Parent = l.Parent
				CollectionService:AddTag(depth, "TextDepth")
			end
		else
			l.FontFace = SUB_FONT2
			l.TextColor3 = theme.sub
			child(l, "UIStroke", { Color = INK2, Thickness = math.clamp(textH * 0.035, 1, 4), LineJoinMode = Enum.LineJoinMode.Round })
		end
	end
	sg:SetAttribute("SignKit", "30Nov")
	return true
end

