-- SignKit (builder, run from the command bar / MCP; not shipped to players)
-- (29 Nov, owner: "all the signs are trash rn" -> one sign system, from the ChatGPT + Gemini sign review)
-- Restyles every player-facing SurfaceGui sign IN PLACE: same labels, same names (scripts find Title / Rule / Plate /
-- Small / Name / Price / TextLabel), only fonts, fills, outlines and a themed panel change. Realistic props (plates,
-- treadmill screens, posters, leaderboard rows, photos, containers, shop fronts) are left alone.
local SignKit = {}

local TITLE_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Heavy, Enum.FontStyle.Italic)
local SUB_FONT = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal)
local INK = Color3.fromHex("#080D17")

local function hex(h) return Color3.fromHex(h) end
-- panel = sign face, rim = frame colour, title = gradient stops, sub = small text colour
local THEMES = {
	standard = { panel = hex("#151C29"), rim = hex("#69798E"), title = { hex("#FFFFFF"), hex("#E2E8F0") }, sub = hex("#D4DEEC") },
	xmas = { panel = hex("#981E2B"), rim = hex("#D6AA50"), title = { hex("#FFFFFF"), hex("#FFE7A0") }, sub = hex("#FFE7A0") },
	ice = { panel = hex("#101830"), rim = hex("#87D5F5"), title = { hex("#FFFFFF"), hex("#BFE6FF") }, sub = hex("#FFD36B") },
	gem = { panel = hex("#21152F"), rim = hex("#9966D9"), title = { hex("#FFFFFF"), hex("#E2CCFF") }, sub = hex("#D9C4FF") },
	members = { panel = hex("#102923"), rim = hex("#54AF88"), title = { hex("#FFFFFF"), hex("#D6F5E6") }, sub = hex("#65E6A0") },
	vip = { panel = hex("#17151D"), rim = hex("#C99A40"), title = { hex("#FFE7A0"), hex("#FFC34D") }, sub = hex("#FFE7A0") },
	golden = { panel = hex("#21190D"), rim = hex("#B78A36"), title = { hex("#FFE7A0"), hex("#FFC34D") }, sub = hex("#F3DDAA") },
	strongman = { panel = hex("#392329"), rim = hex("#B75A45"), title = { hex("#FFFFFF"), hex("#FFE2C8") }, sub = hex("#FFC9A8") },
	hall = { panel = hex("#10182B"), rim = hex("#FFC34D"), title = { hex("#FFE7A0"), hex("#FFC34D") }, sub = hex("#FFE7A0") },
	lock = { panel = hex("#141923"), rim = hex("#626B7D"), title = { hex("#FFFFFF"), hex("#E2E8F0") }, sub = hex("#FFC34D") },
	street = { panel = hex("#1E3A2C"), rim = hex("#8FB59E"), title = { hex("#FFFFFF"), hex("#FFFFFF") }, sub = hex("#D4DEEC"), plain = true },
	pro = { panel = hex("#151C29"), rim = hex("#FF4B4B"), title = { hex("#FFFFFF"), hex("#E2E8F0") }, sub = hex("#D4DEEC") },
}

-- which signs get the system (path patterns, first match wins) and their theme
local RULES = {
	{ "Buildings%.Building%.ShopSign", nil }, -- town shop fronts stay realistic
	{ "LeaderboardWall%.Panel", nil }, { "LeaderboardStand%.Panel", nil }, { "LeaderboardStand%.BackPanel", nil },
	{ "LockPlate", "lock" }, { "LockSign", "lock" }, { "Shutter%.SignBoard", "lock" },
	{ "TitanSign", "ice" },
	{ "%.Xmas%.", "xmas" },
	{ "GemMineGym%.PlateForge%.Rack%.Tag_", "gem" }, { "GemMineGym", "gem" },
	{ "MembersGym", "members" },
	{ "VipGym", "vip" },
	{ "GoldenEraGym", "golden" },
	{ "HallOfFame", "hall" },
	{ "StrongmanYard", "strongman" }, { "YardGate%.GateSign", "strongman" }, { "YardDoor%.YardSignInside", "strongman" },
	{ "Street%.Signpost%.Arrow", "street" }, { "BeachGym%.AreaSign", "street" },
	{ "ProBadge", "pro" }, { "ProGym%.Props%.ZoneSign", "standard" }, { "ProGym%.ZoneSignsEast", "standard" },
	{ "Feature_Trainers%.TrainerDesk%.FrontPanel", "standard" }, { "CoachSign", "standard" }, { "FrontDesk%.DeskSign", "standard" },
	{ "Feature_Leaderboards%..-%.Header$", "standard" },
	{ "AgencyDesk_Powerlifting", "strongman" }, { "PowerliftingGym%.Facade%.SignBoard", "strongman" }, { "PRBell", "strongman" },
	{ "SportsCourt%.CourtSign", "standard" },
	{ "PumpShop%.Storefront", "standard" }, { "PumpShop%.Interior%.BackWall%.BackSign", "standard" },
	{ "PumpShop%.Interior%.DnaLab%.DnaSign", "standard" }, { "PumpShop%.Interior%.GearCorner%.GearSign", "standard" },
	{ "Sauna%.SaunaSign", "standard" }, { "ClothingStore%.Sign", "standard" },
	{ "GymFront%.GymSign", "standard" },
	{ "^ProgressMirror", "standard" },
}
SignKit.Themes = THEMES

