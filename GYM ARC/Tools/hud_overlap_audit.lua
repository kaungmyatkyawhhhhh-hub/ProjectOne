-- GYM ARC HUD overlap audit (6 Dec 2026, owner: "test everything with phone mode, u see how that bug showed when it
-- was on mobile device"). Run with execute_luau in the CLIENT datamodel during Play, once per emulated device
-- (Studio's device bar: iPhone SE, iPhone 14, Galaxy A06, iPad ...). Read-only: it changes nothing.
-- Reports, in screen px:
--   CORE  something sits under Roblox's own top-left buttons (GuiService.TopbarInset.Min.X) - e.g. a DEAL tag
--   OFF   a button / text runs past a screen edge
--   OVER  two pieces from different widgets overlap (> 20% of the smaller one), e.g. a top-bar pill over a tile
--   FIT   a text label whose text does not fit (TextFits false, no truncation set)
local GuiService = game:GetService("GuiService")
local player = game:GetService("Players").LocalPlayer
local pg = player:WaitForChild("PlayerGui")
local vp = workspace.CurrentCamera.ViewportSize
local inset = GuiService.TopbarInset
local gi = GuiService:GetGuiInset().Y
local core = { x0 = 0, y0 = -gi, x1 = inset.Min.X, y1 = inset.Max.Y - gi } -- (in AbsolutePosition space)

local function shown(g: GuiObject): boolean
	local p = g
	while p and p ~= pg do
		if p:IsA("GuiObject") and not p.Visible then return false end
		if p:IsA("LayerCollector") and not p.Enabled then return false end
		if p:IsA("CanvasGroup") and p.GroupTransparency > 0.95 then return false end
		p = p.Parent
	end
	return p == pg
end
local function invisible(g: GuiObject): boolean
	local bgOff = g.BackgroundTransparency > 0.95
	if g:FindFirstAncestorWhichIsA("BillboardGui") or g:FindFirstAncestorWhichIsA("SurfaceGui") then return true end -- (3D boards, not HUD)
	if g:IsA("TextLabel") or g:IsA("TextButton") then
		return bgOff and (g.Text == "" or g.TextTransparency > 0.95) and not g:FindFirstChildWhichIsA("ImageLabel")
	elseif g:IsA("ImageLabel") or g:IsA("ImageButton") then
		return bgOff and (g.Image == "" or g.ImageTransparency > 0.95)
	end
	return true
end
-- the widget a piece belongs to: its nearest button (or self), else its ancestor two levels under the ScreenGui
local function widget(g: Instance): Instance
	local p = g
	while p and p ~= pg do
		if p:IsA("GuiButton") then return p end
		p = p.Parent
	end
	local chain = {}
	p = g
	while p and p ~= pg do table.insert(chain, 1, p) p = p.Parent end
	return chain[3] or chain[2] or g
end
local function clipped(g: GuiObject): boolean -- inside a ClipsDescendants / ScrollingFrame parent (scrolling lists)
	local p = g.Parent
	while p and p ~= pg do
		if p:IsA("ScrollingFrame") then return true end
		p = p.Parent
	end
	return false
end

local pieces = {}
for _, g in ipairs(pg:GetDescendants()) do
	if (g:IsA("GuiButton") or g:IsA("TextLabel") or g:IsA("ImageLabel")) and g.AbsoluteSize.X >= 8 and g.AbsoluteSize.Y >= 8 and shown(g) and not invisible(g)
		and not clipped(g) and g.Name ~= "Depth" and not g:FindFirstAncestor("Depth") and g.Name ~= "Overlay" then
		local a, s = g.AbsolutePosition, g.AbsoluteSize
		table.insert(pieces, { g = g, w = widget(g), x0 = a.X, y0 = a.Y, x1 = a.X + s.X, y1 = a.Y + s.Y, area = s.X * s.Y })
	end
end

local out, seen = {}, {}
local function name(g) return (g:FindFirstAncestorOfClass("ScreenGui") and g:FindFirstAncestorOfClass("ScreenGui").Name or "?") .. ":" .. (g:GetFullName():match("[^%.]+%.[^%.]+%.[^%.]+$") or g.Name) end
local function add(kind, text) if not seen[kind .. text] then seen[kind .. text] = true table.insert(out, kind .. " " .. text) end end
for _, p in ipairs(pieces) do
	local ix = math.min(p.x1, core.x1) - math.max(p.x0, core.x0)
	local iy = math.min(p.y1, core.y1) - math.max(p.y0, core.y0)
	if ix > 4 and iy > 4 and p.g:FindFirstAncestorOfClass("ScreenGui").Name ~= "TopbarStandard" then add("CORE", name(p.g)) end
	if p.g:IsA("GuiButton") or p.g:IsA("TextLabel") then
		-- (AbsolutePosition's origin is under the top bar: screen y = y + the inset height)
		local top = GuiService:GetGuiInset().Y
		if p.x0 < -2 or p.y0 + top < -2 or p.x1 > vp.X + 2 or p.y1 + top > vp.Y + 2 then add("OFF", name(p.g) .. string.format(" [%d,%d - %d,%d]", p.x0, p.y0, p.x1, p.y1)) end
	end
	if p.g:IsA("TextLabel") and not p.g.TextFits and p.g.TextTruncate == Enum.TextTruncate.None and not p.g.TextScaled and p.g.Text ~= "" then
		add("FIT", name(p.g) .. ' "' .. p.g.Text:sub(1, 40) .. '"')
	end
end
for i = 1, #pieces do
	local a = pieces[i]
	for j = i + 1, #pieces do
		local b = pieces[j]
		if a.w ~= b.w and not a.g:IsDescendantOf(b.g) and not b.g:IsDescendantOf(a.g) and not a.w:IsDescendantOf(b.w) and not b.w:IsDescendantOf(a.w) then
			local ix = math.min(a.x1, b.x1) - math.max(a.x0, b.x0)
			local iy = math.min(a.y1, b.y1) - math.max(a.y0, b.y0)
			if ix > 2 and iy > 2 and ix * iy > 0.2 * math.min(a.area, b.area) then
				add("OVER", name(a.w) .. "  x  " .. name(b.w))
			end
		end
	end
end
table.sort(out)
table.insert(out, 1, string.format("viewport %dx%d, core buttons end x=%d, top bar h=%d, %d pieces", vp.X, vp.Y, inset.Min.X, inset.Max.Y, #pieces))
return table.concat(out, "\n")
