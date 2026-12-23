-- Run in Play on the Client; no clicks of its own. Must FAIL before patch 4 and PASS after. It only judges what is on screen now, so run it once per scene:
--  A Dex's box up (Guide), standing at a machine: PC, then TestPhoneSize 844x390 + TestInput "Touch"     B phone, at an arm table
--  C phone, seated on a machine for 5 s     D Stats open     E HOME open beside a rack     F Genetics open in the arm room
local p = game.Players.LocalPlayer
local pg = p.PlayerGui
local cam = workspace.CurrentCamera
local out, bad = {}, 0
local function say(ok, text) if not ok then bad += 1 end table.insert(out, (if ok then "PASS " else "FAIL ") .. text) end
local function note(text) table.insert(out, "NOTE " .. text) end
local function shown(o)
	while o and o ~= pg do
		if o:IsA("GuiObject") and not o.Visible then return false end
		if o:IsA("LayerCollector") and not o.Enabled then return false end
		o = o.Parent
	end
	return o ~= nil
end
local function rect(o) return { o.AbsolutePosition.X, o.AbsolutePosition.Y, o.AbsolutePosition.X + o.AbsoluteSize.X, o.AbsolutePosition.Y + o.AbsoluteSize.Y } end
local function hit(a, b) return a[1] < b[3] - 1 and b[1] < a[3] - 1 and a[2] < b[4] - 1 and b[2] < a[4] - 1 end
local size = workspace:GetAttribute("TestPhoneSize")
local screen = if typeof(size) == "Vector2" then size else cam.ViewportSize
local phone = math.min(screen.X, screen.Y) < 500
note((if phone then "phone " else "PC ") .. tostring(screen))
local character = p.Character
local head = character and character:FindFirstChild("Head")
local inset = game:GetService("GuiService"):GetGuiInset()
-- where a world point stands, in the guis' own pixels
local function at(world) local v = cam:WorldToViewportPoint(world) return Vector2.new(v.X, v.Y) - inset, v.Z > 0 end
local headRect = nil
if head then
	local c, on = at(head.Position)
	local top = at(head.Position + Vector3.new(0, head.Size.Y / 2, 0))
	local h = math.abs(c.Y - top.Y)
	if on then headRect = { c.X - h, c.Y - h, c.X + h, c.Y + h } end
end

-- A. Dex's box
local dex = pg:FindFirstChild("Guide") and pg.Guide:FindFirstChild("CoachDialog", true)
local key = pg:FindFirstChild("MachineKey") and pg.MachineKey:FindFirstChild("Holder")
if dex and shown(dex) then
	local box = rect(dex)
	local nearest = math.huge
	for _, tag in ipairs({ "Machine", "ArmWrestleTable" }) do
		for _, m in ipairs(game:GetService("CollectionService"):GetTagged(tag)) do
			for _, d in ipairs(m:GetDescendants()) do
				if d:IsA("ProximityPrompt") and d.Enabled and d.Parent:IsA("Attachment") then
					nearest = math.min(nearest, (d.Parent.WorldPosition - character.HumanoidRootPart.Position).Magnitude)
				end
			end
		end
	end
	if nearest < 6 then say(key ~= nil and key.Visible, "the machine's key works while Dex talks") else note("no machine within 6 studs: key not judged") end
	if phone then
		local menu = pg.MainHud:FindFirstChild("MenuBar", true)
		if menu and shown(menu) then say(not hit(box, rect(menu)), "Dex's box is clear of the left buttons") end
		if headRect then say(not hit(box, headRect), "Dex's box is clear of your head") end
	end
	local words = dex:FindFirstChild("Text", true)
	say(words.TextFits, "Dex's words fit")
else note("Dex's box is not up") end
local skip = pg:FindFirstChild("GuideSkip") and pg.GuideSkip:FindFirstChild("Skip", true)
if skip and shown(skip) then
	local s, clear = rect(skip), true
	for _, d in ipairs(pg.RightColumn:GetDescendants()) do
		if d:IsA("TextLabel") and d.Text ~= "" and shown(d) and hit(s, rect(d)) then clear = false end
	end
	say(clear, "SKIP is clear of the growth card")
	if headRect then say(not hit(s, headRect), "SKIP is clear of your head") end