function SignKit.ThemeFor(sg: SurfaceGui)
	local path = sg.Parent:GetFullName():gsub("^Workspace%.", "")
	for _, r in ipairs(RULES) do
		if path:find(r[1]) then return r[2] and THEMES[r[2]], r[2] end
	end
	return nil
end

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

-- restyle one SurfaceGui with a theme
function SignKit.Apply(sg: SurfaceGui, theme)
	local canvas = sg.AbsoluteSize
	if canvas.X < 2 or canvas.Y < 2 then return false end
	local old = sg:FindFirstChild("SignPanel"); if old then old:Destroy() end
	local labels = {}
	for _, d in ipairs(sg:GetDescendants()) do
		if d:IsA("TextLabel") and d.Name ~= "TitleShadow" then table.insert(labels, d) end
	end
	if #labels == 0 then return false end
	-- the title is the tallest label
	table.sort(labels, function(a, b) return a.AbsoluteSize.Y > b.AbsoluteSize.Y end)
	local h0 = labels[1].AbsoluteSize.Y

	-- the themed panel: face colour with a lighter top, a rim, a thin top highlight (no labels inside: Frame only)
	local short = math.min(canvas.X, canvas.Y)
	local rimPx = math.clamp(math.floor(short * 0.045 + 0.5), 2, 14)
	local panel = child(sg, "Frame", { Name = "SignPanel", BackgroundColor3 = theme.panel, BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -rimPx * 2, 1, -rimPx * 2), ZIndex = 0 })
	child(panel, "UICorner", { CornerRadius = UDim.new(0, math.floor(short * 0.08)) })
	child(panel, "UIStroke", { Color = theme.rim, Thickness = rimPx, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	if not theme.plain then
		child(panel, "UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.72, 0.72, 0.72)) })
		child(panel, "Frame", { Name = "Shine", BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.82, BorderSizePixel = 0,
			Position = UDim2.new(0.04, 0, 0, math.max(1, math.floor(rimPx * 0.5))), Size = UDim2.new(0.92, 0, 0, math.max(1, math.floor(rimPx * 0.4))), ZIndex = 1 })
	end
	panel:SetAttribute("SignKit", true)

	-- hide old backgrounds that would cover the panel (plain frames/labels behind the text)
	for _, d in ipairs(sg:GetDescendants()) do
		if d:IsA("GuiObject") and not d:IsDescendantOf(panel) and d ~= panel then
			if d:IsA("TextLabel") or (d:IsA("Frame") and not d:FindFirstChildWhichIsA("UICorner") and d.Name ~= "PriceRow" and d.Name ~= "Ribbon") then
				d.BackgroundTransparency = 1
			end
			if d.ZIndex < 2 then d.ZIndex = 2 end
		end
		if d:IsA("ImageLabel") and d.Name ~= "CaneIcon" and d.Image ~= "" and not d:IsDescendantOf(panel) then
			-- old plate textures / backgrounds: the panel replaces them
			local big = d.AbsoluteSize.X > canvas.X * 0.7 and d.AbsoluteSize.Y > canvas.Y * 0.6
			if big then d.ImageTransparency = 1 end
		end
	end

	for i, l in ipairs(labels) do
		local isTitle = (i == 1) or (l.AbsoluteSize.Y >= h0 * 0.8)
		clearDeco(l)
		l.TextStrokeTransparency = 1
		l.BackgroundTransparency = 1
		if not l.RichText then l.Text = string.upper(l.Text) end
		local textH = if l.TextScaled then l.AbsoluteSize.Y * 0.8 else l.TextSize
		if isTitle then
			l.FontFace = TITLE_FONT
			l.TextColor3 = Color3.new(1, 1, 1)
			child(l, "UIGradient", { Rotation = 90, Color = ColorSequence.new(theme.title[1], theme.title[2]) })
			child(l, "UIStroke", { Color = INK, Thickness = math.clamp(textH * 0.06, 1.5, 10), LineJoinMode = Enum.LineJoinMode.Round })
		else
			l.FontFace = SUB_FONT
			l.TextColor3 = theme.sub
			child(l, "UIStroke", { Color = INK, Thickness = math.clamp(textH * 0.05, 1, 5), LineJoinMode = Enum.LineJoinMode.Round })
		end
	end
	sg:SetAttribute("SignKit", "29Nov")
	return true
end

-- restyle every matching sign in the workspace; returns counts by theme
function SignKit.ApplyAll()
	local counts, total = {}, 0
	for _, sg in ipairs(workspace:GetDescendants()) do
		if sg:IsA("SurfaceGui") and sg.Parent then
			local theme, name = SignKit.ThemeFor(sg)
			if theme and name ~= "ice" and not sg.Parent:GetFullName():find("LiftRig%.SignBoard") then
				local hasText = sg:FindFirstChildWhichIsA("TextLabel", true)
				if hasText and SignKit.Apply(sg, theme) then
					counts[name] = (counts[name] or 0) + 1
					total += 1
				end
			end
		end
	end
	return total, counts
end

return SignKit
