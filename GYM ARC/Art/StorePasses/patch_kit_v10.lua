-- v10 Kit (7 Dec, owner via founder: "learn from blade ball"): Kit.Tag draws an OUTLINED LABEL (no chip plate), plus
-- Kit.Slab (slanted striped buy slab) and Kit.SlantTag (LIMITED / NEW!). Re-runnable.
local s = game.ReplicatedStorage.Shared.UI.Kit
local src = s.Source
local function once(a, b)
	local i = src:find(a, 1, true)
	assert(i, "missing: " .. a:sub(1, 60))
	assert(not src:find(a, i + 1, true), "twice: " .. a:sub(1, 60))
	src = src:sub(1, i - 1) .. b .. src:sub(i + #a)
end
-- 0) strip an earlier v10 slab block
do
	local a = src:find("-- (v10 slab)", 1, true)
	if a then
		local b = src:find("-- (v10 slab end)\n", a, true)
		src = src:sub(1, a - 1) .. src:sub(b + #"-- (v10 slab end)\n")
	end
end
-- 1) paintTag: label mode (strip an earlier v10 hook first)
do
	local a = src:find("\t-- (v10 label)", 1, true)
	if a then
		local b = src:find("\t-- (v10 label end)\n", a, true)
		src = src:sub(1, a - 1) .. src:sub(b + #"\t-- (v10 label end)\n")
	end
end
once([[	local icon = tag:FindFirstChild("Icon")
	if icon and icon:IsA("ImageLabel") and icon:GetAttribute("Flat") then icon.ImageColor3 = ink end
end
function Kit.SetTagColor]], [[	local icon = tag:FindFirstChild("Icon")
	if icon and icon:IsA("ImageLabel") and icon:GetAttribute("Flat") then icon.ImageColor3 = ink end
	-- (v10 label) (7 Dec, owner: "u see in blade ball, there is none of that": no chip plates) a tag is an OUTLINED LABEL:
	-- the word in its colour (grey/white = white, gold = #FFD43B) with a thick near-black stroke, its icon in front; no plate,
	-- edge or gloss. A caller that really wants the old plate sets tag:SetAttribute("Plate", true) before painting.
	if tag:GetAttribute("Plate") ~= true then
		local _, s2, v2 = color:ToHSV()
		local lab = if s2 < 0.18 or v2 < 0.2 then WHITE else color:Lerp(WHITE, 0.08)
		if math.abs(color.R - 1) < 0.08 and color.G > 0.7 and color.B < 0.45 then lab = Color3.fromHex("#FFD43B") end
		tag.BackgroundTransparency = 1
		tag:SetAttribute("TagInk", lab)
		for _, ch in ipairs(tag:GetChildren()) do
			if ch:IsA("UIStroke") then ch.Enabled = false
			elseif ch:IsA("UIGradient") then ch.Enabled = false
			elseif ch:IsA("GuiObject") and ch.Name ~= "Text" and ch.Name ~= "Icon" then ch.Visible = false
			elseif ch:IsA("Folder") then for _, f in ipairs(ch:GetDescendants()) do if f:IsA("GuiObject") then f.Visible = false end end end
		end
		if word and word:IsA("TextLabel") then
			word.TextColor3 = lab
			local stroke = word:FindFirstChild("TextStroke")
			if stroke and stroke:IsA("UIStroke") then
				stroke.Color, stroke.Transparency = Color3.fromHex("#101019"), 0
				stroke.Thickness = math.max(1.6, word.TextSize * 0.11)
				stroke.LineJoinMode = Enum.LineJoinMode.Round
			end
		end
		if icon and icon:IsA("ImageLabel") and icon:GetAttribute("Flat") then icon.ImageColor3 = lab end
	end
	-- (v10 label end)
end
function Kit.SetTagColor]])

-- 2) Kit.Slab / Kit.SlantTag
local SLAB = [==[
-- (v10 slab) (7 Dec, the Blade Ball buttons study: vault Research/2026-12-07 Blade Ball shop buttons and labels study)
-- Kit.Slab(style, props, opts): a slanted (15 deg) striped buy slab, an ImageButton. styles: Gold (Buy), Green (TRY / go),
-- Red (LIMITED), Navy (timer), Grey (sold out). Painted art (Art/UIKit/slab_7dec): a parallelogram mask tinted by a gradient,
-- a dark copy under it as the lip, 3 faint 35 deg stripes. Words: white heavy, stroked in the colour's own dark ink.
-- opts: text, robux (number: "Buy [R$] 799"), icon (a Pieces icon before the text), textScale (0-1 of the height), slant
-- (false = a straight bar with rounded corners). Returns slab, setText(text, robux?).
local SLAB_ART = { mask = "rbxassetid://83300872304243", stripes = "rbxassetid://134348801524423", tag = "rbxassetid://119437392727504",
	bar = "rbxassetid://82796150368591" }
Kit.SlabArt = SLAB_ART
local SLAB_STYLE = {
	Gold = { "#FFE654", "#FFC000", "#452300", "#B07A00" },
	Green = { "#86F53A", "#3FC21A", "#10270B", "#1F7A12" },
	Red = { "#FF4552", "#E0101E", "#3A0308", "#8A0A12" },
	Navy = { "#1E3E74", "#142F5C", "#070F1F", "#0A1830" },
	Grey = { "#8A93A3", "#5F6878", "#1A1E26", "#3A404C" },
}
function Kit.Slab(style: string, props: { [string]: any }?, opts: { [string]: any }?)
	props = props or {}
	opts = opts or {}
	local st = SLAB_STYLE[style] or SLAB_STYLE.Gold
	local z = props.ZIndex or 1
	local slant = opts.slant ~= false
	props.BackgroundTransparency = 1
	if not opts.label then
		props.AutoButtonColor = false
		props.Image = ""
	end
	local slab = New(if opts.label then "Frame" else "ImageButton", props)
	local function piece(name, image, zi, color, extra)
		local p = New("ImageLabel", { Name = name, BackgroundTransparency = 1, Image = image, ImageColor3 = color, ScaleType = Enum.ScaleType.Stretch,
			Size = UDim2.fromScale(1, 1), ZIndex = zi, Parent = slab })
		if not slant then
			p.Image = ""
			p.BackgroundTransparency = 0
			p.BackgroundColor3 = color
			New("UICorner", { CornerRadius = UDim.new(0.18, 0), Parent = p })
		end
		for k, v in pairs(extra or {}) do p[k] = v end
		return p
	end
	-- the lip: the same shape in the dark shade, 3 px lower
	piece("Lip", SLAB_ART.mask, z, Color3.fromHex(st[4]), { Position = UDim2.new(0, 0, 0, 3) })
	local body = piece("Body", SLAB_ART.mask, z + 1, Color3.new(1, 1, 1))
	New("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.fromHex(st[1]), Color3.fromHex(st[2])), Parent = body })
	if slant then
		New("ImageLabel", { Name = "Stripes", BackgroundTransparency = 1, Image = SLAB_ART.stripes, ScaleType = Enum.ScaleType.Stretch,
			Size = UDim2.fromScale(1, 1), ZIndex = z + 2, Parent = slab })
	end
	local row = New("Frame", { Name = "Content", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = z + 3, Parent = slab }, {
		New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	local ink = Color3.fromHex(st[3])
	local function word(name, order)
		local t = New("TextLabel", { Name = name, BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromScale(0, 1),
			FontFace = Font.fromEnum(Enum.Font.FredokaOne), TextColor3 = Color3.new(1, 1, 1), TextScaled = false,
			LayoutOrder = order, ZIndex = z + 4, Parent = row })
		local ok, UIFonts = pcall(require, script.Parent:WaitForChild("UIFonts"))
		if ok and UIFonts.Display then t.FontFace = UIFonts.Display end
		New("UIStroke", { Name = "TextStroke", Color = ink, LineJoinMode = Enum.LineJoinMode.Round, Parent = t })
		return t
	end
	local icon = if opts.icon then Pieces.Icon(opts.icon, Color3.new(1, 1, 1), { Name = "Icon", LayoutOrder = 1, ZIndex = z + 4, Parent = row }) else nil
	local main = word("Text", 2)
	local rbx = Pieces.Icon("robux", Color3.new(1, 1, 1), { Name = "Robux", LayoutOrder = 3, ZIndex = z + 4, Visible = false, Parent = row })
	local price = word("Price", 4)
	local function size()
		local h = slab.AbsoluteSize.Y
		local sc = 1
		local g = slab.Parent
		-- (the slab's own units: AbsoluteSize / every UIScale above it)
		while g and g:IsA("GuiBase2d") do
			local u = g:FindFirstChildOfClass("UIScale")
			if u then sc *= u.Scale end
			g = g.Parent
		end
		h = if sc > 0 then h / sc else h
		if h <= 0 then h = props.Size and props.Size.Y.Offset or 30 end
		local ts = math.max(14, math.floor(h * (opts.textScale or 0.58)))
		for _, t in ipairs({ main, price }) do
			t.TextSize = ts
			t.TextStroke.Thickness = math.max(1.6, ts * 0.09)
		end
		local isz = math.floor(ts * 0.9)
		rbx.Size = UDim2.fromOffset(isz, isz)
		if icon then icon.Size = UDim2.fromOffset(isz, isz) end
		row.Position = UDim2.fromOffset(if slant then math.floor(h * 0.06) else 0, -1)
	end
	local function setText(text: string, robux: number?)
		main.Text = text or ""
		main.Visible = main.Text ~= ""
		rbx.Visible = robux ~= nil
		price.Visible = robux ~= nil
		price.Text = if robux then tostring(robux) else ""
	end
	setText(opts.text or "", opts.robux)
	slab:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	task.defer(size)
	if not opts.label then
		-- press: 1 -> 0.95 -> 1 (0.14 s)
		local scale = New("UIScale", { Name = "PressScale", Parent = slab })
		local TS = game:GetService("TweenService")
		slab.MouseButton1Down:Connect(function() TS:Create(scale, TweenInfo.new(0.06), { Scale = 0.95 }):Play() end)
		slab.MouseButton1Up:Connect(function() TS:Create(scale, TweenInfo.new(0.08, Enum.EasingStyle.Back), { Scale = 1 }):Play() end)
		slab.MouseLeave:Connect(function() scale.Scale = 1 end)
	end
	return slab, setText
end
-- Kit.SlantTag(text, style, props): a LIMITED / NEW! tag: the slanted plate (no stripes), white heavy italic word.
function Kit.SlantTag(text: string, style: string, props: { [string]: any }?)
	local tag, setText = Kit.Slab(style, props, { text = text, label = true, textScale = 0.66 })
	for _, n in ipairs({ "Lip", "Body" }) do
		local p = tag:FindFirstChild(n)
		if p and p.Image ~= "" then p.Image = SLAB_ART.tag end
	end
	local st = tag:FindFirstChild("Stripes")
	if st then st:Destroy() end
	local w = tag.Content:FindFirstChild("Text")
	if w then
		local f = w.FontFace
		w.FontFace = Font.new(f.Family, Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
	end
	return tag, setText
end
-- (v10 slab end)
]==]
once("function Kit.SetTagColor(tag: GuiObject, color: Color3)", SLAB .. "function Kit.SetTagColor(tag: GuiObject, color: Color3)")
local fn, err = loadstring(src)
assert(fn, err)
game:GetService("ScriptEditorService"):UpdateSourceAsync(s, function() return src end)
return "kit v10 applied, " .. #src