end

-- G. after HOME / Genetics closed everything must be back
local viewing = (pg:FindFirstChild("GeneticsScreen") and pg.GeneticsScreen.Enabled) or workspace:FindFirstChild("HomeBoard") ~= nil
if not viewing then say(p:GetAttribute("ClearShotOn") ~= true, "nothing is left hidden from HOME or Genetics") end

-- B. the key, GO TRAIN and the item bar
if key and shown(key) then
	local k = nil
	for _, d in ipairs(key:GetDescendants()) do
		if d:IsA("GuiObject") and d.Visible and (not d:IsA("TextLabel") or d.Text ~= "") then
			local r = rect(d)
			k = if k then { math.min(k[1], r[1]), math.min(k[2], r[2]), math.max(k[3], r[3]), math.max(k[4], r[4]) } else r
		end
	end
	local go = pg:FindFirstChild("GoTrain") and pg.GoTrain:FindFirstChild("GoTrain", true)
	if dex and shown(dex) then say(not hit(k, rect(dex)), "the key is clear of Dex's box") end
	if go and shown(go) then say(not hit(k, rect(go)), "GO TRAIN is clear of the key") else note("GO TRAIN is away") end
	local bar = pg:FindFirstChild("Hotbar") and pg.Hotbar:FindFirstChild("Slots", true)
	if bar and shown(bar) and bar.AbsoluteSize.X > 0 then say(not hit(k, rect(bar)), "the key is clear of the item bar") end
end

-- C. on a machine
if p:GetAttribute("OnMachine") == true and phone then
	local row = pg:FindFirstChild("TopTiles") and pg.TopTiles:FindFirstChild("Row")
	say(not (row and shown(row)), "no top-right row while lifting")
	local card = pg:FindFirstChild("RightColumn")
	say(not (card and card.Enabled), "no growth card while lifting")
end

-- D. the Core line
local labels = pg:FindFirstChild("StatsLabels")
if labels and labels.Enabled then note("Stats is open: look at the picture, the Core dot must be on the stomach (and not on the shorts)") end

-- E / F. what stands between the camera and you, measured on the parts' boxes
if pg:FindFirstChild("GeneticsScreen") and pg.GeneticsScreen.Enabled or workspace:FindFirstChild("HomeBoard") then
	local root = character.HumanoidRootPart
	local _, body = character:GetBoundingBox()
	local eye, blocked = cam.CFrame.Position, {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and not d:IsA("Terrain") and d.Transparency < 0.9 and d.LocalTransparencyModifier < 0.9 and not d:IsDescendantOf(character) then
			for _, y in ipairs({ 0.4, 0.18, -0.05 }) do
				local a, b = d.CFrame:PointToObjectSpace(eye), d.CFrame:PointToObjectSpace(root.Position + Vector3.new(0, body.Y * y, 0))
				local t0, t1 = 0, 1
				for _, x in ipairs({ "X", "Y", "Z" }) do
					local da, h = b[x] - a[x], d.Size[x] / 2
					if math.abs(da) < 1e-6 then if math.abs(a[x]) > h then t1 = -1 end
					else local n, f = (-h - a[x]) / da, (h - a[x]) / da t0, t1 = math.max(t0, math.min(n, f)), math.min(t1, math.max(n, f)) end
				end
				if t0 <= t1 then blocked[d.Parent.Name .. "/" .. d.Name] = true end
			end
		end
	end
	local names = {}
	for n in pairs(blocked) do table.insert(names, n) end
	say(#names == 0, "nothing stands between the camera and you" .. (if #names > 0 then ": " .. table.concat(names, ", ", 1, math.min(#names, 6)) else ""))
	local signs = 0
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BillboardGui") and d.Enabled and d.MaxDistance ~= 0 and d.MaxDistance > 1 and d.Name ~= "NameTag" then
			local o = d.Adornee or d.Parent
			if o and o:IsA("BasePart") and (o.Position - root.Position).Magnitude < 20 then signs += 1 end
		end
	end
	note(signs .. " floating signs still near you (your own tag is fine): look at the picture")
end
return (if bad == 0 then "PASS\n" else "FAIL\n") .. table.concat(out, "\n")
